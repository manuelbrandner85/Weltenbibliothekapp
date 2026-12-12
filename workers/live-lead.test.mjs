// Run: node --test workers/live-lead.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import {
  guestIdentity, isGuestIdentity, pickLeader, roomAdminJwt, turnMetadata, verifyLiveToken, verifyWebhook,
} from './src/lib/live_lead.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const SECRET = 'test-secret-1234567890';
const ROOM = 'wb-materie-live';

// A token shaped like the one /api/livekit/token signs.
async function liveToken(identity, room = ROOM, { secret = SECRET, exp } = {}) {
  const enc = new TextEncoder();
  const b64 = (bytes) => btoa(String.fromCharCode(...bytes))
    .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
  const now = Math.floor(Date.now() / 1000);
  const h = b64(enc.encode(JSON.stringify({ alg: 'HS256', typ: 'JWT' })));
  const p = b64(enc.encode(JSON.stringify({
    iss: 'key', sub: identity, nbf: now, exp: exp ?? now + 3600,
    video: { roomJoin: true, room },
  })));
  const key = await crypto.subtle.importKey('raw', enc.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(`${h}.${p}`));
  return `${h}.${p}.${b64(new Uint8Array(sig))}`;
}

test('token check: right secret, room and time only', async () => {
  const t = await liveToken('anna');
  assert.deepEqual(await verifyLiveToken(t, SECRET), { identity: 'anna', room: ROOM });
  assert.equal(await verifyLiveToken(t, 'other-secret'), null);
  assert.equal(await verifyLiveToken(await liveToken('anna', ROOM, { exp: 10 }), SECRET), null);
  assert.equal(await verifyLiveToken('a.b.c', SECRET), null);
  assert.equal(await verifyLiveToken(null, SECRET), null);
  // Changed payload with the old signature fails.
  const [h, , s] = t.split('.');
  const forged = Buffer.from(JSON.stringify({ sub: 'boss', exp: 9e9, video: { roomJoin: true, room: ROOM } }))
    .toString('base64url');
  assert.equal(await verifyLiveToken(`${h}.${forged}.${s}`, SECRET), null);
});

test('admin jwt can be checked with the same secret', async () => {
  const jwt = await roomAdminJwt('key', SECRET, ROOM, 'lead-service');
  assert.equal(jwt.split('.').length, 3);
});

test('leader is the longest present, hidden helpers never lead', () => {
  assert.equal(pickLeader([
    { identity: 'cem', joined_at: '200' },
    { identity: 'rec', joined_at: '10', permission: { hidden: true } },
    { identity: 'anna', joined_at: '100' },
    { identity: 'bea', joined_at: '100' },
  ]), 'anna');
  assert.equal(pickLeader([]), null);
  assert.equal(pickLeader(null), null);
});

test('turn metadata', () => {
  assert.equal(JSON.parse(turnMetadata('cem', 5)).turn, 'cem');
  assert.equal(JSON.parse(turnMetadata('')).turn, '');
});

const ENV = {
  LIVEKIT_API_KEY: 'key',
  LIVEKIT_API_SECRET: SECRET,
  LIVEKIT_URL: 'wss://lk.example',
  SUPABASE_SERVICE_ROLE_KEY: 'svc',
};
const PEOPLE = [
  { identity: 'anna', name: 'Anna', joined_at: '100', tracks: [{ type: 'AUDIO', sid: 'TR_a' }] },
  { identity: 'cem', name: 'Cem', joined_at: '200', tracks: [{ type: 'AUDIO', sid: 'TR_c' }], permission: {} },
];

function fakeLivekit() {
  const calls = [];
  globalThis.fetch = async (url, init = {}) => {
    calls.push({ url: String(url), body: init.body ? JSON.parse(init.body) : null });
    if (String(url).endsWith('/ListParticipants')) {
      return new Response(JSON.stringify({ participants: PEOPLE }), { status: 200 });
    }
    return new Response('{}', { status: 200 });
  };
  return calls;
}

const lead = async (body) => {
  const r = await worker.fetch(new Request('https://api.example/api/livekit/lead', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  }), ENV, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
};

test('someone who does not lead is refused', async () => {
  const calls = fakeLivekit();
  const r = await lead({ token: await liveToken('cem'), action: 'kick', identity: 'anna' });
  assert.equal(r.status, 403);
  assert.ok(!calls.some((c) => c.url.endsWith('/RemoveParticipant')));
});

