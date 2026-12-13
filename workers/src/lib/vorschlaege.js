// Ideas for the Werkstatt. Asks several free AIs at once with fixed time
// limits, keeps what is complete in a cut-off answer, and names the reason
// when none of them delivers.
import {
  CEREBRAS_MODEL, extractAiText, GROQ_MODEL, groqOptions, OPENROUTER_MODEL,
} from './ai.js';

export const VORSCHLAG_TYPEN = new Set(['bug', 'neuerung', 'erweiterung', 'verbesserung', 'performance', 'ux']);
export const VORSCHLAG_KATEGORIEN = new Set(['ui_ux', 'feature', 'module', 'bugfix', 'performance', 'other']);

const schluessel = (t) => String(t || '').toLowerCase().replace(/[^a-zäöüß0-9]+/g, ' ').trim();

/** Every complete {...} inside [text] from [ab] on; a cut-off last one is left out. */
function ganzeObjekte(text, ab) {
  const teile = [];
  let tiefe = 0, start = -1, inText = false, esc = false;
  for (let i = ab; i < text.length; i++) {
    const c = text[i];
    if (esc) { esc = false; continue; }
    if (inText) { if (c === '\\') esc = true; else if (c === '"') inText = false; continue; }
    if (c === '"') inText = true;
    else if (c === '{') { if (tiefe++ === 0) start = i; }
    else if (c === '}' && tiefe > 0 && --tiefe === 0) {
      try { teile.push(JSON.parse(text.slice(start, i + 1))); } catch (_) { /* damaged one */ }
    } else if (c === ']' && tiefe === 0) break;
  }
  return teile;
}

/** Reads suggestions from an AI answer, also from a cut-off one. null if there are none. */
export function liesVorschlaege(roh) {
  const text = String(roh || '');
  const feld = text.search(/"suggestions"\s*:\s*\[/);
  const ab = feld >= 0 ? text.indexOf('[', feld) + 1 : text.indexOf('[') + 1;
  const stufe = (v) => {
    const n = parseInt(v, 10);
    return Number.isFinite(n) ? Math.max(1, Math.min(5, n)) : 3;
  };
  const gesehen = new Set();
  const liste = ganzeObjekte(text, ab).map((s) => ({
    type: VORSCHLAG_TYPEN.has(String(s.type || '').trim()) ? String(s.type).trim() : 'verbesserung',
    category: VORSCHLAG_KATEGORIEN.has(String(s.category || '').trim()) ? String(s.category).trim() : 'other',
    title: String(s.title || '').trim().slice(0, 120),
    description: String(s.description || '').trim().slice(0, 600),
    reason: String(s.reason || '').trim().slice(0, 300),
    impact: stufe(s.impact),
    effort: stufe(s.effort),
  })).filter((s) => {
    const k = schluessel(s.title);
    if (!k || !s.description || gesehen.has(k)) return false;
    gesehen.add(k);
    return true;
  });
  if (!liste.length) return null;
  let themen = [];
  const t = text.match(/"learnedTopics"\s*:\s*(\[[^\]]*\])/);
  if (t) { try { themen = JSON.parse(t[1]).map((x) => String(x).trim()).filter(Boolean).slice(0, 5); } catch (_) { /* optional */ } }
  return { suggestions: liste, learnedTopics: themen };
}

/** Leaves out what exists already or is in progress. */
export function ohneBekannte(liste, bekannt) {
  const alt = new Set((bekannt || []).map((t) => schluessel(String(t).replace(/^\[[^\]]*\]\s*/, '').replace(/^(Neues Tool|Tool-Erweiterung): /, ''))));
  return liste.filter((s) => !alt.has(schluessel(s.title)));
}

function grundAus(status) {
  if (status === 429 || status === 413) return 'Gratis-Limit erreicht';
  if (status === 401 || status === 403) return 'Zugang abgelehnt';
  if (status === 404) return 'Modell nicht mehr verfügbar';
  return 'antwortet nicht';
}

const MAX_TOKENS = 3000;

async function oaiKompatibel(url, key, modell, sys, user, ms, extra) {
  const r = await fetch(url, {
    method: 'POST',
    headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      model: modell,
      messages: [{ role: 'system', content: sys }, { role: 'user', content: user }],
      max_tokens: MAX_TOKENS, temperature: 0.9, ...extra,
    }),
    signal: AbortSignal.timeout(ms),
  });
  if (!r.ok) throw new Error(grundAus(r.status));
  return (await r.json())?.choices?.[0]?.message?.content;
}

