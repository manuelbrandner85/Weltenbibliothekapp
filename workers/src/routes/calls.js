// Private calls: ring a person (also when the app is closed), answer,
// add people during the call, call log. The database functions of
// migration v191 keep the state; this route checks who is calling and
// sends the pushes that make the phones ring.
import { verifyAnonJwt } from '../lib/auth.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { sendDataToProfiles } from '../lib/push.js';
import { roomAdminJwt } from '../lib/live_lead.js';
import { profileForUid } from '../lib/actor.js';
import { notBlocked } from '../lib/blocks.js';

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const RING_SECONDS = 45;
const BUSY = 'Anrufe sind gerade nicht möglich. Bitte gleich noch einmal.';

export const CALL_PATHS = [
  '/api/call/start', '/api/call/invite', '/api/call/answer', '/api/call/leave',
  '/api/call/state', '/api/call/history', '/api/call/forget', '/api/call/forget-all',
  '/api/call/reach',
];

/// The live room of every world (lib/services/live_room.dart).
export const LIVE_ROOMS = ['materie', 'energie', 'ursprung', 'vorhang'].map((w) => `wb-${w}-live`);

/// True when [target] is a visible participant of a live room under their
/// own signed-in identity. Anonymous ('anon-...') and guest identities
/// never count: they are not the account that would be called.
export function inLive(participants, target) {
  return (Array.isArray(participants) ? participants : []).some((p) =>
    p && typeof p.identity === 'string' && !p.permission?.hidden && !p.permission?.recorder
      && p.identity === target);
}

/// What the caller is told before ringing: only a state, never details.
/// [db] is the answer of call_reach_state: 'no' (the caller could not
/// ring this person now) gives the neutral 'free' and nothing else.
/// "Nicht stören" wins over the live room: it is what the person chose.
export function reachState({ db, live }) {
  if (db !== 'dnd' && db !== 'ok') return 'free';
  if (db === 'dnd') return 'dnd';
  if (live === true) return 'live';
  return 'free';
}

