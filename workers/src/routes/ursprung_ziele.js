// DELETE /api/ursprung/ziele/<id> — remove one of the own six-step goals.
// Reading, adding and changing goes straight to the table; for deleting the
// table gives the app no right, so it happens here, only for the signed-in
// person and only for a row that belongs to this person.
import { requireActor, UUID_RE } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';

const PREFIX = '/api/ursprung/ziele/';

export async function handleUrsprungZieleRoutes(request, env, ctx, url, path, method) {
  if (!path.startsWith(PREFIX) || method !== 'DELETE') return NO_MATCH;
  const id = path.slice(PREFIX.length);
  if (!UUID_RE.test(id)) return errorResponse('Dieses Ziel gibt es nicht.', 400);
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!key) return errorResponse('Löschen geht gerade nicht. Versuch es später nochmal.', 503);
  const { actor, response } = await requireActor(request, env);
  if (response) return response;
  try {
    const res = await fetch(
      `${SUPABASE_URL}/rest/v1/ursprung_patterns?id=eq.${id}&user_id=eq.${encodeURIComponent(actor.uid)}`,
      {
        method: 'DELETE',
        headers: { apikey: key, Authorization: `Bearer ${key}`, Prefer: 'return=representation' },
        signal: AbortSignal.timeout(10000),
      },
    );
    if (!res.ok) throw new Error(`status ${res.status}`);
    const rows = await res.json();
    if (!Array.isArray(rows) || rows.length === 0) {
      return errorResponse('Dieses Ziel gibt es nicht mehr.', 404, 'NOT_FOUND');
    }
    return jsonResponse({ success: true });
  } catch (e) {
    console.warn('[ursprung-ziele] delete failed:', e.message);
    return errorResponse('Das ließ sich nicht löschen. Versuch es nochmal.', 502);
  }
}
