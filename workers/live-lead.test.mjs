// Run: node --test workers/live-lead.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import { pickLeader, roomAdminJwt, turnMetadata, verifyLiveToken } from './src/lib/live_lead.js';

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
