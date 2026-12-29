import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

interface ServiceAccount {
  project_id: string;
  client_email: string;
  private_key: string;
}

function base64UrlEncode(input: Uint8Array | string): string {
  const bytes = typeof input === 'string' ? new TextEncoder().encode(input) : input;
  let binary = '';
  for (let i = 0; i < bytes.length; i++) {
    binary += String.fromCharCode(bytes[i]);
  }
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function getFcmAccessToken(sa: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = base64UrlEncode(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claim = base64UrlEncode(
    JSON.stringify({
      iss: sa.client_email,
      scope: 'https://www.googleapis.com/auth/firebase.messaging',
      aud: 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600,
    }),
  );
  const signingInput = `${header}.${claim}`;

  const pemBody = sa.private_key
    .replace(/-----BEGIN PRIVATE KEY-----/g, '')
    .replace(/-----END PRIVATE KEY-----/g, '')
    .replace(/\s+/g, '');
  const binaryDer = Uint8Array.from(atob(pemBody), (c) => c.charCodeAt(0));

  const cryptoKey = await crypto.subtle.importKey(
    'pkcs8',
    binaryDer.buffer,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    cryptoKey,
    new TextEncoder().encode(signingInput),
  );
  const jwt = `${signingInput}.${base64UrlEncode(new Uint8Array(signature))}`;

  const tokenRes = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: `grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=${jwt}`,
  });
  const tokenJson = await tokenRes.json();
  if (!tokenRes.ok || !tokenJson.access_token) {
    throw new Error(`OAuth token exchange failed: ${JSON.stringify(tokenJson)}`);
  }
  return tokenJson.access_token;
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const fcmJsonRaw = Deno.env.get('FCM_SERVICE_ACCOUNT_JSON');

    if (!fcmJsonRaw) {
      return new Response(
        JSON.stringify({ error: 'FCM_SERVICE_ACCOUNT_JSON secret not configured.' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    // Require service-role authorization so only scheduled cron/backend triggers can run the worker
    const authHeader = req.headers.get('Authorization');
    if (authHeader !== `Bearer ${serviceRoleKey}`) {
      return new Response(
        JSON.stringify({ error: 'Unauthorized worker invocation.' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const sa: ServiceAccount = JSON.parse(fcmJsonRaw);
    const adminClient = createClient(supabaseUrl, serviceRoleKey);
    const nowIso = new Date().toISOString();

    const { data: dueRows, error: fetchError } = await adminClient
      .from('notification_outbox')
      .select('*')
      .eq('status', 'pending')
      .lte('send_at_utc', nowIso)
      .order('send_at_utc', { ascending: true })
      .limit(50);

    if (fetchError) {
      return new Response(
        JSON.stringify({ error: fetchError.message }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    if (!dueRows || dueRows.length === 0) {
      return new Response(
        JSON.stringify({ processed: 0 }),
        { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const accessToken = await getFcmAccessToken(sa);
    let sentCount = 0;

    for (const row of dueRows) {
      // Claim row atomically
      const { data: claimed } = await adminClient
        .from('notification_outbox')
        .update({ status: 'processing', attempts: (row.attempts ?? 0) + 1 })
        .eq('id', row.id)
        .eq('status', 'pending')
        .select()
        .maybeSingle();

      if (!claimed) continue;

      if (row.expires_at_utc && new Date(row.expires_at_utc) < new Date()) {
        await adminClient
          .from('notification_outbox')
          .update({ status: 'cancelled', last_error: 'Expired before delivery' })
          .eq('id', row.id);
        continue;
      }

      // Check preferences
      const { data: prefs } = await adminClient
        .from('notification_preferences')
        .select('*')
        .eq('user_id', row.user_id)
        .maybeSingle();

      const globalOk = prefs?.global_enabled ?? true;
      const categoryCol = `${row.category}_enabled`;
      const categoryOk = prefs && categoryCol in prefs ? Boolean(prefs[categoryCol]) : true;
      if (!globalOk || !categoryOk) {
        await adminClient
          .from('notification_outbox')
          .update({ status: 'cancelled', last_error: 'Opted out by user preference' })
          .eq('id', row.id);
        continue;
      }

      const { data: devices } = await adminClient
        .from('notification_devices')
        .select('id, fcm_token')
        .eq('user_id', row.user_id)
        .eq('is_active', true)
        .eq('notifications_enabled', true);

      if (!devices || devices.length === 0) {
        await adminClient
          .from('notification_outbox')
          .update({ status: 'cancelled', last_error: 'No active devices' })
          .eq('id', row.id);
        continue;
      }

      const useGeneric = prefs?.lock_screen_privacy ?? true;
      const title = useGeneric && row.category !== 'general'
        ? 'Bloom'
        : row.title;
      const body = useGeneric && row.category !== 'general'
        ? 'You have a new Bloom reminder.'
        : row.body;

      let delivered = false;
      let lastErr = '';

      for (const dev of devices) {
        const fcmRes = await fetch(
          `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`,
          {
            method: 'POST',
            headers: {
              Authorization: `Bearer ${accessToken}`,
              'Content-Type': 'application/json',
            },
            body: JSON.stringify({
              message: {
                token: dev.fcm_token,
                notification: { title, body },
                data: row.action_route ? { page: String(row.action_route) } : {},
              },
            }),
          },
        );

        if (fcmRes.ok) {
          delivered = true;
        } else {
          const errText = await fcmRes.text();
          lastErr = errText.slice(0, 300);
          if (errText.includes('UNREGISTERED') || errText.includes('INVALID_ARGUMENT')) {
            await adminClient
              .from('notification_devices')
              .update({ is_active: false, updated_at: nowIso })
              .eq('id', dev.id);
          }
        }
      }

      if (delivered) {
        sentCount++;
        await adminClient
          .from('notification_outbox')
          .update({ status: 'sent', sent_at: nowIso, last_error: null })
          .eq('id', row.id);
      } else {
        const nextStatus = (claimed.attempts ?? 1) >= 3 ? 'failed' : 'pending';
        await adminClient
          .from('notification_outbox')
          .update({ status: nextStatus, last_error: lastErr })
          .eq('id', row.id);
      }
    }

    return new Response(
      JSON.stringify({ processed: dueRows.length, sent: sentCount }),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({ error: err instanceof Error ? err.message : 'Unexpected worker error.' }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  }
});
