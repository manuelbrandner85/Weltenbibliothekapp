// The livestream of a private room (migration v214).
//
// The LiveKit room is named after the private room, so the server always
// knows which members may enter. Rights come from the database on every
// call, never from the app: main admin > owner > moderator > member.
import { profileForUid } from './actor.js';
import { SUPABASE_URL } from './http.js';
import { accountIdOf, roomAdminJwt } from './live_lead.js';
import { dispatchPushQueue } from './push.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const LIVE_RE = /^private_([0-9a-f]{8})([0-9a-f]{4})([0-9a-f]{4})([0-9a-f]{4})([0-9a-f]{12})$/;

/** LiveKit room name of a private room, '' for a broken id. */
export function privateLiveName(roomId) {
  const id = String(roomId || '');
  return UUID_RE.test(id) ? `private_${id.toLowerCase().replace(/-/g, '')}` : '';
}

/** Every name of this kind is closed, also a broken one. */
export function isPrivateLive(roomName) {
  return /^private_/i.test(String(roomName || ''));
}

/** Id of the private room behind a LiveKit room name, or null. */
export function privateRoomIdOf(roomName) {
  const m = LIVE_RE.exec(String(roomName || ''));
  return m ? m.slice(1).join('-') : null;
}

export const RANKS = { root: 4, owner: 3, moderator: 2, member: 1 };
export function rankOf(level) {
  return RANKS[level] || 0;
}

export async function privateRpc(env, name, args) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/${name}`, {
    method: 'POST',
    headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(args),
    signal: AbortSignal.timeout(10000),
  });
  if (!r.ok) throw new Error(`supabase ${r.status}`);
  return r.json();
}

/** Profile id behind a live identity (also a profile bound to the sign-in). */
async function profileIdOf(env, identity) {
  const uid = accountIdOf(identity);
  if (!UUID_RE.test(uid)) return null;
  const p = await profileForUid(env, uid);
  return p?.id ? String(p.id) : uid;
}

/** Rank of a live identity in this private live; 0 means "not allowed in". */
export async function privateRank(env, roomName, identity) {
  const room = privateRoomIdOf(roomName);
  if (!room || !env.SUPABASE_SERVICE_ROLE_KEY) return 0;
  const me = await profileIdOf(env, identity);
  if (!me) return 0;
  return rankOf(await privateRpc(env, 'private_room_level', { p_me: me, p_room: room }));
}

/**
 * May this identity join? { level, started, name, world, others, me } or
 * { error }. Called for the first pass and for every renewal, so a person
 * who was removed gets no new one.
 */
export async function enterPrivateLive(env, roomName, identity) {
  const closed = 'Diesen privaten Raum gibt es nicht mehr.';
  const room = privateRoomIdOf(roomName);
  if (!room || !env.SUPABASE_SERVICE_ROLE_KEY) return { error: closed };
  const me = await profileIdOf(env, identity);
  if (!me) return { error: 'Bitte melde dich neu an, dann klappt der Livestream.' };
  const res = await privateRpc(env, 'private_room_live_enter', { p_me: me, p_room: room });
  if (!res || typeof res !== 'object') return { error: closed };
  return res.error ? { error: String(res.error) } : { ...res, me, room };
}

/** Tells the other members once that a livestream started in their room. */
export async function announcePrivateLive(env, entry, fromName) {
  const others = Array.isArray(entry?.others) ? entry.others : [];
  if (!entry?.started || others.length === 0) return 0;
  // Long lives: somebody joining late does not announce it again.
  if (await privateLiveCount(env, entry.room) > 0) return 0;
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  const auth = { apikey: key, Authorization: `Bearer ${key}` };
  const r = await fetch(`${SUPABASE_URL}/rest/v1/notification_queue`, {
    method: 'POST',
    headers: { ...auth, 'Content-Type': 'application/json', Prefer: 'return=minimal' },
    body: JSON.stringify(others.map((id) => ({
      user_id: id,
      title: `Livestream in ${entry.name}`,
      body: `${fromName} ist live in eurem privaten Raum`,
      data: { type: 'private_live', room_id: entry.room, world: entry.world },
      status: 'pending',
    }))),
  });
  if (!r.ok) return 0;
  try { await dispatchPushQueue(env, auth); } catch (_) { /* shown in the app anyway */ }
  return others.length;
}

/** RoomService call for this room, or null when LiveKit is not set up. */
async function roomService(env, roomName) {
  const url = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
  if (!url || !env.LIVEKIT_API_KEY || !env.LIVEKIT_API_SECRET || !roomName) return null;
  const jwt = await roomAdminJwt(env.LIVEKIT_API_KEY, env.LIVEKIT_API_SECRET, roomName, 'room-service');
  return (name, payload, ms = 5000) => fetch(`${url}/twirp/livekit.RoomService/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${jwt}` },
    body: JSON.stringify({ room: roomName, ...payload }),
    signal: AbortSignal.timeout(ms),
  });
}

async function peopleIn(rpc, ms) {
  const r = await rpc('ListParticipants', {}, ms);
  if (!r.ok) return []; // LiveKit answers "not found" when nobody is in it
  const list = (await r.json().catch(() => ({}))).participants;
  return (Array.isArray(list) ? list : []).filter((p) => p?.identity && !p.permission?.hidden);
}

/** How many people are live in this private room right now. */
export async function privateLiveCount(env, roomId) {
  try {
    const rpc = await roomService(env, privateLiveName(roomId));
    return rpc ? (await peopleIn(rpc, 2500)).length : 0;
  } catch (_) {
    return 0;
  }
}

/**
 * Brings a running livestream in line with the room after a change: people
 * without a right to be there leave, the others carry their current level.
 */
export async function syncPrivateLive(env, roomId) {
  const roomName = privateLiveName(roomId);
  const rpc = await roomService(env, roomName);
  if (!rpc) return;
  const people = await peopleIn(rpc);
  await Promise.all(people.map(async (p) => {
    const rank = await privateRank(env, roomName, p.identity);
    if (rank === 0) {
      await rpc('RemoveParticipant', { identity: p.identity });
      return;
    }
    const level = Object.keys(RANKS).find((k) => RANKS[k] === rank);
    if ((p.attributes?.wbRole || '') !== level) {
      await rpc('UpdateParticipant', { identity: p.identity, attributes: { wbRole: level } });
    }
  }));
}
