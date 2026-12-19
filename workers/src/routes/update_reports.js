// Signed-in update reports (Weltenbibliothek 7.0, item 26).
//   POST /api/updates/offer   { from_version, to_version }  header X-Supabase-Token
//   POST /api/updates/report  { to_version, outcome }       header X-Supabase-Token
// Only a verified Supabase token of a real account counts (no anonymous
// device sign-in). update_offer_verified (v203) records that the server
// offers the version to this account: its stage bucket comes from the
// account id, not from the device. update_report_verified checks the account
// (real, confirmed, older than 7 days by auth.users, not banned), needs that
// earlier offer, keeps one report per account and version and pauses the
// staged rollout when the rule below is met. It only pauses: no rollback,
// the minimum version is never touched; every pause is in the audit log.
import { verifyAnonJwt } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';

export const UPDATE_REPORT_PATH = '/api/updates/report';
export const UPDATE_OFFER_PATH = '/api/updates/offer';

/**
 * Auto-pause rule, same numbers as in update_report_verified (v203):
 * for the version being rolled out, counting reports after the last resume
 * from accounts that were offered the version, pause when
 *   failed >= max(MIN_FAILS, ceil(COHORT_PCT % of the accounts offered))
 *   and failed / (failed + installed) >= MIN_RATE %.
 */
export const AUTO_PAUSE = Object.freeze({ MIN_FAILS: 5, COHORT_PCT: 2, MIN_RATE: 20, MIN_ACCOUNT_DAYS: 7 });

/** Failures needed for a cohort of [offered] accounts. */
export function neededFails(offered) {
  const n = Math.max(0, Number(offered) || 0);
  return Math.max(AUTO_PAUSE.MIN_FAILS, Math.ceil((n * AUTO_PAUSE.COHORT_PCT) / 100));
}

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const VERSION_RE = /^\d{1,4}\.\d{1,4}\.\d{1,4}$/;
export const REPORT_OUTCOMES = ['installed', 'download_failed', 'verify_failed', 'install_failed'];

/** True when the rule pauses for these counts (mirror of the SQL rule). */
export function shouldAutoPause(failed, total, offered = 0) {
  const f = Number(failed) || 0;
  const t = Number(total) || 0;
  return f >= neededFails(offered) && f * 100 >= AUTO_PAUSE.MIN_RATE * t;
}

/** Validates the body; returns { version, outcome } or null. */
export function cleanReport(body) {
  const version = typeof body?.to_version === 'string' ? body.to_version.trim() : '';
  const outcome = typeof body?.outcome === 'string' ? body.outcome : '';
  if (!VERSION_RE.test(version) || !REPORT_OUTCOMES.includes(outcome)) return null;
  return { version, outcome };
}

/** Validates an offer body; returns { from, version } or null. */
export function cleanOffer(body) {
  const from = typeof body?.from_version === 'string' ? body.from_version.trim() : '';
  const version = typeof body?.to_version === 'string' ? body.to_version.trim() : '';
  if (!VERSION_RE.test(from) || !VERSION_RE.test(version)) return null;
  return { from, version };
}

/** The account id of a verified token of a real (not anonymous) account. */
export function reporterId(payload) {
  if (!payload || payload.role !== 'authenticated' || payload.is_anonymous === true) return null;
  const sub = String(payload.sub || '');
  return UUID_RE.test(sub) ? sub : null;
}

export async function handleUpdateReportRoutes(request, env, ctx, url, path, method, deps = {}) {
  if (path !== UPDATE_REPORT_PATH && path !== UPDATE_OFFER_PATH) return NO_MATCH;
  if (method !== 'POST') return errorResponse('Methode nicht erlaubt', 405);
  const isOffer = path === UPDATE_OFFER_PATH;
  const verify = deps.verify || verifyAnonJwt;
  const me = reporterId(await verify(request, env));
  if (!me) return errorResponse('Nur mit angemeldetem Konto.', 401);
  if (!env.SUPABASE_SERVICE_ROLE_KEY) return errorResponse('Gerade nicht erreichbar.', 503);
  if (env.UPDATE_REPORT_LIMITER) {
    const ok = await env.UPDATE_REPORT_LIMITER.limit({ key: `${isOffer ? 'offer' : 'upd'}:${me}` });
    if (!ok.success) return errorResponse('Zu viele Meldungen in kurzer Zeit.', 429);
  }
  let body;
  try {
    const text = await request.text();
    if (text.length > 1024) return errorResponse('Anfrage zu groß', 413);
    body = JSON.parse(text || '{}');
  } catch (_) {
    return errorResponse('Ungültige Anfrage', 400);
  }
  let rpcName, args;
  if (isOffer) {
    const offer = cleanOffer(body);
    if (!offer) return errorResponse('Ungültige Anfrage', 400);
    rpcName = 'update_offer_verified';
    args = { p_user: me, p_from_version: offer.from, p_to_version: offer.version };
  } else {
    const report = cleanReport(body);
    if (!report) return errorResponse('Ungültige Meldung', 400);
    rpcName = 'update_report_verified';
    args = { p_user: me, p_to_version: report.version, p_outcome: report.outcome };
  }

  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  try {
    const r = await (deps.fetch || fetch)(`${SUPABASE_URL}/rest/v1/rpc/${rpcName}`, {
      method: 'POST',
      headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(args),
      signal: AbortSignal.timeout(10000),
    });
    if (!r.ok) return errorResponse('Gerade nicht erreichbar.', 502);
    const res = await r.json().catch(() => ({}));
    if (isOffer) return jsonResponse({ ok: true, offered: res?.offered === true });
    if (res?.paused === true) {
      console.warn(`[updates] rollout ${args.p_to_version} paused automatically`);
    }
    return jsonResponse({ ok: true, counted: res?.counted === true });
  } catch (_) {
    return errorResponse('Gerade nicht erreichbar.', 502);
  }
}
