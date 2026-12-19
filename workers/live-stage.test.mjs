// Run: node --test workers/live-stage.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import {
  changeStage, egressReady, highlightsFrom, maySpeakOnStage, recordingRowFromEgress, stageOf,
  streamTarget, withStage, withTurn, worldOfRoom,
} from './src/lib/live_stage.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const SECRET = 'test-secret-1234567890';
const ROOM = 'wb-materie-live';

async function liveToken(identity, room = ROOM) {
  const enc = new TextEncoder();
  const b64 = (bytes) => btoa(String.fromCharCode(...bytes))
    .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
  const now = Math.floor(Date.now() / 1000);
  const h = b64(enc.encode(JSON.stringify({ alg: 'HS256', typ: 'JWT' })));
  const p = b64(enc.encode(JSON.stringify({
    iss: 'key', sub: identity, nbf: now, exp: now + 3600, video: { roomJoin: true, room },
  })));
  const key = await crypto.subtle.importKey('raw', enc.encode(SECRET),
    { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(`${h}.${p}`));
  return `${h}.${p}.${b64(new Uint8Array(sig))}`;
}

// ── Pure rules ─────────────────────────────────────────────────────────────

test('stage from metadata: broken or unknown values fall back', () => {
  assert.deepEqual(stageOf(''), { mode: 'open', topic: '', guests: [] });
  assert.deepEqual(stageOf('not json'), { mode: 'open', topic: '', guests: [] });
  const s = stageOf(JSON.stringify({ mode: 'talk', topic: ' Ein\nThema ', guests: ['a', 'a', 'b', 'c', 'd', 'e', 5] }));
  assert.equal(s.mode, 'talk');
  assert.equal(s.topic, 'Ein Thema');
  assert.deepEqual(s.guests, ['a', 'b', 'c', 'd']);
  assert.equal(stageOf('{"mode":"party"}').mode, 'open');
});

test('changing the stage: four guests, only people in the room', () => {
  let cur = JSON.stringify({ mode: 'talk', guests: [] });
  const here = ['lead', 'a', 'b', 'c', 'd', 'e'];
  for (const g of ['a', 'b', 'c', 'd']) {
    const r = changeStage(cur, { addGuest: g }, here);
    assert.ok(r.stage, g);
    cur = withStage(cur, r.stage);
  }
  assert.match(changeStage(cur, { addGuest: 'e' }, here).error, /4 Gäste/);
  assert.match(changeStage(cur, { addGuest: 'x' }, here).error, /nicht mehr/);
  assert.deepEqual(changeStage(cur, { removeGuest: 'b' }, here).stage.guests, ['a', 'c', 'd']);
  // Someone who left loses the seat; open mode has no guests.
  assert.deepEqual(changeStage(cur, {}, ['lead', 'a']).stage.guests, ['a']);
  assert.deepEqual(changeStage(cur, { mode: 'open' }, here).stage.guests, []);
  assert.ok(changeStage(cur, { mode: 'disco' }, here).error);
});

test('stage and turn keep each other in the metadata', () => {
  const m1 = withStage(withTurn('', 'cem', 5), { mode: 'event', topic: 'Pyramiden', guests: ['cem'] });
  const p1 = JSON.parse(m1);
  assert.equal(p1.turn, 'cem');
  assert.equal(p1.mode, 'event');
  const p2 = JSON.parse(withTurn(m1, ''));
  assert.equal(p2.turn, '');
  assert.equal(p2.topic, 'Pyramiden');
});

test('who may speak', () => {
  const st = { mode: 'talk', guests: ['g1'] };
  assert.equal(maySpeakOnStage(st, 'lead', 'lead'), true);
  assert.equal(maySpeakOnStage(st, 'g1', 'lead'), true);
  assert.equal(maySpeakOnStage(st, 'x', 'lead'), false);
  assert.equal(maySpeakOnStage({ mode: 'open' }, 'x', 'lead'), true);
});

test('stream target: rtmp only, no private hosts, key kept whole', () => {
  assert.equal(streamTarget('rtmps://push.tiktok.example/live/', 'abc-123?x=1'),
    'rtmps://push.tiktok.example/live/abc-123?x=1');
  assert.equal(streamTarget('https://x.example/live', 'k'), null);
  assert.equal(streamTarget('rtmp://localhost/live', 'k'), null);
  assert.equal(streamTarget('rtmp://10.0.0.1/live', 'k'), null);
  assert.equal(streamTarget('rtmp://user:pw@x.example/live', 'k'), null);
  assert.equal(streamTarget('rtmp://x.example/live', 'bad key'), null);
  assert.equal(streamTarget('rtmp://x.example/live', ''), null);
});

test('egress only when it is switched on', () => {
  assert.equal(egressReady({}), false);
  assert.equal(egressReady({ LIVEKIT_EGRESS_READY: 'TRUE ' }), true);
  assert.equal(worldOfRoom('wb-energie-live'), 'energie');
  assert.equal(worldOfRoom('call-abc'), '');
});

test('recording row from a finished egress', () => {
  const start = Date.parse('2026-12-19T10:00:00Z') * 1e6;
  const ev = {
    event: 'egress_ended',
    egressInfo: {
      egress_id: 'EG_1', room_name: ROOM, status: 'EGRESS_COMPLETE',
      file_results: [{ filename: 'live/wb-materie-live 1.mp4', started_at: String(start),
        ended_at: String(start + 600e9), duration: String(600e9) }],
    },
  };
  assert.equal(recordingRowFromEgress(ev), null); // no public address yet
  const row = recordingRowFromEgress(ev, { publicBase: 'https://rec.example/' });
  assert.equal(row.recording_url, 'https://rec.example/live/wb-materie-live%201.mp4');
  assert.equal(row.world, 'materie');
  assert.equal(row.duration_sec, 600);
  assert.equal(row.started_at, '2026-12-19T10:00:00.000Z');
  assert.equal(recordingRowFromEgress({ egressInfo: { ...ev.egressInfo, status: 'EGRESS_FAILED' } },
    { publicBase: 'https://rec.example' }), null);
});

test('highlights only inside the recording, in order', () => {
  const h = highlightsFrom([
    { at: '2026-12-19T10:05:00Z', label: 'Zweite Frage' },
    { at: '2026-12-19T10:01:00Z', label: 'Start' },
    { at: '2026-12-19T09:59:00Z', label: 'davor' },
    { at: '2026-12-19T11:00:00Z', label: 'danach' },
    { at: 'kaputt', label: 'x' },
  ], '2026-12-19T10:00:00Z', 600);
  assert.deepEqual(h, [
    { timestamp_sec: 60, text: 'Start' },
    { timestamp_sec: 300, text: 'Zweite Frage' },
  ]);
});

// ── Routes ─────────────────────────────────────────────────────────────────

const ENV = {
  LIVEKIT_API_KEY: 'key',
  LIVEKIT_API_SECRET: SECRET,
  LIVEKIT_URL: 'wss://lk.example',
  SUPABASE_SERVICE_ROLE_KEY: 'svc',
};
const PEOPLE = [
  { identity: 'anna', name: 'Anna', joined_at: '100', permission: { can_publish: true } },
  { identity: 'cem', name: 'Cem', joined_at: '200', permission: { can_publish: true } },
  { identity: 'dora', name: 'Dora', joined_at: '300', permission: { can_publish: true } },
];

function fake({ metadata = '', egressItems = [] } = {}) {
  const calls = [];
  globalThis.fetch = async (url, init = {}) => {
    const u = String(url);
    let body = null;
    try { body = init.body ? JSON.parse(init.body) : null; } catch (_) { body = init.body; }
    calls.push({ url: u, method: init.method || 'GET', body });
    const json = (v) => new Response(JSON.stringify(v), { status: 200 });
    if (u.endsWith('/ListParticipants')) return json({ participants: PEOPLE });
    if (u.endsWith('/ListRooms')) return json({ rooms: [{ name: ROOM, metadata }] });
    if (u.endsWith('/ListEgress')) return json({ items: egressItems });
    if (u.endsWith('/StartRoomCompositeEgress')) return json({ egress_id: 'EG_9', status: 0 });
    if (u.includes('/rest/v1/') && (init.method || 'GET') === 'GET') return json([]);
    return new Response('{}', { status: 200 });
  };
  return calls;
}

async function post(path, body, env = ENV) {
  const r = await worker.fetch(new Request(`https://api.example${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  }), env, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
}

test('egress status says whether recording can work', async () => {
  const r = await worker.fetch(new Request('https://api.example/api/livekit/egress/status'),
    { ...ENV, LIVEKIT_EGRESS_READY: 'true' }, { waitUntil() {} });
  assert.deepEqual(await r.json(), { ready: true });
});

test('recording: off while egress is missing, leader only, room from token', async () => {
  let calls = fake();
  assert.equal((await post('/api/livekit/recording/start', { token: await liveToken('anna') })).status, 503);
  assert.equal(calls.length, 0);
  const env = { ...ENV, LIVEKIT_EGRESS_READY: 'true' };
  calls = fake();
  assert.equal((await post('/api/livekit/recording/start', { roomName: ROOM }, env)).status, 401);
  assert.equal((await post('/api/livekit/recording/start', { token: await liveToken('cem') }, env)).status, 403);
  assert.ok(!calls.some((c) => c.url.endsWith('/StartRoomCompositeEgress')));
  const ok = await post('/api/livekit/recording/start',
    { token: await liveToken('anna'), roomName: 'wb-vorhang-live' }, env);
  assert.equal(ok.status, 200);
  assert.equal(ok.body.egressId, 'EG_9');
  const start = calls.find((c) => c.url.endsWith('/StartRoomCompositeEgress'));
  assert.equal(start.body.room_name, ROOM);
});

test('stopping only an egress of the own room', async () => {
  const env = { ...ENV, LIVEKIT_EGRESS_READY: 'true' };
  let calls = fake({ egressItems: [{ egress_id: 'EG_X', room_name: 'wb-energie-live' }] });
  const r = await post('/api/livekit/recording/stop', { token: await liveToken('anna'), egressId: 'EG_X' }, env);
  assert.equal(r.status, 404);
  assert.ok(!calls.some((c) => c.url.endsWith('/StopEgress')));
  calls = fake({ egressItems: [{ egress_id: 'EG_1', room_name: ROOM }] });
  assert.equal((await post('/api/livekit/stream/stop', { token: await liveToken('anna'), egressId: 'EG_1' }, env)).status, 200);
  assert.ok(calls.some((c) => c.url.endsWith('/StopEgress')));
});

test('streaming out: checked address, key never echoed', async () => {
  const env = { ...ENV, LIVEKIT_EGRESS_READY: 'true' };
  const calls = fake();
  const bad = await post('/api/livekit/stream/start',
    { token: await liveToken('anna'), serverUrl: 'http://x.example', streamKey: 'k' }, env);
  assert.equal(bad.status, 400);
  const ok = await post('/api/livekit/stream/start',
    { token: await liveToken('anna'), serverUrl: 'rtmps://push.example/live', streamKey: 'SECRETKEY1' }, env);
  assert.equal(ok.status, 200);
  assert.ok(!JSON.stringify(ok.body).includes('SECRETKEY1'));
  const start = calls.find((c) => c.url.endsWith('/StartRoomCompositeEgress'));
  assert.deepEqual(start.body.stream_outputs, [{ protocol: 1, urls: ['rtmps://push.example/live/SECRETKEY1'] }]);
});

test('moments are stored for the leader only', async () => {
  let calls = fake();
  assert.equal((await post('/api/livekit/moment', { token: await liveToken('cem'), label: 'x' })).status, 403);
  calls = fake();
  assert.equal((await post('/api/livekit/moment', { token: await liveToken('anna'), label: '' })).status, 400);
  const r = await post('/api/livekit/moment', { token: await liveToken('anna'), label: ' Die  Kernfrage ' });
  assert.equal(r.status, 200);
  const w = calls.find((c) => c.url.includes('/rest/v1/live_moments') && c.method === 'POST');
  assert.deepEqual(w.body, { room_name: ROOM, label: 'Die Kernfrage', by_identity: 'anna' });
});

test('talk show: leader asks a guest up, the rest listens', async () => {
  const calls = fake({ metadata: JSON.stringify({ turn: 'cem' }) });
  const r = await post('/api/livekit/lead', {
    token: await liveToken('anna'), action: 'stage', stage: { mode: 'talk', topic: 'Atlantis', addGuest: 'cem' },
  });
  assert.equal(r.status, 200);
  assert.deepEqual(r.body.stage, { mode: 'talk', topic: 'Atlantis', guests: ['cem'] });
  const meta = JSON.parse(calls.find((c) => c.url.endsWith('/UpdateRoomMetadata')).body.metadata);
  assert.equal(meta.turn, 'cem');
  assert.equal(meta.mode, 'talk');
  const upd = calls.filter((c) => c.url.endsWith('/UpdateParticipant'));
  assert.deepEqual(upd.map((c) => [c.body.identity, c.body.permission.can_publish]), [['dora', false]]);
});

test('a guest cannot change the stage', async () => {
  const calls = fake();
  const r = await post('/api/livekit/lead', { token: await liveToken('dora'), action: 'stage', stage: { mode: 'event' } });
  assert.equal(r.status, 403);
  assert.ok(!calls.some((c) => c.url.endsWith('/UpdateRoomMetadata')));
});
