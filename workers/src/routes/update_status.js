// The app tells which update it runs (admin list "Update-Stand").
//   POST /api/updates/state { version, stamp, patch, pending }  header X-Supabase-Token
// Device sign-ins count too: most people use the app without a password.
// The account comes from the checked token, never from the body.
import { verifyAnonJwt } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';

export const UPDATE_STATE_PATH = '/api/updates/state';
const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const VERSION_RE = /^\d{1,4}\.\d{1,4}\.\d{1,4}$/;

/** Checked values, or null. A patch number may be missing (null). */
export function cleanState(body, nowMs = Date.now()) {
  const version = typeof body?.version === 'string' ? body.version : '';
  const stamp = body?.stamp ?? 0;
  if (!VERSION_RE.test(version)) return null;
  if (!Number.isInteger(stamp) || stamp < 0 || stamp > nowMs / 1000 + 86400) return null;
  const out = { version, stamp };
  for (const k of ['patch', 'pending']) {
    const v = body[k] ?? null;
    if (v !== null && (!Number.isInteger(v) || v < 0 || v > 1000000)) return null;
    out[k] = v;
  }
  return out;
}

export async function handleUpdateStatusRoutes(request, env, ctx, url, path, method, deps = {}) {
  if (path !== UPDATE_STATE_PATH) return NO_MATCH;
  if (method !== 'POST') return errorResponse('Methode nicht erlaubt', 405);
  const user = await (deps.verify || verifyAnonJwt)(request, env);
  if (user?.role !== 'authenticated' || !UUID_RE.test(String(user.sub || ''))) {
    return errorResponse('Nicht angemeldet.', 401);
  }
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!key) return errorResponse('Gerade nicht erreichbar.', 503);
  if (env.UPDATE_REPORT_LIMITER) {
    const ok = await env.UPDATE_REPORT_LIMITER.limit({ key: `state:${user.sub}` });
    if (!ok.success) return errorResponse('Zu viele Meldungen in kurzer Zeit.', 429);
  }
  let state = null;
  try {
    const text = await request.text();
    if (text.length <= 512) state = cleanState(JSON.parse(text));
  } catch (_) { /* answered below */ }
  if (!state) return errorResponse('Ungültige Meldung', 400);
  try {
    const r = await (deps.fetch || fetch)(`${SUPABASE_URL}/rest/v1/rpc/save_update_status`, {
      method: 'POST',
      headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({
        p_user: user.sub, p_version: state.version, p_stamp: state.stamp,
        p_patch: state.patch, p_pending: state.pending,
      }),
      signal: AbortSignal.timeout(10000),
    });
    return r.ok ? jsonResponse({ ok: true }) : errorResponse('Gerade nicht erreichbar.', 502);
  } catch (_) {
    return errorResponse('Gerade nicht erreichbar.', 502);
  }
}