test('a bad token is refused before LiveKit is asked', async () => {
  const calls = fakeLivekit();
  const r = await lead({ token: await liveToken('anna', ROOM, { secret: 'x' }), action: 'kick', identity: 'cem' });
  assert.equal(r.status, 401);
  assert.equal(calls.length, 0);
});

test('the leader removes someone and the ban is stored', async () => {
  const calls = fakeLivekit();
  const r = await lead({ token: await liveToken('anna'), action: 'kick', identity: 'cem' });
  assert.equal(r.status, 200);
  const rm = calls.find((c) => c.url.endsWith('/RemoveParticipant'));
  assert.deepEqual(rm.body, { room: ROOM, identity: 'cem' });
  const ban = calls.find((c) => c.url.includes('/live_room_bans'));
  assert.equal(ban.body.identity, 'cem');
  assert.equal(ban.body.room_name, ROOM);
});

test('the room comes from the token, not from the request', async () => {
  const calls = fakeLivekit();
  await lead({ token: await liveToken('anna'), action: 'mute', identity: 'cem', roomName: 'wb-vorhang-live' });
  const mute = calls.find((c) => c.url.endsWith('/MutePublishedTrack'));
  assert.equal(mute.body.room, ROOM);
  assert.equal(mute.body.track_sid, 'TR_c');
  const upd = calls.find((c) => c.url.endsWith('/UpdateParticipant'));
  assert.equal(upd.body.permission.can_publish, false);
});

test('turn goes into room metadata, report into user_reports', async () => {
  const calls = fakeLivekit();
  assert.equal((await lead({ token: await liveToken('anna'), action: 'turn', identity: 'cem' })).status, 200);
  const meta = calls.find((c) => c.url.endsWith('/UpdateRoomMetadata'));
  assert.equal(JSON.parse(meta.body.metadata).turn, 'cem');
  assert.equal((await lead({ token: await liveToken('anna'), action: 'report', identity: 'cem', reason: 'x'.repeat(900) })).status, 200);
  const rep = calls.find((c) => c.url.includes('/user_reports'));
  assert.equal(rep.body.type, 'voice');
  assert.equal(rep.body.body.length, 500);
});

test('unknown action and unknown person', async () => {
  fakeLivekit();
  assert.equal((await lead({ token: await liveToken('anna'), action: 'ban', identity: 'cem' })).status, 400);
  assert.equal((await lead({ token: await liveToken('anna'), action: 'mute', identity: 'nobody' })).status, 404);
  assert.equal((await lead({ token: await liveToken('anna'), action: 'mute', identity: 'anna' })).status, 400);
});

// ── Tighter checks: guests, team members, join, webhook ──────────────────

const LEAD_UUID = '11111111-1111-4111-8111-111111111111';
const MOD_UUID = '22222222-2222-4222-8222-222222222222';

// LiveKit plus Supabase answers chosen per test.
function fakeAll({ people = PEOPLE, roles = {}, mutes = [], bans = [], user = null, joins = [], banWriteOk = true, joinWriteOk = true } = {}) {
  const calls = [];
  globalThis.fetch = async (url, init = {}) => {
    const u = String(url);
    let body = null;
    try { body = init.body ? JSON.parse(init.body) : null; } catch (_) { body = init.body; }
    calls.push({ url: u, method: init.method || 'GET', body });
    const json = (v) => new Response(JSON.stringify(v), { status: 200 });
    if (u.endsWith('/ListParticipants')) return json({ participants: people });
    if (u.includes('/auth/v1/user')) return user ? json(user) : new Response('{}', { status: 401 });
    if (u.includes('/rest/v1/profiles?username=eq.')) {
      return json([{ id: MOD_UUID, role: 'moderator', is_banned: false, username: 'teamchef' }]);
    }
    if (u.includes('/rest/v1/profiles?id=eq.')) {
      const id = decodeURIComponent(u.split('id=eq.')[1].split('&')[0]);
      return json(roles[id] ? [{ role: roles[id] }] : []);
    }
    if (u.includes('/rest/v1/live_room_mutes') && (init.method || 'GET') === 'GET') {
      const q = decodeURIComponent(u);
      return json(mutes.filter((m) => !m.identity || q.includes(`identity=eq.${m.identity}&`)));
    }
    if (u.includes('/rest/v1/live_room_bans') && (init.method || 'GET') === 'GET') {
      // Ban rows match by identity or address, as the query asks.
      const q = decodeURIComponent(u);
      return json(bans.filter((b) => !b.identity || q.includes(`identity.eq.${b.identity}`)
        || q.includes(`identity=eq.${b.identity}`) || (b.ip_hash && q.includes(`ip_hash.eq.${b.ip_hash}`))
        || (!q.includes('identity=eq.') && !q.includes('identity.eq.'))));
    }
    if (u.includes('/rest/v1/live_room_bans') && init.method === 'POST' && !banWriteOk) {
      return new Response('{"message":"down"}', { status: 500 });
    }
    if (u.includes('/rest/v1/live_room_joins') && (init.method || 'GET') === 'GET') {
      // Join rows match by identity (one or a list) and by address.
      const q = decodeURIComponent(u);
      const inList = /identity=in\.\(([^)]*)\)/.exec(q);
      return json(joins.filter((j) => (!j.identity
          || (inList ? inList[1].split(',').includes(`"${j.identity}"`)
            : (!q.includes('identity=eq.') || q.includes(`identity=eq.${j.identity}&`))))
        && (!q.includes('ip_hash=eq.') || q.includes(`ip_hash=eq.${j.ip_hash}&`))));
    }
    if (u.includes('/rest/v1/live_room_joins') && init.method === 'POST' && !joinWriteOk) {
      return new Response('{"message":"down"}', { status: 500 });
    }
    return json({});
  };
  return calls;
}

