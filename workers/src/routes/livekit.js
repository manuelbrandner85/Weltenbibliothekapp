import { verifyAdminCaller } from '../lib/auth.js';
import { allowed, clampInt, profileForUid, resolveActor } from '../lib/actor.js';
import { outOfReach } from '../lib/admin-helpers.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import { dispatchPushQueue } from '../lib/push.js';
import {
  ANON_PREFIX, BAN_MINUTES, accountIdOf, JOIN_TOKEN_SECONDS, LEAD_ACTIONS, cleanText, guestIdentity, isGuestIdentity,
  isStaffRole, pickLeader, roomAdminJwt, verifyLiveToken, verifyWebhook,
} from '../lib/live_lead.js';
import { rateLimitKey } from '../../media.mjs';
import {
  changeStage, cleanMomentLabel, egressReady, highlightsFrom, maySpeakOnStage, recordingRowFromEgress,
  shownPictureId, stageOf, streamTarget, withPictureSize, withStage, withTurn,
} from '../lib/live_stage.js';
import { callPerson, isCallRoom, mayJoinCall } from './calls.js';
import { senderName } from './chat.js';
import { hasOwnName, personLabel } from '../lib/person-name.js';
import { announcePrivateLive, enterPrivateLive, isPrivateLive, privateRank, rankOf } from '../lib/private_live.js';

// A mute in a live room holds this long (also across leaving and joining).
const MUTE_HOURS = 2;

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function svcHeadersOf(env) {
  const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
  return svcKey ? { 'apikey': svcKey, 'Authorization': `Bearer ${svcKey}` } : null;
}

/// Role of a signed-in identity from profiles, or '' (guests, unknown).
async function profileRole(env, liveIdentity) {
  const identity = accountIdOf(liveIdentity);
  if (!UUID_RE.test(identity)) return '';
  // Also finds a profile that is bound to this sign-in.
  const profile = await profileForUid(env, identity);
  return typeof profile?.role === 'string' ? profile.role : '';
}

/// Who muted a person in a room, as stored by the worker, or null.
async function liveMuteOf(env, roomName, identity) {
  const headers = svcHeadersOf(env);
  if (!headers) return null;
  try {
    const r = await fetch(
      `${SUPABASE_URL}/rest/v1/live_room_mutes?room_name=eq.${encodeURIComponent(roomName)}`
        + `&identity=eq.${encodeURIComponent(accountIdOf(identity))}`
        + `&until=gt.${encodeURIComponent(new Date().toISOString())}&select=by_identity,by_staff&limit=1`,
      { headers },
    );
    if (!r.ok) return null;
    const rows = await r.json().catch(() => []);
    return Array.isArray(rows) && rows[0] ? rows[0] : null;
  } catch (_) {
    return null;
  }
}

async function storeLiveMute(env, roomName, identity, muted, byIdentity, byStaff) {
  const headers = svcHeadersOf(env);
  if (!headers) return;
  const base = `${SUPABASE_URL}/rest/v1/live_room_mutes`;
  try {
    if (muted) {
      // A mute by the team stays a mute by the team.
      if (!byStaff) {
        const cur = await liveMuteOf(env, roomName, identity);
        if (cur && cur.by_staff) return;
      }
      const until = new Date(Date.now() + MUTE_HOURS * 3600 * 1000).toISOString();
      await fetch(`${base}?on_conflict=room_name,identity`, {
        method: 'POST',
        headers: { ...headers, 'Content-Type': 'application/json',
          'Prefer': 'resolution=merge-duplicates,return=minimal' },
        body: JSON.stringify({
          room_name: roomName, identity: accountIdOf(identity), by_identity: byIdentity, by_staff: !!byStaff, until,
        }),
      });
    } else {
      // Both forms, also rows written before the account form was used.
      const id = accountIdOf(identity);
      const both = encodeURIComponent(`"${id}","${ANON_PREFIX}${id}"`);
      await fetch(`${base}?room_name=eq.${encodeURIComponent(roomName)}&identity=in.(${both})`, {
        method: 'DELETE', headers: { ...headers, 'Prefer': 'return=minimal' },
      });
    }
  } catch (_) { /* the LiveKit state is what counts */ }
}

const BAN_SAVE_FAILED = 'Entfernen ist gerade nicht möglich, weil die Sperre nicht '
  + 'gespeichert werden konnte. Bitte gleich noch einmal.';

/// Keeps a person out of a live room for BAN_MINUTES, then removes them.
/// The ban is written first; without it nobody is removed (a removal that
/// does not hold would only look like success). Used by the team route and
/// the leader route. Returns { ok, banFailed, res }.
async function removeAndBan(env, livekitUrl, adminJwt, roomName, identity, byIdentity) {
  const headers = svcHeadersOf(env);
  if (!headers) return { ok: false, banFailed: true, res: null };
  const join = await liveJoinOf(env, roomName, identity);
  const until = new Date(Date.now() + BAN_MINUTES * 60 * 1000).toISOString();
  let saved = false;
  try {
    const b = await fetch(`${SUPABASE_URL}/rest/v1/live_room_bans?on_conflict=room_name,identity`, {
      method: 'POST',
      headers: { ...headers, 'Content-Type': 'application/json',
        'Prefer': 'resolution=merge-duplicates,return=minimal' },
      body: JSON.stringify({
        room_name: roomName, identity: accountIdOf(identity), until, by_identity: byIdentity,
        ip_hash: join?.ip_hash || null,
      }),
    });
    saved = b.ok;
  } catch (_) {
    saved = false;
  }
  if (!saved) return { ok: false, banFailed: true, res: null };
  await storeLiveJoin(env, roomName, identity, speakFields(false));
  const remove = (who) => fetch(`${livekitUrl}/twirp/livekit.RoomService/RemoveParticipant`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${adminJwt}` },
    body: JSON.stringify({ room: roomName, identity: who }),
  });
  const res = await remove(identity);
  // Guests and anonymous accounts present from the same address go as well
  // (the ban holds for the address); signed-in people and the remover stay.
  if (res.ok && join?.ip_hash) {
    try {
      const list = await fetch(`${livekitUrl}/twirp/livekit.RoomService/ListParticipants`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${adminJwt}` },
        body: JSON.stringify({ room: roomName }),
      });
      const present = list.ok ? ((await list.json().catch(() => ({}))).participants || []) : [];
      const others = present.map((p) => p?.identity)
        .filter((id) => isGuestIdentity(id) && id !== identity && id !== byIdentity);
      for (let i = 0; i < others.length; i += 50) {
        const part = others.slice(i, i + 50).map((id) => `"${id}"`).join(',');
        const r = await fetch(
          `${SUPABASE_URL}/rest/v1/live_room_joins?room_name=eq.${encodeURIComponent(roomName)}`
            + `&ip_hash=eq.${encodeURIComponent(join.ip_hash)}`
            + `&identity=in.(${encodeURIComponent(part)})&select=identity`,
          { headers },
        );
        const rows = r.ok ? await r.json().catch(() => []) : [];
        for (const row of Array.isArray(rows) ? rows : []) {
          if (typeof row?.identity !== 'string') continue;
          // Team members stay (the ban does not hold for them either).
          if (isStaffRole(await profileRole(env, row.identity))) continue;
          await remove(row.identity).catch(() => null);
        }
      }
    } catch (_) { /* the main removal stands */ }
  }
  return { ok: res.ok, banFailed: false, res };
}

