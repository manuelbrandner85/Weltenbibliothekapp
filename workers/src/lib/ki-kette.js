// One question to the free AIs. The next one starts when the current one fails
// or needs longer than a few seconds, the first usable answer wins.
import { ANBIETER, antwortText, holeModelle, zusatz } from './ki-modelle.js';
import { mitFreimaurerRegel } from './freimaurer-regel.js';
import { extractAiText } from './ai.js';

const DATEI = 'ki/modelle.json';
// Cloudflare's own models. They all share the free 10,000 neurons a day.
const WORKERS_AI = ['@cf/openai/gpt-oss-120b', '@cf/meta/llama-3.3-70b-instruct-fp8-fast', '@cf/google/gemma-4-26b-a4b-it', '@cf/meta/llama-3.1-8b-instruct-fast'];

let gemerkt = null; // { bis, modelle }
const pausen = new Map(); // "provider/model" -> time until it is asked again

/** For tests. */
export function vergiss() { gemerkt = null; pausen.clear(); }

async function modelle(env) {
  if (gemerkt && gemerkt.bis > Date.now()) return gemerkt.modelle;
  let m = {};
  try { m = (await (await env.R2_BUCKET?.get(DATEI))?.json())?.modelle || {}; } catch (_) { /* the built-in names do */ }
  gemerkt = { bis: Date.now() + 3600_000, modelle: m };
  return m;
}

/** Daily: which models are free right now. Returns the new lists. */
export async function erneuereModelle(env) {
  if (!env.R2_BUCKET) return null;
  const neu = await holeModelle(env, await modelle(env));
  await env.R2_BUCKET.put(DATEI, JSON.stringify({ zeit: new Date().toISOString(), modelle: neu }), { httpMetadata: { contentType: 'application/json' } });
  gemerkt = null;
  return neu;
}

function grundAus(status) {
  if (status === 429 || status === 413 || status === 402) return 'Gratis-Limit erreicht';
  if (status === 401 || status === 403) return 'Zugang abgelehnt';
  if (status === 404 || status === 410) return 'Modell nicht mehr verfügbar';
  return 'antwortet nicht';
}
class KiFehler extends Error {
  constructor(grund, pause) { super(grund); this.grund = grund; this.pause = pause; }
}

async function frageAnbieter(a, key, modell, messages, o) {
  const r = await fetch(`${a.url}/chat/completions`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', ...(key && { Authorization: `Bearer ${key}` }) },
    body: JSON.stringify({ model: modell, messages, temperature: o.temperature, max_tokens: o.maxTokens, ...zusatz(a.name, modell, o.maxTokens) }),
    signal: AbortSignal.timeout(o.ms),
  });
  if (!r.ok) {
    const warte = Math.min(Number(r.headers.get('retry-after')) || 60, 6 * 3600);
    const pause = [404, 410, 401, 403].includes(r.status) ? 3600 : r.status === 429 || r.status === 402 ? warte : 0;
    throw new KiFehler(grundAus(r.status), pause * 1000);
  }
  return antwortText(await r.json());
}

async function frageWorkersAi(env, modell, messages, o) {
  const input = { messages, max_tokens: o.maxTokens + (/gpt-oss/.test(modell) ? 1000 : 0), temperature: o.temperature };
  if (modell.includes('gemma-4')) input.chat_template_kwargs = { enable_thinking: false };
  let uhr;
  const zeit = new Promise((_, nein) => { uhr = setTimeout(() => nein(new KiFehler('zu langsam', 0)), o.ms); });
  const lauf = Promise.resolve().then(() => env.AI.run(modell, input)).catch((e) => {
    const limit = /neuron|limit|quota|allocation/i.test(e?.message || '');
    throw new KiFehler(limit ? 'Gratis-Limit erreicht' : 'antwortet nicht', limit ? 600_000 : 60_000);
  });
  try { return extractAiText(await Promise.race([lauf, zeit])).trim(); } finally { clearTimeout(uhr); }
}