test('guests never lead, even when they came first', async () => {
  assert.equal(pickLeader([
    { identity: 'guest-aa', joined_at: '1' },
    { identity: 'anna', joined_at: '100' },
  ]), 'anna');
  fakeAll({ people: [
    { identity: 'guest-aa', name: 'Gast', joined_at: '1' },
    { identity: 'cem', name: 'Cem', joined_at: '200', tracks: [] },
  ] });
  const r = await lead({ token: await liveToken('guest-aa'), action: 'kick', identity: 'cem' });
  assert.equal(r.status, 403);
});

test('a leader does not remove or mute team members', async () => {
  const people = [
    { identity: LEAD_UUID, name: 'Lea', joined_at: '100' },
    { identity: MOD_UUID, name: 'Mod', joined_at: '200', tracks: [{ type: 'AUDIO', sid: 'TR_m' }] },
  ];
  for (const action of ['kick', 'mute', 'unmute']) {
    const calls = fakeAll({ people, roles: { [MOD_UUID]: 'moderator' } });
    const r = await lead({ token: await liveToken(LEAD_UUID), action, identity: MOD_UUID });
    assert.equal(r.status, 403, action);
    assert.ok(!calls.some((c) => /RemoveParticipant|MutePublishedTrack|UpdateParticipant/.test(c.url)));
  }
  // Reporting stays possible.
  fakeAll({ people, roles: { [MOD_UUID]: 'moderator' } });
  assert.equal((await lead({ token: await liveToken(LEAD_UUID), action: 'report', identity: MOD_UUID })).status, 200);
});

test('a mute by the team is lifted by the team only; mutes are stored', async () => {
  let calls = fakeAll({ mutes: [{ by_identity: 'team:x', by_staff: true }] });
  const r = await lead({ token: await liveToken('anna'), action: 'unmute', identity: 'cem' });
  assert.equal(r.status, 403);
  assert.ok(!calls.some((c) => c.url.endsWith('/UpdateParticipant')));

  calls = fakeAll();
  assert.equal((await lead({ token: await liveToken('anna'), action: 'mute', identity: 'cem' })).status, 200);
  const stored = calls.find((c) => c.url.includes('/live_room_mutes') && c.method === 'POST');
  assert.equal(stored.body.identity, 'cem');
  assert.equal(stored.body.by_identity, 'anna');
  assert.equal(stored.body.by_staff, false);

  calls = fakeAll({ mutes: [{ by_identity: 'anna', by_staff: false }] });
  assert.equal((await lead({ token: await liveToken('anna'), action: 'unmute', identity: 'cem' })).status, 200);
  assert.ok(calls.some((c) => c.url.includes('/live_room_mutes') && c.method === 'DELETE'));
});

// Fake rate limiter: allows [max] calls per key.
function limiter(max = 100) {
  const seen = new Map();
  return {
    seen,
    async limit({ key }) {
      seen.set(key, (seen.get(key) || 0) + 1);
      return { success: seen.get(key) <= max };
    },
  };
}
let guestLimiter = limiter();

