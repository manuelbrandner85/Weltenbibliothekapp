import { SUPABASE_URL } from './http.js';
import { allowed } from './actor.js';
import { rateLimitKey } from '../../media.mjs';

// Errors of the app on people's phones. Stored without any hint to a person:
// no account, no address, and everything that could name somebody is cut out
// of the text before it is saved.

/** Removes mail addresses, ids, keys, numbers and the query part of links. */
export function anonymize(text) {
  return String(text ?? '')
    .replace(/[\w.+-]+@[\w-]+\.[\w.-]+/g, '<mail>')
    .replace(/\beyJ[\w-]+(\.[\w-]+){0,2}/g, '<token>')
    .replace(/(https?:\/\/[^\s?#"')]+)[?#][^\s"')]*/g, '$1')
    .replace(/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/gi, '<id>')
    .replace(/\buser_[0-9a-f]{8,}/gi, '<id>')
    .replace(/\b[A-Za-z0-9_-]{40,}\b/g, '<key>')
    .replace(/\+?\d[\d ()/-]{7,}\d/g, '<nummer>');
}

/** Phones without internet are no fault of the app. */
export function isOnlyOffline(error) {
  return /SocketException|Failed host lookup|Connection (closed|reset|refused|terminated|timed out)|Network is unreachable|Software caused connection abort|HandshakeException|TimeoutException/i
    .test(String(error || ''));
}

/** Row for client_errors, or null when there is nothing worth keeping. */
export function cleanClientError(body) {
  const error = anonymize(body?.error).trim().slice(0, 1000);
  if (!error || isOnlyOffline(error)) return null;
  const version = /^\d+\.\d+\.\d+$/.test(body?.app_version) ? body.app_version : null;
  const stamp = Number.isInteger(body?.build_stamp) && body.build_stamp > 0 && body.build_stamp < 1e11
    ? body.build_stamp : null;
  const at = Date.parse(body?.timestamp || '');
  return {
    error,
    library: anonymize(body?.library).slice(0, 200),
    stack: anonymize(body?.stack ?? body?.stack_trace).slice(0, 4000),
    context: anonymize(body?.context).slice(0, 300),
    platform: String(body?.platform || '').slice(0, 30),
    app_version: version,
    build_stamp: stamp,
    client_timestamp: Number.isFinite(at) ? new Date(at).toISOString() : null,
  };
}

/** Both old and new addresses of the app end here. Never throws. */
export async function storeClientError(request, env, fetchFn = fetch) {
  try {
    const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
    if (!(await allowed(env.UPDATE_REPORT_LIMITER, `ce:${rateLimitKey(ip)}`))) return false;
    const row = cleanClientError(await request.json().catch(() => null));
    if (!row || !env.SUPABASE_SERVICE_ROLE_KEY) return false;
    const r = await fetchFn(`${SUPABASE_URL}/rest/v1/client_errors`, {
      method: 'POST',
      headers: {
        apikey: env.SUPABASE_SERVICE_ROLE_KEY,
        Authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
        'Content-Type': 'application/json',
        Prefer: 'return=minimal',
      },
      body: JSON.stringify(row),
    });
    if (!r.ok) console.error('[client_errors]', r.status);
    return r.ok;
  } catch (e) {
    console.error('[client_errors]', String(e).slice(0, 200));
    return false;
  }
}

/** Place in our own code where it happened, e.g. "widgets/chat.dart:12". */
export function placeOf(stack) {
  const m = /package:weltenbibliothek\/([\w/.-]+\.dart)(?::(\d+))?/.exec(String(stack || ''));
  return m ? m[1] + (m[2] ? `:${m[2]}` : '') : null;
}

/** Same errors together, the most frequent first. */
export function groupErrors(rows) {
  const by = new Map();
  for (const r of rows || []) {
    const key = String(r.error || '').replace(/0x[0-9a-f]+/gi, '0x').replace(/\d+/g, '#').trim().slice(0, 90);
    if (!key) continue;
    let g = by.get(key);
    if (!g) {
      g = { error: String(r.error).slice(0, 300), context: String(r.context || ''), place: null, count: 0, last: null, versions: [] };
      by.set(key, g);
    }
    g.count++;
    if (!g.last || String(r.received_at) > g.last) g.last = String(r.received_at || '') || null;
    if (!g.place) g.place = placeOf(r.stack);
    if (r.app_version && !g.versions.includes(r.app_version)) g.versions.push(r.app_version);
  }
  return [...by.values()].sort((a, b) => b.count - a.count || String(b.last).localeCompare(String(a.last)));
}
