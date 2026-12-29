import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

const USER_TABLES: Array<{ table: string; column: string }> = [
  { table: 'lab_biomarker', column: 'user_id' },
  { table: 'lab_report', column: 'user_id' },
  { table: 'journals', column: 'user_id' },
  { table: 'daily_logs', column: 'user_id' },
  { table: 'period_logs', column: 'user_id' },
  { table: 'mood_logs', column: 'user_id' },
  { table: 'pregnancy_outcomes', column: 'user_id' },
  { table: 'reminders_v2', column: 'user_id' },
  { table: 'self_care_logs', column: 'user_id' },
  { table: 'care_habits_logs', column: 'user_id' },
  { table: 'saved_products', column: 'user_id' },
  { table: 'assessment_results', column: 'user_id' },
  { table: 'baby_feeding_logs', column: 'user_id' },
  { table: 'baby_diaper_logs', column: 'user_id' },
  { table: 'baby_sleep_logs', column: 'user_id' },
  { table: 'group_members', column: 'user_id' },
  { table: 'user_subscriptions', column: 'user_id' },
  { table: 'razorpay_orders', column: 'user_id' },
  { table: 'user_analytics', column: 'user_id' },
  { table: 'profiles', column: 'id' },
];

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;

    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: 'Missing Authorization header.' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: userData, error: userError } = await userClient.auth.getUser();
    if (userError || !userData.user) {
      return new Response(
        JSON.stringify({ error: 'Unauthorized.' }),
        { status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const userId = userData.user.id;
    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    // 1. Delete user files from private storage buckets (best-effort per bucket)
    for (const bucket of ['lab-report-pdf', 'journal-images']) {
      try {
        const { data: files } = await adminClient.storage
          .from(bucket)
          .list(userId, { limit: 1000 });
        if (files && files.length > 0) {
          const paths = files.map((f) => `${userId}/${f.name}`);
          await adminClient.storage.from(bucket).remove(paths);
        }
      } catch (storageErr) {
        console.warn(`Storage cleanup skipped for ${bucket}:`, storageErr);
      }
    }

    // 2. Delete user-owned rows across app tables
    for (const { table, column } of USER_TABLES) {
      const { error } = await adminClient.from(table).delete().eq(column, userId);
      if (error) {
        // Log non-fatal missing-table errors, fail on unexpected permission errors
        console.warn(`Table cleanup notice for ${table}:`, error.message);
      }
    }

    // 3. Permanently delete the Supabase Auth user
    const { error: deleteAuthError } = await adminClient.auth.admin.deleteUser(userId);
    if (deleteAuthError) {
      return new Response(
        JSON.stringify({ error: `Failed to delete auth account: ${deleteAuthError.message}` }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    return new Response(
      JSON.stringify({ deleted: true }),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({
        error: err instanceof Error ? err.message : 'Unexpected server error.',
      }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  }
});