const joinToken = async (body, headers = {}, ip = '203.0.113.7') => {
  const r = await worker.fetch(new Request('https://api.example/api/livekit/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'CF-Connecting-IP': ip, ...headers },
    body: JSON.stringify(body),
  }), { ...ENV, SUPABASE_ANON_KEY: 'anon', LIVE_GUEST_LIMITER: guestLimiter }, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
};

const claimsOf = (t) => JSON.parse(Buffer.from(t.split('.')[1], 'base64url').toString());

test('join tokens are short and guest identities come from the server', async () => {
  fakeAll();
  const r = await joinToken({ roomName: ROOM, clientGuestId: 'device-key-123456' });
  assert.equal(r.status, 200);
  const c = claimsOf(r.body.token);
  assert.equal(c.sub, await guestIdentity(SECRET, 'device-key-123456'));
  assert.notEqual(c.sub, 'guest-device-key-123456');
  assert.ok(c.exp - c.nbf <= 900);
  // Another guest key gives another identity.
  const r2 = await joinToken({ roomName: ROOM, clientGuestId: 'device-key-999999' });
  assert.notEqual(claimsOf(r2.body.token).sub, c.sub);
});

test('a removed person gets no new token, team members do', async () => {
  fakeAll({ bans: [{ until: '2999-01-01' }] });
  assert.equal((await joinToken({ roomName: ROOM, clientGuestId: 'device-key-123456' })).status, 403);

  fakeAll({ bans: [{ until: '2999-01-01' }], user: { id: MOD_UUID }, roles: { [MOD_UUID]: 'admin' } });
  const r = await joinToken({ roomName: ROOM }, { Authorization: 'Bearer user-token' });
  assert.equal(r.status, 200);
  assert.equal(claimsOf(r.body.token).sub, MOD_UUID);
});

async function webhookAuth(raw, secret = SECRET) {
  const enc = new TextEncoder();
  const b64 = (bytes) => btoa(String.fromCharCode(...bytes))
    .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
  const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', enc.encode(raw)));
  const now = Math.floor(Date.now() / 1000);
  const h = b64(enc.encode(JSON.stringify({ alg: 'HS256', typ: 'JWT' })));
  const p = b64(enc.encode(JSON.stringify({
    iss: 'key', nbf: now, exp: now + 300, sha256: btoa(String.fromCharCode(...digest)),
  })));
  const key = await crypto.subtle.importKey('raw', enc.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(`${h}.${p}`));
  return `${h}.${p}.${b64(new Uint8Array(sig))}`;
}

const hook = async (raw, auth) => {
  const r = await worker.fetch(new Request('https://api.example/api/livekit/webhook', {
    method: 'POST',
    headers: { 'Content-Type': 'application/webhook+json', Authorization: auth },
    body: raw,
  }), ENV, { waitUntil() {} });
  return r.status;
};

test('webhook: removed people are sent out again when they join', async () => {
  const raw = JSON.stringify({
    event: 'participant_joined', room: { name: ROOM }, participant: { identity: 'cem' },
  });
  assert.ok(await verifyWebhook(await webhookAuth(raw), raw, SECRET));
  assert.equal(await verifyWebhook(await webhookAuth(raw), raw + ' ', SECRET), false);

  let calls = fakeAll({ bans: [{ until: '2999-01-01' }] });
  assert.equal(await hook(raw, await webhookAuth(raw, 'wrong')), 401);
  assert.ok(!calls.some((c) => c.url.endsWith('/RemoveParticipant')));

  calls = fakeAll({ bans: [{ until: '2999-01-01' }] });
  assert.equal(await hook(raw, await webhookAuth(raw)), 200);
  const rm = calls.find((c) => c.url.endsWith('/RemoveParticipant'));
  assert.deepEqual(rm.body, { room: ROOM, identity: 'cem' });

  calls = fakeAll({ bans: [] });
  assert.equal(await hook(raw, await webhookAuth(raw)), 200);
  assert.ok(!calls.some((c) => c.url.endsWith('/RemoveParticipant')));
});

test('a leader mute keeps a team mute a team mute', async () => {
  const calls = fakeAll({ mutes: [{ by_identity: 'team:x', by_staff: true }] });
  assert.equal((await lead({ token: await liveToken('anna'), action: 'mute', identity: 'cem' })).status, 200);
  assert.ok(!calls.some((c) => c.url.includes('/live_room_mutes') && c.method === 'POST'));
});

