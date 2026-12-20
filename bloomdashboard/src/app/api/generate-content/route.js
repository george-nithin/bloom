// AI Content Generation API
// OmniRoute primary (felo/felo-chat → auto/best-free) → Gemini → OpenAI → Groq fallback
import { verifyAdminRequest } from '../../../lib/adminAuth';

function buildArticlePrompt(topic) {
  return `You are a professional women's health content writer for a healthcare app called Bloom.
Research and write a comprehensive, medically accurate, empathetic article about:

TOPIC: "${topic}"

Return ONLY valid JSON (no markdown, no backticks, no extra text):
{
  "title": "<clear engaging title>",
  "subtitle": "<one comprehensive sentence describing what the article covers>",
  "icon_name": "<a single relevant emoji>",
  "content_blocks": [
    { "heading": "Overview", "description": "<2-3 paragraphs, engaging introduction>" },
    { "heading": "What Is It?", "description": "<definition and basic explanation>" },
    { "heading": "Common Causes", "description": "<detailed paragraph-style explanation>" },
    { "heading": "Signs and Symptoms", "description": "<comprehensive descriptions>" },
    { "heading": "Hormonal Factors", "description": "<how hormones relate>" },
    { "heading": "Lifestyle Factors", "description": "<diet, sleep, stress, exercise connections>" },
    { "heading": "Medical Conditions Linked", "description": "<related conditions>" },
    { "heading": "Diagnosis", "description": "<how doctors diagnose, tests involved>" },
    { "heading": "Treatment Options", "description": "<medical and non-medical treatments>" },
    { "heading": "Lifestyle Changes That Help", "description": "<practical daily changes>" },
    { "heading": "Self-Care Tips", "description": "<gentle actionable advice>" },
    { "heading": "Possible Complications", "description": "<if left untreated>" },
    { "heading": "When Should You See a Doctor?", "description": "<clear red flags and guidance>" },
    { "heading": "Frequently Asked Questions", "description": "<3-5 Q&A pairs as Q: ... A: ...>" },
    { "heading": "Key Takeaways", "description": "<5-7 bullet points using • as bullet>" }
  ]
}

Write each description with 2-5 rich informative sentences. Plain text only. Address reader as you.`;
}

function buildPhotoCardPrompt(topic) {
  return `You are a professional women's health content writer for the Bloom healthcare app.
Research and write a comprehensive, medically accurate, and content-rich photo insight explainer about:

TOPIC: "${topic}"

Return ONLY valid JSON (no markdown, no backticks, no extra text):
{
  "title": "<clear engaging title>",
  "icon_name": "<a single relevant emoji>",
  "content_blocks": [
    { "heading": "What You Need to Know", "description": "<2-3 rich paragraphs — engaging introduction and hook>" },
    { "heading": "Understanding the Basics", "description": "<comprehensive explanation for someone new>" },
    { "heading": "Why It Happens", "description": "<detailed, in-depth explanation of the causes>" },
    { "heading": "What It Feels Like", "description": "<relatable, highly detailed description of symptoms>" },
    { "heading": "Effective Solutions & Tips", "description": "<5-7 rich tips, each explained in detail>" },
    { "heading": "When to Get Professional Help", "description": "<clear, detailed guidance on seeing a doctor and red flags>" },
    { "heading": "Key Takeaways & Facts", "description": "<2-3 paragraphs of surprising, empowering, or informative facts>" }
  ]
}

Write each description with 3-5 rich informative sentences or detailed bullet points. Make the content big and rich, just like a full article. Plain text only. Address the reader as you.`;
}

function parseJSON(text) {
  // Strip markdown fences
  let cleaned = text.replace(/```json\n?/g, '').replace(/```\n?/g, '').trim();
  // Extract first JSON object
  const start = cleaned.indexOf('{');
  const end = cleaned.lastIndexOf('}');
  if (start === -1 || end === -1) throw new Error('No JSON object found in response');
  return JSON.parse(cleaned.slice(start, end + 1));
}

async function callOpenAICompatible({ baseURL, apiKey, model, prompt, providerName }) {
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 150000); // 150s timeout

  try {
    const response = await fetch(`${baseURL}/chat/completions`, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model,
        messages: [
          {
            role: 'system',
            content: "You are a professional women's health content writer. Respond ONLY with valid JSON. No markdown fences, no extra text before or after the JSON."
          },
          { role: 'user', content: prompt }
        ],
        temperature: 0.7,
        stream: false,
      }),
      signal: controller.signal,
    });

    clearTimeout(timeout);

    if (!response.ok) {
      const err = await response.json().catch(() => ({}));
      throw new Error(`HTTP ${response.status}: ${err.error?.message || response.statusText}`);
    }

    const contentType = response.headers.get('content-type') || '';
    
    // Handle SSE streaming response (some OmniRoute providers stream by default)
    if (contentType.includes('text/event-stream')) {
      const text = await response.text();
      let fullContent = '';
      for (const line of text.split('\n')) {
        if (line.startsWith('data: ') && !line.includes('[DONE]')) {
          try {
            const chunk = JSON.parse(line.slice(6));
            const delta = chunk.choices?.[0]?.delta?.content;
            if (delta) fullContent += delta;
          } catch {}
        }
      }
      if (!fullContent) throw new Error(`${providerName} returned empty streaming content`);
      return parseJSON(fullContent);
    }

    // Normal JSON response
    const data = await response.json();
    const text = data.choices?.[0]?.message?.content;
    if (!text) throw new Error(`${providerName} returned empty content`);
    return parseJSON(text);

  } finally {
    clearTimeout(timeout);
  }
}

