// Friends and direct chats (migration v251). The database decides who may
// write, read, call or see somebody online; this route checks who asks,
// sends the notices and looks after the files.
// Direct chats belong to the people in them: there is no way in for a role.
import { allowed, resolveActor } from '../lib/actor.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { privateRpc as rpc } from '../lib/private_live.js';
import { sendDataToProfiles } from '../lib/push.js';
import { MEDIA_ROUTE } from '../../media.mjs';
import { WHISPER_MODEL } from './call_extras.js';
import { callTargets, cleanTargets } from './calls.js';
import { cleanRoomName, ownMediaUrl } from './private_rooms.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const BUSY = 'Das hat gerade nicht geklappt. Bitte gleich noch einmal.';
const AI_BUSY = 'Die kostenlose KI ist gerade ausgelastet. Bitte versuch es später noch einmal.';

/** Voice messages one person may turn into text per day. */
export const TRANSCRIPTS_PER_DAY = 20;
/** Biggest sound file that is turned into text. */
const AUDIO_MAX = 4 * 1024 * 1024;

const GET_PATHS = ['/api/friends', '/api/friends/find', '/api/friends/person',
  '/api/dm/chats', '/api/dm/messages', '/api/dm/badge'];
const POST_PATHS = ['/api/friends/ask', '/api/friends/answer', '/api/friends/remove', '/api/friends/settings',
  '/api/dm/open', '/api/dm/send', '/api/dm/edit', '/api/dm/delete', '/api/dm/react', '/api/dm/read',
  '/api/dm/chat', '/api/dm/clear', '/api/dm/group', '/api/dm/group-change', '/api/dm/group-leave',
  '/api/dm/report', '/api/dm/transcribe'];
export const FRIEND_PATHS = [...GET_PATHS, ...POST_PATHS];

/** Text of a message: at most 4000 characters, no control characters. */
export function cleanDmText(raw) {
  return [...String(raw ?? '').replace(/[\u0000-\u0008\u000b-\u001f\u007f]/g, '')].slice(0, 4000).join('').trim();
}

/** A GIF of the GIF search, nothing else from other servers. */
export function gifUrl(raw) {
  if (typeof raw !== 'string' || raw.length > 600) return null;
  try {
    const u = new URL(raw);
    return u.protocol === 'https:' && !u.username && /(^|\.)klipy\.com$/.test(u.hostname) ? u.toString() : null;
  } catch (_) {
    return null;
  }
}

