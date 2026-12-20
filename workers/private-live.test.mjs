// Run: node --test workers/private-live.test.mjs
// Rights in private rooms and their livestream, against a faked database
// and a faked LiveKit server.
import assert from 'node:assert/strict';
import { createHmac } from 'node:crypto';
import { test } from 'node:test';
import { isPrivateLive, privateLiveName, privateRoomIdOf } from './src/lib/private_live.js';
import { shownPictureId, withPictureSize, withStage, withTurn } from './src/lib/live_stage.js';
import { handleLivekitRoutes } from './src/routes/livekit.js';
import { handlePrivateRoomRoutes } from './src/routes/private_rooms.js';

const ORIGIN = 'https://api.test';
const ROOM = '33333333-3333-4333-8333-333333333333';
const LIVE = privateLiveName(ROOM);
const id = (n) => `${String(n).repeat(8)}-1111-4111-8111-111111111111`;
const ROOT = id(1), OWNER = id(2), MOD = id(3), MEMBER = id(4), OTHER = id(5), STAFF = id(6);
const LEVELS = { [ROOT]: 'root', [OWNER]: 'owner', [MOD]: 'moderator', [MEMBER]: 'member' };
const PIC = `${ORIGIN}/api/media/file/media/${MEMBER}/0f8fad5b-d9cb-469f-a165-70867728950e.jpg`;

const env = {
  SUPABASE_SERVICE_ROLE_KEY: 'svc', SUPABASE_ANON_KEY: 'anon',
  LIVEKIT_API_KEY: 'key', LIVEKIT_API_SECRET: 'secret', LIVEKIT_URL: 'wss://live.test',
};

const b64 = (v) => Buffer.from(v).toString('base64url');
function sign(claims) {
  const head = `${b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }))}.${b64(JSON.stringify(claims))}`;
  return `${head}.${createHmac('sha256', 'secret').update(head).digest('base64url')}`;
}
const now = () => Math.floor(Date.now() / 1000);
const liveToken = (who, room = LIVE) => sign({ sub: who, exp: now() + 600, video: { room, roomJoin: true } });

/** Fakes every request the routes make and records them. */
async function withWorld(run, { people = [ROOT, OWNER, MOD, MEMBER], metadata = '', mutes = [], uid } = {}) {
  const calls = [];
  const real = globalThis.fetch;
  globalThis.fetch = async (input, init = {}) => {
    const url = String(input?.url || input);
    const body = typeof init.body === 'string' ? JSON.parse(init.body) : null;
    calls.push({ url, method: init.method || 'GET', body });
    const json = (v, status = 200) => new Response(JSON.stringify(v), { status });
    if (url.includes('/auth/v1/user')) return uid ? json({ id: uid, role: 'authenticated', aud: 'authenticated' }) : json({}, 401);
    if (url.includes('/rest/v1/profiles')) {
      const who = [ROOT, OWNER, MOD, MEMBER, OTHER, STAFF].find((x) => url.includes(x));
      const role = who === ROOT ? 'root_admin' : who === STAFF ? 'moderator' : 'user';
      return json(who ? [{ id: who, username: 'name', role }] : []);
    }
    if (url.endsWith('/rpc/private_room_level')) return json(LEVELS[body.p_me] || null);
    if (url.endsWith('/rpc/private_room_live_enter')) {
      const level = LEVELS[body.p_me];
      return json(level
        ? { level, started: body.p_me === OWNER, name: 'Lesekreis', world: 'materie', others: [MOD, MEMBER] }
        : { error: 'In diesen Livestream dürfen nur Mitglieder des Raums.' });
    }
    if (url.includes('/rest/v1/live_room_mutes') && (init.method || 'GET') === 'GET') return json(mutes);
    if (url.includes('/ListParticipants')) {
      return json({ participants: people.map((p, i) => ({
        identity: p, name: p[0], joined_at: String(1000 + i), tracks: [],
        attributes: p === MEMBER ? { showPic: PIC } : {},
      })) });
    }
    if (url.includes('/ListRooms')) return json({ rooms: [{ metadata }] });
    return json(url.includes('/rest/v1/') && !url.includes('/rpc/') ? [] : {});
  };
  try {
    return { res: await run(), calls };
  } finally {
    globalThis.fetch = real;
  }
}

