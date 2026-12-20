// Running livestreams for the admin area: list and end them.
import { isCallRoom } from '../routes/calls.js';
import { profileForUid } from './actor.js';
import { outOfReach } from './admin-helpers.js';
import { SUPABASE_URL } from './http.js';
import { accountIdOf, isGuestIdentity, pickLeader, roomAdminJwt } from './live_lead.js';
import { stageOf } from './live_stage.js';
import { isPrivateLive, privateRoomIdOf } from './private_live.js';

const WORLDS = ['materie', 'energie', 'vorhang', 'ursprung'];

/** May this team member see and end the room? Private ones: main admin only. */
export function mayManageLive(caller, roomName) {
  if (!roomName || isCallRoom(roomName)) return false;
  if (isPrivateLive(roomName)) return caller?.isRootAdmin === true;
  return ['root_admin', 'admin', 'moderator'].includes(caller?.role);
}

export function worldOfRoom(roomName) {
  return WORLDS.find((w) => new RegExp(`(^|[-_])${w}([-_]|$)`).test(String(roomName))) || null;
}

function server(env) {
  const url = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
  if (!url || !env.LIVEKIT_API_KEY || !env.LIVEKIT_API_SECRET) return null;
  return async (name, payload, grants) => {
    const jwt = await roomAdminJwt(env.LIVEKIT_API_KEY, env.LIVEKIT_API_SECRET,
      payload.room || '', 'admin-live', undefined, grants);
    return fetch(`${url}/twirp/livekit.RoomService/${name}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${jwt}` },
      body: JSON.stringify(payload),
      signal: AbortSignal.timeout(8000),
    });
  };
}

async function people(rpc, room) {
  const r = await rpc('ListParticipants', { room });
  if (!r.ok) return [];
  const list = (await r.json().catch(() => ({}))).participants;
  return (Array.isArray(list) ? list : [])
    .filter((p) => p?.identity && !p.permission?.hidden && !p.permission?.recorder);
}

/** { lives } or { error, status }. Calls between people never show up. */
export async function listLives(env, svcHeaders, caller) {
  const rpc = server(env);
  if (!rpc) return { error: 'Der Live-Server ist nicht eingerichtet.', status: 503 };
  const r = await rpc('ListRooms', {}, { roomList: true });
  if (!r.ok) return { error: 'Der Live-Server antwortet gerade nicht. Bitte gleich noch einmal.', status: 502 };
  const rooms = ((await r.json().catch(() => ({}))).rooms || []).filter((x) => mayManageLive(caller, x?.name));

  const names = {};
  const ids = rooms.map((x) => privateRoomIdOf(x.name)).filter(Boolean);
  if (ids.length) {
    const q = await fetch(`${SUPABASE_URL}/rest/v1/private_rooms?id=in.(${ids.join(',')})&select=id,name,world`,
      { headers: svcHeaders });
    for (const row of q.ok ? await q.json().catch(() => []) : []) names[row.id] = row;
  }
  const lives = await Promise.all(rooms.map(async (x) => {
    const here = await people(rpc, x.name);
    if (here.length === 0) return null;
    const leader = here.find((p) => p.identity === pickLeader(here));
    const room = names[privateRoomIdOf(x.name)];
    const started = Number(x.creation_time ?? x.creationTime ?? 0);
    return {
      room: x.name,
      private: isPrivateLive(x.name),
      world: room?.world || worldOfRoom(x.name),
      title: room?.name || stageOf(x.metadata)?.topic || '',
      host: leader?.name || '',
      people: here.map((p) => ({
        name: p.name || 'Ohne Namen',
        id: isGuestIdentity(p.identity) ? null : accountIdOf(p.identity),
      })),
      started_at: started > 0 ? new Date(started * 1000).toISOString() : null,
    };
  }));
  return { lives: lives.filter(Boolean).sort((a, b) => b.people.length - a.people.length) };
}

/** Ends a livestream for everybody in it. */
export async function endLive(env, caller, roomName) {
  if (!mayManageLive(caller, roomName)) return { error: 'Diesen Livestream darfst du nicht beenden.', status: 403 };
  const rpc = server(env);
  if (!rpc) return { error: 'Der Live-Server ist nicht eingerichtet.', status: 503 };
  const here = await people(rpc, roomName);
  if (here.length === 0) return { error: 'Dieser Livestream läuft nicht mehr.', status: 404 };
  const leader = await profileForUid(env, accountIdOf(pickLeader(here)));
  if (outOfReach(caller, leader?.role, leader?.id)) {
    return { error: 'Diesen Livestream leitet jemand mit gleichem oder höherem Rang.', status: 403 };
  }
  const r = await rpc('DeleteRoom', { room: roomName }, { roomCreate: true });
  if (!r.ok) return { error: 'Der Livestream ließ sich nicht beenden. Bitte nochmal versuchen.', status: 502 };
  return { ok: true, count: here.length, ids: here.map((p) => p.identity).filter((i) => !isGuestIdentity(i)).map(accountIdOf) };
}