async function generateWithOmniRouteFelo(prompt) {
  const apiKey = process.env.OMNIROUTE_API_KEY;
  const baseURL = process.env.OMNIROUTE_BASE_URL || 'http://localhost:20128/v1';
  if (!apiKey) throw new Error('OMNIROUTE_API_KEY not set');
  return callOpenAICompatible({ baseURL, apiKey, model: 'felo/felo-chat', prompt, providerName: 'OmniRoute (Felo)' });
}

async function generateWithOmniRouteFree(prompt) {
  const apiKey = process.env.OMNIROUTE_API_KEY;
  const baseURL = process.env.OMNIROUTE_BASE_URL || 'http://localhost:20128/v1';
  if (!apiKey) throw new Error('OMNIROUTE_API_KEY not set');
  return callOpenAICompatible({ baseURL, apiKey, model: 'auto/best-free', prompt, providerName: 'OmniRoute (Auto-Free)' });
}

async function generateWithOpenAI(prompt) {
  const apiKey = process.env.OPENAI_API_KEY;
  if (!apiKey) throw new Error('OPENAI_API_KEY not set');
  return callOpenAICompatible({
    baseURL: 'https://api.openai.com/v1',
    apiKey, model: 'gpt-4o-mini', prompt, providerName: 'OpenAI'
  });
}

async function generateWithGemini(prompt) {
  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) throw new Error('GEMINI_API_KEY not set');
  return callOpenAICompatible({
    baseURL: 'https://generativelanguage.googleapis.com/v1beta/openai',
    apiKey, model: 'gemini-2.0-flash', prompt, providerName: 'Gemini'
  });
}

async function generateWithGroq(prompt) {
  const apiKey = process.env.GROQ_API_KEY;
  if (!apiKey) throw new Error('GROQ_API_KEY not set');
  return callOpenAICompatible({
    baseURL: 'https://api.groq.com/openai/v1',
    apiKey, model: 'llama-3.3-70b-versatile', prompt, providerName: 'Groq'
  });
}

async function generateWithFallback(prompt) {
  const providers = [
    { name: 'OmniRoute/Felo',     fn: generateWithOmniRouteFelo },
    { name: 'OmniRoute/AutoFree', fn: generateWithOmniRouteFree },
    { name: 'Gemini',             fn: generateWithGemini },
    { name: 'OpenAI',             fn: generateWithOpenAI },
    { name: 'Groq',               fn: generateWithGroq },
  ];

  const errors = [];
  for (const { name, fn } of providers) {
    try {
      console.log(`[AI Generate] Trying ${name}...`);
      const result = await fn(prompt);
      console.log(`[AI Generate] ✓ Success with ${name}`);
      return { result, provider: name };
    } catch (err) {
      console.warn(`[AI Generate] ✗ ${name} failed: ${err.message}`);
      errors.push(`${name}: ${err.message}`);
    }
  }
  throw new Error(`All AI providers failed:\n${errors.join('\n')}`);
}

export async function POST(request) {
  const auth = await verifyAdminRequest(request);
  if (!auth.ok) {
    return Response.json({ error: auth.error }, { status: auth.status });
  }

  try {
    const { topic, type } = await request.json();
    const cleanTopic = typeof topic === 'string' ? topic.trim() : '';
    if (!cleanTopic || cleanTopic.length > 200) {
      return Response.json({ error: 'Topic must be between 1 and 200 characters' }, { status: 400 });
    }
    if (type !== undefined && type !== 'article' && type !== 'photo_card') {
      return Response.json({ error: 'Invalid content type' }, { status: 400 });
    }

    const prompt = type === 'photo_card' ? buildPhotoCardPrompt(cleanTopic) : buildArticlePrompt(cleanTopic);
    const { result, provider } = await generateWithFallback(prompt);

    return Response.json({ success: true, data: result, provider });
  } catch (err) {
    console.error('[AI Generate] Fatal:', err?.message || err);
    return Response.json({ error: 'Content generation failed' }, { status: 500 });
  }
}
