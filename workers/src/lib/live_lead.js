// Who leads a live room, and the server side of what the leader may do.
//
// Every world has one fixed LiveKit room. The person who has been in it the
// longest opened it (or took over when the opener left) and leads it. The
// app shows the same rule, so everybody sees the same leader. Admins and
// moderators may act in every room as well (checked with their HMAC proof).
//
// The caller proves who they are with their own LiveKit token: we signed it,
// so its subject and room cannot be faked.

export const LEAD_ACTIONS = [
  'mute', 'unmute', 'kick', 'report', 'turn', 'stage', 'picture_small', 'picture_big',
];

// A removed person may come back after this time.
export const BAN_MINUTES = 30;

// Join tokens are short; the app renews them while it stays in the room.
export const JOIN_TOKEN_SECONDS = 900;

// Team roles: they are never removed or muted by a leader of the room.
export const STAFF_ROLES = ['root_admin', 'admin', 'moderator'];

export function isStaffRole(role) {
  return STAFF_ROLES.includes(String(role || ''));
}

/// Guests join without an account; anonymous accounts get the prefix
/// 'anon-'. Both identities are set by the server in the signed token, so
/// nobody can drop the mark. They never lead and listen first in rooms
/// with bans or mutes.
export const ANON_PREFIX = 'anon-';
/// The account behind a live identity: anonymous accounts without the
/// prefix. Profiles, bans and mutes use it, so they still hold when the
/// account is upgraded later.
export function accountIdOf(identity) {
  const id = typeof identity === 'string' ? identity : '';
  return id.startsWith(ANON_PREFIX) ? id.slice(ANON_PREFIX.length) : id;
}
export function isGuestIdentity(identity) {
  return typeof identity === 'string'
    && (identity.startsWith('guest-') || identity.startsWith(ANON_PREFIX));
}

export async function guestIdentity(secret, clientGuestId) {
  const key = await hmacKey(secret, 'sign');
  const mac = new Uint8Array(await crypto.subtle.sign(
    'HMAC', key, enc.encode(`guest:${clientGuestId}`)));
  let hex = '';
  for (const b of mac.slice(0, 16)) hex += b.toString(16).padStart(2, '0');
  return `guest-${hex}`;
}

const enc = new TextEncoder();

function b64urlBytes(bytes) {
  let s = '';
  for (const b of bytes) s += String.fromCharCode(b);
  return btoa(s).replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
}

function b64urlDecode(part) {
  const pad = '='.repeat((4 - (part.length % 4)) % 4);
  const bin = atob(part.replace(/-/g, '+').replace(/_/g, '/') + pad);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

async function hmacKey(secret, usage) {
  return crypto.subtle.importKey(
    'raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, [usage],
  );
}

/// Checks an HS256 token signed with [secret]. Returns its claims or null.
async function verifyJwt(token, secret, nowSec) {
  if (typeof token !== 'string' || !secret || token.length > 8192) return null;
  const parts = token.split('.');
  if (parts.length !== 3) return null;
  try {
    const key = await hmacKey(secret, 'verify');
    const ok = await crypto.subtle.verify(
      'HMAC', key, b64urlDecode(parts[2]), enc.encode(`${parts[0]}.${parts[1]}`),
    );
    if (!ok) return null;
    const header = JSON.parse(new TextDecoder().decode(b64urlDecode(parts[0])));
    if (header?.alg !== 'HS256') return null;
    const claims = JSON.parse(new TextDecoder().decode(b64urlDecode(parts[1])));
    if (typeof claims.exp !== 'number' || claims.exp < nowSec) return null;
    if (typeof claims.nbf === 'number' && claims.nbf > nowSec + 60) return null;
    return claims;
  } catch (_) {
    return null;
  }
}

/// Checks a LiveKit token we issued. Returns { identity, room } or null.
export async function verifyLiveToken(token, secret, nowSec = Math.floor(Date.now() / 1000)) {
  const claims = await verifyJwt(token, secret, nowSec);
  if (!claims) return null;
  try {
    const identity = typeof claims.sub === 'string' ? claims.sub : '';
    const room = typeof claims.video?.room === 'string' ? claims.video.room : '';
    if (!identity || !room || claims.video?.roomJoin !== true) return null;
    return { identity, room };
  } catch (_) {
    return null;
  }
}

/// Short-lived server token with admin rights on one room.
export async function roomAdminJwt(apiKey, apiSecret, room, sub, nowSec = Math.floor(Date.now() / 1000), grants = {}) {
  const header = b64urlBytes(enc.encode(JSON.stringify({ alg: 'HS256', typ: 'JWT' })));
  const payload = b64urlBytes(enc.encode(JSON.stringify({
    iss: apiKey,
    sub,
    nbf: nowSec,
    exp: nowSec + 300,
    video: { roomAdmin: true, room, ...grants },
  })));
  const key = await hmacKey(apiSecret, 'sign');
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(`${header}.${payload}`));
  return `${header}.${payload}.${b64urlBytes(new Uint8Array(sig))}`;
}

function joinedSeconds(p) {
  const n = Number(p?.joined_at ?? p?.joinedAt ?? 0);
  return Number.isFinite(n) && n > 0 ? n : Number.MAX_SAFE_INTEGER;
}

/// Checks a LiveKit webhook: the Authorization header is a token signed with
/// the API secret whose "sha256" claim is the base64 hash of the raw body.
export async function verifyWebhook(authHeader, bodyText, secret, nowSec = Math.floor(Date.now() / 1000)) {
  const token = String(authHeader || '').replace(/^Bearer\s+/i, '');
  const claims = await verifyJwt(token, secret, nowSec);
  if (!claims || typeof claims.sha256 !== 'string') return false;
  const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', enc.encode(bodyText)));
  let bin = '';
  for (const b of digest) bin += String.fromCharCode(b);
  return btoa(bin) === claims.sha256;
}

/// The leader: whoever signed in has been in the room the longest. Guests,
/// anonymous accounts and hidden helpers (recorder) never lead. Same rule
/// as liveLeader() in the app.
export function pickLeader(participants) {
  const list = (Array.isArray(participants) ? participants : [])
    .filter((p) => p && typeof p.identity === 'string' && p.identity
      && !isGuestIdentity(p.identity)
      && !p.permission?.hidden && !p.permission?.recorder);
  if (list.length === 0) return null;
  list.sort((a, b) => joinedSeconds(a) - joinedSeconds(b)
    || (a.identity < b.identity ? -1 : a.identity > b.identity ? 1 : 0));
  return list[0].identity;
}

/// Room metadata after "your turn". Only the server writes room metadata,
/// so the app can trust it.
export function turnMetadata(identity, nowMs = Date.now()) {
  return JSON.stringify(identity ? { turn: identity, turnAt: nowMs } : { turn: '' });
}

export function cleanText(v, max) {
  return String(v ?? '').replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F]/g, '').trim().slice(0, max);
}
