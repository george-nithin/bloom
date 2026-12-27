import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

// Authoritative server-side plan pricing in INR paise (1 INR = 100 paise).
// Never trust prices sent from the client app.
const PLAN_PRICES_PAISE: Record<string, { monthly: number; yearly: number }> = {
  cycle: { monthly: 9900, yearly: 89900 },
  pregnancy: { monthly: 14900, yearly: 134900 },
  postpartum: { monthly: 14900, yearly: 134900 },
  premium: { monthly: 29900, yearly: 269900 },
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const razorpayKeyId = Deno.env.get('RAZORPAY_KEY_ID');
    const razorpayKeySecret = Deno.env.get('RAZORPAY_KEY_SECRET');

    if (!razorpayKeyId || !razorpayKeySecret) {
      return new Response(
        JSON.stringify({ error: 'Razorpay credentials not configured on server.' }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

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

    const { tier, isYearly } = await req.json();
    const pricing = PLAN_PRICES_PAISE[String(tier)];
    if (!pricing) {
      return new Response(
        JSON.stringify({ error: 'Invalid subscription tier.' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const amountPaise = isYearly ? pricing.yearly : pricing.monthly;
    const receipt = `bloom_${userData.user.id.slice(0, 8)}_${Date.now()}`;

    const basicAuth = btoa(`${razorpayKeyId}:${razorpayKeySecret}`);
    const rzpRes = await fetch('https://api.razorpay.com/v1/orders', {
      method: 'POST',
      headers: {
        Authorization: `Basic ${basicAuth}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        amount: amountPaise,
        currency: 'INR',
        receipt,
        notes: {
          user_id: userData.user.id,
          tier: String(tier),
          is_yearly: String(Boolean(isYearly)),
        },
      }),
    });

    const rzpOrder = await rzpRes.json();
    if (!rzpRes.ok) {
      return new Response(
        JSON.stringify({ error: rzpOrder?.error?.description ?? 'Failed to create Razorpay order.' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const adminClient = createClient(supabaseUrl, serviceRoleKey);
    const { error: insertError } = await adminClient.from('razorpay_orders').insert({
      user_id: userData.user.id,
      razorpay_order_id: rzpOrder.id,
      tier: String(tier),
      is_yearly: Boolean(isYearly),
      amount_paise: amountPaise,
      currency: 'INR',
      status: 'created',
    });

    if (insertError) {
      console.error('razorpay_orders insert error:', insertError);
      return new Response(
        JSON.stringify({ error: `Failed to record order: ${insertError.message}` }),
        { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    return new Response(
      JSON.stringify({
        order_id: rzpOrder.id,
        amount: amountPaise,
        currency: 'INR',
        key_id: razorpayKeyId,
      }),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({ error: err instanceof Error ? err.message : 'Unexpected server error.' }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
    );
  }
});
