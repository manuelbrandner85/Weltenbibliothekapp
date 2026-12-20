// Private chat rooms (migrations v197, v214): only members who accepted an
// invitation read and write, plus the main admin. Only the owner invites;
// nobody is added without saying yes. The owner has full rights in the own
// room, names moderators for it and may delete it; the main admin stands
// above the owner. The database decides every one of these.
// The worker checks who asks (Supabase token) and calls the database
// functions with the service role; the tables are closed for direct writes.
import { resolveActor } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { privateLiveCount, privateRpc as rpc, syncPrivateLive } from '../lib/private_live.js';
import { cleanTargets } from './calls.js';
import { notBlocked } from '../lib/blocks.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const BUSY = 'Private Räume sind gerade nicht erreichbar. Bitte gleich noch einmal.';
const WORLDS = ['materie', 'energie', 'vorhang', 'ursprung'];

export const PRIVATE_PATHS = [
  '/api/private/rooms', '/api/private/create', '/api/private/invite',
  '/api/private/leave', '/api/private/remove', '/api/private/messages',
  '/api/private/send', '/api/private/delete',
  '/api/private/invitations', '/api/private/respond',
  '/api/private/delete-room', '/api/private/moderator',
];

/** Room name: trimmed, no control characters, 1 to 60 characters. */
export function cleanRoomName(raw) {
  const s = String(raw ?? '').replace(/[\u0000-\u001f\u007f]/g, ' ').replace(/\s+/g, ' ').trim();
  if (!s) return null;
  return [...s].slice(0, 60).join('');
}

/** Text of a message: at most 2000 characters, no control characters. */
export function cleanMessageText(raw) {
  return [...String(raw ?? '').replace(/[\u0000-\u0008\u000b-\u001f\u007f]/g, '')]
    .slice(0, 2000).join('').trim();
}

/**
 * Only files stored by this worker's upload route may be sent: pictures from
 * /api/media/file/media/<own user>/... and voice from .../voice/<own user>/...
 */
export function ownMediaUrl(raw, origin, userId, type) {
  if (typeof raw !== 'string' || raw.length > 400) return null;
  let u;
  try {
    u = new URL(raw);
  } catch (_) {
    return null;
  }
  if (u.origin !== origin || u.protocol !== 'https:' || u.search || u.hash) return null;
  const folder = type === 'voice' ? 'voice' : 'media';
  const prefix = `/api/media/file/${folder}/${userId}/`;
  if (!u.pathname.startsWith(prefix)) return null;
  // Pictures only (no video) and short voice: the extension is set by the
  // upload route from the real file content.
  const ext = type === 'voice' ? '(m4a|aac|mp3|ogg|wav|webm)' : '(jpg|png|gif|webp)';
  if (!new RegExp(`^[0-9a-f-]{36}\\.${ext}$`).test(u.pathname.slice(prefix.length))) return null;
  return u.toString();
}

function answer(result, status = 409) {
  if (result && typeof result === 'object' && !Array.isArray(result) && result.error) {
    return errorResponse(String(result.error), status);
  }
  return null;
}