test('a mute holds on rejoin: token without publish, webhook takes it away', async () => {
  fakeAll({ mutes: [{ by_identity: 'anna', by_staff: false }] });
  const r = await joinToken({ roomName: ROOM, clientGuestId: 'device-key-123456' });
  assert.equal(r.status, 200);
  assert.equal(claimsOf(r.body.token).video.canPublish, false);

  fakeAll();
  const free = await joinToken({ roomName: ROOM, clientGuestId: 'device-key-123456' });
  assert.equal(claimsOf(free.body.token).video.canPublish, true);

  const raw = JSON.stringify({
    event: 'participant_joined', room: { name: ROOM },
    participant: { identity: 'cem', permission: { canSubscribe: true, canPublish: true } },
  });
  const calls = fakeAll({ mutes: [{ by_identity: 'anna', by_staff: false }] });
  assert.equal(await hook(raw, await webhookAuth(raw)), 200);
  const upd = calls.find((c) => c.url.endsWith('/UpdateParticipant'));
  assert.equal(upd.body.permission.can_publish, false);
  assert.equal(upd.body.permission.can_subscribe, true);
  assert.equal(upd.body.permission.canPublish, undefined, 'one spelling only');
});

test('mutes are stored with an end time', async () => {
  const calls = fakeAll();
  await lead({ token: await liveToken('anna'), action: 'mute', identity: 'cem' });
  const stored = calls.find((c) => c.url.includes('/live_room_mutes') && c.method === 'POST');
  const hours = (Date.parse(stored.body.until) - Date.now()) / 3600000;
  assert.ok(hours > 1.9 && hours <= 2.01);
});

test('a kick by the team keeps the person out as well', async () => {
  const ADMIN_SECRET = 'admin-secret-xyz';
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey('raw', enc.encode(ADMIN_SECRET),
    { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const mac = [...new Uint8Array(await crypto.subtle.sign('HMAC', key, enc.encode('teamchef')))]
    .map((b) => b.toString(16).padStart(2, '0')).join('');
  const calls = fakeAll();
  const r = await worker.fetch(new Request('https://api.example/api/livekit/moderate', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'X-Admin-Username': 'teamchef', 'X-Admin-Token': mac },
    body: JSON.stringify({ roomName: ROOM, identity: 'cem', action: 'kick' }),
  }), { ...ENV, ADMIN_AUTH_SECRET: ADMIN_SECRET, SUPABASE_URL: 'https://db.example' }, { waitUntil() {} });
  assert.equal(r.status, 200);
  assert.ok(calls.some((c) => c.url.endsWith('/RemoveParticipant')));
  const ban = calls.find((c) => c.url.includes('/live_room_bans') && c.method === 'POST');
  assert.equal(ban.body.identity, 'cem');
  assert.equal(ban.body.by_identity, 'team:teamchef');
});

test('new guest identities are limited per address', async () => {
  fakeAll();
  guestLimiter = limiter(2);
  try {
    assert.equal((await joinToken({ roomName: ROOM, clientGuestId: 'key-aaaaaaaa1' })).status, 200);
    assert.equal((await joinToken({ roomName: ROOM, clientGuestId: 'key-aaaaaaaa2' })).status, 200);
    assert.equal((await joinToken({ roomName: ROOM, clientGuestId: 'key-aaaaaaaa3' })).status, 429);
    // Another address is counted on its own.
    assert.equal((await joinToken({ roomName: ROOM, clientGuestId: 'key-aaaaaaaa4' }, {}, '198.51.100.9')).status, 200);
  } finally {
    guestLimiter = limiter();
  }
});

test('a removed guest stays out with a new guest key from the same address', async () => {
  // The join stores the address hash; the kick copies it into the ban.
  let calls = fakeAll();
  await joinToken({ roomName: ROOM, clientGuestId: 'old-key-12345' });
  const join = calls.find((c) => c.url.includes('/live_room_joins') && c.method === 'POST');
  assert.match(join.body.ip_hash, /^[0-9a-f]{32}$/);
  assert.ok(!JSON.stringify(join.body).includes('203.0.113.7'), 'no plain address stored');

  calls = fakeAll({ bans: [{ identity: 'someone-else', ip_hash: join.body.ip_hash, until: '2999-01-01' }] });
  assert.equal((await joinToken({ roomName: ROOM, clientGuestId: 'new-key-67890' })).status, 403);
  // From another address the same new key gets in.
  fakeAll({ bans: [{ identity: 'someone-else', ip_hash: join.body.ip_hash, until: '2999-01-01' }] });
  assert.equal((await joinToken({ roomName: ROOM, clientGuestId: 'new-key-67890' }, {}, '198.51.100.9')).status, 200);
});