/** The configured AIs as { name, frage(sys, user, ms) }, best ones first. */
export function anbieter(env) {
  const alle = [];
  if (env.GROQ_API_KEY) {
    alle.push({
      name: 'groq',
      frage: (s, u, ms) => oaiKompatibel('https://api.groq.com/openai/v1/chat/completions', env.GROQ_API_KEY, GROQ_MODEL, s, u, ms, groqOptions(MAX_TOKENS - 500)),
    });
  }
  if (env.GEMINI_API_KEY) {
    alle.push({
      name: 'gemini',
      frage: async (s, u, ms) => {
        const r = await fetch('https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'x-goog-api-key': env.GEMINI_API_KEY },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: s }] },
            contents: [{ role: 'user', parts: [{ text: u }] }],
            // Thinking counts towards the limit, so it needs room.
            generationConfig: { temperature: 0.9, maxOutputTokens: 8000, responseMimeType: 'application/json' },
          }),
          signal: AbortSignal.timeout(ms),
        });
        if (!r.ok) throw new Error(grundAus(r.status));
        const teile = (await r.json())?.candidates?.[0]?.content?.parts || [];
        return teile.filter((p) => !p.thought).map((p) => p.text || '').join('');
      },
    });
  }
  if (env.CEREBRAS_API_KEY) {
    alle.push({ name: 'cerebras', frage: (s, u, ms) => oaiKompatibel('https://api.cerebras.ai/v1/chat/completions', env.CEREBRAS_API_KEY, CEREBRAS_MODEL, s, u, ms) });
  }
  if (env.AI) {
    alle.push({
      name: 'workers-ai',
      frage: async (s, u, ms) => {
        let uhr;
        const zeit = new Promise((_, nein) => { uhr = setTimeout(() => nein(new Error('antwortet nicht')), ms); });
        const lauf = env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
          messages: [{ role: 'system', content: s }, { role: 'user', content: u }], max_tokens: MAX_TOKENS,
        }).catch((e) => { throw new Error(/neuron|limit|quota/i.test(e?.message || '') ? 'Gratis-Limit erreicht' : 'antwortet nicht'); });
        try { return extractAiText(await Promise.race([lauf, zeit])); } finally { clearTimeout(uhr); }
      },
    });
  }
  if (env.OPENROUTER_API_KEY) {
    alle.push({ name: 'openrouter', frage: (s, u, ms) => oaiKompatibel('https://openrouter.ai/api/v1/chat/completions', env.OPENROUTER_API_KEY, OPENROUTER_MODEL, s, u, ms) });
  }
  return alle;
}

/**
 * Two AIs at once, the first usable answer wins; if both fail, the next two.
 * With [mehrere] the answers of the first pair that delivers are combined, best
 * first. Returns { suggestions, learnedTopics, source } or { gruende }.
 */
export async function holeVorschlaege(env, sys, user, { bekannt = [], mehrere = false, ms = 22_000, kis = anbieter(env) } = {}) {
  const gruende = [];
  const frage = async (ki) => {
    try {
      const gelesen = liesVorschlaege(await ki.frage(sys, user, ms));
      const neu = gelesen ? ohneBekannte(gelesen.suggestions, bekannt) : [];
      if (!neu.length) throw new Error(gelesen ? 'nur schon Bekanntes' : 'Antwort unbrauchbar');
      return { suggestions: neu, learnedTopics: gelesen.learnedTopics, source: ki.name };
    } catch (e) {
      const m = e?.name === 'TimeoutError' || e?.name === 'AbortError' ? 'zu langsam' : String(e?.message || '');
      gruende.push(`${ki.name}: ${/^(Gratis|Zugang|Modell|nur|Antwort|zu langsam|antwortet)/.test(m) ? m : 'antwortet nicht'}`);
      throw e;
    }
  };
  for (let i = 0; i < kis.length; i += 2) {
    const paar = kis.slice(i, i + 2).map(frage);
    if (mehrere) {
      const gut = (await Promise.allSettled(paar)).filter((p) => p.status === 'fulfilled').map((p) => p.value);
      if (!gut.length) continue;
      const beste = gut.flatMap((g) => g.suggestions).sort((a, b) => (b.impact * 2 - b.effort) - (a.impact * 2 - a.effort));
      return { suggestions: ohneDoppelte(beste).slice(0, 5), learnedTopics: gut[0].learnedTopics, source: gut.length > 1 ? 'voting' : gut[0].source };
    }
    const erste = await Promise.any(paar).catch(() => null);
    if (erste) return { ...erste, suggestions: erste.suggestions.slice(0, 5) };
  }
  return { gruende };
}

function ohneDoppelte(liste) {
  const gesehen = new Set();
  return liste.filter((s) => !gesehen.has(schluessel(s.title)) && gesehen.add(schluessel(s.title)));
}