function post(path, body, headers = {}) {
  const url = new URL(ORIGIN + path);
  const req = new Request(url, {
    method: 'POST', headers: { 'Content-Type': 'application/json', ...headers }, body: JSON.stringify(body),
  });
  const route = path.startsWith('/api/private/') ? handlePrivateRoomRoutes : handleLivekitRoutes;
  return route(req, env, null, url, path, 'POST');
}
const lead = (who, action, identity, room) => post('/api/livekit/lead', { token: liveToken(who, room), action, identity });

test('room names', () => {
  assert.equal(LIVE, 'private_33333333333343338333333333333333');
  assert.equal(privateRoomIdOf(LIVE), ROOM);
  assert.equal(privateLiveName('x'), '');
  assert.equal(privateRoomIdOf('private_x'), null);
  assert.ok(isPrivateLive('private_x') && isPrivateLive('PRIVATE_x'));
  assert.ok(!isPrivateLive('wb-materie-live'));
});

test('only members and the main admin get a pass', async () => {
  for (const [who, level] of [[MEMBER, 'member'], [ROOT, 'root'], [MOD, 'moderator']]) {
    const { res, calls } = await withWorld(
      () => post('/api/livekit/token', { roomName: LIVE }, { Authorization: 'Bearer t' }), { uid: who });
    assert.equal(res.status, 200);
    const claims = JSON.parse(Buffer.from((await res.json()).token.split('.')[1], 'base64url'));
    assert.equal(claims.attributes.wbRole, level);
    assert.equal(claims.video.room, LIVE);
    assert.ok(!calls.some((c) => c.url.includes('notification_queue')), 'no notice for later people');
  }
  for (const who of [OTHER, STAFF]) {
    const { res } = await withWorld(
      () => post('/api/livekit/token', { roomName: LIVE }, { Authorization: 'Bearer t' }), { uid: who });
    assert.equal(res.status, 403);
  }
  const guest = await withWorld(() => post('/api/livekit/token', { roomName: LIVE, clientGuestId: 'abcdefgh1234' }));
  assert.equal(guest.res.status, 403);
  const broken = await withWorld(
    () => post('/api/livekit/token', { roomName: 'private_x' }, { Authorization: 'Bearer t' }), { uid: ROOT });
  assert.equal(broken.res.status, 403);
});

test('the first person live tells the other members', async () => {
  const { res, calls } = await withWorld(
    () => post('/api/livekit/token', { roomName: LIVE, displayName: 'Anna' }, { Authorization: 'Bearer t' }), { uid: OWNER, people: [] });
  assert.equal(res.status, 200);
  const note = calls.find((c) => c.url.includes('notification_queue') && c.method === 'POST');
  assert.deepEqual(note.body.map((n) => n.user_id), [MOD, MEMBER]);
  assert.equal(note.body[0].data.room_id, ROOM);
  const late = await withWorld(
    () => post('/api/livekit/token', { roomName: LIVE }, { Authorization: 'Bearer t' }), { uid: OWNER, people: [MEMBER] });
  assert.ok(!late.calls.some((c) => c.url.includes('notification_queue')), 'a running live is not announced again');
});

test('rank decides in the live: main admin, owner, moderator', async () => {
  const ok = [[ROOT, OWNER], [OWNER, MOD], [OWNER, MEMBER], [MOD, MEMBER]];
  const no = [[OWNER, ROOT], [MOD, OWNER], [MOD, ROOT], [MEMBER, MOD], [MEMBER, OWNER]];
  for (const [who, whom] of ok) {
    const { res, calls } = await withWorld(() => lead(who, 'kick', whom));
    assert.equal(res.status, 200, `${LEVELS[who]} removes ${LEVELS[whom]}`);
    assert.ok(calls.some((c) => c.url.includes('RemoveParticipant') && c.body.identity === whom));
  }
  for (const [who, whom] of no) {
    for (const action of ['kick', 'mute']) {
      const { res, calls } = await withWorld(() => lead(who, action, whom), { people: [MEMBER, MOD, OWNER, ROOT] });
      assert.equal(res.status, 403, `${LEVELS[who]} not on ${LEVELS[whom]}`);
      assert.ok(!calls.some((c) => c.url.includes('RemoveParticipant') || c.url.includes('UpdateParticipant')));
    }
  }
});