test('while a room has bans or mutes, new guests listen until allowed', async () => {
  fakeAll({ bans: [{ identity: 'someone-else', ip_hash: 'zzz', until: '2999-01-01' }] });
  const r = await joinToken({ roomName: ROOM, clientGuestId: 'quiet-key-1234' }, {}, '198.51.100.20');
  assert.equal(r.status, 200);
  assert.equal(claimsOf(r.body.token).video.canPublish, false);

  // Let speak by the leader: stored, next token may publish.
  const later = new Date(Date.now() + 3600e3).toISOString();
  fakeAll({ bans: [{ identity: 'someone-else', ip_hash: 'zzz', until: '2999-01-01' }], joins: [{ may_speak: true, may_speak_until: later }] });
  const r2 = await joinToken({ roomName: ROOM, clientGuestId: 'quiet-key-1234' }, {}, '198.51.100.20');
  assert.equal(claimsOf(r2.body.token).video.canPublish, true);

  // A permission to speak ends.
  const before = new Date(Date.now() - 1000).toISOString();
  fakeAll({ bans: [{ identity: 'someone-else', ip_hash: 'zzz', until: '2999-01-01' }], joins: [{ may_speak: true, may_speak_until: before }] });
  const r3 = await joinToken({ roomName: ROOM, clientGuestId: 'quiet-key-1234' }, {}, '198.51.100.20');
  assert.equal(claimsOf(r3.body.token).video.canPublish, false);

  const calls = fakeAll();
  assert.equal((await lead({ token: await liveToken('anna'), action: 'unmute', identity: 'cem' })).status, 200);
  const allow = calls.find((c) => c.url.includes('/live_room_joins') && c.method === 'POST');
  assert.equal(allow.body.may_speak, true);
  assert.ok(Date.parse(allow.body.may_speak_until) > Date.now());
});

test('no removal without a stored ban', async () => {
  const calls = fakeAll({ banWriteOk: false });
  const r = await lead({ token: await liveToken('anna'), action: 'kick', identity: 'cem' });
  assert.equal(r.status, 503);
  assert.match(r.body.error, /Sperre/);
  assert.ok(!calls.some((c) => c.url.endsWith('/RemoveParticipant')));
  // Ban first, then the removal.
  const ok = fakeAll();
  await lead({ token: await liveToken('anna'), action: 'kick', identity: 'cem' });
  const iBan = ok.findIndex((c) => c.url.includes('/live_room_bans') && c.method === 'POST');
  const iRm = ok.findIndex((c) => c.url.endsWith('/RemoveParticipant'));
  assert.ok(iBan >= 0 && iRm > iBan);
});

// ── One decision for token and join webhook ─────────────────────────────

const ANON_UUID = '33333333-3333-4333-8333-333333333333';
const ANON_ID = 'anon-' + ANON_UUID;
const RESTRICTED = [{ identity: 'someone-else', ip_hash: 'zzz', until: '2999-01-01' }];

test('anonymous accounts are treated like guests', async () => {
  guestLimiter = limiter(1);
  const anon = { id: ANON_UUID, is_anonymous: true };
  let calls = fakeAll({ user: anon });
  const first = await joinToken({ roomName: ROOM }, { Authorization: 'Bearer anon-user' }, '198.51.100.40');
  assert.equal(first.status, 200);
  // The mark sits in the identity the server signs.
  assert.equal(claimsOf(first.body.token).sub, ANON_ID);
  assert.equal(isGuestIdentity(ANON_ID), true);
  const stored = calls.find((c) => c.url.includes('/live_room_joins') && c.method === 'POST');
  // Limited per address like guests.
  assert.equal((await joinToken({ roomName: ROOM }, { Authorization: 'Bearer anon-user' }, '198.51.100.40')).status, 429);
  guestLimiter = limiter();

  // Listen first in a restricted room.
  fakeAll({ user: anon, bans: RESTRICTED });
  const r = await joinToken({ roomName: ROOM }, { Authorization: 'Bearer anon-user' }, '198.51.100.41');
  assert.equal(r.status, 200);
  assert.equal(claimsOf(r.body.token).video.canPublish, false);

  // Banned by address.
  calls = fakeAll({ user: anon, bans: [{ identity: 'other', ip_hash: stored.body.ip_hash, until: '2999-01-01' }] });
  assert.equal((await joinToken({ roomName: ROOM }, { Authorization: 'Bearer anon-user' }, '198.51.100.40')).status, 403);

  // No join record, no token.
  fakeAll({ user: anon, joinWriteOk: false });
  assert.equal((await joinToken({ roomName: ROOM }, { Authorization: 'Bearer anon-user' }, '198.51.100.43')).status, 503);
  fakeAll({ joinWriteOk: false });
  assert.equal((await joinToken({ roomName: ROOM, clientGuestId: 'device-key-777777' }, {}, '198.51.100.44')).status, 503);

  // A signed-in account is none of this.
  fakeAll({ user: { id: LEAD_UUID }, bans: RESTRICTED, joinWriteOk: false });
  const s = await joinToken({ roomName: ROOM }, { Authorization: 'Bearer real-user' }, '198.51.100.42');
  assert.equal(claimsOf(s.body.token).sub, LEAD_UUID);
  assert.equal(claimsOf(s.body.token).video.canPublish, true);
});

