// Who runs the newest update (admin area, table update_status of v213).
import { hasOwnName, personLabel } from './person-name.js';

/// Build time of a history row in UTC seconds. Rows from before the stamp
/// existed count with the time they were published.
export function stampOf(row) {
  const s = Number(row?.build_stamp);
  if (Number.isFinite(s) && s > 0) return s;
  const t = Date.parse(row?.published_at || '');
  return Number.isFinite(t) ? Math.floor(t / 1000) : 0;
}

/// The newest published update, or null.
export function newestUpdate(history) {
  let best = null;
  for (const r of history || []) if (!best || stampOf(r) > stampOf(best)) best = r;
  return best;
}

/// 'updated' runs the newest update, 'received' has it and waits for a
/// restart, 'older' has neither.
export function updateState(row, newestStamp) {
  if (Number(row.build_stamp) > 0 && Number(row.build_stamp) >= newestStamp) return 'updated';
  const arrived = Date.parse(row.pending_at || '') / 1000;
  if (row.pending_patch != null && arrived >= newestStamp) return 'received';
  return 'older';
}

const ORDER = { received: 0, older: 1, silent: 2, updated: 3 };

/**
 * The list for the admin. [status] are update_status rows, [profiles] all
 * profiles that belong to them or were seen lately. One line per profile;
 * of several devices the one seen last counts. Accounts without a name of
 * their own are only counted.
 */
export function summarizePeople(status, profiles, newest) {
  const stamp = newest ? stampOf(newest) : 0;
  const byUid = new Map();
  for (const p of profiles || []) {
    const old = byUid.get(p.id);
    if (!old) byUid.set(p.id, p);
  }
  // A bound profile wins over the nameless row of the device sign-in.
  for (const p of profiles || []) if (p.auth_uid) byUid.set(p.auth_uid, p);

  const counts = { updated: 0, received: 0, older: 0, silent: 0 };
  const unnamed = { updated: 0, received: 0, older: 0 };
  const seen = new Set();
  const people = [];
  const rows = [...(status || [])].sort((a, b) => String(b.seen_at).localeCompare(String(a.seen_at)));
  for (const r of rows) {
    const state = updateState(r, stamp);
    const p = byUid.get(r.user_id);
    if (!p || !hasOwnName(p.username, p.display_name)) { unnamed[state]++; continue; }
    if (seen.has(p.id)) continue;
    seen.add(p.id);
    counts[state]++;
    people.push({
      name: personLabel(p.username, p.display_name),
      avatarUrl: p.avatar_url || null,
      state,
      version: r.app_version,
      patch: r.patch ?? null,
      since: state === 'received' ? r.pending_at : r.active_since,
      seenAt: r.seen_at,
    });
  }
  for (const p of profiles || []) {
    if (seen.has(p.id) || !p.last_seen_at || !hasOwnName(p.username, p.display_name)) continue;
    seen.add(p.id);
    counts.silent++;
    people.push({
      name: personLabel(p.username, p.display_name), avatarUrl: p.avatar_url || null,
      state: 'silent', version: null, patch: null, since: null, seenAt: p.last_seen_at,
    });
  }
  people.sort((a, b) => ORDER[a.state] - ORDER[b.state] || String(b.seenAt).localeCompare(String(a.seenAt)));
  return { counts, unnamed, people };
}
