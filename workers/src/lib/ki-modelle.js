// Which free AI models exist today. Providers replace their models every few
// months, so nothing here relies on one name: the lists are read once a day and
// ranked, the names below are only the start and the fallback.
//
// Only offers that stay free: no trial credits, no model with an expiry date,
// no stealth or preview models. Shared by the worker and by the Werkstatt
// build (.github/werkstatt), so this file imports nothing.
//
// Left out on purpose: OVHcloud without a key (its headers show a limit of one
// request per year) and LLM7 (its free access is undocumented).

/**
 * privat: the provider does not train on free prompts, so it may see what
 * people write about themselves.
 * protokolliert: models whose hosts may log prompts. Only for texts that are
 * public anyway or come from the operator (Werkstatt).
 */
export const ANBIETER = [
  {
    name: 'groq', url: 'https://api.groq.com/openai/v1', schluessel: 'GROQ_API_KEY', privat: true,
    fest: ['openai/gpt-oss-120b', 'qwen/qwen3.8-27b', 'openai/gpt-oss-20b'],
  },
  {
    // The -latest names always point to the current model.
    name: 'gemini', url: 'https://generativelanguage.googleapis.com/v1beta/openai', schluessel: 'GEMINI_API_KEY',
    fest: ['gemini-flash-latest', 'gemini-flash-lite-latest', 'gemma-4-31b-it'],
  },
  {
    name: 'openrouter', url: 'https://openrouter.ai/api/v1', schluessel: 'OPENROUTER_API_KEY', protokolliert: /^(?!google\/gemma)/,
    fest: ['nvidia/nemotron-3-ultra-550b-a55b:free', 'google/gemma-4-31b-it:free', 'nvidia/nemotron-3.5-super-vl:free'],
  },
  {
    name: 'cerebras', url: 'https://api.cerebras.ai/v1', schluessel: 'CEREBRAS_API_KEY', privat: true,
    fest: ['gpt-oss-120b'],
  },
  {
    // Free models need no key: 200 requests per hour and address.
    name: 'kilo', url: 'https://api.kilo.ai/api/gateway', schluessel: null, protokolliert: /./,
    fest: ['nvidia/nemotron-3-ultra-550b-a55b:free', 'recursive/flint-v1.1:free', 'nvidia/nemotron-3.5-super-vl:free'],
  },
];

// Best first. What is not named here follows by size.
const VORLIEBE = [
  /^gemini-flash-latest$/, /nemotron-\d+(\.\d+)?-ultra/, /muse-ember/, /gpt-oss-120b/, /^gemini-flash-lite-latest$/,
  /qwen-?3\.\d+-(2[7-9]|[3-9]\d|\d{3})b/, /nemotron.*super/, /flint/, /gemma-\d+-31b/, /llama-3\.3-70b/, /gemma-\d+-2\db/, /gpt-oss-20b/,
];
const UNGEEIGNET = /guard|embed|whisper|tts|image|audio|lyria|speech|toolcall|translat|ocr|rerank|preview|stealth|nano|live|robotics|computer|research|learnlm|-vision|\/free$|auto\/free$|^~|compound/i;

const rang = (id) => {
  const i = VORLIEBE.findIndex((r) => r.test(id));
  return i < 0 ? VORLIEBE.length : i;
};
const groesse = (id) => Math.max(0, ...[...id.matchAll(/(\d+(?:\.\d+)?)b(?![a-z])/gi)].map((m) => Number(m[1])));

/** The usable models of one provider, best first. [] when the list says nothing. */
export function waehleModelle(name, liste, max = 4) {
  const nullpreis = (m) => Number(m.pricing?.prompt) === 0 && Number(m.pricing?.completion) === 0;
  const ok = (m) => {
    const id = String(m?.id || '').replace(/^models\//, '');
    if (!id || UNGEEIGNET.test(id) || m.active === false) return false;
    if (m.expiration_date || m.deprecated || m.deprecation_date) return false;
    if (name === 'openrouter' || name === 'kilo') return id.endsWith(':free') && nullpreis(m) && (rang(id) < VORLIEBE.length || groesse(id) >= 20);
    // Pro models are not part of Google's free tier.
    if (name === 'gemini') return /^gemini-flash(-lite)?-latest$/.test(id) || /^gemma-\d+-31b/.test(id);
    return rang(id) < VORLIEBE.length || groesse(id) >= 20;
  };
  const ids = (Array.isArray(liste) ? liste : []).filter(ok).map((m) => String(m.id).replace(/^models\//, ''));
  return [...new Set(ids)].sort((a, b) => rang(a) - rang(b) || groesse(b) - groesse(a) || a.localeCompare(b)).slice(0, max);
}

/** Asks every configured provider what it offers today. A silent one keeps [alt]. */
export async function holeModelle(env, alt = {}, ms = 10_000) {
  const modelle = {};
  await Promise.all(ANBIETER.map(async (a) => {
    modelle[a.name] = alt[a.name]?.length ? alt[a.name] : a.fest;
    const key = a.schluessel ? env[a.schluessel] : '';
    if (a.schluessel && !key) return;
    try {
      const r = await fetch(`${a.url}/models`, { headers: key ? { Authorization: `Bearer ${key}` } : {}, signal: AbortSignal.timeout(ms) });
      if (!r.ok) return;
      const d = await r.json();
      const neu = waehleModelle(a.name, d?.data);
      if (neu.length) modelle[a.name] = neu;
    } catch (_) { /* keeps what it had */ }
  }));
  return modelle;
}

/** What a model needs on top of the plain request. */
export function zusatz(anbieter, modell, maxTokens) {
  if (anbieter === 'groq' || anbieter === 'cerebras') {
    if (/gpt-oss/.test(modell)) return { reasoning_effort: 'low', max_tokens: maxTokens + 1000 };
    if (anbieter === 'groq' && /qwen/.test(modell)) return { reasoning_format: 'hidden', max_tokens: maxTokens + 1500 };
    return {};
  }
  // These think first, and that counts towards the limit.
  if (anbieter === 'gemini' && /^gemini/.test(modell)) return { reasoning_effort: 'low', max_tokens: maxTokens + 3000 };
  if (anbieter === 'openrouter' || anbieter === 'kilo') return { reasoning: { effort: 'low' }, max_tokens: maxTokens + 2500 };
  return {};
}

/** Text of an OpenAI-style answer without visible thinking. */
export function antwortText(d) {
  const c = d?.choices?.[0]?.message?.content;
  const t = Array.isArray(c) ? c.map((x) => x?.text || '').join('') : String(c || '');
  return t.replace(/^\s*<think>[\s\S]*?<\/think>\s*/i, '').trim();
}
