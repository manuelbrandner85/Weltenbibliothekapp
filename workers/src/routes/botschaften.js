// Vorhang: "Versteckte Botschaften", one changeable vote per person and case.
//
//   GET  /api/botschaften/stimmen?fall=   own vote, and the sums if there is one
//   POST /api/botschaften/stimmen         { fall, antwort } -> the same answer
//
// Who votes: the verified Supabase session (X-Supabase-Token), otherwise the
// random guest id of the app (X-Device-ID). Neither is stored nor returned: the
// table only holds a keyed hash per case, so one person cannot be followed from
// case to case. Sums are only sent to somebody who has voted on that case.
//
// A guest id can be made up, so this is an opinion poll, not an election. The
// limit per address keeps the effort for stuffing high.

import { verifyAnonJwt } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { rateLimitKey } from '../../media.mjs';
import { readBounded } from './vorhang_detector.js';

const PATH = '/api/botschaften/stimmen';
const MAX_BODY = 512;
const BUSY = 'Die Abstimmung ist gerade nicht erreichbar. Bitte versuch es später noch einmal.';

// The cases with a vote in lib/data/versteckte_botschaften/ (checked by a test).
export const FAELLE = [
  'bernard_bianca', 'arielle_cover', 'arielle_hochzeit', 'loewen_staub', 'aladdin_balkon',
  'roger_rabbit', 'clock_cleaners', 'loewen_plakat', 'sehtafel',
  'handschuhe', 'drei_kreise', 'schriftzug_666', 'club_33', 'kiste_abiff', 'zwei_finger',
];
export const ANTWORTEN = ['absicht', 'zufall', 'nichts', 'unklar'];

/// 'user:<sub>' or 'guest:<id>', null without any usable id.
async function personOf(request, env) {
  const token = (request.headers.get('X-Supabase-Token') || '').trim();
  if (token) {
    const user = await verifyAnonJwt(request, env);
    if (user?.sub) return `user:${user.sub}`;
  }
  const guest = (request.headers.get('X-Device-ID') || '').trim();
  return /^[A-Za-z0-9_-]{16,200}$/.test(guest) ? `guest:${guest}` : null;
}

export async function voteHash(secret, person, fall) {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey('raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(`botschaft:${fall}:${person}`));
  return [...new Uint8Array(sig)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

/// Only known answers and whole numbers leave the server.
export function cleanResult(fall, row) {
  const eigene = ANTWORTEN.includes(row?.eigene) ? row.eigene : null;
  if (!eigene) return { fall, eigene: null };
  const summen = {};
  for (const a of ANTWORTEN) summen[a] = Math.max(0, Math.trunc(Number(row?.summen?.[a]) || 0));
  return { fall, eigene, summen, gesamt: ANTWORTEN.reduce((n, a) => n + summen[a], 0) };
}

async function rpc(env, name, args) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!key) throw new Error('no key');
  const base = env.SUPABASE_URL || 'https://adtviduaftdquvfjpojb.supabase.co';
  const r = await fetch(`${base}/rest/v1/rpc/${name}`, {
    method: 'POST',
    headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(args),
    signal: AbortSignal.timeout(10000),
  });
  if (!r.ok) throw new Error(`supabase ${r.status}`);
  return r.json();
}

export async function handleBotschaftenRoutes(request, env, ctx, url, path, method) {
  if (path !== PATH || (method !== 'GET' && method !== 'POST')) return NO_MATCH;

  const secret = env.QUELLE_MUSTER_SECRET || env.ADMIN_AUTH_SECRET;
  const limiter = env.LIVE_GUEST_LIMITER;
  if (!secret || !limiter) return errorResponse(BUSY, 503);
  // Own prefixes: reading results must not use up votes or live rooms.
  const address = rateLimitKey(request.headers.get('CF-Connecting-IP') || 'unknown');
  if (!(await limiter.limit({ key: `botschaft-${method}:${address}` })).success) {
    return errorResponse('Zu viele Anfragen in kurzer Zeit. Bitte warte eine Minute.', 429, 'RATE_LIMITED');
  }

  let fall = url.searchParams.get('fall');
  let antwort = null;
  if (method === 'POST') {
    let body;
    try {
      body = JSON.parse(await readBounded(request, MAX_BODY));
    } catch (_) {
      return errorResponse('Ungültige Anfrage', 400);
    }
    fall = body?.fall;
    antwort = body?.antwort;
    if (!ANTWORTEN.includes(antwort)) return errorResponse('Diese Antwort gibt es nicht.', 400);
  }
  if (!FAELLE.includes(fall)) return errorResponse('Diesen Fall gibt es nicht.', 400);

  const person = await personOf(request, env);
  if (!person) return errorResponse('Die App konnte sich nicht ausweisen. Bitte starte sie neu.', 400);

  try {
    const p_person = await voteHash(secret, person, fall);
    const row = method === 'POST'
      ? await rpc(env, 'botschaft_abstimmen', { p_fall: fall, p_person, p_antwort: antwort })
      : await rpc(env, 'botschaft_ergebnis', { p_fall: fall, p_person });
    return jsonResponse(cleanResult(fall, row));
  } catch (_) {
    return errorResponse(BUSY, 503);
  }
}
