import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

const MAX_TEXT_CHARS = 12000;
const MAX_BASE64_CHARS = 8_000_000; // ~6 MB binary payload
const ALLOWED_MIME_TYPES = new Set([
  'image/jpeg',
  'image/jpg',
  'image/png',
  'image/webp',
  'application/pdf',
]);

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const geminiApiKey = Deno.env.get('GEMINI_API_KEY');
    const geminiModel = Deno.env.get('GEMINI_MODEL') ?? 'gemini-2.5-flash';

    if (!geminiApiKey) {
      return new Response(
        JSON.stringify({ error: 'Lab analyzer AI is not configured on the server.' }),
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
    const fileName = String(body?.fileName ?? 'report').slice(0, 200);
    const rawText = typeof body?.text === 'string' ? body.text.trim() : '';
    const fileBase64 = typeof body?.fileBase64 === 'string' ? body.fileBase64 : '';
    const rawMime = typeof body?.mimeType === 'string' ? body.mimeType.trim().toLowerCase() : 'image/jpeg';
    const mimeType = ALLOWED_MIME_TYPES.has(rawMime) ? rawMime : '';

    if (!rawText && !fileBase64) {
      return new Response(
        JSON.stringify({ error: 'No text or image data provided for analysis.' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    if (fileBase64 && !mimeType) {
      return new Response(
        JSON.stringify({ error: 'Unsupported file type. Upload a PDF, JPEG, PNG, or WebP.' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    if (fileBase64.length > MAX_BASE64_CHARS) {
      return new Response(
        JSON.stringify({ error: 'Uploaded file is too large for analysis.' }),
        { status: 413, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const truncatedText =
      rawText.length > MAX_TEXT_CHARS ? rawText.slice(0, MAX_TEXT_CHARS) : rawText;

    const promptText = `
You are a board-certified clinical laboratory pathologist and medical AI analyzer.
First, verify if this document is actually a medical or diagnostic lab report. If it is NOT a medical report (e.g., it's a resume, a bill, a normal letter, or random text), set "isMedicalReport" to false and return empty arrays. Do not try to extract names, ages, dates, or non-medical parameters as biomarkers.
If it is a medical report, set "isMedicalReport" to true and extract ALL diagnostic test markers, their values, units, reference ranges, and health statuses.

Report Filename: ${fileName}
Extracted Document Text:
${truncatedText}

Return strict JSON only (no markdown wrapping, no extra text) matching this JSON structure:
{
  "isMedicalReport": true,
  "title": "Comprehensive Diagnostic Lab Report",
  "overallScore": 80,
  "overallStatus": "Good — Minor Biomarker Adjustments Needed",
  "biomarkers": [
    {
      "name": "Test Name",
      "value": 12.6,
      "unit": "g/dL",
      "referenceRange": "11.5 - 16.5",
      "status": "normal",
      "category": "Blood & Iron",
      "clinicalInsight": "Detailed medical explanation of this marker result."
    }
  ],
  "keyFindings": ["Key finding bullet point 1"],
  "dietRecommendations": ["Diet recommendation 1"],
  "supplementRecommendations": ["Supplement recommendation 1"],
  "lifestyleRecommendations": ["Lifestyle recommendation 1"],
  "questionsForDoctor": ["Question for doctor 1"]
}

Note: For status, use strictly one of: "normal", "high", "low", "borderline".
Category should be one of: "Blood & Iron", "Thyroid", "Hormones", "Vitamins", "Metabolic", "Lipids", "Liver Function", "Kidney Function", "General Diagnostics".
`;

    const parts: Array<Record<string, unknown>> = [{ text: promptText }];
    if (!truncatedText && fileBase64) {
      parts.push({
        inline_data: {
          mime_type: mimeType,
          data: fileBase64,
        },
      });
    }

    const requestBody = {
      contents: [{ parts }],
      generationConfig: { responseMimeType: 'application/json' },
    };

    const isAuthKey = geminiApiKey.startsWith('AQ.');
    const endpoint = isAuthKey
      ? `https://generativelanguage.googleapis.com/v1beta/models/${geminiModel}:generateContent`
      : `https://generativelanguage.googleapis.com/v1beta/models/${geminiModel}:generateContent?key=${geminiApiKey}`;
    const headers: Record<string, string> = {
      'Content-Type': 'application/json',
      ...(isAuthKey ? { 'x-goog-api-key': geminiApiKey } : {}),
    };

    const upstreamRes = await fetch(endpoint, {
      method: 'POST',
      headers,
      body: JSON.stringify(requestBody),
    });

    if (!upstreamRes.ok) {
      return new Response(
        JSON.stringify({ error: `Gemini AI error (${upstreamRes.status}).` }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    const resJson = await upstreamRes.json();
    let rawJson = resJson?.candidates?.[0]?.content?.parts?.[0]?.text ?? '';
    if (typeof rawJson !== 'string' || !rawJson.trim()) {
      return new Response(
        JSON.stringify({ error: 'Empty response from Gemini AI.' }),
        { status: 502, headers: { ...corsHeaders, 'Content-Type': 'application/json' } },
      );
    }

    rawJson = rawJson
      .replace(/^```json\s*/i, '')
      .replace(/^```\s*/i, '')
      .replace(/```$/i, '')
      .trim();

    const parsedData = JSON.parse(rawJson);
    return new Response(
      JSON.stringify({ report: parsedData }),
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
