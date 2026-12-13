
// ══════════════════════════════════════════════════════════════════════════
// SHARED AI CORE (2026-06-07) -- 5-Quellen-Kette fuer ALLE Endpunkte.
// Groq -> Gemini 2.0 Flash -> OpenRouter -> Workers-AI 70b -> 8b.
// Top-Level damit /recherche, /api/virgil/chat, Modul-Werkstatt, Video-KI,
// Moderation etc. dieselbe robuste Pipeline teilen.
// ══════════════════════════════════════════════════════════════════════════

// Groq model of all chat calls. It thinks first, and those tokens count
// towards the limit, so it gets some on top.
export const GROQ_MODEL = 'openai/gpt-oss-120b';
// Free chat models of the other providers. Both lists change now and then: a
// model that is gone answers 404 and that provider silently drops out.
export const OPENROUTER_MODEL = 'google/gemma-4-31b-it:free';
export const CEREBRAS_MODEL = 'gpt-oss-120b';
export const groqOptions = (maxTokens) => ({
  model: GROQ_MODEL,
  reasoning_effort: 'low',
  ...(maxTokens && { max_tokens: maxTokens + 1000 }),
});

// Robuste JSON-Extraktion: schneidet das erste balancierte {} oder [] aus
// einem KI-Text heraus (auch wenn Prosa/Markdown drumherum steht).
export function extractJson(text) {
  if (!text) return null;
  let t = String(text).trim();
  const fence = t.match(/```(?:json)?\s*([\s\S]*?)\s*```/);
  if (fence) t = fence[1].trim();
  const start = t.search(/[\{\[]/);
  if (start < 0) return null;
  const open = t[start];
  const close = open === '{' ? '}' : ']';
  let depth = 0, inStr = false, esc = false;
  for (let i = start; i < t.length; i++) {
    const c = t[i];
    if (esc) { esc = false; continue; }
    if (c === '\\') { esc = true; continue; }
    if (c === '"') { inStr = !inStr; continue; }
    if (inStr) continue;
    if (c === open) depth++;
    else if (c === close) {
      depth--;
      if (depth === 0) {
        try { return JSON.parse(t.slice(start, i + 1)); } catch (_) { return null; }
      }
    }
  }
  return null;
}

// Interner Multi-Quellen-Call. jsonMode=true -> Gemini responseMimeType JSON
// + extractJson; jsonMode=false -> roher Text-Output. Gibt bei JSON-Mode das
// geparste Objekt zurueck, sonst den String. null/'' bei Totalausfall.
export async function _aiCall(env, systemMsg, userMsg, maxTokens, jsonMode) {
  const sys = jsonMode
    ? systemMsg + '\n\nWICHTIG: Antworte AUSSCHLIESSLICH mit gueltigem JSON. ' +
        'Kein Markdown, keine Code-Fences, keine Erklaerung, kein Text davor oder danach.'
    : systemMsg;
  const pick = (content) => jsonMode ? extractJson(content) : (content || '').trim() || null;

  const tryOpenAi = async (apiUrl, apiKey, model, extraHeaders = {}, extraBody = {}) => {
    try {
      const r = await fetch(apiUrl, {
        method: 'POST',
        headers: { 'Authorization': `Bearer ${apiKey}`, 'Content-Type': 'application/json', ...extraHeaders },
        body: JSON.stringify({
          model,
          messages: [{ role: 'system', content: sys }, { role: 'user', content: userMsg }],
          temperature: 0.6,
          max_tokens: maxTokens,
          ...extraBody,
        }),
        signal: AbortSignal.timeout(28000),
      });
      if (r.ok) {
        const data = await r.json();
        return pick(data?.choices?.[0]?.message?.content || '');
      }
    } catch (_) { /* fall through */ }
    return null;
  };

  // 1) Groq
  if (env.GROQ_API_KEY) {
    const out = await tryOpenAi('https://api.groq.com/openai/v1/chat/completions',
      env.GROQ_API_KEY, GROQ_MODEL, {}, groqOptions(maxTokens));
    if (out) return out;
  }
  // 2) Gemini 2.0 Flash
  if (env.GEMINI_API_KEY) {
    try {
      const genConfig = { temperature: 0.6, maxOutputTokens: maxTokens };
      if (jsonMode) genConfig.responseMimeType = 'application/json';
      const r = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent?key=${encodeURIComponent(env.GEMINI_API_KEY)}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: sys }] },
            contents: [{ role: 'user', parts: [{ text: userMsg }] }],
            generationConfig: genConfig,
          }),
          signal: AbortSignal.timeout(28000),
        },
      );
      if (r.ok) {
        const data = await r.json();
        const out = pick(data?.candidates?.[0]?.content?.parts?.[0]?.text || '');
        if (out) return out;
      }
    } catch (_) { /* fall through */ }
  }
  // 3) OpenRouter (free)
  if (env.OPENROUTER_API_KEY) {
    const out = await tryOpenAi('https://openrouter.ai/api/v1/chat/completions',
      env.OPENROUTER_API_KEY, OPENROUTER_MODEL,
      { 'HTTP-Referer': 'https://weltenbibliothek-api.brandy13062.workers.dev', 'X-Title': 'Weltenbibliothek' });
    if (out) return out;
  }
  // 4+5) Workers-AI
  if (env.AI) {
    const models = [
      '@cf/meta/llama-3.3-70b-instruct-fp8-fast',
      '@cf/google/gemma-4-26b-a4b-it',
      '@cf/meta/llama-3.1-8b-instruct-fast',
    ];
    for (const model of models) {
      try {
        const input = {
          messages: [{ role: 'system', content: sys }, { role: 'user', content: userMsg }],
          max_tokens: maxTokens,
        };
        if (model.includes('gemma-4')) input.chat_template_kwargs = { enable_thinking: false };
        const res = await env.AI.run(model, input);
        const out = pick(extractAiText(res));
        if (out) return out;
      } catch (_) { /* next model */ }
    }
  }
  return null;
}