test('anonymous accounts never lead', async () => {
  assert.equal(pickLeader([
    { identity: ANON_ID, joined_at: '1' },
    { identity: LEAD_UUID, joined_at: '100' },
  ]), LEAD_UUID);
  fakeAll({ people: [
    { identity: ANON_ID, name: 'Anon', joined_at: '1' },
    { identity: 'cem', name: 'Cem', joined_at: '200', tracks: [] },
  ] });
  const r = await lead({ token: await liveToken(ANON_ID), action: 'kick', identity: 'cem' });
  assert.equal(r.status, 403);
});

test('webhook: same decision for guests and anonymous accounts', async () => {
  const joinedAs = (identity) => JSON.stringify({
    event: 'participant_joined', room: { name: ROOM },
    participant: { identity, permission: { can_publish: true } },
  });
  const guest = 'guest-' + 'a'.repeat(32);

  // Banned by address only.
  let raw = joinedAs(guest);
  let calls = fakeAll({
    joins: [{ identity: guest, ip_hash: 'h1' }],
    bans: [{ identity: 'other', ip_hash: 'h1', until: '2999-01-01' }],
  });
  assert.equal(await hook(raw, await webhookAuth(raw)), 200);
  assert.deepEqual(calls.find((c) => c.url.endsWith('/RemoveParticipant')).body, { room: ROOM, identity: guest });

  // Restricted room, not allowed yet: speaking taken away.
  raw = joinedAs(ANON_ID);
  calls = fakeAll({ joins: [{ identity: ANON_ID, ip_hash: 'h2' }], bans: RESTRICTED });
  assert.equal(await hook(raw, await webhookAuth(raw)), 200);
  const up = calls.find((c) => c.url.endsWith('/UpdateParticipant'));
  assert.equal(up.body.identity, ANON_ID);
  assert.equal(up.body.permission.can_publish, false);

  // Allowed until later: nothing to do.
  const later = new Date(Date.now() + 3600e3).toISOString();
  calls = fakeAll({ joins: [{ identity: ANON_ID, may_speak: true, may_speak_until: later }], bans: RESTRICTED });
  assert.equal(await hook(raw, await webhookAuth(raw)), 200);
  assert.ok(!calls.some((c) => /RemoveParticipant|UpdateParticipant/.test(c.url)));

  // Signed-in people in a restricted room keep speaking.
  raw = joinedAs(LEAD_UUID);
  calls = fakeAll({ joins: [{ identity: LEAD_UUID, ip_hash: 'h3' }], bans: RESTRICTED });
  assert.equal(await hook(raw, await webhookAuth(raw)), 200);
  assert.ok(!calls.some((c) => /RemoveParticipant|UpdateParticipant/.test(c.url)));
});

