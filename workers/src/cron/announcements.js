import { SUPABASE_URL } from '../lib/http.js';

const WORLDS = ['materie', 'energie', 'vorhang', 'ursprung'];

// Delivery starts with this release. Rows created before it were never sent
// (there was no sender) and must not all go out on the first cron run.
export const ANNOUNCEMENTS_SINCE = '2026-12-12T00:00:00.000Z';
// A row that is due for longer than this is outdated and is skipped.
export const ANNOUNCEMENT_MAX_DELAY_MS = 24 * 3600 * 1000;

/** PostgREST filter for rows due now that may still be sent. */
export function dueAnnouncementsFilter(now) {
  const nowIso = new Date(now).toISOString();
  const oldest = new Date(now - ANNOUNCEMENT_MAX_DELAY_MS).toISOString();
  return `sent=eq.false&created_at=gte.${ANNOUNCEMENTS_SINCE}`
    + `&run_at=lte.${nowIso}&run_at=gte.${oldest}`;
}

// Delivers announcements the admin scheduled (POST /api/admin/announcements).
// Every due row is marked sent first, so it never goes out twice. Each
// recipient gets an in-app notification; with push=true also a push.
export async function queueScheduledAnnouncements(pushAuth, now = Date.now()) {
  const rest = `${SUPABASE_URL}/rest/v1`;
  const json = { ...pushAuth, 'Content-Type': 'application/json' };
  const due = await fetch(
    `${rest}/scheduled_announcements?${dueAnnouncementsFilter(now)}&select=id,title,body,world,push`,
    { method: 'PATCH', headers: { ...json, Prefer: 'return=representation' }, body: '{"sent":true}' },
  );
  if (!due.ok) throw new Error(`scheduled_announcements ${due.status}`);
  let delivered = 0;
  for (const a of await due.json()) {
    const filter = WORLDS.includes(a.world) ? `&world=eq.${a.world}` : '';
    const rec = await fetch(`${rest}/profiles?select=id,legacy_user_id${filter}&limit=5000`, { headers: pushAuth });
    if (!rec.ok) { console.error('announcement recipients:', rec.status); continue; }
    const people = (await rec.json()).filter((p) => p.id && !String(p.id).startsWith('00000000-'));
    if (people.length === 0) continue;
    const data = { type: 'admin_broadcast', source: 'scheduled_announcement', announcement_id: a.id };
    const inApp = await fetch(`${rest}/notifications`, {
      method: 'POST',
      headers: { ...json, Prefer: 'return=minimal' },
      body: JSON.stringify(people.map((p) => ({
        user_id: p.id, type: 'system', title: a.title, body: a.body, data,
      }))),
    });
    if (!inApp.ok) console.error('announcement notifications:', inApp.status);
    if (a.push) {
      const queued = await fetch(`${rest}/notification_queue`, {
        method: 'POST',
        headers: { ...json, Prefer: 'return=minimal' },
        body: JSON.stringify(people.map((p) => ({
          user_id: p.id, legacy_user_id: p.legacy_user_id || null,
          title: a.title, body: a.body, data, status: 'pending',
        }))),
      });
      if (!queued.ok) console.error('announcement queue:', queued.status);
    }
    delivered += people.length;
  }
  return delivered;
}
