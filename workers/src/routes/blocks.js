// GET  /api/blocks                        my blocked people
// POST /api/blocks { id | name, blocked } block or unblock somebody
// Always for the signed-in person; nobody learns who blocked them.
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { UUID_RE, allowed, requireActor } from '../lib/actor.js';
import { blockRpc } from '../lib/blocks.js';

const BUSY = 'Das geht gerade nicht. Bitte gleich noch einmal.';

export async function handleBlockRoutes(request, env, ctx, url, path, method) {
  if (path !== '/api/blocks') return NO_MATCH;
  if (method !== 'GET' && method !== 'POST') return errorResponse('Methode nicht erlaubt', 405);
  const { actor, response } = await requireActor(request, env);
  if (!actor) return response;
  if (!actor.profileId) return errorResponse('Bitte lege zuerst dein Profil an.', 409, 'profile_required');
  const me = actor.profileId;
  try {
    if (method === 'GET') {
      const blocks = await blockRpc(env, 'user_block_list', { p_me: me });
      return jsonResponse({ blocks: Array.isArray(blocks) ? blocks : [] });
    }
    if (!await allowed(env.IDENTITY_LOOKUP_LIMITER, `block:${me}`)) {
      return errorResponse('Das war zu schnell. Bitte warte kurz.', 429);
    }
    const body = await request.json().catch(() => null);
    const id = String(body?.id || '').trim();
    const name = String(body?.name || '').trim().slice(0, 80);
    if (typeof body?.blocked !== 'boolean' || (!UUID_RE.test(id) && !name)) {
      return errorResponse('Wen möchtest du blockieren?', 400);
    }
    const done = await blockRpc(env, 'user_block_set', {
      p_me: me, p_id: UUID_RE.test(id) ? id : null, p_name: name || null, p_on: body.blocked,
    });
    if (!done || done.error) return errorResponse(done?.error || BUSY, done?.error ? 409 : 503);
    return jsonResponse({ blocks: done.blocks || [] });
  } catch (e) {
    console.error('blocks', e?.message);
    return errorResponse(BUSY, 503);
  }
}
