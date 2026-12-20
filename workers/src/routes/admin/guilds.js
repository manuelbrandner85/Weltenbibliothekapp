import { checkOutranks, logAudit } from '../../lib/admin-helpers.js';
import { UUID_RE } from '../../lib/actor.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';

// POST /api/admin/guilds/:id/remove  Body: { reason }
// Moderators and up take away a guild, for example for an insulting name.
export async function handleAdminGuilds(request, path, method, caller, svcHeaders, pushNotif) {
  const hit = /^\/api\/admin\/guilds\/([^/]+)\/remove\/?$/.exec(path);
  if (method !== 'POST' || !hit) return NO_MATCH;
  if (!caller.isRootAdmin && caller.role !== 'admin' && caller.role !== 'moderator') {
    return errorResponse('Das darf nur das Team ab Moderator.', 403, 'insufficient_privilege');
  }
  const id = hit[1];
  if (!UUID_RE.test(id)) return errorResponse('Diese Gilde gibt es nicht.', 400);
  const body = await request.json().catch(() => ({}));
  const reason = String(body?.reason || '').trim().slice(0, 300);
  if (!reason) return errorResponse('Bitte gib einen Grund an.', 400);
  const one = `${SUPABASE_URL}/rest/v1/guilds?id=eq.${id}`;
  try {
    const r = await fetch(`${one}&select=id,name,description,world,leader_id,member_count&limit=1`, { headers: svcHeaders });
    if (!r.ok) return errorResponse('Die Gilde ließ sich nicht laden. Bitte nochmal versuchen.', 502);
    const guild = (await r.json())[0];
    if (!guild) return errorResponse('Diese Gilde gibt es nicht mehr.', 404, 'gone');
    if (guild.leader_id && String(guild.leader_id) !== String(caller.userId)) {
      const target = await checkOutranks(caller, guild.leader_id, svcHeaders);
      // A leader without a profile cannot protect the name.
      if (target.error && target.error.status !== 404) {
        return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');
      }
    }
    const gone = await fetch(one, { method: 'DELETE', headers: { ...svcHeaders, Prefer: 'return=representation' } });
    const rows = gone.ok ? await gone.json().catch(() => []) : [];
    if (!Array.isArray(rows) || rows.length === 0) {
      return errorResponse('Die Gilde ließ sich nicht entfernen. Bitte nochmal versuchen.', 502);
    }
    if (guild.leader_id) {
      await pushNotif(guild.leader_id, 'system', 'Deine Gilde wurde entfernt',
        `Das Team hat „${guild.name}“ entfernt. Grund: ${reason}`, { type: 'guild_removed' });
    }
    logAudit(svcHeaders, {
      admin_username: caller.username, action: 'guild_remove', target_id: id, target_username: guild.name,
      world: guild.world, details: { reason, members: guild.member_count, description: guild.description },
    });
    return jsonResponse({ success: true });
  } catch (e) {
    console.error('guild remove:', e.message);
    return errorResponse('Die Gilde ließ sich nicht entfernen. Bitte nochmal versuchen.', 500);
  }
}