/// Whether [target] is in one of the world live rooms right now. Unknown
/// (no LiveKit settings, server down) counts as not live.
async function targetInLive(env, target) {
  const apiKey = env.LIVEKIT_API_KEY;
  const apiSecret = env.LIVEKIT_API_SECRET;
  const base = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
  if (!apiKey || !apiSecret || !base) return false;
  const one = async (room) => {
    try {
      const jwt = await roomAdminJwt(apiKey, apiSecret, room, 'reach-check');
      const r = await fetch(`${base}/twirp/livekit.RoomService/ListParticipants`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${jwt}` },
        body: JSON.stringify({ room }),
        signal: AbortSignal.timeout(2500),
      });
      if (!r.ok) return false;
      return inLive((await r.json().catch(() => ({}))).participants, target);
    } catch (_) {
      return false;
    }
  };
  return (await Promise.all(LIVE_ROOMS.map(one))).some(Boolean);
}

/// Up to [max] distinct profile ids from a request body.
export function cleanTargets(list, max = 7) {
  const out = [];
  for (const v of Array.isArray(list) ? list : []) {
    const id = String(v || '').trim();
    if (UUID_RE.test(id) && !out.includes(id)) out.push(id);
    if (out.length >= max) break;
  }
  return out;
}

/// What a ringing phone needs: who calls, which call, voice or video.
export function ringData(call, callerId) {
  const members = Array.isArray(call?.members) ? call.members : [];
  const caller = members.find((m) => m.id === callerId) || {};
  const active = members.filter((m) => ['calling', 'ringing', 'accepted'].includes(m.state));
  return {
    type: 'call_incoming',
    call_id: call.id,
    room_name: call.room_name,
    caller_id: callerId,
    caller_name: String(caller.name || 'Mitglied').slice(0, 60),
    caller_avatar: caller.avatar || '',
    video: call.video ? '1' : '0',
    group: active.length > 2 ? '1' : '0',
    ring_seconds: String(RING_SECONDS),
    sent_at: String(Date.now()),
    // Shown by app versions that cannot ring yet.
    title: `Anruf von ${String(caller.name || 'Mitglied').slice(0, 60)}`,
    body: 'Aktualisiere die Weltenbibliothek, um Anrufe annehmen zu können.',
  };
}

async function rpc(env, name, args) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  if (!key) throw new Error('no key');
  const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/${name}`, {
    method: 'POST',
    headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(args),
    signal: AbortSignal.timeout(10000),
  });
  if (!r.ok) throw new Error(`supabase ${r.status}`);
  return r.json();
}

/// Closes old calls whose apps are gone, so nobody looks busy for ever.
/// Tidying must never stop a call or the list.
async function tidyPeople(env, ids) {
  await rpc(env, 'call_tidy_people', { p_ids: ids }).catch(() => 0);
}

function pushAuthOf(env) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  return { apikey: key, Authorization: `Bearer ${key}` };
}

/// Profiles whose phones must ring now.
function ringingIds(call, onlyThese) {
  const members = Array.isArray(call?.members) ? call.members : [];
  return members
    .filter((m) => m.state === 'ringing' && (!onlyThese || onlyThese.includes(m.id)))
    .map((m) => m.id);
}

/// Room names of private calls; the token route lets only members in.
export function isCallRoom(roomName) {
  return /^call_[0-9a-f]{32}$/.test(String(roomName || ''));
}

/// Who is calling: members of a call are profiles, the app signs in with an
/// id of its own when the profile is bound to it. [out] turns the profile id
/// in an answer back into the id the app knows itself by.
export async function callPerson(env, uid) {
  const me = String((await profileForUid(env, uid))?.id || uid);
  const out = (data) => (me === uid ? data : JSON.parse(JSON.stringify(data).replaceAll(me, uid)));
  return { me, out };
}

/// The people behind [ids]. Lists and chats may name the sign-in of somebody
/// whose profile is bound to it; that person answers as the profile, so the
/// call has to go there too.
export async function callTargets(env, ids, me) {
  const people = await Promise.all(ids.map(async (id) => String((await profileForUid(env, id))?.id || id)));
  return [...new Set(people)].filter((id) => id !== me);
}

export async function mayJoinCall(env, identity, roomName) {
  if (!UUID_RE.test(String(identity || ''))) return false;
  try {
    return (await rpc(env, 'call_may_join', { p_me: identity, p_room: roomName })) === true;
  } catch (_) {
    return false;
  }
}

export async function handleCallRoutes(request, env, ctx, url, path, method) {
  if (!CALL_PATHS.includes(path)) return NO_MATCH;
  const isGet = path === '/api/call/state' || path === '/api/call/history'
    || path === '/api/call/reach';
  if (method !== (isGet ? 'GET' : 'POST')) return errorResponse('Methode nicht erlaubt', 405);
  if (!env.SUPABASE_SERVICE_ROLE_KEY) return errorResponse(BUSY, 503);

  const user = await verifyAnonJwt(request, env);
  if (!UUID_RE.test(String(user?.sub || ''))) return errorResponse('Bitte melde dich neu an, dann klappt der Anruf.', 401);
  const { me, out } = await callPerson(env, user.sub);

  try {
    if (path === '/api/call/history') {
      const lim = Math.min(Math.max(parseInt(url.searchParams.get('limit') || '60', 10) || 60, 1), 200);
      await tidyPeople(env, [me]);
      const calls = await rpc(env, 'call_history', { p_me: me, p_limit: lim });
      return jsonResponse({ calls: Array.isArray(calls) ? out(calls) : [] });
    }
    if (path === '/api/call/reach') {
      // Before ringing: "Nicht stören" or in a live room. Only the state
      // goes back, and only to a real account that could ring the person
      // right now; everybody else gets the neutral 'free'.
      if (user?.is_anonymous === true) {
        return errorResponse('Bitte melde dich mit deinem Konto an.', 403);
      }
      const free = () => jsonResponse({ state: 'free' });
      const asked = url.searchParams.get('id') || '';
      if (!UUID_RE.test(asked)) return free();
      const [target] = await callTargets(env, [asked], me);
      if (!target) return free();
      // Per caller, per caller and person, per person: nobody can watch
      // someone, alone or with many accounts.
      if (!env.LIVE_GUEST_LIMITER) return free();
      for (const key of [`reach:${me}`, `reach:${me}:${target}`, `reachto:${target}`]) {
        const ok = await env.LIVE_GUEST_LIMITER.limit({ key });
        if (!ok.success) return free();
      }
      const db = await rpc(env, 'call_reach_state', { p_me: me, p_target: target }).catch(() => 'no');
      if (db !== 'dnd' && db !== 'ok') return free();
      // In a live room people are known by their sign-in.
      // Whoever hides being online, or has blocked the caller, is not shown there.
      const shown = db === 'ok'
        && await rpc(env, 'person_shown', { p_me: me, p_other: target }).catch(() => false) === true;
      const live = shown ? await targetInLive(env, asked) : false;
      return jsonResponse({ state: reachState({ db, live }) });
    }
    if (path === '/api/call/state') {
      const id = url.searchParams.get('id') || '';
      if (!UUID_RE.test(id)) return errorResponse('Kein Anruf.', 400);
      const call = await rpc(env, 'call_state', { p_me: me, p_call: id });
      if (!call) return errorResponse('Kein Anruf.', 404);
      return jsonResponse({ call: out(call) });
    }

    // Needs no call id: empties my whole log.
    if (path === '/api/call/forget-all') {
      const n = await rpc(env, 'call_forget_all', { p_me: me });
      return jsonResponse({ removed: Number.isInteger(n) ? n : 0 });
    }

    const body = await request.json().catch(() => ({}));
    const callId = String(body?.call_id || '');

    if (path === '/api/call/start' || path === '/api/call/invite') {
      const asked = cleanTargets(body?.to);
      if (asked.length === 0) return errorResponse('Wen möchtest du anrufen?', 400);
      let targets = await callTargets(env, asked, me);
      if (targets.length === 0) return errorResponse('Das bist du selbst.', 400);
      // "Wer darf mich erreichen": the others of a group are still called.
      const takes = await rpc(env, 'reach_allowed', { p_me: me, p_targets: targets, p_kind: 'call' });
      // No clear answer: nobody rings against their own setting.
      if (!Array.isArray(takes)) return errorResponse('Gerade keine Verbindung. Versuch es gleich noch einmal.', 503);
      targets = targets.filter((t) => takes.includes(t));
      if (targets.length === 0) {
        return errorResponse(asked.length > 1 ? 'Diese Personen nehmen gerade keine Anrufe von dir an.'
          : 'Diese Person nimmt keine Anrufe von dir an.', 403);
      }
      if (env.LIVE_GUEST_LIMITER) {
        // Per caller, per network and per caller+person, so nobody can ring
        // someone over and over. How often a person rings in total is
        // limited below, counted only for rings that really go out.
        const ip = request.headers.get('CF-Connecting-IP') || '';
        const keys = [`call:${me}`, ...(ip ? [`callip:${ip}`] : []),
          ...targets.map((t) => `callto:${me}:${t}`)];
        for (const key of keys) {
          const ok = await env.LIVE_GUEST_LIMITER.limit({ key });
          if (!ok.success) return errorResponse('Zu viele Anrufe in kurzer Zeit. Bitte warte eine Minute.', 429);
        }
      }
      let call;
      if (path === '/api/call/start') {
        await tidyPeople(env, [me, ...targets]);
        call = await rpc(env, 'call_start', { p_me: me, p_targets: targets, p_video: body?.video === true });
      } else {
        if (!UUID_RE.test(callId)) return errorResponse('Kein Anruf.', 400);
        call = await rpc(env, 'call_invite', { p_me: me, p_call: callId, p_targets: targets });
      }
      if (!call || call.error) return errorResponse(call?.error || BUSY, 409);
      const added = Array.isArray(call.added) ? call.added : null;
      const all = ringingIds(call, added);
      // The phone of somebody who blocked the caller stays silent. The
      // caller sees a call nobody answers, never a hint at the block.
      let ring = await notBlocked(env, me, all);
      const silent = all.length - ring.length;
      if (env.CALL_RING_LIMITER && ring.length) {
        // Whoever rings: a phone rings at most ten times a minute.
        // Over that, the call stays open and the person sees it as missed.
        const allowed = [];
        for (const id of ring) {
          const ok = await env.CALL_RING_LIMITER.limit({ key: `ring:${id}` });
          if (ok.success) allowed.push(id);
        }
        const skipped = ring.filter((id) => !allowed.includes(id));
        ring = allowed;
        if (skipped.length) {
          await rpc(env, 'call_mark_missed', { p_call: call.id, p_ids: skipped });
        }
      }
      const data = ringData(call, me);
      // The caller of an added person is whoever added them.
      const reached = ring.length
        ? await sendDataToProfiles(env, pushAuthOf(env), ring, data, RING_SECONDS)
        : 0;
      return jsonResponse({ call: out(call), rang: ring.length + silent, reached: reached + silent });
    }

    if (!UUID_RE.test(callId)) return errorResponse('Kein Anruf.', 400);

    if (path === '/api/call/answer') {
      const action = String(body?.action || '');
      const call = await rpc(env, 'call_answer', { p_me: me, p_call: callId, p_action: action });
      if (!call || call.error) return errorResponse(call?.error || BUSY, 409);
      // My other phones stop ringing.
      ctx?.waitUntil?.(sendDataToProfiles(env, pushAuthOf(env), [me],
        { type: 'call_cancel', call_id: callId, reason: 'answered',
          title: 'Anruf angenommen', body: 'Der Anruf läuft auf einem anderen Gerät.' }, 30));
      return jsonResponse({ call: out(call) });
    }

    if (path === '/api/call/leave') {
      const call = await rpc(env, 'call_leave', { p_me: me, p_call: callId });
      if (!call || call.error) return errorResponse(call?.error || 'Kein Anruf.', 404);
      // Phones that never rang because of a block get no "missed call" either.
      const stop = await notBlocked(env, me,
        Array.isArray(call.stop) ? call.stop.filter((id) => UUID_RE.test(id)) : []);
      if (stop.length) {
        // Ringing always stops. Only the visible "missed call" notice is
        // limited per person; over the limit the stop is sent silently.
        let loud = stop;
        if (env.CALL_RING_LIMITER) {
          loud = [];
          for (const id of stop) {
            const ok = await env.CALL_RING_LIMITER.limit({ key: `missed:${id}` });
            if (ok.success) loud.push(id);
          }
        }
        // Stops are never limited, so no phone keeps ringing. Only people
        // whose phone really rang are still 'ringing' here, so there are
        // never more stops than rings.
        const quiet = stop.filter((id) => !loud.includes(id));
        const caller = (call.members || []).find((m) => m.id === me);
        const name = String(caller?.name || 'Mitglied').slice(0, 60);
        const sends = [];
        if (loud.length) {
          sends.push(sendDataToProfiles(env, pushAuthOf(env), loud, {
            type: 'call_cancel', call_id: callId, reason: 'missed',
            caller_id: me, caller_name: name,
            video: call.video ? '1' : '0',
            title: `Verpasster Anruf von ${name}`,
            body: 'Tippe, um die Weltenbibliothek zu öffnen.',
          }, 60 * 60));
        }
        if (quiet.length) {
          sends.push(sendDataToProfiles(env, pushAuthOf(env), quiet,
            // Text only for old app versions, which show every push.
            { type: 'call_cancel', call_id: callId, reason: 'ended',
              title: 'Anruf beendet', body: 'Der Anruf ist vorbei.' }, 60));
        }
        const send = Promise.all(sends);
        if (ctx?.waitUntil) ctx.waitUntil(send); else await send;
      }
      return jsonResponse({ call: out(call) });
    }

    if (path === '/api/call/forget') {
      const ok = await rpc(env, 'call_forget', { p_me: me, p_call: callId });
      return jsonResponse({ removed: ok === true });
    }
  } catch (_) {
    return errorResponse(BUSY, 503);
  }
  return NO_MATCH;
}