export async function handlePrivateRoomRoutes(request, env, ctx, url, path, method) {
  if (!PRIVATE_PATHS.includes(path)) return NO_MATCH;
  const isGet = path === '/api/private/rooms' || path === '/api/private/messages'
    || path === '/api/private/invitations';
  if (method !== (isGet ? 'GET' : 'POST')) return errorResponse('Methode nicht erlaubt', 405);
  if (!env.SUPABASE_SERVICE_ROLE_KEY) return errorResponse(BUSY, 503);

  const actor = await resolveActor(request, env);
  // The profile behind the sign-in: a person may be bound to an older one.
  const me = actor ? (actor.profileId || actor.uid) : null;
  if (!me || !UUID_RE.test(me)) {
    return errorResponse('Bitte melde dich neu an, dann klappen private Räume.', 401);
  }
  if (!isGet && env.PRIVATE_CHAT_LIMITER) {
    const ok = await env.PRIVATE_CHAT_LIMITER.limit({ key: `pr:${me}` });
    if (!ok.success) return errorResponse('Zu viele Nachrichten in kurzer Zeit. Bitte kurz warten.', 429);
  }

  // A running livestream follows the change: removed people leave, new
  // moderators get their rights. Never blocks the answer.
  const follow = (roomId) => {
    const p = syncPrivateLive(env, roomId).catch((e) => console.error('private live sync', e?.message));
    if (ctx?.waitUntil) ctx.waitUntil(p);
    return p;
  };

  try {
    if (path === '/api/private/rooms') {
      if (me !== actor.uid) await rpc(env, 'private_room_adopt', { p_uid: actor.uid, p_profile: me });
      const isRoot = actor.profile?.role === 'root_admin';
      const [rooms, all] = await Promise.all([
        rpc(env, 'private_room_list', { p_me: me }),
        isRoot ? rpc(env, 'private_room_all', { p_me: me }) : [],
      ]);
      return jsonResponse({
        me,
        rooms: Array.isArray(rooms) ? rooms : [],
        ...(isRoot ? { all_rooms: Array.isArray(all) ? all : [] } : {}),
      });
    }
    if (path === '/api/private/invitations') {
      const list = await rpc(env, 'private_room_invitations', { p_me: me });
      return jsonResponse({ invitations: Array.isArray(list) ? list : [] });
    }
    if (path === '/api/private/messages') {
      const room = url.searchParams.get('room') || '';
      if (!UUID_RE.test(room)) return errorResponse('Kein Raum.', 400);
      const lim = Math.min(Math.max(parseInt(url.searchParams.get('limit') || '150', 10) || 150, 1), 300);
      const res = await rpc(env, 'private_room_messages_of', { p_me: me, p_room: room, p_limit: lim });
      return answer(res, 404) || jsonResponse({
        me,
        room: res.room,
        messages: Array.isArray(res.messages) ? res.messages : [],
        live: await privateLiveCount(env, room),
      });
    }

    const body = await request.json().catch(() => ({}));
    const room = String(body?.room_id || '');

    if (path === '/api/private/create') {
      const name = cleanRoomName(body?.name);
      if (!name) return errorResponse('Bitte gib dem Raum einen Namen.', 400);
      const world = WORLDS.includes(body?.world) ? body.world : 'materie';
      const res = await rpc(env, 'private_room_create', {
        p_me: me, p_name: name, p_world: world,
        p_members: await notBlocked(env, me, cleanTargets(body?.members, 19)),
      });
      return answer(res) || jsonResponse({ room: res.room });
    }

    if (!UUID_RE.test(room)) return errorResponse('Kein Raum.', 400);

    if (path === '/api/private/invite') {
      const members = cleanTargets(body?.members, 19);
      if (members.length === 0) return errorResponse('Wen möchtest du einladen?', 400);
      // Same answer as for anybody who cannot be reached: a block stays private.
      const res = await rpc(env, 'private_room_invite', { p_me: me, p_room: room, p_members: await notBlocked(env, me, members) });
      return answer(res) || jsonResponse({ room: res.room });
    }
    if (path === '/api/private/respond') {
      const res = await rpc(env, 'private_room_respond', { p_me: me, p_room: room, p_accept: body?.accept === true });
      return answer(res, 404) || jsonResponse({ room: res.room || null, ok: true });
    }
    if (path === '/api/private/leave') {
      await rpc(env, 'private_room_leave', { p_me: me, p_room: room });
      follow(room);
      return jsonResponse({ ok: true });
    }
    if (path === '/api/private/delete-room') {
      const res = await rpc(env, 'private_room_delete', { p_me: me, p_room: room });
      const no = answer(res, 403);
      if (no) return no;
      follow(room);
      return jsonResponse({ ok: true });
    }
    if (path === '/api/private/moderator') {
      const member = String(body?.member_id || '');
      if (!UUID_RE.test(member)) return errorResponse('Keine Person.', 400);
      const res = await rpc(env, 'private_room_set_moderator', {
        p_me: me, p_room: room, p_member: member, p_on: body?.on === true,
      });
      const no = answer(res);
      if (no) return no;
      follow(room);
      return jsonResponse({ room: res.room });
    }
    if (path === '/api/private/remove') {
      const member = String(body?.member_id || '');
      if (!UUID_RE.test(member)) return errorResponse('Keine Person.', 400);
      const res = await rpc(env, 'private_room_remove', { p_me: me, p_room: room, p_member: member });
      const no = answer(res, 403);
      if (no) return no;
      follow(room);
      return jsonResponse({ room: res.room });
    }
    if (path === '/api/private/delete') {
      const id = String(body?.message_id || '');
      if (!UUID_RE.test(id)) return errorResponse('Keine Nachricht.', 400);
      const res = await rpc(env, 'private_room_delete_message', { p_me: me, p_message: id });
      return answer(res, 403) || jsonResponse({ ok: true });
    }
    if (path === '/api/private/send') {
      const type = body?.type === 'image' || body?.type === 'voice' ? body.type : 'text';
      const text = cleanMessageText(body?.text);
      let media = null;
      if (type !== 'text') {
        // Uploads are stored under the sign-in id.
        media = ownMediaUrl(body?.media_url, url.origin, actor.uid, type);
        if (!media) return errorResponse('Diese Datei kann nicht gesendet werden.', 400);
      } else if (!text) {
        return errorResponse('Die Nachricht ist leer.', 400);
      }
      const reply = UUID_RE.test(String(body?.reply_to || '')) ? body.reply_to : null;
      const res = await rpc(env, 'private_room_send', {
        p_me: me, p_room: room, p_content: text, p_type: type, p_media_url: media, p_reply_to: reply,
      });
      return answer(res) || jsonResponse({ message: res.message });
    }
  } catch (e) {
    console.error('private rooms failed:', e.message);
    return errorResponse(BUSY, 503);
  }
  return NO_MATCH;
}
