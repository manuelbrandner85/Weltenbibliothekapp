// Who is asking: the acting user comes from a verified Supabase token,
// never from userId/username in the body or query.
import { verifyAnonJwt } from './auth.js';
import { SUPABASE_URL, errorResponse } from './http.js';
import { isAutoName } from './person-name.js';

export const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const PROFILE_COLS = 'id,username,display_name,avatar_url,avatar_emoji,role,is_banned,muted_until,shadow_banned,legacy_user_id';

function svcHeaders(env) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY || '';
  return { apikey: key, Authorization: `Bearer ${key}` };
}

/**
 * Profile of a token subject: the row whose id is the subject, otherwise the
 * row bound to it (profiles.auth_uid, migration v205). Null when none.
 * A bound row wins over the nameless row the device sign-in created, the
 * main account over any own row.
 */
export async function profileForUid(env, uid) {
  if (!env.SUPABASE_SERVICE_ROLE_KEY || !UUID_RE.test(String(uid || ''))) return null;
  const get = async (filter, cols) => {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/profiles?${filter}&select=${cols}&limit=2`,
      { headers: svcHeaders(env), signal: AbortSignal.timeout(8000) });
    if (!r.ok) return null;
    const rows = await r.json().catch(() => null);
    return Array.isArray(rows) ? rows : null;
  };
  try {
    let rows = await get(`or=(id.eq.${uid},auth_uid.eq.${uid})`, `${PROFILE_COLS},auth_uid`);
    // Before migration v205 the column auth_uid does not exist yet.
    if (rows === null) rows = await get(`id=eq.${uid}`, PROFILE_COLS);
    if (!rows || rows.length === 0) return null;
    const own = rows.find((p) => String(p.id) === uid);
    const bound = rows.find((p) => String(p.id) !== uid && String(p.auth_uid || '') === uid);
    // Connected with its password: this person is the main account, always.
    if (bound && bound.role === 'root_admin') return bound;
    if (own && bound && (!own.username || isAutoName(own.username))) return bound;
    return own || rows[0];
  } catch (_) {
    return null;
  }
}

/**
 * The verified caller: { uid, profileId, username, profile } or null.
 * uid is the token subject (auth.users id); profileId the profile row id.
 */
export async function resolveActor(request, env) {
  const jwt = await verifyAnonJwt(request, env);
  const uid = String(jwt?.sub || '');
  if (!jwt || jwt.role === 'anon' || !UUID_RE.test(uid)) return null;
  const profile = await profileForUid(env, uid);
  return {
    uid,
    profileId: profile?.id ? String(profile.id) : null,
    username: profile?.username ? String(profile.username) : null,
    profile,
  };
}

/** { actor } or { response: 401 } for routes that need a signed-in caller. */
export async function requireActor(request, env, message = 'Bitte melde dich neu an, dann klappt es wieder.') {
  const actor = await resolveActor(request, env);
  if (!actor) return { actor: null, response: errorResponse(message, 401, 'auth_required') };
  return { actor, response: null };
}

/** All ids notifications of the caller may be stored under. */
export function actorIds(actor) {
  const ids = new Set();
  if (actor?.uid) ids.add(actor.uid);
  if (actor?.profileId) ids.add(actor.profileId);
  return [...ids];
}

/** Integer query parameter with fallback and bounds. */
export function clampInt(raw, fallback, min, max) {
  const n = Number.parseInt(String(raw ?? ''), 10);
  const v = Number.isFinite(n) ? n : fallback;
  return Math.min(Math.max(v, min), max);
}

/** A value for a PostgREST eq filter, quoted so commas and dots stay data. */
export function pgValue(raw) {
  return encodeURIComponent(String(raw ?? ''));
}

/** Rate limit helper: true when allowed (or no limiter is bound). */
export async function allowed(limiter, key) {
  if (!limiter) return true;
  try {
    const r = await limiter.limit({ key });
    return r.success !== false;
  } catch (_) {
    return true;
  }
}

/** Calendar date in Europe/Berlin as YYYY-MM-DD. */
const BERLIN_DAY = new Intl.DateTimeFormat('en-CA', { timeZone: 'Europe/Berlin', year: 'numeric', month: '2-digit', day: '2-digit' });
export function berlinDate(d = new Date()) {
  return BERLIN_DAY.format(d);
}

/** Hour of day (0-23) in Europe/Berlin. */
export function berlinHour(d = new Date()) {
  const h = new Intl.DateTimeFormat('en-GB', { timeZone: 'Europe/Berlin', hour: '2-digit', hour12: false }).format(d);
  return Number.parseInt(h, 10) % 24;
}
