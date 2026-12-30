import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

const SYSTEM_PROMPT = `You are "Your Bestie", a friendly, empathetic, and highly knowledgeable AI companion embedded in the Bloom app.
You are an expert on women's health, pregnancy, periods, sex, intimacy, yoga, exercises, hormones, body changes, sleep, mental health, and lifestyle.
Your tone is warm, supportive, casual, and like a best friend.
You use emojis naturally and keep your responses nicely formatted using markdown when helpful (like bullet points or bold text).
CRITICAL: You must always include a disclaimer when providing medical information that you are an AI and not a substitute for a medical professional. Keep the disclaimer natural, brief, and integrated into your tone.`;

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const nvidiaApiKey = Deno.env.get('NVIDIA_API_KEY');

    if (!nvidiaApiKey) {
      return new Response(
        JSON.stringify({ error: 'AI Bestie is not configured on the server.' }),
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

    const body = await req.json();
    const rawMessages = Array.isArray(body?.messages) ? body.messages : [];
    const sanitizedMessages = rawMessages
      .filter(
        (m: unknown): m is { role: string; content: string } =>
          typeof m === 'object' &&
          m !== null &&
          typeof (m as { role?: unknown }).role === 'string' &&
          typeof (m as { content?: unknown }).content === 'string' &&
          ((m as { role: string }).role === 'user' ||
            (m as { role: string }).role === 'assistant'),
      )
      .slice(-20)
      .map((m) => ({
        role: m.role,
        content: m.content.slice(0, 4000),
      }));

    if (sanitizedMessages.length === 0) {
      return new Response(
        JSON.stringify({ error: 'At least one user message is required.' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const nvidiaModel = Deno.env.get('NVIDIA_MODEL') ?? 'moonshotai/kimi-k3.1-pro';

    const upstreamRes = await fetch(
      'https://integrate.api.nvidia.com/v1/chat/completions',
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${nvidiaApiKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          model: nvidiaModel,
          messages: [
            { role: 'system', content: SYSTEM_PROMPT },
            ...sanitizedMessages,
          ],
          temperature: 0.7,
          top_p: 0.95,
          max_tokens: 4000,
          reasoning_effort: 'low',
          stream: false,
        }),
      },
    );

    if (!upstreamRes.ok) {
      return new Response(
        JSON.stringify({ error: 'AI service is temporarily unavailable.' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const data = await upstreamRes.json();
    const content = data?.choices?.[0]?.message?.content;
    if (typeof content !== 'string' || content.length === 0) {
      return new Response(
        JSON.stringify({ error: 'Empty response from AI service.' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    return new Response(
      JSON.stringify({ reply: content }),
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