/**
 * The AIs to ask, best first: from every provider its best one, then the second
 * ones. [privat]: only providers that do not train on what they read. [offen]:
 * also those that may log it, for texts without anything personal.
 * Each is { name, modell, frage(messages, {maxTokens, temperature, ms}) }.
 */
export async function kandidaten(env, { privat = false, offen = false } = {}) {
  const listen = await modelle(env);
  const reihen = [];
  for (const a of ANBIETER) {
    const key = a.schluessel ? env[a.schluessel] : '';
    if ((a.schluessel && !key) || (privat && !a.privat)) continue;
    const ids = (listen[a.name]?.length ? listen[a.name] : a.fest).filter((id) => offen || !a.protokolliert?.test(id));
    reihen.push(ids.map((modell) => ({ name: a.name, modell, frage: (m, o) => frageAnbieter(a, key, modell, m, o) })));
  }
  if (env.AI) {
    reihen.splice(Math.min(2, reihen.length), 0, WORKERS_AI.map((modell) => ({ name: 'workers-ai', modell, frage: (m, o) => frageWorkersAi(env, modell, m, o) })));
  }
  const alle = [];
  for (let i = 0; i < 4; i++) for (const r of reihen) if (r[i]) alle.push(r[i]);
  const wach = alle.filter((k) => !((pausen.get(`${k.name}/${k.modell}`) || 0) > Date.now()));
  return (wach.length ? wach : alle).slice(0, 12);
}

/** Asks one AI and remembers how long to leave it alone. Throws {grund}. */
export async function frageEine(k, messages, o) {
  try {
    return await k.frage(mitFreimaurerRegel(messages), { maxTokens: 1200, temperature: 0.6, ms: 25_000, ...o });
  } catch (e) {
    const grund = e?.grund || (e?.name === 'TimeoutError' || e?.name === 'AbortError' ? 'zu langsam' : 'antwortet nicht');
    if (e?.pause) pausen.set(`${k.name}/${k.modell}`, Date.now() + e.pause);
    throw Object.assign(new Error(grund), { grund });
  }
}

/**
 * Returns { wert, modell } or { gruende }. [pruefe] turns the text into the
 * wanted value; null or an exception means unusable, then the next AI is asked.
 */
export async function frageKis(env, messages, {
  pruefe = (t) => t, privat = false, offen = false, gesamt = 50_000, staffel = 8_000, kis, ...o
} = {}) {
  const liste = kis || await kandidaten(env, { privat, offen });
  const gruende = [];
  const ende = Date.now() + gesamt;
  return new Promise((fertig) => {
    let i = 0, laeuft = 0, vorbei = false;
    const schluss = (e) => { if (!vorbei) { vorbei = true; clearTimeout(grenze); fertig(e); } };
    const grenze = setTimeout(() => schluss({ gruende: gruende.length ? gruende : ['zu langsam'] }), gesamt);
    const naechste = () => {
      if (vorbei) return;
      if (i >= liste.length || Date.now() >= ende) { if (!laeuft) schluss({ gruende }); return; }
      const k = liste[i++];
      laeuft++;
      const uhr = setTimeout(naechste, staffel);
      frageEine(k, messages, o).then((text) => {
        let wert = null;
        try { wert = text ? pruefe(text) : null; } catch (_) { /* unusable */ }
        if (wert == null || wert === '') throw Object.assign(new Error(), { grund: 'Antwort unbrauchbar' });
        clearTimeout(uhr);
        schluss({ wert, modell: `${k.name}: ${k.modell.replace(/^@cf\//, '').replace(/:free$/, '')}` });
      }).catch((e) => {
        clearTimeout(uhr);
        laeuft--;
        gruende.push(`${k.name}: ${e.grund || 'antwortet nicht'}`);
        naechste();
      });
    };
    naechste();
  });
}