// Workers AI chat models answer either legacy-style ({response}) or
// OpenAI-style ({choices}); read both. When the answer is valid JSON, Workers AI
// hands it over already parsed: turn it back into text.
export function extractAiText(res) {
  if (!res) return '';
  if (typeof res === 'string') return res;
  const text = res.response ?? res.choices?.[0]?.message?.content ?? res.description ?? '';
  return typeof text === 'object' ? JSON.stringify(text) : String(text);
}

// GDELT throttles shared Cloudflare egress IPs hard, so news lists fall
// back to Google News RSS (no key, fast).
export async function fetchNewsRss(query, { lang = 'de', max = 30 } = {}) {
  const loc = lang === 'de' ? 'hl=de&gl=DE&ceid=DE:de' : 'hl=en-US&gl=US&ceid=US:en';
  const feedUrl = `https://news.google.com/rss/search?q=${encodeURIComponent(query)}&${loc}`;
  const cache = typeof caches !== 'undefined' ? caches.default : null;
  let xml = '';
  const cached = cache ? await cache.match(feedUrl).catch(() => null) : null;
  if (cached) xml = await cached.text();
  // Google intermittently returns empty/non-200 to Cloudflare egress; retry once.
  for (let attempt = 0; !xml.includes('<item>') && attempt < 2; attempt++) {
    try {
      const r = await fetch(feedUrl, { signal: AbortSignal.timeout(5000) });
      if (r.ok) xml = await r.text();
    } catch (_) { /* retry */ }
  }
  if (!xml.includes('<item>')) return [];
  if (cache && !cached) {
    await cache.put(feedUrl, new Response(xml, {
      headers: { 'Content-Type': 'application/xml', 'Cache-Control': 'max-age=900' },
    })).catch(() => {});
  }
  const decode = (t) => t
    .replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, '$1')
    .replace(/&amp;/g, '&').replace(/&lt;/g, '<').replace(/&gt;/g, '>')
    .replace(/&quot;/g, '"').replace(/&#39;/g, "'").trim();
  const items = [];
  for (const m of xml.matchAll(/<item>([\s\S]*?)<\/item>/g)) {
    const it = m[1];
    const pick = (tag) => decode((it.match(new RegExp(`<${tag}[^>]*>([\\s\\S]*?)</${tag}>`)) || [])[1] || '');
    const srcUrl = (it.match(/<source url="([^"]*)"/) || [])[1] || '';
    const source = pick('source');
    let title = pick('title');
    if (source && title.endsWith(` - ${source}`)) title = title.slice(0, -(source.length + 3));
    const pub = Date.parse(pick('pubDate'));
    items.push({
      title,
      url: pick('link'),
      domain: srcUrl.replace(/^https?:\/\/(www\.)?/, '') || source,
      date: Number.isNaN(pub) ? '' : new Date(pub).toISOString().slice(0, 10),
    });
    if (items.length >= max) break;
  }
  return items.filter((x) => x.title && x.url);
}

export const WAI_VISION_MODEL = '@cf/google/gemma-4-26b-a4b-it';

export async function runWorkersAiVision(env, base64, mime, prompt, maxTokens) {
  const res = await env.AI.run(WAI_VISION_MODEL, {
    messages: [{
      role: 'user',
      content: [
        { type: 'text', text: prompt },
        { type: 'image_url', image_url: { url: `data:${mime || 'image/jpeg'};base64,${base64}` } },
      ],
    }],
    max_tokens: maxTokens,
    chat_template_kwargs: { enable_thinking: false },
  });
  return extractAiText(res);
}

// Oeffentliche Helfer: aiJson (JSON-Objekt/Array) + aiText (Freitext).
// A4: verstaendliche Fehlermeldung statt technischem Text -- propagiert in
// alle KI-Endpunkte (Modul-/Tool-Generierung, Dossier, Uebersetzung ...).
export const AI_BUSY_MSG = 'Die KI ist gerade ausgelastet oder nicht erreichbar. Bitte in ein paar Sekunden erneut versuchen.';
export async function aiJson(env, systemMsg, userMsg, maxTokens = 1200) {
  const out = await _aiCall(env, systemMsg, userMsg, maxTokens, true);
  if (out == null) throw new Error(AI_BUSY_MSG);
  return out;
}
export async function aiText(env, systemMsg, userMsg, maxTokens = 800) {
  const out = await _aiCall(env, systemMsg, userMsg, maxTokens, false);
  if (out == null) throw new Error(AI_BUSY_MSG);
  return out;
}