/// Hash of the caller's network address (IPv6 by /64), keyed with the
/// LiveKit secret. Stored instead of the address itself.
async function ipHashOf(env, request) {
  const ip = request.headers.get('CF-Connecting-IP') || '';
  if (!ip || !env.LIVEKIT_API_SECRET) return '';
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(env.LIVEKIT_API_SECRET),
    { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const mac = new Uint8Array(await crypto.subtle.sign('HMAC', key,
    new TextEncoder().encode(`ip:${rateLimitKey(ip)}`)));
  let hex = '';
  for (const b of mac.slice(0, 16)) hex += b.toString(16).padStart(2, '0');
  return hex;
}

/// Last join of a person in a room: { ip_hash, may_speak } or null.
async function liveJoinOf(env, roomName, identity) {
  const headers = svcHeadersOf(env);
  if (!headers) return null;
  try {
    const r = await fetch(
      `${SUPABASE_URL}/rest/v1/live_room_joins?room_name=eq.${encodeURIComponent(roomName)}`
        + `&identity=eq.${encodeURIComponent(identity)}&select=ip_hash,may_speak,may_speak_until&limit=1`,
      { headers },
    );
    if (!r.ok) return null;
    const rows = await r.json().catch(() => []);
    return Array.isArray(rows) && rows[0] ? rows[0] : null;
  } catch (_) {
    return null;
  }
}

/// Writes the join of a person (and, if given, whether a guest may speak).
async function storeLiveJoin(env, roomName, identity, fields) {
  const headers = svcHeadersOf(env);
  if (!headers) return false;
  try {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/live_room_joins?on_conflict=room_name,identity`, {
      method: 'POST',
      headers: { ...headers, 'Content-Type': 'application/json',
        'Prefer': 'resolution=merge-duplicates,return=minimal' },
      body: JSON.stringify({ room_name: roomName, identity, seen_at: new Date().toISOString(), ...fields }),
    });
    return r.ok;
  } catch (_) {
    return false;
  }
}

/// True while the room has an active ban or mute: then new guests join
/// listening until the leader or the team lets them speak.
async function liveRoomRestricted(env, roomName) {
  const headers = svcHeadersOf(env);
  if (!headers) return false;
  const now = encodeURIComponent(new Date().toISOString());
  const room = encodeURIComponent(roomName);
  for (const table of ['live_room_bans', 'live_room_mutes']) {
    try {
      const r = await fetch(
        `${SUPABASE_URL}/rest/v1/${table}?room_name=eq.${room}&until=gt.${now}&select=identity&limit=1`,
        { headers },
      );
      if (!r.ok) continue;
      const rows = await r.json().catch(() => []);
      if (Array.isArray(rows) && rows.length > 0) return true;
    } catch (_) { /* next */ }
  }
  return false;
}

/// Publish rights for a participant, keeping the rest as it is. Reads both
/// spellings LiveKit may send and writes one, so no field is sent twice.
function publishPermission(perm, canPublish) {
  const p = perm || {};
  const pick = (snake, camel, dflt) => p[snake] ?? p[camel] ?? dflt;
  const out = {
    can_publish: canPublish,
    can_subscribe: pick('can_subscribe', 'canSubscribe', true),
    can_publish_data: pick('can_publish_data', 'canPublishData', true),
    can_update_metadata: pick('can_update_metadata', 'canUpdateMetadata', true),
    hidden: pick('hidden', 'hidden', false),
    recorder: pick('recorder', 'recorder', false),
  };
  const sources = pick('can_publish_sources', 'canPublishSources', null);
  if (Array.isArray(sources) && sources.length) out.can_publish_sources = sources;
  return out;
}

/// The one decision who may be in a live room and speak there. Used by the
/// token route and by the participant_joined webhook, so both decide alike.
///   untrusted: guests and anonymous accounts (cheap new identities)
///   ipHash:    keyed hash of their network address
/// Returns { banned, canPublish }.
async function liveAccess(env, roomName, identity, { untrusted = false, ipHash = '' } = {}) {
  if (await isBannedFromLive(env, roomName, identity, untrusted ? ipHash : '')) {
    return { banned: true, canPublish: false };
  }
  if (await liveMuteOf(env, roomName, identity)) return { banned: false, canPublish: false };
  if (untrusted && await liveRoomRestricted(env, roomName)) {
    const join = await liveJoinOf(env, roomName, identity);
    const until = Date.parse(join?.may_speak_until || '');
    const allowed = join?.may_speak === true && Number.isFinite(until) && until > Date.now();
    return { banned: false, canPublish: allowed };
  }
  return { banned: false, canPublish: true };
}

/// Lets a person speak again (or not) in a room; a permission ends after
/// MUTE_HOURS.
function speakFields(maySpeak) {
  return maySpeak
    ? { may_speak: true, may_speak_until: new Date(Date.now() + MUTE_HOURS * 3600 * 1000).toISOString() }
    : { may_speak: false, may_speak_until: null };
}

/// True while a person removed by the leader must stay out of the room.
/// Team members (admin, moderator) are never kept out.
async function isBannedFromLive(env, roomName, identity, ipHash = '') {
  const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
  if (!svcKey) return false;
  if (isStaffRole(await profileRole(env, identity))) return false;
  try {
    const now = new Date().toISOString();
    const r = await fetch(
      `${SUPABASE_URL}/rest/v1/live_room_bans?room_name=eq.${encodeURIComponent(roomName)}`
        + (ipHash
          ? `&or=(identity.eq.${encodeURIComponent(accountIdOf(identity))},ip_hash.eq.${encodeURIComponent(ipHash)})`
          : `&identity=eq.${encodeURIComponent(accountIdOf(identity))}`)
        + `&until=gt.${encodeURIComponent(now)}&select=until&limit=1`,
      { headers: { 'apikey': svcKey, 'Authorization': `Bearer ${svcKey}` } },
    );
    if (!r.ok) return false;
    const rows = await r.json().catch(() => []);
    return Array.isArray(rows) && rows.length > 0;
  } catch (_) {
    return false;
  }
}

const EGRESS_MISSING =
  'Aufnehmen und Mitsenden sind auf unserem Live-Server noch nicht eingerichtet.';

/// Checks that the caller leads the room (or is from the team) with their
/// own LiveKit token. Returns the context for server calls, or
/// { error, status }.
async function leadContext(request, env, token) {
  const apiKey = env.LIVEKIT_API_KEY;
  const apiSecret = env.LIVEKIT_API_SECRET;
  const livekitUrl = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
  if (!apiKey || !apiSecret || !livekitUrl) {
    return { error: 'LiveKit serverseitig nicht konfiguriert', status: 503 };
  }
  const caller = await verifyLiveToken(token, apiSecret);
  if (!caller) return { error: 'Bitte verlasse das Live und tritt neu bei.', status: 401 };
  const roomName = caller.room;
  if (isCallRoom(roomName)) return { error: 'Das geht nur im Live einer Welt.', status: 403 };
  // Private rooms are never recorded or sent elsewhere.
  if (isPrivateLive(roomName)) return { error: 'In privaten Räumen wird nicht aufgenommen.', status: 403 };
  const adminJwt = await roomAdminJwt(apiKey, apiSecret, roomName, 'lead-service');
  const headers = { 'Content-Type': 'application/json', 'Authorization': `Bearer ${adminJwt}` };
  const room = (rpc, payload) => fetch(`${livekitUrl}/twirp/livekit.RoomService/${rpc}`, {
    method: 'POST', headers, body: JSON.stringify(payload),
  });
  const egress = (rpc, payload) => fetch(`${livekitUrl}/twirp/livekit.Egress/${rpc}`, {
    method: 'POST', headers, body: JSON.stringify(payload),
  });
  const listRes = await room('ListParticipants', { room: roomName });
  if (!listRes.ok) {
    return { error: 'Der Live-Server antwortet gerade nicht. Bitte gleich noch einmal.', status: 502 };
  }
  const participants = (await listRes.json().catch(() => ({}))).participants || [];
  if (!participants.some((p) => p.identity === caller.identity)) {
    return { error: 'Du bist nicht in diesem Live.', status: 403 };
  }
  const leader = pickLeader(participants);
  const isLeader = !isGuestIdentity(caller.identity) && leader === caller.identity;
  const mod = await verifyAdminCaller(request, env);
  const isAdmin = !!mod && isStaffRole(mod.role);
  if (!isLeader && !isAdmin) return { error: 'Das darf nur, wer das Live leitet.', status: 403 };
  return { caller, roomName, participants, leader, isLeader, isAdmin, room, egress };
}

/// Metadata of a running room, '' when it has none or the call fails.
async function roomMetadataOf(rpc, roomName) {
  try {
    const r = await rpc('ListRooms', { names: [roomName] });
    if (!r.ok) return '';
    const rooms = (await r.json().catch(() => ({}))).rooms || [];
    return typeof rooms[0]?.metadata === 'string' ? rooms[0].metadata : '';
  } catch (_) {
    return '';
  }
}

/// People who may always speak: the team in a world, owner, moderators and
/// the main admin in a private room (team roles do not count there).
async function alwaysSpeaks(env, roomName, identity) {
  return isPrivateLive(roomName)
    ? (await privateRank(env, roomName, identity)) >= 2
    : isStaffRole(await profileRole(env, identity));
}

/// Gives or takes the right to speak after a stage change: only the
/// leader and the guests speak in talk and event mode. Team members and
/// people muted on purpose are left as they are.
async function applyStageRights(env, rpc, roomName, stage, participants, leader) {
  let failed = 0;
  for (const p of participants) {
    if (!p || typeof p.identity !== 'string' || p.permission?.hidden || p.permission?.recorder) continue;
    const perm = p.permission || {};
    const now = perm.can_publish ?? perm.canPublish ?? true;
    let want = maySpeakOnStage(stage, p.identity, leader);
    if (!want && await alwaysSpeaks(env, roomName, p.identity)) want = true;
    if (want && await liveMuteOf(env, roomName, p.identity)) want = false;
    if (want === now) continue;
    const r = await rpc('UpdateParticipant', {
      room: roomName, identity: p.identity, permission: publishPermission(perm, want),
    });
    if (!r.ok) failed++;
  }
  return failed;
}

/// Saves a finished recording (egress_ended webhook) for the replay list.
async function storeRecording(env, ev, rpc) {
  const svc = svcHeadersOf(env);
  if (!svc) return false;
  const row = recordingRowFromEgress(ev, { publicBase: env.LIVEKIT_RECORDINGS_PUBLIC_BASE || '' });
  if (!row) return false;
  // Title, host and audience while the room still runs.
  try {
    const stage = stageOf(await roomMetadataOf(rpc, row.room_name));
    const list = await rpc('ListParticipants', { room: row.room_name });
    const people = list.ok ? ((await list.json().catch(() => ({}))).participants || []) : [];
    const leader = pickLeader(people);
    const host = people.find((p) => p.identity === leader);
    row.title = cleanText(stage.topic, 120);
    row.host_name = cleanText(host?.name || '', 80);
    row.participant_count = people.filter((p) => !p.permission?.hidden && !p.permission?.recorder).length;
  } catch (_) { /* title stays empty, the app shows "Ohne Titel" */ }
  if (!row.title) {
    const w = row.world ? row.world[0].toUpperCase() + row.world.slice(1) : '';
    row.title = w ? `Live in ${w}` : 'Live';
  }
  try {
    const r = await fetch(
      `${SUPABASE_URL}/rest/v1/live_moments?room_name=eq.${encodeURIComponent(row.room_name)}`
        + `&at=gte.${encodeURIComponent(row.started_at)}&select=at,label&order=at.asc&limit=100`,
      { headers: svc },
    );
    const moments = r.ok ? await r.json().catch(() => []) : [];
    row.highlights = highlightsFrom(moments, row.started_at, row.duration_sec);
  } catch (_) {
    row.highlights = [];
  }
  const w = await fetch(`${SUPABASE_URL}/rest/v1/live_recordings?on_conflict=egress_id`, {
    method: 'POST',
    headers: { ...svc, 'Content-Type': 'application/json', 'Prefer': 'resolution=merge-duplicates,return=minimal' },
    body: JSON.stringify(row),
  });
  return w.ok;
}

// Route group moved verbatim from the fetch() if-chain in api-worker.js.
// Returns NO_MATCH when none of its routes matched so the caller continues
// with the next group in the original order.
export async function handleLivekitRoutes(request, env, ctx, url, path, method) {

    // ── LiveKit Token ─────────────────────────────────────────
    // POST /api/livekit/token   { roomName, displayName? }
    // Auth: Bearer <Supabase-Access-Token>
    //
    // Generiert ein LiveKit-AccessToken (HMAC-SHA256-JWT) das exakt der
    // Mensaena-Implementierung entspricht: identity = user.id, name = displayName,
    // ttl = 4h, grants: roomJoin/canPublish/canSubscribe/canPublishData +
    // canPublishSources für Camera/Microphone/Screen-Share.
    //
    // Server-Secrets als Wrangler-Secret:
    //   wrangler secret put LIVEKIT_API_KEY
    //   wrangler secret put LIVEKIT_API_SECRET
    //   wrangler secret put LIVEKIT_URL  (optional — sonst returned der Endpoint
    //                                     leeren String und Client nutzt seinen eigenen)
    if (path === '/api/livekit/token' && method === 'POST') {
      try {
        // Body zuerst parsen — clientGuestId wird auch im Guest-Modus gebraucht
        const body = await request.json().catch(() => ({}));
        const roomName = body.roomName;
        if (!roomName || typeof roomName !== 'string') {
          return jsonResponse({ error: 'roomName fehlt' }, 400);
        }

        // ── Auth-Modus ermitteln ──────────────────────────────────────
        // 1) User-Modus: Bearer ist gültiger Supabase-Access-Token
        // 2) Guest-Modus: Bearer fehlt ODER ist nur Anon-Key → identity
        //    aus clientGuestId. Damit können sich auch nicht-eingeloggte
        //    User in den Sprach-Anruf wählen (Polished UX-Anforderung).
        let identity = null;
        let displayName = body.displayName;
        let isGuest = true;
        let isAnonymous = false;

        const authHeader = request.headers.get('Authorization') || '';
        const anonKey = env.SUPABASE_ANON_KEY || '';
        if (authHeader.startsWith('Bearer ')) {
          const supabaseToken = authHeader.slice(7);
          // Anon-Key als Bearer = guest-mode (kein Round-Trip zu /auth/v1/user)
          if (supabaseToken && supabaseToken !== anonKey) {
            try {
              const userRes = await fetch(`${SUPABASE_URL}/auth/v1/user`, {
                headers: {
                  'apikey': anonKey,
                  'Authorization': `Bearer ${supabaseToken}`,
                },
              });
              if (userRes.ok) {
                const user = await userRes.json();
                if (user && user.id) {
                  isGuest = false;
                  // Anonymous accounts cost nothing: treated like guests,
                  // marked in the identity the server signs.
                  isAnonymous = user.is_anonymous === true;
                  identity = isAnonymous ? `${ANON_PREFIX}${user.id}` : user.id;
                  const meta = user.user_metadata || {};
                  if (!displayName) {
                    displayName = meta.username
                      || meta.display_name
                      || (user.email ? user.email.split('@')[0] : null);
                  }
                }
              }
            } catch (_) {
              // Network-Fehler beim Auth-Lookup → Guest-Fallback
            }
          }
        }

        if (isGuest) {
          // Guest-Modus: stabile Identity aus clientGuestId (vom Client als
          // SharedPreferences-UUID generiert, persistent über App-Restarts).
          const guestId = (body.clientGuestId || '').toString().trim();
          if (!guestId || guestId.length < 8) {
            return jsonResponse(
              { error: 'clientGuestId fehlt (für Gast-Modus erforderlich)' },
              400,
            );
          }
          if (guestId.length > 200 || !env.LIVEKIT_API_SECRET) {
            return jsonResponse({ error: 'Gast-Zugang gerade nicht möglich' }, 503);
          }
          // Derived on the server: only the device that keeps the guest key
          // gets this identity.
          identity = await guestIdentity(env.LIVEKIT_API_SECRET, guestId);
        }
        // A private call is only for the people in it (signed in, with
        // their own profile).
        if (isCallRoom(roomName)) {
          // Everybody in the call is known by the profile id.
          const caller = isGuest ? null : (await callPerson(env, accountIdOf(identity))).me;
          if (!caller || !await mayJoinCall(env, caller, roomName)) {
            return jsonResponse({ error: 'Dieser Anruf ist schon beendet.' }, 403);
          }
          if (caller !== accountIdOf(identity)) identity = caller;
        }
        // The livestream of a private room: members and the main admin. The
        // database decides again on every renewal.
        let privateEntry = null;
        if (isPrivateLive(roomName)) {
          privateEntry = isGuest
            ? { error: 'Bitte melde dich neu an, dann klappt der Livestream.' }
            : await enterPrivateLive(env, roomName, identity);
          if (privateEntry.error) return jsonResponse({ error: privateEntry.error }, 403);
        }
        // People invited into a private room are known there.
        const untrusted = (isGuest || isAnonymous) && !privateEntry;
        if (untrusted) {
          // New cheap identities cost: a few tokens per address and minute.
          if (!env.LIVE_GUEST_LIMITER) {
            return jsonResponse({ error: 'Gast-Zugang gerade nicht möglich' }, 503);
          }
          const rlKey = rateLimitKey(request.headers.get('CF-Connecting-IP') || 'unknown');
          if (!(await env.LIVE_GUEST_LIMITER.limit({ key: `live-guest:${rlKey}` })).success) {
            return jsonResponse(
              { error: 'Zu viele Versuche in kurzer Zeit. Bitte warte eine Minute.' }, 429);
          }
        }
        const ipHash = await ipHashOf(env, request);

        // The name others see: the one of the account, never just any name
        // the device sends (same rule as in the chat).
        const self = isGuest ? null : await profileForUid(env, accountIdOf(identity));
        const shown = await senderName(env, {
          uid: accountIdOf(identity), profileId: self?.id ? String(self.id) : null,
          username: self?.username || null, profile: self,
        }, displayName, svcHeadersOf(env) || {});
        displayName = shown.name || 'Mitglied';

        // One decision for bans, mutes and "listen first" (same as the
        // join webhook). Guests and anonymous accounts are also matched by
        // their network address, so a new identity does not help.
        const access = await liveAccess(env, roomName, identity, { untrusted, ipHash });
        if (access.banned) {
          return jsonResponse({
            error: 'Die Leitung hat dich aus diesem Live entfernt. '
              + `Du kannst in ${BAN_MINUTES} Minuten wieder beitreten.`,
          }, 403);
        }

        const apiKey = env.LIVEKIT_API_KEY;
        const apiSecret = env.LIVEKIT_API_SECRET;
        if (!apiKey || !apiSecret) {
          return jsonResponse(
            { error: 'LiveKit ist serverseitig nicht konfiguriert' },
            503,
          );
        }
        const mutedHere = !access.canPublish;
        const joinSaved = await storeLiveJoin(env, roomName, identity, ipHash ? { ip_hash: ipHash } : {});
        // Guests and anonymous accounts are checked by their address on
        // later joins; without that record they get no token.
        if (untrusted && !joinSaved) {
          return jsonResponse({ error: 'Gast-Zugang gerade nicht möglich' }, 503);
        }

        // base64url-Encoding (RFC 7515) — JWT-Header/Payload/Signature
        // UTF-8-sicher: btoa() wirft bei Multi-Byte-Chars (z.B. Umlauten in
        // Display-Namen). Wir encoden zuerst zu Bytes, dann btoa über Latin-1.
        const enc = new TextEncoder();
        const b64urlBytes = (bytes) => btoa(String.fromCharCode(...bytes))
          .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
        const b64url = (str) => b64urlBytes(enc.encode(str));

        const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
        const now = Math.floor(Date.now() / 1000);
        const payload = b64url(JSON.stringify({
          iss: apiKey,
          sub: identity,
          name: displayName,
          ...(privateEntry ? { attributes: { wbRole: privateEntry.level } } : {}),
          nbf: now,
          // Short; the app renews it while it stays (and a removed person
          // gets no new one).
          exp: now + JOIN_TOKEN_SECONDS,
          video: {
            roomJoin: true,
            room: roomName,
            canPublish: !mutedHere,
            canSubscribe: true,
            canPublishData: true,
            // Hand raise, avatar and figure travel as own attributes.
            canUpdateOwnMetadata: true,
            canPublishSources: [
              'camera',
              'microphone',
              'screen_share',
              'screen_share_audio',
            ],
          },
        }));

        // HMAC-SHA256 Signatur — nutzt denselben TextEncoder wie b64url
        const key = await crypto.subtle.importKey(
          'raw',
          enc.encode(apiSecret),
          { name: 'HMAC', hash: 'SHA-256' },
          false,
          ['sign'],
        );
        const sigBytes = await crypto.subtle.sign(
          'HMAC',
          key,
          enc.encode(`${header}.${payload}`),
        );
        // Signatur sind raw Bytes — b64urlBytes direkt verwenden, NICHT b64url
        // (das würde durch UTF-8-Encoding Bytes >127 zu Multi-Byte expandieren).
        const signature = b64urlBytes(new Uint8Array(sigBytes));

        if (privateEntry?.started) {
          const told = announcePrivateLive(env, privateEntry, cleanText(displayName, 60))
            .catch((e) => console.error('private live notice', e?.message));
          if (ctx?.waitUntil) ctx.waitUntil(told); else await told;
        }
        return jsonResponse({
          token: `${header}.${payload}.${signature}`,
          url: env.LIVEKIT_URL || '',
        });
      } catch (e) {
        return errorResponse(`LiveKit Token-Generierung fehlgeschlagen: ${e.message}`);
      }
    }

    // ── LiveKit Recording (Egress) ────────────────────────────
    // POST /api/livekit/recording/start   { token }      (leader or team)
    // POST /api/livekit/recording/stop    { token, egressId }
    // POST /api/livekit/stream/start      { token, serverUrl, streamKey }
    // GET  /api/livekit/egress/status     -> { ready }
    // Everything needs LIVEKIT_EGRESS_READY=true, see docs/LIVEKIT_EGRESS.md.
    //
    // Benötigt LiveKit Egress Runner auf dem VPS + optional R2-Credentials:
    //   wrangler secret put LIVEKIT_EGRESS_S3_ENDPOINT   (z.B. https://<accountid>.r2.cloudflarestorage.com)
    //   wrangler secret put LIVEKIT_EGRESS_S3_BUCKET
    //   wrangler secret put LIVEKIT_EGRESS_S3_ACCESS_KEY
    //   wrangler secret put LIVEKIT_EGRESS_S3_SECRET
    //
    // Ohne S3-Credentials → lokale Datei-Ausgabe (Pfad: /recordings/<room>-<ts>.mp4)
    if (path === '/api/livekit/egress/status' && method === 'GET') {
      return jsonResponse({ ready: egressReady(env) });
    }

    if (path === '/api/livekit/recording/start' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        if (!egressReady(env)) return jsonResponse({ error: EGRESS_MISSING }, 503);
        const lead = await leadContext(request, env, body.token);
        if (lead.error) return jsonResponse({ error: lead.error }, lead.status);
        const roomName = lead.roomName;

        // Output: R2/S3 when configured, else a file on the LiveKit server.
        const ts = Date.now();
        const filepath = `${roomName}-${ts}.mp4`;
        let output;
        if (env.LIVEKIT_EGRESS_S3_BUCKET && env.LIVEKIT_EGRESS_S3_ACCESS_KEY) {
          output = {
            file_type: 1, // MP4
            filepath,
            s3: {
              access_key: env.LIVEKIT_EGRESS_S3_ACCESS_KEY,
              secret: env.LIVEKIT_EGRESS_S3_SECRET || '',
              bucket: env.LIVEKIT_EGRESS_S3_BUCKET,
              endpoint: env.LIVEKIT_EGRESS_S3_ENDPOINT || '',
              region: 'auto',
            },
          };
        } else {
          output = { file_type: 1, filepath: `/recordings/${filepath}` };
        }

        const egressRes = await lead.egress('StartRoomCompositeEgress', {
          room_name: roomName, layout: 'speaker', file: output,
        });
        const egressBody = await egressRes.json().catch(() => ({}));
        if (!egressRes.ok) {
          return jsonResponse({ error: 'Die Aufnahme ließ sich nicht starten. Bitte gleich noch einmal.' }, 502);
        }
        return jsonResponse({ egressId: egressBody.egress_id, status: egressBody.status });
      } catch (e) {
        return errorResponse('Die Aufnahme ließ sich nicht starten.');
      }
    }

    // Sends the live room to an outside live server (for example TikTok
    // LIVE with the person's own stream key). The key is passed on to
    // LiveKit once and never stored or logged here.
    if (path === '/api/livekit/stream/start' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        if (!egressReady(env)) return jsonResponse({ error: EGRESS_MISSING }, 503);
        const target = streamTarget(body.serverUrl, body.streamKey);
        if (!target) {
          return jsonResponse({ error: 'Bitte prüfe Server-Adresse (rtmp://...) und Stream-Schlüssel.' }, 400);
        }
        const lead = await leadContext(request, env, body.token);
        if (lead.error) return jsonResponse({ error: lead.error }, lead.status);
        const res = await lead.egress('StartRoomCompositeEgress', {
          room_name: lead.roomName,
          layout: 'speaker',
          stream_outputs: [{ protocol: 1, urls: [target] }],
        });
        const out = await res.json().catch(() => ({}));
        if (!res.ok) {
          return jsonResponse({ error: 'Das Mitsenden ließ sich nicht starten. Bitte gleich noch einmal.' }, 502);
        }
        return jsonResponse({ egressId: out.egress_id, status: out.status });
      } catch (_) {
        return errorResponse('Das Mitsenden ließ sich nicht starten.');
      }
    }

    // Stops a recording or a stream of the caller's own room.
    if ((path === '/api/livekit/recording/stop' || path === '/api/livekit/stream/stop')
        && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const egressId = cleanText(body.egressId, 120);
        if (!egressId) return jsonResponse({ error: 'egressId fehlt' }, 400);
        const lead = await leadContext(request, env, body.token);
        if (lead.error) return jsonResponse({ error: lead.error }, lead.status);
        // Only an egress of this room may be stopped from it.
        const listRes = await lead.egress('ListEgress', { room_name: lead.roomName, egress_id: egressId });
        const list = (await listRes.json().catch(() => ({}))).items || [];
        if (!listRes.ok || !list.some((i) => i && i.egress_id === egressId && i.room_name === lead.roomName)) {
          return jsonResponse({ error: 'Diese Aufnahme gehört nicht zu diesem Live.' }, 404);
        }
        const stopRes = await lead.egress('StopEgress', { egress_id: egressId });
        if (!stopRes.ok) {
          return jsonResponse({ error: 'Beenden hat nicht geklappt. Bitte noch einmal.' }, 502);
        }
        return jsonResponse({ status: 'stopped' });
      } catch (e) {
        return errorResponse('Beenden hat nicht geklappt.');
      }
    }

    // Marks a moment of the running live ("Moment merken"). Moments that
    // fall into a recording become its highlights.
    if (path === '/api/livekit/moment' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const label = cleanMomentLabel(body.label);
        if (!label) return jsonResponse({ error: 'Bitte gib dem Moment einen kurzen Namen.' }, 400);
        const svc = svcHeadersOf(env);
        if (!svc) return jsonResponse({ error: 'Merken ist gerade nicht möglich.' }, 503);
        const lead = await leadContext(request, env, body.token);
        if (lead.error) return jsonResponse({ error: lead.error }, lead.status);
        const r = await fetch(`${SUPABASE_URL}/rest/v1/live_moments`, {
          method: 'POST',
          headers: { ...svc, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
          body: JSON.stringify({ room_name: lead.roomName, label, by_identity: lead.caller.identity }),
        });
        if (!r.ok) return jsonResponse({ error: 'Der Moment wurde nicht gespeichert. Bitte noch einmal.' }, 502);
        return jsonResponse({ success: true, label });
      } catch (_) {
        return errorResponse('Der Moment wurde nicht gespeichert.');
      }
    }

    // ── LiveKit Moderation (Kick / Mute) ──────────────────────
    // POST /api/livekit/moderate
    //   Body: { roomName, identity, action: 'kick'|'mute'|'unmute', adminUsername }
    //
    // Admin/Moderator-only. Re-prüft die Rolle serverseitig gegen profiles.role
    // (verhindert dass ein normaler User per curl Teilnehmer rauswirft).
    //
    // - kick:   livekit.RoomService/RemoveParticipant
    // - mute:   ListParticipants → audio-track-sid → MutePublishedTrack(true)
    //           PLUS UpdateParticipant(permission.can_publish=false), damit
    //           der User keinen NEUEN Track publishen kann (echtes Publish-
    //           Verbot, nicht nur das Abklemmen des aktuellen Tracks).
    // - unmute: MutePublishedTrack(false) + UpdateParticipant(can_publish=true)
    //
    // Jede erfolgreiche Aktion wird in admin_audit_log persistiert.
    if (path === '/api/livekit/moderate' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const { roomName, identity, action } = body;
        if (!roomName || !identity || !action) {
          return jsonResponse({ error: 'roomName, identity, action erforderlich' }, 400);
        }
        if (!['kick', 'mute', 'unmute'].includes(action)) {
          return jsonResponse({ error: 'action muss kick|mute|unmute sein' }, 400);
        }

        const apiKey = env.LIVEKIT_API_KEY;
        const apiSecret = env.LIVEKIT_API_SECRET;
        const livekitUrl = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
        if (!apiKey || !apiSecret || !livekitUrl) {
          return jsonResponse({ error: 'LiveKit serverseitig nicht konfiguriert' }, 503);
        }

        // 1) Caller must prove admin/moderator via HMAC headers. The old
        //    check trusted body.adminUsername, so anyone could kick/mute
        //    by sending a known admin's name.
        const modCaller = await verifyAdminCaller(request, env);
        const allowedRoles = ['root_admin', 'admin', 'moderator'];
        if (!modCaller || !allowedRoles.includes(modCaller.role)) {
          return jsonResponse({ error: 'Keine Berechtigung' }, 403);
        }
        // Team roles do not count in private rooms, only the main admin does.
        if (isPrivateLive(roomName) && modCaller.role !== 'root_admin') {
          return jsonResponse({ error: 'Keine Berechtigung' }, 403);
        }
        // Nobody acts on a team member of the same or a higher rank.
        const person = await profileForUid(env, accountIdOf(identity));
        if (outOfReach(modCaller, person?.role, person?.id)) {
          return jsonResponse({ error: 'Das geht bei dieser Person nicht: gleicher oder höherer Rang.' }, 403);
        }
        const adminUsername = modCaller.username;
        const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
        const svcAuthHeaders = {
          'apikey': svcKey,
          'Authorization': `Bearer ${svcKey}`,
          'Content-Type': 'application/json',
        };

        // 2) Admin-JWT für RoomService (roomAdmin-Grant auf dem konkreten Raum).
        const enc = new TextEncoder();
        const b64urlBytes = (bytes) => btoa(String.fromCharCode(...bytes))
          .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
        const b64url = (str) => b64urlBytes(enc.encode(str));
        const now = Math.floor(Date.now() / 1000);
        const header = b64url(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
        const payload = b64url(JSON.stringify({
          iss: apiKey,
          sub: 'moderation-' + adminUsername.toLowerCase(),
          nbf: now,
          exp: now + 300,
          video: { roomAdmin: true, room: roomName },
        }));
        const key = await crypto.subtle.importKey(
          'raw', enc.encode(apiSecret),
          { name: 'HMAC', hash: 'SHA-256' }, false, ['sign'],
        );
        const sigBytes = await crypto.subtle.sign('HMAC', key, enc.encode(`${header}.${payload}`));
        const adminJwt = `${header}.${payload}.${b64urlBytes(new Uint8Array(sigBytes))}`;

        const lkHeaders = {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${adminJwt}`,
        };
        const twirp = (rpc) => `${livekitUrl}/twirp/livekit.RoomService/${rpc}`;

        // Welt aus roomName ableiten (z.B. 'wb-materie-politik' → 'materie').
        // Fallback null, wenn Pattern nicht passt.
        let derivedWorld = null;
        const wMatch = String(roomName).match(/(?:^|-)(materie|energie|vorhang|ursprung)(?:-|$)/);
        if (wMatch) derivedWorld = wMatch[1];

        // Audit-Log-Schreiber: fire-and-forget, blockiert die Antwort nicht.
        // Schema: admin_audit_log mit jsonb 'details' für Extras (track_sid,
        // can_publish flag, etc).
        const writeAudit = async (act, targetUsername, details) => {
          try {
            await fetch(`${SUPABASE_URL}/rest/v1/admin_audit_log`, {
              method: 'POST',
              headers: { ...svcAuthHeaders, 'Prefer': 'return=minimal' },
              body: JSON.stringify({
                admin_username: adminUsername,
                action: act,
                target_identity: identity,
                target_username: targetUsername || null,
                room_name: roomName,
                world: derivedWorld,
                details: details || {},
              }),
            });
          } catch (_) { /* audit darf nie den Haupt-Flow stoppen */ }
        };

        // Best-effort: User-Name zum Identity finden (für lesbare Audit-Zeilen).
        const lookupUsername = async () => {
          try {
            const r = await fetch(
              `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(accountIdOf(identity))}&select=username&limit=1`,
              { headers: svcAuthHeaders },
            );
            const arr = await r.json().catch(() => []);
            return Array.isArray(arr) && arr[0] ? arr[0].username : null;
          } catch (_) { return null; }
        };

        // 3a) KICK
        if (action === 'kick') {
          const out = await removeAndBan(
            env, livekitUrl, adminJwt, roomName, identity, `team:${adminUsername}`);
          if (out.banFailed) return jsonResponse({ error: BAN_SAVE_FAILED }, 503);
          if (!out.ok) {
            const res = out.res;
            const errBody = await res.json().catch(() => ({}));
            return jsonResponse({ error: errBody.message || `Kick fehlgeschlagen (HTTP ${res.status})` }, 502);
          }
          const targetUsername = await lookupUsername();
          await writeAudit('livekit_kick', targetUsername, {});
          return jsonResponse({ success: true, action: 'kick', identity });
        }

        // 3b) MUTE / UNMUTE
        // Erst Participant + audio-track-sid ermitteln; dann sowohl
        // MutePublishedTrack (klemmt aktuellen Track) als auch
        // UpdateParticipant (verbietet/erlaubt neues Publishen) absetzen.
        const muting = action === 'mute';

        const listRes = await fetch(twirp('ListParticipants'), {
          method: 'POST',
          headers: lkHeaders,
          body: JSON.stringify({ room: roomName }),
        });
        if (!listRes.ok) {
          const errBody = await listRes.json().catch(() => ({}));
          return jsonResponse({ error: errBody.message || `ListParticipants fehlgeschlagen (HTTP ${listRes.status})` }, 502);
        }
        const listBody = await listRes.json().catch(() => ({}));
        const participants = listBody.participants || [];
        const target = participants.find((p) => p.identity === identity);
        if (!target) {
          return jsonResponse({ error: 'Teilnehmer nicht im Raum gefunden' }, 404);
        }

        // a) Aktuellen Audio-Track muten/unmuten (nice-to-have — fehlt nur
        //    wenn der User gerade nicht publisht).
        const audioTrack = (target.tracks || []).find((t) => t.type === 'AUDIO' || t.type === 0);
        let trackSid = null;
        let trackWarn = null;
        if (audioTrack && audioTrack.sid) {
          trackSid = audioTrack.sid;
          const muteRes = await fetch(twirp('MutePublishedTrack'), {
            method: 'POST',
            headers: lkHeaders,
            body: JSON.stringify({
              room: roomName,
              identity,
              track_sid: trackSid,
              muted: muting,
            }),
          });
          if (!muteRes.ok) {
            const errBody = await muteRes.json().catch(() => ({}));
            return jsonResponse({ error: errBody.message || `Mute fehlgeschlagen (HTTP ${muteRes.status})` }, 502);
          }
        } else {
          trackWarn = 'kein aktiver Audio-Track — nur Publish-Permission aktualisiert';
        }

        // b) Publish-Permission auf can_publish=false/true setzen.
        //    Diese existing-permission-Felder müssen ALLE mitgesendet werden
        //    weil LiveKit den ganzen Permission-Block ersetzt.
        const existingPerm = target.permission || {};
        const newPerm = {
          ...existingPerm,
          can_publish: !muting,                              // Kern dieser Änderung
          can_subscribe: existingPerm.can_subscribe ?? true,
          can_publish_data: existingPerm.can_publish_data ?? true,
          hidden: existingPerm.hidden ?? false,
          recorder: existingPerm.recorder ?? false,
        };
        const updRes = await fetch(twirp('UpdateParticipant'), {
          method: 'POST',
          headers: lkHeaders,
          body: JSON.stringify({
            room: roomName,
            identity,
            permission: newPerm,
          }),
        });
        if (!updRes.ok) {
          const errBody = await updRes.json().catch(() => ({}));
          return jsonResponse({
            error: errBody.message || `UpdateParticipant fehlgeschlagen (HTTP ${updRes.status})`,
          }, 502);
        }

        await storeLiveMute(env, roomName, identity, muting, `team:${adminUsername}`, true);
        await storeLiveJoin(env, roomName, identity, speakFields(!muting));
        const targetUsername = await lookupUsername();
        await writeAudit(
          muting ? 'livekit_mute' : 'livekit_unmute',
          targetUsername,
          { track_sid: trackSid, can_publish: !muting, warn: trackWarn },
        );

        return jsonResponse({
          success: true,
          action,
          identity,
          track_sid: trackSid,
          can_publish: !muting,
          warn: trackWarn,
        });
      } catch (e) {
        return errorResponse(`Moderation fehlgeschlagen: ${e.message}`);
      }
    }

    // ── LiveKit webhook: keep removed people out on join ──────
    // POST /api/livekit/webhook  (LiveKit server, signed with the API secret)
    // Set as webhook URL in the LiveKit server config. On participant_joined
    // a person still kept out of that room is removed again at once.
    if (path === '/api/livekit/webhook' && method === 'POST') {
      try {
        const apiKey = env.LIVEKIT_API_KEY;
        const apiSecret = env.LIVEKIT_API_SECRET;
        const livekitUrl = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
        if (!apiKey || !apiSecret || !livekitUrl) {
          return jsonResponse({ error: 'LiveKit serverseitig nicht konfiguriert' }, 503);
        }
        const raw = await request.text();
        if (raw.length > 65536) return jsonResponse({ error: 'zu groß' }, 413);
        const ok = await verifyWebhook(request.headers.get('Authorization'), raw, apiSecret);
        if (!ok) return jsonResponse({ error: 'unauthorized' }, 401);
        const ev = JSON.parse(raw);
        // A finished recording: save it for the replay list.
        if (ev?.event === 'egress_ended') {
          const info = ev.egressInfo || ev.egress_info || {};
          const eRoom = String(info.room_name || info.roomName || '');
          if (!eRoom) return jsonResponse({ success: true, action: 'none' });
          const eJwt = await roomAdminJwt(apiKey, apiSecret, eRoom, 'lead-service');
          const eRpc = (name, payload) => fetch(`${livekitUrl}/twirp/livekit.RoomService/${name}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${eJwt}` },
            body: JSON.stringify(payload),
          });
          const saved = await storeRecording(env, ev, eRpc);
          return jsonResponse({ success: true, action: saved ? 'recorded' : 'none' });
        }
        const roomName = typeof ev?.room?.name === 'string' ? ev.room.name : '';
        const identity = typeof ev?.participant?.identity === 'string' ? ev.participant.identity : '';
        if (ev?.event !== 'participant_joined' || !roomName || !identity) {
          return jsonResponse({ success: true, action: 'none' });
        }
        const adminJwt = await roomAdminJwt(apiKey, apiSecret, roomName, 'lead-service');
        const rpc = (name, payload) => fetch(`${livekitUrl}/twirp/livekit.RoomService/${name}`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${adminJwt}` },
          body: JSON.stringify(payload),
        });
        // Somebody whose place in the private room ended in the meantime.
        if (isPrivateLive(roomName) && (await privateRank(env, roomName, identity)) === 0) {
          const r = await rpc('RemoveParticipant', { room: roomName, identity });
          return jsonResponse({ success: r.ok, action: 'removed' }, r.ok ? 200 : 502);
        }
        // Same decision as the token route, with what that route stored.
        const join = await liveJoinOf(env, roomName, identity);
        const access = await liveAccess(env, roomName, identity, {
          untrusted: isGuestIdentity(identity) && !isPrivateLive(roomName),
          ipHash: join?.ip_hash || '',
        });
        if (access.banned) {
          const r = await rpc('RemoveParticipant', { room: roomName, identity });
          return jsonResponse({ success: r.ok, action: 'removed' }, r.ok ? 200 : 502);
        }
        if (!access.canPublish) {
          const r = await rpc('UpdateParticipant', {
            room: roomName,
            identity,
            permission: publishPermission(ev.participant.permission, false),
          });
          return jsonResponse({ success: r.ok, action: 'muted' }, r.ok ? 200 : 502);
        }
        // Talk show or event: newcomers listen until the leader asks them up.
        const stage = stageOf(typeof ev?.room?.metadata === 'string' ? ev.room.metadata : '');
        if (stage.mode !== 'open' && !stage.guests.includes(identity)) {
          const list = await rpc('ListParticipants', { room: roomName });
          const people = list.ok ? ((await list.json().catch(() => ({}))).participants || []) : [];
          const leader = isPrivateLive(roomName) ? null : pickLeader(people);
          if (!maySpeakOnStage(stage, identity, leader) && !(await alwaysSpeaks(env, roomName, identity))) {
            const r = await rpc('UpdateParticipant', {
              room: roomName,
              identity,
              permission: publishPermission(ev.participant.permission, false),
            });
            return jsonResponse({ success: r.ok, action: 'audience' }, r.ok ? 200 : 502);
          }
        }
        return jsonResponse({ success: true, action: 'none' });
      } catch (_) {
        return jsonResponse({ error: 'webhook failed' }, 400);
      }
    }

    // ── Live leading: mute, remove, report, "your turn" ───────
    // POST /api/livekit/lead  { token, action, identity?, reason? }
    // token: the caller's own LiveKit token (proves identity + room).
    // Allowed: the leader of the room (longest present) or an admin/
    // moderator with HMAC headers. Everything is checked here, not in the app.
    if (path === '/api/livekit/lead' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const action = String(body.action || '');
        if (!LEAD_ACTIONS.includes(action)) {
          return jsonResponse({ error: 'Unbekannte Aktion' }, 400);
        }
        const apiKey = env.LIVEKIT_API_KEY;
        const apiSecret = env.LIVEKIT_API_SECRET;
        const livekitUrl = (env.LIVEKIT_URL || '').replace(/^wss?:\/\//, 'https://');
        if (!apiKey || !apiSecret || !livekitUrl) {
          return jsonResponse({ error: 'LiveKit serverseitig nicht konfiguriert' }, 503);
        }
        const caller = await verifyLiveToken(body.token, apiSecret);
        if (!caller) {
          return jsonResponse({ error: 'Bitte verlasse das Live und tritt neu bei.' }, 401);
        }
        const roomName = caller.room;
        const target = cleanText(body.identity, 200);

        const adminJwt = await roomAdminJwt(apiKey, apiSecret, roomName, 'lead-service');
        const lkHeaders = {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${adminJwt}`,
        };
        const twirp = (rpc) => `${livekitUrl}/twirp/livekit.RoomService/${rpc}`;

        const listRes = await fetch(twirp('ListParticipants'), {
          method: 'POST', headers: lkHeaders, body: JSON.stringify({ room: roomName }),
        });
        if (!listRes.ok) {
          return jsonResponse({ error: 'Der Live-Server antwortet gerade nicht. Bitte gleich noch einmal.' }, 502);
        }
        const participants = (await listRes.json().catch(() => ({}))).participants || [];
        if (!participants.some((p) => p.identity === caller.identity)) {
          return jsonResponse({ error: 'Du bist nicht in diesem Live.' }, 403);
        }
        // Private rooms: the rank in this room counts (main admin, owner,
        // moderator), not a team role and not who came first.
        const inPrivate = isPrivateLive(roomName);
        const rank = inPrivate ? await privateRank(env, roomName, caller.identity) : 0;
        const isLeader = !inPrivate && !isGuestIdentity(caller.identity)
          && pickLeader(participants) === caller.identity;
        const mod = inPrivate ? null : await verifyAdminCaller(request, env);
        const isAdmin = inPrivate ? rank >= 2 : (!!mod && isStaffRole(mod.role));
        const pictureAction = action === 'picture_small' || action === 'picture_big';
        if (inPrivate && rank < 2 && !(rank === 1 && action === 'report')) {
          return jsonResponse({ error: 'Das dürfen nur Ersteller und Moderatoren dieses Raums.' }, 403);
        }
        if (!inPrivate && pictureAction && !isAdmin) {
          return jsonResponse({ error: 'Das dürfen nur Admins und Moderatoren.' }, 403);
        }
        if (!inPrivate && !isLeader && !isAdmin) {
          return jsonResponse({ error: 'Das darf nur, wer das Live leitet.' }, 403);
        }
        // The stage belongs to the leader; a picture to who shows it.
        const owner = pictureAction ? target : action === 'stage' ? pickLeader(participants) : null;
        if (mod && !isLeader && owner) {
          const person = await profileForUid(env, accountIdOf(owner));
          if (outOfReach(mod, person?.role, person?.id)) {
            return jsonResponse({ error: 'Das geht bei dieser Person nicht: gleicher oder höherer Rang.' }, 403);
          }
        }

        const targetP = participants.find((p) => p.identity === target);
        // A picture somebody shows: small for everybody, or big again.
        if (pictureAction) {
          if (!targetP) return jsonResponse({ error: 'Diese Person ist nicht mehr im Live.' }, 404);
          const pictureId = shownPictureId(targetP.attributes?.showPic);
          if (!pictureId) return jsonResponse({ error: 'Diese Person zeigt gerade kein Bild.' }, 404);
          const call = (rpc, payload) => fetch(twirp(rpc), {
            method: 'POST', headers: lkHeaders, body: JSON.stringify(payload),
          });
          const current = await roomMetadataOf(call, roomName);
          const r = await call('UpdateRoomMetadata', {
            room: roomName, metadata: withPictureSize(current, pictureId, action === 'picture_small'),
          });
          if (!r.ok) return jsonResponse({ error: 'Das hat nicht geklappt. Bitte noch einmal.' }, 502);
          return jsonResponse({ success: true, action, identity: target });
        }
        if (action === 'stage') {
          const leader = inPrivate ? null : pickLeader(participants);
          const current = await roomMetadataOf(
            (rpc, payload) => fetch(twirp(rpc), { method: 'POST', headers: lkHeaders, body: JSON.stringify(payload) }),
            roomName);
          const changed = changeStage(current, body.stage, participants.map((p) => p.identity));
          if (changed.error) return jsonResponse({ error: changed.error }, 400);
          const r = await fetch(twirp('UpdateRoomMetadata'), {
            method: 'POST',
            headers: lkHeaders,
            body: JSON.stringify({ room: roomName, metadata: withStage(current, changed.stage) }),
          });
          if (!r.ok) return jsonResponse({ error: 'Das hat nicht geklappt. Bitte noch einmal.' }, 502);
          const failed = await applyStageRights(env,
            (rpc, payload) => fetch(twirp(rpc), { method: 'POST', headers: lkHeaders, body: JSON.stringify(payload) }),
            roomName, changed.stage, participants, leader);
          return jsonResponse({ success: true, action, stage: changed.stage, failed });
        }
        if (action !== 'turn' || target) {
          if (!targetP) return jsonResponse({ error: 'Diese Person ist nicht mehr im Live.' }, 404);
          if (target === caller.identity && action !== 'turn') {
            return jsonResponse({ error: 'Das geht nicht bei dir selbst.' }, 400);
          }
        }
        // Nobody acts on somebody of the same or a higher rank.
        if (inPrivate && ['mute', 'unmute', 'kick'].includes(action)
            && (await privateRank(env, roomName, target)) >= rank) {
          return jsonResponse({ error: 'Das geht bei dieser Person nicht.' }, 403);
        }
        if (inPrivate && action === 'unmute' && rank < rankOf('root')) {
          const m = await liveMuteOf(env, roomName, target);
          if (m && m.by_staff) {
            return jsonResponse({ error: 'Diese Stummschaltung kann nur der Haupt-Admin aufheben.' }, 403);
          }
        }
        if (mod && ['mute', 'unmute', 'kick'].includes(action)) {
          const person = await profileForUid(env, accountIdOf(target));
          if (outOfReach(mod, person?.role, person?.id)) {
            return jsonResponse({ error: 'Das geht bei dieser Person nicht: gleicher oder höherer Rang.' }, 403);
          }
        }
        // A leader without a team role does not act on team members.
        if (!isAdmin && ['mute', 'unmute', 'kick'].includes(action)
            && isStaffRole(await profileRole(env, target))) {
          return jsonResponse({ error: 'Das geht bei Leuten vom Team nicht.' }, 403);
        }
        // A mute by the team is lifted by the team only.
        if (!isAdmin && action === 'unmute') {
          const m = await liveMuteOf(env, roomName, target);
          if (m && m.by_staff) {
            return jsonResponse({ error: 'Diese Stummschaltung kann nur das Team aufheben.' }, 403);
          }
        }

        const svcKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
        const svcHeaders = {
          'apikey': svcKey,
          'Authorization': `Bearer ${svcKey}`,
          'Content-Type': 'application/json',
          'Prefer': 'return=minimal',
        };
        const callerName = cleanText(
          participants.find((p) => p.identity === caller.identity)?.name || caller.identity, 80);
        const targetName = cleanText(targetP?.name || target, 80);
        const wMatch = roomName.match(/(?:^|-)(materie|energie|vorhang|ursprung)(?:-|$)/);
        const audit = async (act, details) => {
          if (!svcKey) return;
          try {
            await fetch(`${SUPABASE_URL}/rest/v1/admin_audit_log`, {
              method: 'POST',
              headers: svcHeaders,
              body: JSON.stringify({
                admin_username: `live:${callerName}`,
                action: act,
                target_identity: target || null,
                target_username: targetName || null,
                room_name: roomName,
                world: wMatch ? wMatch[1] : null,
                details: { ...details, by_identity: caller.identity, as: isLeader ? 'leader' : 'admin' },
              }),
            });
          } catch (_) { /* never blocks the action */ }
        };

        if (action === 'turn') {
          const current = await roomMetadataOf(
            (rpc, payload) => fetch(twirp(rpc), { method: 'POST', headers: lkHeaders, body: JSON.stringify(payload) }),
            roomName);
          const r = await fetch(twirp('UpdateRoomMetadata'), {
            method: 'POST',
            headers: lkHeaders,
            body: JSON.stringify({ room: roomName, metadata: withTurn(current, target) }),
          });
          if (!r.ok) return jsonResponse({ error: 'Das hat nicht geklappt. Bitte noch einmal.' }, 502);
          return jsonResponse({ success: true, action, identity: target });
        }

        if (action === 'report') {
          if (!svcKey) return jsonResponse({ error: 'Melden ist gerade nicht möglich.' }, 503);
          const reason = cleanText(body.reason, 500);
          const r = await fetch(`${SUPABASE_URL}/rest/v1/user_reports`, {
            method: 'POST',
            headers: svcHeaders,
            body: JSON.stringify({
              user_id: accountIdOf(caller.identity),
              username: callerName,
              type: 'voice',
              severity: 'high',
              title: `Meldung aus dem Live: ${targetName}`.slice(0, 200),
              body: reason || null,
              target_id: accountIdOf(target),
              context: { room: roomName, world: wMatch ? wMatch[1] : null, target_name: targetName },
            }),
          });
          if (!r.ok) return jsonResponse({ error: 'Die Meldung kam nicht an. Bitte noch einmal.' }, 502);
          return jsonResponse({ success: true, action, identity: target });
        }

        if (action === 'kick') {
          const r = await removeAndBan(env, livekitUrl, adminJwt, roomName, target, caller.identity);
          if (r.banFailed) return jsonResponse({ error: BAN_SAVE_FAILED }, 503);
          if (!r.ok) return jsonResponse({ error: 'Entfernen hat nicht geklappt. Bitte noch einmal.' }, 502);
          await audit('livekit_kick', { minutes: BAN_MINUTES });
          return jsonResponse({ success: true, action, identity: target });
        }

        // mute / unmute: stop the current track and the right to publish.
        const muting = action === 'mute';
        const audioTrack = (targetP.tracks || []).find((t) => t.type === 'AUDIO' || t.type === 0);
        if (audioTrack && audioTrack.sid) {
          const r = await fetch(twirp('MutePublishedTrack'), {
            method: 'POST',
            headers: lkHeaders,
            body: JSON.stringify({ room: roomName, identity: target, track_sid: audioTrack.sid, muted: muting }),
          });
          if (!r.ok) return jsonResponse({ error: 'Stummschalten hat nicht geklappt.' }, 502);
        }
        const upd = await fetch(twirp('UpdateParticipant'), {
          method: 'POST',
          headers: lkHeaders,
          body: JSON.stringify({
            room: roomName,
            identity: target,
            permission: publishPermission(targetP.permission, !muting),
          }),
        });
        if (!upd.ok) return jsonResponse({ error: 'Stummschalten hat nicht geklappt.' }, 502);
        await storeLiveMute(env, roomName, target, muting, caller.identity,
          inPrivate ? rank === rankOf('root') : isAdmin);
        await storeLiveJoin(env, roomName, target, speakFields(!muting));
        await audit(muting ? 'livekit_mute' : 'livekit_unmute', {});
        return jsonResponse({ success: true, action, identity: target });
      } catch (e) {
        return errorResponse('Das hat nicht geklappt. Bitte noch einmal.');
      }
    }

    // ── Voice-Session Tracking ────────────────────────────────
    // POST /api/voice/session/join   { roomName, world, userId, username, displayName }
    // POST /api/voice/session/leave  { sessionId }
    // GET  /api/voice/sessions?world=materie  → aktive Sessions

    if (path === '/api/voice/session/join' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const { roomName, world, userId, username, displayName } = body;
        if (!roomName || !world) return errorResponse('roomName + world erforderlich', 400);
        // Who is live in a private room is nobody else's business.
        if (isPrivateLive(roomName)) return jsonResponse({ status: 'private' });

        const anonKey = env.SUPABASE_ANON_KEY || '';
        const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;

        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/voice_sessions`,
          {
            method: 'POST',
            headers: {
              'apikey': anonKey,
              'Authorization': `Bearer ${serviceKey}`,
              'Content-Type': 'application/json',
              'Prefer': 'return=representation',
            },
            body: JSON.stringify({
              room_name: roomName,
              world,
              user_id: userId || null,
              username: username || 'Unbekannt',
              display_name: displayName || username || 'Unbekannt',
              is_active: true,
            }),
          }
        );
        const data = await res.json().catch(() => []);
        return jsonResponse(Array.isArray(data) ? data[0] : data);
      } catch (e) {
        return errorResponse(`Session-Join-Fehler: ${e.message}`);
      }
    }

    if (path === '/api/voice/session/leave' && method === 'POST') {
      try {
        const body = await request.json().catch(() => ({}));
        const { sessionId, userId, roomName } = body;

        const anonKey = env.SUPABASE_ANON_KEY || '';
        const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || anonKey;

        // Session per ID oder per userId+roomName beenden
        let queryStr = sessionId
          ? `id=eq.${encodeURIComponent(sessionId)}`
          : `user_id=eq.${encodeURIComponent(userId)}&room_name=eq.${encodeURIComponent(roomName)}&is_active=eq.true`;

        await fetch(
          `${SUPABASE_URL}/rest/v1/voice_sessions?${queryStr}`,
          {
            method: 'PATCH',
            headers: {
              'apikey': anonKey,
              'Authorization': `Bearer ${serviceKey}`,
              'Content-Type': 'application/json',
              'Prefer': 'return=minimal',
            },
            body: JSON.stringify({ is_active: false, left_at: new Date().toISOString() }),
          }
        );
        return jsonResponse({ status: 'left' });
      } catch (e) {
        return errorResponse(`Session-Leave-Fehler: ${e.message}`);
      }
    }

    if (path === '/api/voice/sessions' && method === 'GET') {
      try {
        const world = url.searchParams.get('world') || '';
        const anonKey = env.SUPABASE_ANON_KEY || '';
        const worldFilter = world ? `&world=eq.${encodeURIComponent(world)}` : '';
        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/voice_sessions?is_active=eq.true${worldFilter}&select=id,room_name,world,username,display_name,joined_at&order=joined_at.desc`,
          { headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` } }
        );
        const data = await res.json().catch(() => []);
        return jsonResponse(data);
      } catch (e) {
        return errorResponse(`Session-List-Fehler: ${e.message}`);
      }
    }

    // ── Presence: online users (for livestream invite picker) ──
    // GET /api/presence/online?exclude=<user_id>
    // Returns app users with last_seen_at within the last 15 minutes.
    if (path === '/api/presence/online' && method === 'GET') {
      try {
        const anonKey = env.SUPABASE_ANON_KEY || '';
        const excludeId = url.searchParams.get('exclude') || '';
        const cutoff = new Date(Date.now() - 15 * 60 * 1000).toISOString();
        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/profiles?select=id,username,display_name,avatar_url,last_seen_at` +
            `&last_seen_at=gte.${encodeURIComponent(cutoff)}` +
            `&order=last_seen_at.desc&limit=80`,
          { headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` } }
        );
        const rows = await res.json().catch(() => []);
        const safe = Array.isArray(rows) ? rows : [];
        // One row per person, only people with a name of their own.
        const seen = new Set();
        const users = safe
          .filter((p) => String(p.id) !== excludeId && hasOwnName(p.username, p.display_name))
          .filter((p) => !seen.has(p.id) && seen.add(p.id))
          .slice(0, 50)
          .map((p) => ({
            user_id: p.id,
            username: personLabel(p.username, p.display_name),
            avatar_url: p.avatar_url || null,
            last_seen: p.last_seen_at || null,
          }));
        return jsonResponse({ users, count: users.length });
      } catch (e) {
        return jsonResponse({ users: [], count: 0 });
      }
    }

    // ── LiveKit invite: push notification to selected users ────
    const INVITE_MAX_TARGETS = 20;
    // POST /api/livekit/invite
    // Body: { from_name, room_name, world, target_user_ids: [...] }
    if (path === '/api/livekit/invite' && method === 'POST') {
      const serviceKey = env.SUPABASE_SERVICE_ROLE_KEY || '';
      const anonKey = env.SUPABASE_ANON_KEY || '';
      const pushAuth = serviceKey
        ? { 'apikey': serviceKey, 'Authorization': `Bearer ${serviceKey}` }
        : { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` };
      if (!serviceKey) return errorResponse('SERVICE_ROLE_KEY required', 500);
      try {
        // The sender is the verified caller; the shown name comes from the profile.
        const actor = await resolveActor(request, env);
        if (!actor) return errorResponse('Bitte melde dich neu an.', 401, 'auth_required');
        if (!(await allowed(env.INVITE_LIMITER, `inv:${actor.uid}`))) {
          return errorResponse('Zu viele Einladungen. Bitte kurz warten.', 429);
        }
        const body = await request.json().catch(() => null);
        if (!body || typeof body !== 'object') return errorResponse('Ungültige Anfrage.', 400);
        const fromName = String(actor.profile?.display_name || actor.username || 'Jemand').slice(0, 60);
        const roomName = (body?.room_name || '').toString().trim().slice(0, 120);
        const world = ['materie', 'energie', 'vorhang', 'ursprung'].includes(body?.world) ? body.world : '';
        const targetIds = [...new Set((Array.isArray(body?.target_user_ids) ? body.target_user_ids : [])
          .map((id) => String(id || '').trim())
          .filter((id) => UUID_RE.test(id) || /^user_[0-9a-z_]{4,80}$/i.test(id)))];
        if (isPrivateLive(roomName)) {
          return errorResponse('In einen privaten Raum lädst du im Raum selbst ein.', 403);
        }
        if (!roomName || targetIds.length === 0) {
          return errorResponse('room_name and target_user_ids required', 400);
        }
        if (targetIds.length > INVITE_MAX_TARGETS) {
          return errorResponse(`Höchstens ${INVITE_MAX_TARGETS} Personen auf einmal einladen.`, 400);
        }
        // Build one notification_queue row per target. Mirror send-to-user:
        // legacy 'user_' ids use legacy_user_id, UUIDs use user_id.
        const rows = targetIds.map((id) => {
          const base = {
            title: '🎙️ Live-Einladung',
            body: `${fromName} lädt dich in einen Live-Call ein`,
            data: { type: 'livekit_invite', room_name: roomName, world, from_name: fromName, from_user_id: actor.uid },
            status: 'pending',
          };
          return id.startsWith('user_')
            ? { legacy_user_id: id, ...base }
            : { user_id: id, ...base };
        });
        const ins = await fetch(
          `${SUPABASE_URL}/rest/v1/notification_queue`,
          {
            method: 'POST',
            headers: { ...pushAuth, 'Content-Type': 'application/json', 'Prefer': 'return=minimal' },
            body: JSON.stringify(rows),
          }
        );
        if (!ins.ok) {
          console.error('livekit invite enqueue', ins.status);
          return errorResponse('Die Einladung konnte nicht verschickt werden.', 502);
        }
        // Immediate dispatch.
        try {
          await dispatchPushQueue(env, pushAuth);
        } catch (_) {}
        return jsonResponse({ success: true, invited: targetIds.length });
      } catch (e) {
        console.error('livekit invite', e?.message);
        return errorResponse('Die Einladung konnte nicht verschickt werden.', 500);
      }
    }

    // ── Nutzer-Suche fuer Einladungssheet ─────────────────────
    // GET /api/users/search?q=<query>&limit=20
    // Gibt Nutzerliste zurueck (gefiltert nach Username-Prefix, case-insensitive).
    if (path === '/api/users/search' && method === 'GET') {
      try {
        const q = (url.searchParams.get('q') || '').trim();
        const lim = clampInt(url.searchParams.get('limit'), 20, 1, 50);
        const anonKey = env.SUPABASE_ANON_KEY || '';
        // Search the chosen name too, not only the account name. Characters
        // that PostgREST reads as syntax are dropped from the query.
        const term = q.replace(/[,()*\\:."']/g, ' ').trim().slice(0, 40);
        const filter = term.length >= 1
          ? `&or=${encodeURIComponent(`(username.ilike.${term}*,display_name.ilike.${term}*)`)}`
          : '';
        const res = await fetch(
          `${SUPABASE_URL}/rest/v1/profiles?select=id,username,display_name,avatar_url,last_seen_at${filter}&order=username.asc&limit=${Math.min(lim * 2, 100)}`,
          { headers: { 'apikey': anonKey, 'Authorization': `Bearer ${anonKey}` } }
        );
        const rows = await res.json().catch(() => []);
        const safe = Array.isArray(rows) ? rows : [];
        const now = Date.now();
        const seen = new Set();
        const users = safe
          .filter((p) => !String(p.id).startsWith('00000000-')) // accounts of the app itself
          .filter((p) => hasOwnName(p.username, p.display_name))
          .filter((p) => !seen.has(p.id) && seen.add(p.id))
          .slice(0, lim)
          .map(p => ({
          user_id: p.id,
          username: personLabel(p.username, p.display_name),
          avatar_url: p.avatar_url || null,
          is_online: p.last_seen_at
            ? (now - new Date(p.last_seen_at).getTime()) < 15 * 60 * 1000
            : false,
        }));
        return jsonResponse({ users, count: users.length });
      } catch (e) {
        return jsonResponse({ users: [], count: 0 });
      }
    }
    return NO_MATCH;
}
