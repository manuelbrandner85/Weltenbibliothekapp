// One way to warn somebody, for one person and for many at once.
import { checkOutranks, logAudit } from './admin-helpers.js';
import { SUPABASE_URL } from './http.js';

export const CHAT_BLOCK_HOURS = 24;
export const BAN_DAYS = 7;

/**
 * Stores a warning and takes the step that belongs to it: the second one
 * closes the chat for a day, the third one the account for a week. The
 * person is told each time. Returns { warning_count, auto_banned, told } or
 * { error, status }.
 */
export async function warnPerson(svcHeaders, caller, rawUserId, reason, pushNotif, now = Date.now()) {
  const target = await checkOutranks(caller, rawUserId, svcHeaders);
  if (target.error) return { error: target.error.message, status: target.error.status };
  const userId = target.profileId;
  const rest = `${SUPABASE_URL}/rest/v1`;
  const q = encodeURIComponent(userId);
  const iso = (ms) => new Date(now + ms).toISOString();

  const who = await fetch(`${rest}/profiles?id=eq.${q}&select=username,is_banned&limit=1`, { headers: svcHeaders });
  const known = who.ok ? (await who.json().catch(() => []))[0] || {} : {};
  const username = known.username || null;

  const ins = await fetch(`${rest}/admin_warnings`, {
    method: 'POST',
    headers: { ...svcHeaders, Prefer: 'return=minimal' },
    body: JSON.stringify({ user_id: userId, username, warned_by: caller.username, reason, created_at: iso(0) }),
  });
  if (!ins.ok) {
    console.error('admin_warnings:', ins.status);
    return { error: 'Die Verwarnung ließ sich nicht speichern.', status: 502 };
  }
  const cnt = await fetch(`${rest}/admin_warnings?user_id=eq.${q}&select=id`,
    { headers: { ...svcHeaders, Prefer: 'count=exact', Range: '0-0' } });
  const count = parseInt(cnt.headers.get('content-range')?.split('/')[1] || '1', 10) || 1;

  logAudit(svcHeaders, {
    admin_username: caller.username, action: 'warning', target_id: userId, target_username: username,
    details: { reason, warning_count: count },
  });

  const write = async (path, method, body) => {
    const r = await fetch(`${rest}/${path}`, {
      method,
      headers: { ...svcHeaders, Prefer: method === 'POST' ? 'resolution=merge-duplicates,return=minimal' : 'return=minimal' },
      body: JSON.stringify(body),
    }).catch(() => null);
    if (!r?.ok) console.error(`${path.split('?')[0]}:`, r?.status);
    return r?.ok === true;
  };

  // A longer ban that already runs is not shortened.
  if (count >= 3 && known.is_banned !== true) {
    const text = `Automatisch gesperrt nach ${count} Verwarnungen`;
    const banned = await write(`profiles?id=eq.${q}`, 'PATCH', { is_banned: true });
    // Without this row the ban would never end by itself.
    const dated = banned && await write('admin_bans?on_conflict=user_id', 'POST', {
      user_id: userId, username, banned_by: 'system', reason: text,
      is_permanent: false, expires_at: iso(BAN_DAYS * 86400000), created_at: iso(0),
    });
    if (banned && !dated) await write(`profiles?id=eq.${q}`, 'PATCH', { is_banned: false });
    if (dated) {
      logAudit(svcHeaders, {
        admin_username: 'system', action: 'ban', target_id: userId, target_username: username,
        details: { reason: text, expires_at: iso(BAN_DAYS * 86400000), auto: true },
      });
      const sent = await pushNotif(userId, 'system', 'Konto gesperrt',
        `Du wurdest nach ${count} Verwarnungen automatisch für ${BAN_DAYS} Tage gesperrt. Grund: ${reason}`,
        { type: 'banned', auto: true });
      return { warning_count: count, auto_banned: true, told: sent?.inApp !== false };
    }
  }
  // A longer chat block that already runs is not shortened either.
  const until = now + CHAT_BLOCK_HOURS * 3600000;
  const longer = count === 2 && await fetch(`${rest}/user_restrictions?user_id=eq.${q}&scope=eq.chat&select=is_permanent,expires_at&limit=1`, { headers: svcHeaders })
    .then((r) => (r.ok ? r.json() : []), () => [])
    .then((rows) => Array.isArray(rows) && rows.some((b) => b.is_permanent || !b.expires_at || Date.parse(b.expires_at) > until), () => false);
  const blocked = count === 2 && !longer && await write('user_restrictions?on_conflict=user_id,scope', 'POST', {
    user_id: userId, username, scope: 'chat', reason: `Automatisch nach ${count} Verwarnungen`,
    created_by: 'system', is_permanent: false, expires_at: iso(CHAT_BLOCK_HOURS * 3600000), created_at: iso(0),
  });
  const sent = await pushNotif(userId, 'system', 'Verwarnung',
    blocked
      ? `Du wurdest verwarnt (${count}/3) und bist ${CHAT_BLOCK_HOURS} Stunden vom Chat gesperrt. Grund: ${reason}`
      : `Du wurdest verwarnt (${count}/3). Grund: ${reason}`,
    { type: 'warning', count, reason, ...(blocked ? { auto_chat_block: true } : {}) });
  return { warning_count: count, auto_banned: false, chat_blocked: blocked, told: sent?.inApp !== false };
}
