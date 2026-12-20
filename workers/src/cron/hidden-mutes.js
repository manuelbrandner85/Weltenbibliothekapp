import { SUPABASE_URL } from '../lib/http.js';
import { UUID_RE } from '../lib/actor.js';

/**
 * A hidden mute with an end also stands in the profile, which knows no end.
 * Takes it back once the time is over and removes the finished row. Older
 * rows than a week are left alone. Returns how many ended.
 */
export async function endHiddenMutes(pushAuth, now = Date.now()) {
  const rest = `${SUPABASE_URL}/rest/v1`;
  const iso = (ms) => new Date(ms).toISOString();
  const over = `scope=eq.shadow_mute&is_permanent=eq.false&expires_at=lte.${iso(now)}&expires_at=gt.${iso(now - 7 * 86400e3)}`;
  const r = await fetch(`${rest}/user_restrictions?${over}&select=id,user_id&limit=100`, { headers: pushAuth });
  if (!r.ok) throw new Error(`user_restrictions ${r.status}`);
  const rows = (await r.json()).filter((row) => UUID_RE.test(String(row.user_id)));
  if (!rows.length) return 0;
  const list = (values) => values.map((v) => encodeURIComponent(v)).join(',');
  // The profile first: if that fails, the row stays and the next run repeats it.
  const people = await fetch(`${rest}/profiles?id=in.(${list(rows.map((row) => row.user_id))})`, {
    method: 'PATCH', headers: { ...pushAuth, 'Content-Type': 'application/json', Prefer: 'return=minimal' },
    body: JSON.stringify({ shadow_banned: false }),
  });
  if (!people.ok) throw new Error(`profiles ${people.status}`);
  const gone = await fetch(`${rest}/user_restrictions?id=in.(${list(rows.map((row) => row.id))})&${over}`, {
    method: 'DELETE', headers: pushAuth,
  });
  if (!gone.ok) throw new Error(`user_restrictions ${gone.status}`);
  return rows.length;
}
