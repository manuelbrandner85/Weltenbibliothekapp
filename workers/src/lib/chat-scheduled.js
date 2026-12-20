// Chat messages planned for later: kept on the server and sent by the cron.
import { SUPABASE_URL } from './http.js';

const MIN_MS = 60 * 1000;
const MAX_MS = 7 * 24 * 3600 * 1000;
export const MAX_PLANNED = 20;
const FIELDS = 'id,room_id,message,send_at';
const REST = `${SUPABASE_URL}/rest/v1`;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** { at } as ISO time, or { error } when the time makes no sense. */
export function plannedTime(raw, now = Date.now()) {
  const t = Date.parse(String(raw));
  if (!Number.isFinite(t)) return { error: 'Diese Zeit ist ungültig.' };
  if (t < now + MIN_MS) return { error: 'Wähle eine Zeit, die mindestens eine Minute in der Zukunft liegt.' };
  if (t > now + MAX_MS) return { error: 'Du kannst höchstens sieben Tage im Voraus planen.' };
  return { at: new Date(t).toISOString() };
}

/** Planned messages of one person, next one first. */
export async function listPlanned(svc, uid, roomId = '') {
  const room = roomId ? `&room_id=eq.${encodeURIComponent(roomId)}` : '';
  const r = await fetch(`${REST}/chat_scheduled?user_id=eq.${uid}${room}&select=${FIELDS}&order=send_at.asc&limit=${MAX_PLANNED}`, { headers: svc });
  if (!r.ok) throw new Error(`chat_scheduled ${r.status}`);
  return r.json();
}

/** Keeps a message for later; { planned } or { error, status }. */
export async function planMessage(svc, row) {
  if ((await listPlanned(svc, row.user_id)).length >= MAX_PLANNED) {
    return { error: `Du hast schon ${MAX_PLANNED} Nachrichten geplant. Lösche erst eine davon.`, status: 400 };
  }
  const r = await fetch(`${REST}/chat_scheduled?select=${FIELDS}`, {
    method: 'POST', headers: { ...svc, 'Content-Type': 'application/json', Prefer: 'return=representation' }, body: JSON.stringify(row),
  });
  if (!r.ok) throw new Error(`chat_scheduled insert ${r.status}`);
  return { planned: (await r.json())[0] };
}

/** Takes back an own message; false when it is gone already. */
export async function dropPlanned(svc, uid, id) {
  if (!UUID.test(id)) return false;
  const r = await fetch(`${REST}/chat_scheduled?id=eq.${id}&user_id=eq.${uid}&select=id`, {
    method: 'DELETE', headers: { ...svc, Prefer: 'return=representation' },
  });
  if (!r.ok) throw new Error(`chat_scheduled delete ${r.status}`);
  return (await r.json()).length > 0;
}

/** Sends what is due. Every row is taken out first, so nothing goes twice. */
export async function sendDuePlanned(svc, now = Date.now()) {
  const json = { ...svc, 'Content-Type': 'application/json' };
  const due = await fetch(`${REST}/chat_scheduled?send_at=lte.${new Date(now).toISOString()}&select=*`, {
    method: 'DELETE', headers: { ...json, Prefer: 'return=representation' },
  });
  if (!due.ok) throw new Error(`chat_scheduled due ${due.status}`);
  const rows = (await due.json()).sort((a, b) => String(a.send_at).localeCompare(String(b.send_at)));
  let sent = 0;
  for (const m of rows) {
    const back = (why) => {
      console.error('planned chat message:', why);
      return fetch(`${REST}/chat_scheduled`, { method: 'POST', headers: json, body: JSON.stringify(m) }).catch(() => {});
    };
    try {
      // Blocked in the meantime: the message is dropped, like any other.
      const blocked = await fetch(`${REST}/rpc/member_blocked`, {
        method: 'POST', headers: json, body: JSON.stringify({ member: m.user_id, live: false }),
      });
      if (!blocked.ok) {
        await back(`check ${blocked.status}`);
        continue;
      }
      if ((await blocked.json()) !== false) continue;
      const r = await fetch(`${REST}/chat_messages`, {
        method: 'POST',
        headers: { ...json, Prefer: 'return=minimal' },
        body: JSON.stringify({
          room_id: m.room_id, user_id: m.user_id, username: m.username,
          avatar_url: m.avatar_url, avatar_emoji: m.avatar_emoji,
          content: m.message, message: m.message, message_type: 'text',
        }),
      });
      if (r.ok) sent += 1;
      else if (r.status >= 500) await back(`insert ${r.status}`);
      else console.error('planned chat message refused:', r.status);
    } catch (e) {
      await back(e?.message);
    }
  }
  return sent;
}
