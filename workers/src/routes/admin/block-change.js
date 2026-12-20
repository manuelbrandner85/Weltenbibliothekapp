import { checkOutranks, logAudit } from '../../lib/admin-helpers.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import { RESTRICTION_SCOPES, SCOPE_LABELS, personId } from './user-restrictions.js';

const YEAR_MS = 366 * 24 * 3600 * 1000;
/** profiles.muted_until of a chat block without an end. */
export const MUTED_FOREVER = '9999-12-31T00:00:00.000Z';

/**
 * Some readers know only the profile (rankings, list of people, mute check),
 * so it says the same as the stored rows while a block runs. A hidden mute
 * with an end is taken back by endHiddenMutes(). Null: nothing to write.
 */
export function profileFlags(scopes, until) {
  const flags = {
    ...(scopes.includes('chat') ? { muted_until: until || MUTED_FOREVER } : {}),
    ...(scopes.includes('shadow_mute') ? { shadow_banned: true } : {}),
  };
  return Object.keys(flags).length ? flags : null;
}

/** True while a stored block (restriction or ban row) still counts. */
export function blockRuns(row, now = Date.now()) {
  if (!row) return false;
  if (row.is_permanent === true || !row.expires_at) return true;
  return Date.parse(row.expires_at) > now;
}

/**
 * All running blocks of a person as restriction rows. The quick actions of
 * the admin area (ban, mute, hidden mute) only write to the profile and
 * admin_bans; they appear here as well, so they can be changed and lifted.
 */
export function mergeBlocks(rows, ban, profile, now = Date.now()) {
  const out = Array.isArray(rows) ? [...rows] : [];
  const has = (scope) => out.some((r) => r.scope === scope && blockRuns(r, now));
  const flag = (scope, row) => out.unshift({
    id: null, scope, reason: row?.reason ?? null, is_permanent: row ? row.is_permanent === true || !row.expires_at : true,
    expires_at: row?.expires_at ?? null, created_by: row?.banned_by ?? null, created_at: row?.created_at ?? null,
  });
  if (profile?.is_banned === true && !has('all')) flag('all', blockRuns(ban, now) ? ban : null);
  if (Date.parse(profile?.muted_until || '') > now && !has('chat')) {
    const open = Date.parse(profile.muted_until) >= Date.parse(MUTED_FOREVER);
    flag('chat', { expires_at: open ? null : profile.muted_until });
  }
  if (profile?.shadow_banned === true && !has('shadow_mute')) flag('shadow_mute', null);
  return out;
}

/** What the team asked for: { until, permanent, reason } or { error }. */
export function readChange(body, current, now = Date.now()) {
  const reason = body?.reason == null ? '' : String(body.reason).trim().slice(0, 500);
  let until = current.is_permanent === true ? null : current.expires_at || null;
  if (body?.permanent === true) {
    until = null;
  } else if (body?.expires_at) {
    const t = Date.parse(String(body.expires_at));
    if (Number.isNaN(t)) return { error: 'Dieses Datum ist nicht lesbar.' };
    if (t <= now) return { error: 'Das neue Ende muss in der Zukunft liegen.' };
    if (t > now + 5 * YEAR_MS) return { error: 'Mehr als fünf Jahre gehen nicht. Wähle dann „Dauerhaft“.' };
    until = new Date(t).toISOString();
  }
  const old = current.is_permanent === true || !current.expires_at ? null : new Date(current.expires_at).toISOString();
  const next = reason || current.reason || null;
  const same = (until ? new Date(until).toISOString() : null) === old && next === (current.reason || null);
  if (same) return { error: 'Es hat sich nichts geändert.' };
  return { until, permanent: !until, reason: next };
}

/** "bis 27.12.2026, 18:30 Uhr" in German time, or "dauerhaft". */
export function untilText(iso) {
  if (!iso) return 'dauerhaft';
  const t = new Intl.DateTimeFormat('de-DE', {
    timeZone: 'Europe/Berlin', day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit',
  }).format(new Date(iso));
  return `bis ${t} Uhr`;
}

/** Reads the stored blocks of a profile; null when the database is away. */
export async function loadBlocks(svcHeaders, profileId) {
  const id = encodeURIComponent(profileId);
  const get = async (target) => {
    try {
      const r = await fetch(`${SUPABASE_URL}/rest/v1/${target}`, { headers: svcHeaders });
      const rows = r.ok ? await r.json() : null;
      return Array.isArray(rows) ? rows : null;
    } catch (_) {
      return null;
    }
  };
  const [rows, bans, people] = await Promise.all([
    get(`user_restrictions?user_id=eq.${id}&select=id,scope,reason,is_permanent,expires_at,created_by,created_at&order=created_at.desc`),
    get(`admin_bans?user_id=eq.${id}&select=*&limit=1`),
    get(`profiles?id=eq.${id}&select=username,is_banned,muted_until,shadow_banned&limit=1`),
  ]);
  if (rows === null) return null;
  return { rows: mergeBlocks(rows, bans?.[0], people?.[0]), username: people?.[0]?.username ?? null };
}

