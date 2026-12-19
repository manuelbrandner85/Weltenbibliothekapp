// Personal library, part B of Weltenbibliothek 7.0.
//
//   GET  /api/weltblick/wikipedia
//        German Wikipedia "In den Nachrichten" and "An diesem Tag" for today
//        (Wikimedia feed API, no key). HTML is reduced to plain text.
//        -> { datum, nachrichten: [{text, url}], tag: [{jahr, text, url}],
//             source, sourceUrl }
//   POST /api/lesen/stelle   { titel?, text }
//        Reading companion: one passage in simple words plus the hard words
//        with a short meaning. Limited per IP by WISSEN_LIMITER (fails closed,
//        like the other AI routes of the library). Free client text is never
//        cached.
//        -> { einfach, worte: [{wort, bedeutung}] }

import { aiJson, AI_BUSY_MSG } from '../lib/ai.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { USER_AGENT } from '../lib/research.js';
import { rateLimitKey } from '../../media.mjs';
import { readBounded } from './vorhang_detector.js';

export const STELLE_MAX = 3000;
const BODY_MAX = 16 * 1024;

const STELLE_SYSTEM =
  'Du bist ein ruhiger Lesebegleiter der Weltenbibliothek. Du bekommst eine Stelle ' +
  'aus einem Buch oder einer Lektion. Erkläre sie in einfachen, kurzen deutschen ' +
  'Sätzen, so dass sie jemand ohne Vorwissen versteht. Bleib beim Text, erfinde ' +
  'nichts dazu, keine Wertung. Alte oder schwere Wörter erklärst du einzeln. ' +
  'Antworte als JSON: {"einfach": "3 bis 6 Sätze", ' +
  '"worte": [{"wort": "...", "bedeutung": "ein kurzer Satz"}]} mit höchstens 6 Wörtern, ' +
  'nur Wörter, die wirklich in der Stelle stehen.';

const ENTITY = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ', shy: '' };

/** Plain text from a Wikipedia HTML snippet: tags, entities, soft hyphens out. */
export function klarText(html) {
  return String(html || '')
    .replace(/<[^>]*>/g, '')
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(Number(n)))
    .replace(/&#x([0-9a-f]+);/gi, (_, n) => String.fromCodePoint(parseInt(n, 16)))
    .replace(/&([a-z]+);/gi, (m, n) => (n.toLowerCase() in ENTITY ? ENTITY[n.toLowerCase()] : m))
    .replace(/­/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function seitenUrl(page) {
  const u = page?.content_urls?.mobile?.page || page?.content_urls?.desktop?.page;
  return typeof u === 'string' && /^https:\/\//.test(u) ? u : '';
}

/** The two parts of the feed the app shows. */
export function leseFeed(d) {
  const nachrichten = (Array.isArray(d?.news) ? d.news : []).map((n) => ({
    text: klarText(n?.story).slice(0, 600),
    url: seitenUrl((n?.links || [])[0]),
  })).filter((n) => n.text.length > 10).slice(0, 8);
  const tag = (Array.isArray(d?.onthisday) ? d.onthisday : []).map((e) => ({
    jahr: Number.isInteger(e?.year) ? e.year : parseInt(e?.year, 10),
    text: klarText(e?.text).slice(0, 400),
    url: seitenUrl((e?.pages || [])[0]),
  })).filter((e) => Number.isFinite(e.jahr) && e.text.length > 5)
    .sort((a, b) => b.jahr - a.jahr)
    .slice(0, 40);
  return { nachrichten, tag };
}

/** Checks and trims the answer of the AI; null when it is not usable. */
export function pruefeStelle(json, text) {
  const einfach = String(json?.einfach || '').trim().slice(0, 1200);
  if (einfach.length < 20) return null;
  const klein = String(text || '').toLowerCase();
  const gesehen = new Set();
  const worte = (Array.isArray(json?.worte) ? json.worte : []).map((w) => ({
    wort: String(w?.wort || '').trim().slice(0, 60),
    bedeutung: String(w?.bedeutung || '').trim().slice(0, 240),
  })).filter((w) => {
    const k = w.wort.toLowerCase();
    if (!w.wort || !w.bedeutung || gesehen.has(k) || !klein.includes(k)) return false;
    gesehen.add(k);
    return true;
  }).slice(0, 6);
  return { einfach, worte };
}

const zwei = (n) => String(n).padStart(2, '0');

export async function handleWeltblickRoutes(request, env, ctx, url, path, method) {
  if (path === '/api/weltblick/wikipedia' && method === 'GET') {
    const now = new Date();
    const datum = `${now.getUTCFullYear()}/${zwei(now.getUTCMonth() + 1)}/${zwei(now.getUTCDate())}`;
    const base = {
      datum: datum.replaceAll('/', '-'),
      nachrichten: [],
      tag: [],
      source: 'Wikipedia',
      sourceUrl: 'https://de.wikipedia.org',
    };
    try {
      const r = await fetch(`https://api.wikimedia.org/feed/v1/wikipedia/de/featured/${datum}`, {
        headers: { 'User-Agent': USER_AGENT, Accept: 'application/json' },
        signal: AbortSignal.timeout(12000),
      });
      if (!r.ok) throw new Error(`HTTP ${r.status}`);
      const teile = leseFeed(await r.json());
      return jsonResponse({ ...base, ...teile }, 200, 1800);
    } catch (_) {
      return jsonResponse({ ...base, error: 'Wikipedia ist gerade nicht erreichbar.' });
    }
  }

  if (path === '/api/lesen/stelle' && method === 'POST') {
    if (!env.WISSEN_LIMITER) return errorResponse(AI_BUSY_MSG, 503, 'AI_BUSY');
    const key = rateLimitKey(request.headers.get('CF-Connecting-IP') || 'unknown');
    let ok = false;
    try { ok = (await env.WISSEN_LIMITER.limit({ key })).success; } catch (_) { ok = false; }
    if (!ok) return errorResponse('Zu viele Anfragen in kurzer Zeit. Bitte warte eine Minute.', 429, 'RATE_LIMITED');

    let b = {};
    try {
      b = JSON.parse(await readBounded(request, BODY_MAX) || '{}') || {};
    } catch (_) {
      return errorResponse('Die Stelle ist zu lang.', 413, 'TOO_LARGE');
    }
    const text = String(b.text || '').replace(/\s+/g, ' ').trim().slice(0, STELLE_MAX);
    if (text.length < 40) return errorResponse('Diese Stelle ist zu kurz zum Erklären.', 400, 'MISSING_PARAM');
    const titel = String(b.titel || '').trim().slice(0, 120);
    try {
      const json = await aiJson(env, STELLE_SYSTEM,
        `${titel ? `Aus: ${titel}\n` : ''}Stelle:\n${text}`, 700);
      const data = pruefeStelle(json, text);
      if (!data) return errorResponse(AI_BUSY_MSG, 503, 'AI_BUSY');
      return jsonResponse(data);
    } catch (_) {
      return errorResponse(AI_BUSY_MSG, 503, 'AI_BUSY');
    }
  }

  return NO_MATCH;
}