test('what the main admin muted stays muted for the owner', async () => {
  const mutes = [{ by_staff: true }];
  assert.equal((await withWorld(() => lead(OWNER, 'unmute', MEMBER), { mutes })).res.status, 403);
  assert.equal((await withWorld(() => lead(ROOT, 'unmute', MEMBER), { mutes })).res.status, 200);
});

test('pictures: made small by moderators, not by members', async () => {
  for (const who of [ROOT, OWNER, MOD]) {
    const { res, calls } = await withWorld(() => lead(who, 'picture_small', MEMBER), { metadata: '{"turn":"a"}' });
    assert.equal(res.status, 200);
    const m = JSON.parse(calls.find((c) => c.url.includes('UpdateRoomMetadata')).body.metadata);
    assert.deepEqual(m, { turn: 'a', smallPics: ['0f8fad5b-d9cb-469f-a165-70867728950e'] });
  }
  assert.equal((await withWorld(() => lead(MEMBER, 'picture_small', MEMBER))).res.status, 403);
  assert.equal((await withWorld(() => lead(OWNER, 'picture_small', MOD))).res.status, 404);
  // In a world the first person leads, but only the team makes pictures small.
  const world = await withWorld(() => lead(MEMBER, 'picture_small', MEMBER, 'wb-materie-live'), { people: [MEMBER, MOD] });
  assert.equal(world.res.status, 403);
});

test('picture ids and sizes', () => {
  const pic = '0f8fad5b-d9cb-469f-a165-70867728950e';
  assert.equal(shownPictureId(PIC), pic);
  for (const bad of ['', null, 'http://x/api/media/file/media/a/b.jpg', `${PIC}?x=1`, PIC.replace('.jpg', '.mp4'),
    PIC.replace('/media/file/media/', '/media/file/voice/')]) {
    assert.equal(shownPictureId(bad), '');
  }
  const small = withPictureSize('{"mode":"talk"}', pic, true);
  assert.deepEqual(JSON.parse(small), { mode: 'talk', smallPics: [pic] });
  assert.deepEqual(JSON.parse(withPictureSize(small, pic, false)).smallPics, []);
  assert.deepEqual(JSON.parse(withStage(withTurn(small, 'a', 1), { mode: 'open' })).smallPics, [pic]);
});

test('private lives are not recorded, listed or opened to others', async () => {
  const rec = await withWorld(() => post('/api/livekit/recording/start', { token: liveToken(OWNER) }));
  assert.notEqual(rec.res.status, 200);
  const moment = await withWorld(() => post('/api/livekit/moment', { token: liveToken(OWNER), label: 'x' }));
  assert.equal(moment.res.status, 403);
  const seen = await withWorld(() => post('/api/voice/session/join', { roomName: LIVE, world: 'materie' }));
  assert.ok(!seen.calls.some((c) => c.url.includes('voice_sessions')));
});

test('deleting a room empties its livestream', async () => {
  const gone = { ...LEVELS };
  for (const k of Object.keys(LEVELS)) delete LEVELS[k];
  try {
    const { syncPrivateLive } = await import('./src/lib/private_live.js');
    const { calls } = await withWorld(() => syncPrivateLive(env, ROOM), { people: [OWNER, MEMBER] });
    assert.deepEqual(calls.filter((c) => c.url.includes('RemoveParticipant')).map((c) => c.body.identity).sort(),
      [OWNER, MEMBER].sort());
  } finally {
    Object.assign(LEVELS, gone);
  }
});