// POST /api/admin/users/:id/block-change
// Body: { scope, permanent? | expires_at?, reason? } -- what is left out stays.
export async function handleAdminBlockChange(request, env, url, path, method, caller, svcHeaders, pushNotif) {
  if (method !== 'POST' || !/^\/api\/admin\/users\/[^/]+\/block-change\/?$/.test(path)) return NO_MATCH;
  try {
    const target = await checkOutranks(caller, await personId(env, url, path.split('/')[4]), svcHeaders);
    if (target.error) return errorResponse(target.error.message, target.error.status, 'insufficient_privilege');
    const userId = target.profileId;
    const body = await request.json().catch(() => ({}));
    const scope = String(body?.scope || '');
    if (!RESTRICTION_SCOPES.includes(scope)) return errorResponse('Diesen Bereich gibt es nicht.', 400);

    const now = await loadBlocks(svcHeaders, userId);
    if (!now) return errorResponse('Die Sperre ließ sich nicht laden. Bitte nochmal versuchen.', 502);
    const current = now.rows.find((r) => r.scope === scope && blockRuns(r));
    if (!current) return errorResponse('Diese Sperre läuft nicht mehr.', 409, 'block_over');
    const change = readChange(body, current);
    if (change.error) return errorResponse(change.error, 400);

    const write = (t, m, row, extra = {}) => fetch(`${SUPABASE_URL}/rest/v1/${t}`, {
      method: m, headers: { ...svcHeaders, Prefer: 'return=minimal', ...extra }, body: JSON.stringify(row),
    }).then((r) => r.ok, () => false);
    const merge = { Prefer: 'resolution=merge-duplicates,return=minimal' };
    const end = { reason: change.reason, is_permanent: change.permanent, expires_at: change.until };
    const since = current.created_at || new Date().toISOString();

    // Written first: if the row fails, trying again still finds the old end.
    const flags = profileFlags([scope], change.until);
    let ok = !flags || await write(`profiles?id=eq.${encodeURIComponent(userId)}`, 'PATCH', flags);

    // A mute that only stood in the profile gets its row here; a ban set with
    // the quick action stays in admin_bans alone, where it is lifted as well.
    ok = ok && ((scope === 'all' && !current.id) || await write('user_restrictions?on_conflict=user_id,scope', 'POST', {
      user_id: userId, username: now.username, scope, created_by: current.created_by || caller.username, created_at: since, ...end,
    }, merge));
    if (ok && scope === 'all') {
      ok = await write('admin_bans?on_conflict=user_id', 'POST', {
        user_id: userId, username: now.username, banned_by: current.created_by || caller.username, created_at: since, ...end,
      }, merge);
    }
    if (!ok) return errorResponse('Die Sperre ließ sich nicht ändern. Bitte nochmal versuchen.', 502);

    // Nobody is told about a hidden mute.
    if (scope !== 'shadow_mute') {
      const what = scope === 'all' ? 'Dein Konto ist' : `Der Bereich „${SCOPE_LABELS[scope]}“ ist für dich`;
      await pushNotif(userId, 'system', 'Deine Sperre wurde geändert',
        `${what} jetzt ${untilText(change.until)} gesperrt.${change.reason ? ` Grund: ${change.reason}` : ''}`,
        { type: 'restricted', scopes: [scope], reason: change.reason, expires_at: change.until });
    }
    logAudit(svcHeaders, {
      admin_username: caller.username, action: scope === 'all' ? 'ban_change' : 'restrict_change',
      target_id: userId, target_username: now.username,
      details: {
        scopes: [scope], reason: change.reason, expires_at: change.until, permanent: change.permanent,
        old_reason: current.reason || null, old_expires_at: current.is_permanent ? null : current.expires_at || null,
      },
    });
    return jsonResponse({ success: true, action: 'block_changed', user_id: userId, scope, expires_at: change.until, reason: change.reason });
  } catch (e) {
    console.error('block-change:', e.message);
    return errorResponse('Die Sperre ließ sich nicht ändern. Bitte nochmal versuchen.', 500);
  }
}
