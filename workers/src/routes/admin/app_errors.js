import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import { groupErrors } from '../../lib/client-errors.js';

// GET /api/admin/app-errors?days=1|7|30  errors of the phones, grouped.
export async function handleAdminAppErrors(request, env, ctx, url, path, method, caller, svcKey, svcHeaders) {
  if (path !== '/api/admin/app-errors' || method !== 'GET') return NO_MATCH;
  const want = parseInt(url.searchParams.get('days') || '7', 10);
  const days = [1, 7, 30].includes(want) ? want : 7;
  const since = new Date(Date.now() - days * 86400000).toISOString();
  try {
    const r = await fetch(
      `${SUPABASE_URL}/rest/v1/client_errors?select=error,context,stack,app_version,received_at`
      + `&received_at=gte.${encodeURIComponent(since)}&order=received_at.desc&limit=1000`,
      { headers: svcHeaders },
    );
    if (!r.ok) return errorResponse('Die Fehlermeldungen ließen sich nicht laden.', 502);
    const rows = await r.json();
    return jsonResponse({ success: true, days, total: rows.length, capped: rows.length >= 1000, groups: groupErrors(rows).slice(0, 40) });
  } catch (_) {
    return errorResponse('Die Fehlermeldungen ließen sich nicht laden.', 502);
  }
}