/** One emoji: short, no letters, digits only as part of a keycap. */
export function cleanEmoji(raw) {
  const s = String(raw ?? '').trim();
  return s && [...s].length <= 10 && /\p{Extended_Pictographic}|\u20e3|\p{Regional_Indicator}/u.test(s)
    && !/[\p{L}\s<>&"']/u.test(s) ? s : null;
}

/** What the notice of a message says. */
export function previewOf(message) {
  const text = String(message?.message || '').replace(/\s+/g, ' ').trim();
  switch (message?.message_type) {
    case 'voice': return `Sprachnachricht (${Math.max(1, Number(message.seconds) || 1)} Sekunden)`;
    case 'image': return text ? `Bild: ${text.slice(0, 140)}` : 'Hat dir ein Bild geschickt';
    case 'gif': return 'Hat dir ein GIF geschickt';
    default: return text.length > 160 ? `${text.slice(0, 159)}…` : text;
  }
}

/** Storage key of a file this worker delivers, null for everything else. */
export function mediaKey(raw, origin) {
  try {
    const u = new URL(raw);
    if (u.origin !== origin || !u.pathname.startsWith(MEDIA_ROUTE)) return null;
    const key = u.pathname.slice(MEDIA_ROUTE.length);
    return /^(media|voice)\/[\w-]+\/[0-9a-f-]{36}\.\w+$/.test(key) ? key : null;
  } catch (_) {
    return null;
  }
}

async function dropFiles(env, urls, origin) {
  const keys = (Array.isArray(urls) ? urls : [urls]).map((u) => mediaKey(u, origin)).filter(Boolean);
  if (keys.length && env.R2_BUCKET) await env.R2_BUCKET.delete(keys).catch((e) => console.error('dm files', e?.message));
}

/** Removes vanished messages and their files; called by the cron. */
export async function tidyDirectChats(env) {
  const files = await rpc(env, 'dm_tidy', {});
  if (!Array.isArray(files) || !files.length) return 0;
  const origins = new Set(files.map((f) => { try { return new URL(f).origin; } catch (_) { return ''; } }));
  // Every file here was checked against this worker's address when it was sent.
  for (const o of origins) if (o) await dropFiles(env, files, o);
  return files.length;
}

/** Leaves out people with "Nicht stören" or without notices of [type]. */
async function wantsNotice(env, ids, type) {
  const ok = await Promise.all(ids.map(async (id) => {
    try {
      const c = await rpc(env, 'push_choice', { p_person: id });
      return !(Array.isArray(c?.disabled_types) && c.disabled_types.includes(type))
        && !(c?.dnd_until && Date.parse(c.dnd_until) > Date.now());
    } catch (_) {
      return true;
    }
  }));
  return ids.filter((_, i) => ok[i]);
}

async function notify(env, ids, data, ttl = 24 * 60 * 60) {
  const to = await wantsNotice(env, ids.filter((id) => UUID_RE.test(id)), data.type);
  if (!to.length) return;
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  await sendDataToProfiles(env, { apikey: key, Authorization: `Bearer ${key}` }, to, data, ttl);
}

/** The page behind the QR code: opens the app at this person. */
export function friendPage(id) {
  const link = `weltenbibliothek://live?freund=${id}`;
  return `<!DOCTYPE html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="robots" content="noindex"><title>Weltenbibliothek – Freund werden</title>
<style>body{margin:0;background:#0d0b08;color:#f4efe4;font-family:system-ui,sans-serif;display:flex;flex-direction:column;
align-items:center;justify-content:center;min-height:100vh;text-align:center;padding:24px;box-sizing:border-box}
h1{font-size:1.5rem;margin:0 0 .5rem}p{color:#cfc7b6;line-height:1.5;max-width:26rem}
a{display:inline-block;margin-top:1.25rem;padding:16px 28px;border-radius:12px;background:#ebbe3a;color:#16130f;
font-size:1.05rem;font-weight:700;text-decoration:none}</style>
<script>setTimeout(function(){location.href=${JSON.stringify(link)};},400);</script></head>
<body><h1>Freund werden</h1><p>Tippe auf den Knopf. Die Weltenbibliothek öffnet sich und zeigt dir die Person.</p>
<a href="${link}">In der Weltenbibliothek öffnen</a></body></html>`;
}

function refused(res, status = 409) {
  return res && typeof res === 'object' && res.error ? errorResponse(String(res.error), status) : null;
}

export async function handleFriendRoutes(request, env, ctx, url, path, method) {
  const page = /^\/freund\/([0-9a-f-]{36})$/i.exec(path);
  if (page && method === 'GET' && UUID_RE.test(page[1])) {
    return new Response(friendPage(page[1].toLowerCase()), {
      headers: { 'Content-Type': 'text/html;charset=utf-8', 'Cache-Control': 'no-store' },
    });
  }
  if (!FRIEND_PATHS.includes(path)) return NO_MATCH;
  const isGet = GET_PATHS.includes(path);
  if (method !== (isGet ? 'GET' : 'POST')) return errorResponse('Methode nicht erlaubt', 405);
  if (!env.SUPABASE_SERVICE_ROLE_KEY) return errorResponse(BUSY, 503);

  const actor = await resolveActor(request, env);
  // Friends and chats belong to a profile, not to a bare sign-in.
  const me = actor?.profileId;
  if (!me || !UUID_RE.test(me)) {
    return errorResponse(actor ? 'Lege zuerst dein Profil mit einem Namen an.' : 'Bitte melde dich neu an, dann klappt es wieder.', 401);
  }
  const later = (p) => {
    const done = Promise.resolve(p).catch((e) => console.error('friends later', e?.message));
    if (ctx?.waitUntil) ctx.waitUntil(done);
    return ctx?.waitUntil ? undefined : done;
  };
  const myName = async () => String((await rpc(env, 'friend_person', { p_me: me, p_other: me }))?.name || 'Mitglied').slice(0, 60);

  try {
    if (isGet) {
      const q = url.searchParams;
      if (path !== '/api/dm/badge' && !(await allowed(env.DM_READ_LIMITER, `dmget:${me}`))) {
        return errorResponse('Zu viele Abrufe in kurzer Zeit. Bitte kurz warten.', 429);
      }
      if (path === '/api/friends') return jsonResponse({ me, ...(await rpc(env, 'friend_list', { p_me: me })) });
      if (path === '/api/dm/chats') return jsonResponse({ me, ...(await rpc(env, 'dm_list', { p_me: me })) });
      if (path === '/api/dm/badge') return jsonResponse(await rpc(env, 'dm_badge', { p_me: me }));
      if (path === '/api/friends/find') {
        if (!(await allowed(env.IDENTITY_LOOKUP_LIMITER, `find:${me}`))) {
          return errorResponse('Zu viele Suchen in kurzer Zeit. Bitte kurz warten.', 429);
        }
        const text = String(q.get('q') || '').trim().slice(0, 60);
        const people = text.length < 2 ? [] : await rpc(env, 'friend_find', { p_me: me, p_q: text });
        return jsonResponse({ people: Array.isArray(people) ? people : [] });
      }
      if (path === '/api/friends/person') {
        if (!UUID_RE.test(q.get('id') || '')) return errorResponse('Keine Person.', 400);
        const [id] = await callTargets(env, [q.get('id')], '');
        const person = await rpc(env, 'friend_person', { p_me: me, p_other: id });
        return person ? jsonResponse({ person, self: id === me }) : errorResponse('Diese Person gibt es nicht mehr.', 404);
      }
      // /api/dm/messages
      const chat = q.get('chat') || '';
      if (!UUID_RE.test(chat)) return errorResponse('Kein Chat.', 400);
      const before = Date.parse(q.get('before') || '') ? q.get('before') : null;
      const res = await rpc(env, 'dm_messages_of', {
        p_me: me, p_chat: chat, p_before: before,
        p_limit: Math.min(Math.max(parseInt(q.get('limit') || '60', 10) || 60, 1), 200),
      });
      return refused(res, 404) || jsonResponse({ me, ...res });
    }

    if (path !== '/api/dm/read' && !(await allowed(env.PRIVATE_CHAT_LIMITER, `dm:${me}`))) {
      return errorResponse('Zu viele Nachrichten in kurzer Zeit. Bitte kurz warten.', 429);
    }
    const body = await request.json().catch(() => ({}));
    const id = String(body?.id || '');
    const chat = String(body?.chat || '');

    if (path === '/api/friends/settings') {
      return jsonResponse({ settings: await rpc(env, 'reach_settings_set', { p_me: me, p_set: body?.set || {} }) });
    }
    if (path === '/api/friends/ask' || path === '/api/friends/answer' || path === '/api/friends/remove') {
      if (!UUID_RE.test(id)) return errorResponse('Keine Person.', 400);
      const [name, args] = path.endsWith('/ask') ? ['friend_ask', {}]
        : path.endsWith('/answer') ? ['friend_answer', { p_yes: body?.yes === true }] : ['friend_remove', {}];
      const res = await rpc(env, name, { p_me: me, p_other: id, ...args });
      const no = refused(res);
      if (no) return no;
      if (res.tell) {
        // The phone of somebody who blocked me stays silent.
        later((async () => {
          const to = await rpc(env, 'not_blocked_by', { p_me: me, p_targets: [res.to] });
          const who = await myName();
          await notify(env, Array.isArray(to) ? to : [], {
            type: res.tell, person_id: me,
            title: res.tell === 'friend_yes' ? `${who} ist jetzt dein Freund` : `${who} möchte dein Freund sein`,
            body: res.tell === 'friend_yes' ? 'Ihr könnt euch schreiben und anrufen.' : 'Tippe, um zu antworten.',
          });
        })());
      }
      return jsonResponse({ person: res.person });
    }

    if (path === '/api/dm/open') {
      if (!UUID_RE.test(id)) return errorResponse('Keine Person.', 400);
      const res = await rpc(env, 'dm_open', { p_me: me, p_other: id });
      return refused(res) || jsonResponse({ me, chat: res.chat });
    }

    if (path === '/api/dm/group') {
      const name = cleanRoomName(body?.name);
      if (!name) return errorResponse('Bitte gib der Gruppe einen Namen.', 400);
      const res = await rpc(env, 'dm_group_create', { p_me: me, p_name: name, p_members: cleanTargets(body?.members, 7) });
      const no = refused(res);
      if (no) return no;
      later((async () => notify(env, res.push || [], {
        type: 'dm_message', chat_id: res.chat.id, title: name, body: `${await myName()} hat dich in die Gruppe aufgenommen.`,
      }))());
      return jsonResponse({ me, chat: res.chat });
    }

    // Everything about one message.
    if (['/api/dm/edit', '/api/dm/delete', '/api/dm/react', '/api/dm/report', '/api/dm/transcribe'].includes(path)) {
      if (!UUID_RE.test(id)) return errorResponse('Keine Nachricht.', 400);
      if (path === '/api/dm/edit') {
        const text = cleanDmText(body?.text);
        if (!text) return errorResponse('Die Nachricht ist leer.', 400);
        const res = await rpc(env, 'dm_edit', { p_me: me, p_id: id, p_content: text });
        return refused(res, 403) || jsonResponse({ message: res.message });
      }
      if (path === '/api/dm/delete') {
        const res = await rpc(env, 'dm_delete', { p_me: me, p_id: id });
        const no = refused(res, 403);
        if (no) return no;
        if (res.file) later(dropFiles(env, res.file, url.origin));
        return jsonResponse({ ok: true });
      }
      if (path === '/api/dm/react') {
        const emoji = cleanEmoji(body?.emoji);
        if (!emoji) return errorResponse('Dieses Zeichen geht nicht.', 400);
        const res = await rpc(env, 'dm_react', { p_me: me, p_id: id, p_emoji: emoji });
        return refused(res, 404) || jsonResponse({ message: res.message });
      }
      if (path === '/api/dm/report') {
        const code = /^[a-z_]{2,30}$/.test(String(body?.code || '')) ? body.code : 'other';
        const res = await rpc(env, 'dm_report', { p_me: me, p_id: id, p_code: code, p_note: cleanDmText(body?.note).slice(0, 500) });
        return refused(res, 404) || jsonResponse({ ok: true, already: res.already === true });
      }
      return await transcribe(env, me, id, url.origin);
    }

    if (!UUID_RE.test(chat)) return errorResponse('Kein Chat.', 400);

    if (path === '/api/dm/send') {
      const type = ['image', 'gif', 'voice'].includes(body?.type) ? body.type : 'text';
      const text = cleanDmText(body?.text);
      let media = null;
      if (type === 'gif') media = gifUrl(body?.media_url);
      // Uploads are stored under the sign-in id.
      else if (type !== 'text') media = ownMediaUrl(body?.media_url, url.origin, actor.uid, type);
      if (type !== 'text' && !media) return errorResponse('Diese Datei kann nicht gesendet werden.', 400);
      if (type === 'text' && !text) return errorResponse('Die Nachricht ist leer.', 400);
      const res = await rpc(env, 'dm_send', {
        p_me: me, p_chat: chat, p_kind: type, p_content: text, p_media: media,
        p_seconds: Number.isInteger(body?.seconds) ? body.seconds : null,
        p_wave: /^[0-9a-f]{1,64}$/.test(String(body?.wave || '')) ? body.wave : null,
        p_reply: UUID_RE.test(String(body?.reply_to || '')) ? body.reply_to : null,
      });
      const no = refused(res);
      if (no) return no;
      const who = String(res.message.username || 'Mitglied').slice(0, 60);
      if (res.push?.length) {
        later(notify(env, res.push, {
          type: 'dm_message', chat_id: chat, message_id: res.message.id, person_id: me,
          title: res.group ? `${who} in ${res.group}` : who, body: previewOf(res.message),
        }));
      }
      return jsonResponse({ message: res.message });
    }
    if (path === '/api/dm/read') return jsonResponse(await rpc(env, 'dm_read', { p_me: me, p_chat: chat }));
    if (path === '/api/dm/chat') {
      const res = await rpc(env, 'dm_chat_set', { p_me: me, p_chat: chat, p_set: body?.set || {} });
      return refused(res, 404) || jsonResponse({ chat: res.chat });
    }
    if (path === '/api/dm/clear') return jsonResponse(await rpc(env, 'dm_clear', { p_me: me, p_chat: chat }));
    if (path === '/api/dm/group-change') {
      const remove = String(body?.remove || '');
      const res = await rpc(env, 'dm_group_change', {
        p_me: me, p_chat: chat, p_name: body?.name ? cleanRoomName(body.name) : null,
        p_add: cleanTargets(body?.add, 7), p_remove: UUID_RE.test(remove) ? remove : null,
      });
      const no = refused(res, 403);
      if (no) return no;
      if (res.push?.length) {
        later((async () => notify(env, res.push, {
          type: 'dm_message', chat_id: chat, title: String(res.chat?.name || 'Gruppe'),
          body: `${await myName()} hat dich in die Gruppe aufgenommen.`,
        }))());
      }
      return jsonResponse({ chat: res.chat });
    }
    if (path === '/api/dm/group-leave') {
      const res = await rpc(env, 'dm_group_leave', { p_me: me, p_chat: chat });
      const no = refused(res, 404);
      if (no) return no;
      if (res.files?.length) later(dropFiles(env, res.files, url.origin));
      return jsonResponse({ ok: true });
    }
  } catch (e) {
    console.error('friends failed:', path, e?.message);
    return errorResponse(BUSY, 503);
  }
  return NO_MATCH;
}

async function transcribe(env, me, id, origin) {
  const take = await rpc(env, 'dm_transcript_take', { p_me: me, p_id: id, p_limit: TRANSCRIPTS_PER_DAY });
  const no = refused(take, 429);
  if (no) return no;
  const noWords = () => errorResponse('In dieser Sprachnachricht wurden keine Worte erkannt.', 422);
  if (take.transcript === '') return noWords();
  if (take.transcript != null) return jsonResponse({ text: take.transcript });
  // A fault does not cost one of the uses of the day.
  const giveBack = () => rpc(env, 'dm_transcript_save', { p_me: me, p_id: id, p_text: null }).catch(() => null);
  try {
    const key = mediaKey(take.url, origin);
    const file = key && env.R2_BUCKET ? await env.R2_BUCKET.get(key) : null;
    if (!file || file.size > AUDIO_MAX) {
      await giveBack();
      return errorResponse(file ? 'Diese Sprachnachricht ist zu lang für die Umwandlung.' : 'Die Sprachnachricht ist nicht mehr da.', file ? 413 : 404);
    }
    const audio = Buffer.from(await file.arrayBuffer()).toString('base64');
    const res = await env.AI.run(WHISPER_MODEL, { audio, vad_filter: true });
    const text = String(res?.text || '').replace(/\s+/g, ' ').trim();
    // Kept also without words: the same file is never worked on twice.
    await rpc(env, 'dm_transcript_save', { p_me: me, p_id: id, p_text: text });
    if (!text) return noWords();
    return jsonResponse({ text });
  } catch (e) {
    console.error('dm transcript', e?.message);
    await giveBack();
    return errorResponse(AI_BUSY, 503);
  }
}
