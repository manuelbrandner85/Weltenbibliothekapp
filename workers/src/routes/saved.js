// What a person saved, kept with the account: bookmarks, own passages and
// notes, learning cards. Only for the verified caller with a chosen name,
// and only after the person said yes (user_saved_state, migration v227).
import { allowed, requireActor } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { isAutoName } from '../lib/person-name.js';

export const SAVED_PATH = '/api/account/saved';
export const MAX_ENTRIES = 200;
export const MAX_ENTRY_CHARS = 16000;
const MAX_BODY = 1_500_000;
const KINDS = new Set(['merken', 'symbol', 'buch', 'zeichen', 'favorit', 'beitrag', 'tresor', 'karte', 'wissen']);

const withoutNul = (_, v) => (typeof v === 'string' ? v.replaceAll('\u0000', '') : v);

/**
 * The entries of a request in the shape the database expects, or null when
 * the list itself is no good. Single entries that cannot be kept are listed
 * in refused, so the phone can tell the person.
 */
export function cleanEntries(raw) {
  if (raw === undefined || raw === null) return { entries: [], refused: [] };
  if (!Array.isArray(raw) || raw.length > MAX_ENTRIES) return null;
  const entries = [];
  const refused = [];
  for (const e of raw) {
    const k = String(e?.k ?? '');
    const i = String(e?.i ?? '');
    const t = Number(e?.t);
    const x = e?.x === true;
    const bad = !KINDS.has(k) || i.length < 1 || i.length > 300 || !Number.isFinite(t) || t <= 0 || t > 1e14
      || (!x && (typeof e?.d !== 'object' || e.d === null || Array.isArray(e.d)));
    if (bad) {
      refused.push({ k, i: i.slice(0, 300), why: 'invalid' });
    } else if (!x && JSON.stringify(e.d).length > MAX_ENTRY_CHARS) {
      refused.push({ k, i, why: 'too_long' });
    } else {
      // Postgres cannot store the NUL character in jsonb.
      entries.push(JSON.parse(JSON.stringify(x ? { k, i, x, t } : { k, i, d: e.d, t }), withoutNul));
    }
  }
  return { entries, refused };
}

async function rpc(env, name, body) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/${name}`, {
    method: 'POST',
    headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
    signal: AbortSignal.timeout(15000),
  });
  if (!r.ok) throw new Error(`${name} ${r.status}`);
  return r.json();
}

const LATER = 'Das Gemerkte konnte gerade nicht abgeglichen werden. Es bleibt auf deinem Handy und wird später noch einmal versucht.';

export async function handleSavedRoutes(request, env, ctx, url, path, method, deps = {}) {
  if (path !== SAVED_PATH) return NO_MATCH;
  if (!['GET', 'POST', 'DELETE'].includes(method)) return errorResponse('Diese Anfrage gibt es nicht.', 405);
  if (!env.SUPABASE_SERVICE_ROLE_KEY) return errorResponse(LATER, 503);
  const { actor, response } = await (deps.requireActor || requireActor)(request, env);
  if (response) return response;
  if (!actor.profileId || !actor.username || isAutoName(actor.username)) {
    return errorResponse('Dafür brauchst du erst ein Konto mit eigenem Namen.', 403, 'name_needed');
  }
  if (!await allowed(env.SUCHE_LIMITER, `saved:${actor.profileId}`)) {
    return errorResponse('Einen Moment bitte, das waren sehr viele Anfragen.', 429);
  }
  const me = actor.profileId;

  try {
    if (method === 'DELETE') {
      const n = await rpc(env, 'saved_clear', { p_profile: me });
      return jsonResponse({ success: true, deleted: Number(n) || 0 });
    }

    // Everything that is kept, as the person can take it along.
    if (method === 'GET') {
      const key = env.SUPABASE_SERVICE_ROLE_KEY;
      const rows = [];
      for (let from = 0; from < 10000; from += 1000) {
        const r = await fetch(`${SUPABASE_URL}/rest/v1/user_saved_entries?profile_id=eq.${encodeURIComponent(me)}`
          + `&deleted=is.false&select=kind,entry_id,data,changed_at&order=kind.asc,entry_id.asc&limit=1000&offset=${from}`,
        { headers: { apikey: key, Authorization: `Bearer ${key}` }, signal: AbortSignal.timeout(15000) });
        if (!r.ok) throw new Error(`export ${r.status}`);
        const part = await r.json();
        rows.push(...part);
        if (part.length < 1000) break;
      }
      return jsonResponse({ success: true, count: rows.length, entries: rows });
    }

    const text = await request.text();
    if (text.length > MAX_BODY) return errorResponse('Das war zu viel auf einmal.', 413, 'too_large');
    let body;
    try { body = JSON.parse(text || '{}'); } catch (_) { body = null; }
    const clean = body && typeof body === 'object' ? cleanEntries(body.entries) : null;
    if (!clean) return errorResponse('Das konnte nicht gelesen werden.', 400);
    // The phone still belongs to another account: nothing is mixed.
    if (typeof body.profile === 'string' && body.profile && body.profile !== me) {
      return jsonResponse({ success: true, profile: me, other: true });
    }
    const out = await rpc(env, 'saved_sync', {
      p_profile: me,
      p_epoch: Number.isInteger(body.epoch) ? body.epoch : 0,
      p_since: Number.isSafeInteger(body.since) && body.since > 0 ? body.since : 0,
      p_entries: clean.entries,
      p_turn_on: body.turnOn === true,
    });
    return jsonResponse({
      success: true, profile: me, ...out, refused: [...(out?.refused || []), ...clean.refused],
    });
  } catch (e) {
    console.error('saved:', e?.message || e);
    return errorResponse(LATER, 502);
  }
}