test('a kick takes the permission to speak and sends out the same address', async () => {
  const guests = Array.from({ length: 60 }, (_, i) => 'guest-' + String(i).padStart(32, '0'));
  const people = [
    ...PEOPLE,
    ...guests.map((identity, i) => ({ identity, name: 'G', joined_at: String(500 + i) })),
    { identity: 'guest-' + 'f'.repeat(32), name: 'Weg', joined_at: '900' },
  ];
  const calls = fakeAll({
    people,
    joins: [
      { identity: 'cem', ip_hash: 'h9' },
      ...guests.map((identity) => ({ identity, ip_hash: 'h9' })),
      { identity: 'guest-' + 'e'.repeat(32), ip_hash: 'h9' }, // not present any more
      { identity: 'guest-' + 'f'.repeat(32), ip_hash: 'other' },
    ],
  });
  assert.equal((await lead({ token: await liveToken('anna'), action: 'kick', identity: 'cem' })).status, 200);
  const iSpeak = calls.findIndex((c) => c.url.includes('/live_room_joins') && c.method === 'POST'
    && c.body?.may_speak === false);
  const removed = calls.filter((c) => c.url.endsWith('/RemoveParticipant')).map((c) => c.body.identity);
  const iRm = calls.findIndex((c) => c.url.endsWith('/RemoveParticipant'));
  assert.ok(iSpeak >= 0 && iSpeak < iRm);
  // All present guests from that address, no fixed cap; nobody else.
  assert.deepEqual(removed, ['cem', ...guests]);
});

test('team members stay team members as anonymous identity', async () => {
  const people = [
    { identity: LEAD_UUID, name: 'Lea', joined_at: '100' },
    { identity: ANON_ID, name: 'Mod', joined_at: '200', tracks: [{ type: 'AUDIO', sid: 'TR_a' }] },
  ];
  for (const action of ['kick', 'mute']) {
    const calls = fakeAll({ people, roles: { [ANON_UUID]: 'moderator' } });
    const r = await lead({ token: await liveToken(LEAD_UUID), action, identity: ANON_ID });
    assert.equal(r.status, 403, action);
    assert.ok(!calls.some((c) => /RemoveParticipant|MutePublishedTrack|UpdateParticipant/.test(c.url)));
  }
});

test('bans and mutes follow the account when it is upgraded', async () => {
  const people = [
    { identity: LEAD_UUID, name: 'Lea', joined_at: '100' },
    { identity: ANON_ID, name: 'Anon', joined_at: '200', tracks: [{ type: 'AUDIO', sid: 'TR_a' }] },
  ];
  // Kick: the ban is stored for the account.
  let calls = fakeAll({ people });
  assert.equal((await lead({ token: await liveToken(LEAD_UUID), action: 'kick', identity: ANON_ID })).status, 200);
  const ban = calls.find((c) => c.url.includes('/live_room_bans') && c.method === 'POST');
  assert.equal(ban.body.identity, ANON_UUID);
  // Upgraded account (no longer anonymous): the ban still holds.
  const bans = [{ identity: ban.body.identity, until: '2999-01-01' }];
  fakeAll({ user: { id: ANON_UUID }, bans });
  assert.equal((await joinToken({ roomName: ROOM }, { Authorization: 'Bearer upgraded' }, '198.51.100.50')).status, 403);
  // And for the anonymous identity itself (webhook).
  const raw = JSON.stringify({ event: 'participant_joined', room: { name: ROOM }, participant: { identity: ANON_ID } });
  calls = fakeAll({ bans });
  assert.equal(await hook(raw, await webhookAuth(raw)), 200);
  assert.ok(calls.some((c) => c.url.endsWith('/RemoveParticipant')));

  // Mute: stored for the account, holds after the upgrade.
  calls = fakeAll({ people });
  assert.equal((await lead({ token: await liveToken(LEAD_UUID), action: 'mute', identity: ANON_ID })).status, 200);
  const mute = calls.find((c) => c.url.includes('/live_room_mutes') && c.method === 'POST');
  assert.equal(mute.body.identity, ANON_UUID);
  fakeAll({ user: { id: ANON_UUID }, mutes: [{ identity: ANON_UUID, by_identity: LEAD_UUID, by_staff: false }] });
  const t = await joinToken({ roomName: ROOM }, { Authorization: 'Bearer upgraded' }, '198.51.100.51');
  assert.equal(t.status, 200);
  assert.equal(claimsOf(t.body.token).video.canPublish, false);

  // Unmute removes both forms.
  calls = fakeAll({ people, mutes: [{ identity: ANON_UUID, by_identity: LEAD_UUID, by_staff: false }] });
  assert.equal((await lead({ token: await liveToken(LEAD_UUID), action: 'unmute', identity: ANON_ID })).status, 200);
  const del = calls.find((c) => c.url.includes('/live_room_mutes') && c.method === 'DELETE');
  assert.ok(decodeURIComponent(del.url).includes(`identity=in.("${ANON_UUID}","${ANON_ID}")`));
});
