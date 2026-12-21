// Run: node --test workers/calls.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import { cleanTargets, inLive, isCallRoom, reachState, ringData } from './src/routes/calls.js';
import { tokensOfProfile } from './src/lib/push.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const ME = '11111111-1111-4111-8111-111111111111';
const YOU = '22222222-2222-4222-8222-222222222222';
const CALL = '33333333-3333-4333-8333-333333333333';
const ROOM = `call_${'a'.repeat(32)}`;
const b64 = (s) => Buffer.from(s).toString('base64url');

async function token(sub, secret = 'jwt-secret') {
  const head = `${b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }))}.${b64(JSON.stringify({ sub, exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}

function env(extra = {}) {
  return {
    SUPABASE_SERVICE_ROLE_KEY: 'service-key',
    SUPABASE_JWT_SECRET: 'jwt-secret',
    LIVE_GUEST_LIMITER: { limit: async () => ({ success: true }) },
    ...extra,
  };
}

const ctx = { waitUntil: () => {} };

function callView(states) {
  return {
    id: CALL, room_name: ROOM, video: false, status: 'ringing', created_by: ME,
    members: [
      { id: ME, state: 'calling', name: 'Anna', avatar: null },
      { id: YOU, state: states, name: 'Ben', avatar: null },
    ],
  };
}

test('cleanTargets keeps only distinct profile ids', () => {
  assert.deepEqual(cleanTargets([YOU, YOU, 'x', 42, ME]), [YOU, ME]);
  assert.deepEqual(cleanTargets('nope'), []);
  assert.equal(cleanTargets(Array.from({ length: 20 }, (_, i) =>
    `${String(i).padStart(8, '0')}-1111-4111-8111-111111111111`)).length, 7);
});

test('isCallRoom only matches private call rooms', () => {
  assert.equal(isCallRoom(ROOM), true);
  assert.equal(isCallRoom('materie_live'), false);
  assert.equal(isCallRoom('call_123'), false);
});

test('ringData names the caller and marks group calls', () => {
  const view = callView('ringing');
  const d = ringData(view, ME);
  assert.equal(d.type, 'call_incoming');
  assert.equal(d.caller_name, 'Anna');
  assert.equal(d.room_name, ROOM);
  assert.equal(d.group, '0');
  view.members.push({ id: CALL, state: 'ringing', name: 'C' });
  assert.equal(ringData(view, ME).group, '1');
});

test('calls need a signed-in person', async () => {
  const res = await worker.fetch(new Request('https://w.test/api/call/history'), env(), ctx);
  assert.equal(res.status, 401);
});

test('start asks the database and reports who rings', async () => {
  let tidied = 0;
  const calls = [];
  globalThis.fetch = async (url, init) => {
    if (/\/(profiles|user_restrictions)\?/.test(String(url))) return new Response('[]');
    if (String(url).endsWith('/rpc/not_blocked_by')) return Response.json([YOU]);
    if (String(url).endsWith('/rpc/reach_allowed')) return Response.json(JSON.parse(init.body).p_targets);
    if (String(url).endsWith('/rpc/call_tidy_people')) {
      assert.deepEqual(JSON.parse(init.body), { p_ids: [ME, YOU] });
      tidied += 1;
      return new Response('broken', { status: 500 });
    }
    calls.push(String(url));
    assert.ok(String(url).endsWith('/rest/v1/rpc/call_start'), String(url));
    const args = JSON.parse(init.body);
    assert.equal(args.p_me, ME);
    assert.deepEqual(args.p_targets, [YOU]);
    return new Response(JSON.stringify(callView('ringing')), { status: 200 });
  };
  const res = await worker.fetch(new Request('https://w.test/api/call/start', {
    method: 'POST',
    headers: { 'X-Supabase-Token': await token(ME), 'Content-Type': 'application/json' },
    body: JSON.stringify({ to: [YOU, 'bad'], video: false }),
  }), env(), ctx);
  assert.equal(res.status, 200);
  const body = await res.json();
  assert.equal(body.rang, 1);
  // Without the push secret nobody is reached, and nothing pretends so.
  assert.equal(body.reached, 0);
  assert.equal(calls.length, 1);
  // Old calls are closed first; a failure there never stops the call.
  assert.equal(tidied, 1);
});

test('a call to the sign-in of a connected account rings that account', async () => {
  const MAIN = '99999999-9999-4999-8999-999999999999';
  const rows = [
    { id: YOU, username: `user_${'0a'.repeat(16)}`, role: 'user', auth_uid: null },
    { id: MAIN, username: 'Hauptkonto', role: 'root_admin', auth_uid: YOU },
  ];
  let started = null;
  let answered = null;
  globalThis.fetch = async (url, init) => {
    const u = String(url);
    if (u.includes(`or=(id.eq.${YOU}`)) return Response.json(rows);
    if (u.endsWith('/rpc/reach_allowed')) return Response.json(JSON.parse(init.body).p_targets);
    if (u.endsWith('/rpc/call_start')) {
      started = JSON.parse(init.body).p_targets;
      return Response.json(callView('ringing'));
    }
    if (u.endsWith('/rpc/call_answer')) {
      answered = JSON.parse(init.body).p_me;
      return Response.json(callView('accepted'));
    }
    return Response.json([]);
  };
  const post = async (path, who, body) => worker.fetch(new Request(`https://w.test/api/call/${path}`, {
    method: 'POST', headers: { 'X-Supabase-Token': await token(who) }, body: JSON.stringify(body),
  }), env(), ctx);
  assert.equal((await post('start', ME, { to: [YOU, MAIN] })).status, 200);
  assert.deepEqual(started, [MAIN], 'one person, called once');
  assert.equal((await post('answer', YOU, { call_id: CALL, action: 'accept' })).status, 200);
  assert.equal(answered, started[0], 'who is called can answer');
  assert.equal((await post('start', YOU, { to: [MAIN] })).status, 400, 'nobody calls themselves');
});

test('a connected account is reached on the phone of its sign-in', async () => {
  globalThis.fetch = async (url) => {
    const u = String(url);
    if (u.includes('/profiles?id=eq.')) return Response.json([{ legacy_user_id: null, auth_uid: YOU }]);
    if (u.includes(`user_devices?profile_id=eq.${YOU}`)) return Response.json([{ fcm_token: 'phone' }]);
    return Response.json([]);
  };
  assert.deepEqual(await tokensOfProfile({}, ME), ['phone']);
});

test('a blocked caller sees a normal call that nobody answers', async () => {
  const answerFor = async (free) => {
    globalThis.fetch = async (url, init) => {
      const u = String(url);
      if (u.endsWith('/rpc/not_blocked_by')) return Response.json(free);
      if (u.endsWith('/rpc/reach_allowed')) return Response.json(JSON.parse(init.body).p_targets);
      if (u.endsWith('/rpc/call_start')) {
        assert.deepEqual(JSON.parse(init.body).p_targets, [YOU]);
        return Response.json({
          id: '33333333-3333-4333-8333-333333333333', room_name: 'r', video: false, status: 'ringing',
          members: [{ id: ME, state: 'calling', name: 'Ich' }, { id: YOU, state: 'ringing', name: 'Du' }],
        });
      }
      return Response.json([]);
    };
    const res = await worker.fetch(new Request('https://w.test/api/call/start', {
      method: 'POST',
      headers: { 'X-Supabase-Token': await token(ME) },
      body: JSON.stringify({ to: [YOU] }),
    }), env(), ctx);
    return { status: res.status, body: await res.json() };
  };
  const blocked = await answerFor([]);
  const open = await answerFor([YOU]);
  assert.equal(blocked.status, 200);
  assert.deepEqual(blocked.body.call, open.body.call);
  assert.equal(blocked.body.rang, open.body.rang);
  assert.equal(blocked.body.reached, 1);
  // The open call went to the push step, which has no secret here; the
  // blocked one never got there.
  assert.equal(open.body.reached, 0);
});

test('somebody who takes no calls from me is not rung', async () => {
  let started = false;
  globalThis.fetch = async (url) => {
    if (String(url).endsWith('/rpc/call_start')) started = true;
    return Response.json([]);
  };
  const res = await worker.fetch(new Request('https://w.test/api/call/start', {
    method: 'POST',
    headers: { 'X-Supabase-Token': await token(ME) },
    body: JSON.stringify({ to: [YOU] }),
  }), env(), ctx);
  assert.equal(res.status, 403);
  assert.match((await res.json()).error, /keine Anrufe/);
  assert.equal(started, false);
});

test('a refused start comes back as a clear message', async () => {
  globalThis.fetch = async (url) => new Response(JSON.stringify(String(url).endsWith('/reach_allowed') ? [YOU]
    : { error: 'Diese Person kann nicht angerufen werden.' }));
  const res = await worker.fetch(new Request('https://w.test/api/call/start', {
    method: 'POST',
    headers: { 'X-Supabase-Token': await token(ME) },
    body: JSON.stringify({ to: [YOU] }),
  }), env(), ctx);
  assert.equal(res.status, 409);
  assert.match((await res.json()).error, /nicht angerufen/);
});

test('nobody rings while the reach setting cannot be read', async () => {
  const seen = [];
  globalThis.fetch = async (url) => {
    seen.push(String(url));
    return String(url).endsWith('/reach_allowed') ? new Response('{}', { status: 500 }) : new Response('[]');
  };
  const res = await worker.fetch(new Request('https://w.test/api/call/start', {
    method: 'POST',
    headers: { 'X-Supabase-Token': await token(ME) },
    body: JSON.stringify({ to: [YOU] }),
  }), env(), ctx);
  assert.equal(res.status, 503);
  assert.ok(!seen.some((u) => u.endsWith('/rpc/call_start')), 'no ring went out');
});

test('the voice room of a call refuses guests', async () => {
  globalThis.fetch = async () => new Response('[]', { status: 200 });
  const res = await worker.fetch(new Request('https://w.test/api/livekit/token', {
    method: 'POST',
    body: JSON.stringify({ roomName: ROOM, clientGuestId: 'guest-device-123456' }),
  }), env({ LIVEKIT_API_KEY: 'k', LIVEKIT_API_SECRET: 's' }), ctx);
  assert.equal(res.status, 403);
});

test('the whole call log can be emptied, only for me', async () => {
  globalThis.fetch = async (url, init) => {
    assert.ok(String(url).endsWith('/rest/v1/rpc/call_forget_all'), String(url));
    assert.deepEqual(JSON.parse(init.body), { p_me: ME });
    return new Response('4', { status: 200 });
  };
  const res = await worker.fetch(new Request('https://w.test/api/call/forget-all', {
    method: 'POST',
    headers: { 'X-Supabase-Token': await token(ME) },
    body: '{}',
  }), env(), ctx);
  assert.equal(res.status, 200);
  assert.equal((await res.json()).removed, 4);
});

test('emptying the call log needs a signed-in person', async () => {
  const res = await worker.fetch(new Request('https://w.test/api/call/forget-all', { method: 'POST' }), env(), ctx);
  assert.equal(res.status, 401);
});

const LK = { LIVEKIT_API_KEY: 'k', LIVEKIT_API_SECRET: 's', LIVEKIT_URL: 'wss://lk.test' };

async function token2(claims, secret = 'jwt-secret') {
  const head = `${b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }))}.${b64(JSON.stringify({ exp: Date.now() / 1000 + 600, ...claims }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}

function reachReq(tok, id = YOU) {
  return new Request(`https://w.test/api/call/reach?id=${id}`, { headers: { 'X-Supabase-Token': tok } });
}

/// Fake backend: [db] is the answer of call_reach_state, [inRoom] the
/// identities in wb-energie-live.
function backend(db, inRoom = [], seen = [], shown = true) {
  return async (url, init) => {
    seen.push(String(url));
    if (String(url).endsWith('/rest/v1/rpc/call_reach_state')) {
      assert.deepEqual(JSON.parse(init.body), { p_me: ME, p_target: YOU });
      return new Response(JSON.stringify(db), { status: 200 });
    }
    if (String(url).endsWith('/rest/v1/rpc/person_shown')) {
      assert.deepEqual(JSON.parse(init.body), { p_me: ME, p_other: YOU });
      return new Response(JSON.stringify(shown), { status: 200 });
    }
    if (String(url).includes('ListParticipants')) {
      const room = JSON.parse(init.body).room;
      const people = room === 'wb-energie-live' ? inRoom.map((identity) => ({ identity })) : [];
      return new Response(JSON.stringify({ participants: people }), { status: 200 });
    }
    throw new Error(`unexpected ${url}`);
  };
}

test('reachState: only for allowed callers, Nicht stoeren first, then live', () => {
  assert.equal(reachState({ db: 'dnd', live: true }), 'dnd');
  assert.equal(reachState({ db: 'ok', live: true }), 'live');
  assert.equal(reachState({ db: 'ok', live: false }), 'free');
  assert.equal(reachState({ db: 'no', live: true }), 'free');
  assert.equal(reachState({}), 'free');
});

test('inLive finds the signed-in person only, never anon or hidden ones', () => {
  assert.equal(inLive([{ identity: YOU }], YOU), true);
  assert.equal(inLive([{ identity: `anon-${YOU}` }], YOU), false);
  assert.equal(inLive([{ identity: YOU, permission: { hidden: true } }], YOU), false);
  assert.equal(inLive([{ identity: ME }], YOU), false);
  assert.equal(inLive(null, YOU), false);
});

test('reach: Nicht stoeren comes back as a bare state, without asking LiveKit', async () => {
  const seen = [];
  globalThis.fetch = backend('dnd', [YOU], seen);
  const res = await worker.fetch(reachReq(await token(ME)), env(LK), ctx);
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), { state: 'dnd' });
  assert.equal(seen.filter((u) => u.includes('ListParticipants')).length, 0);
});

test('reach: live when the person is in a world live room', async () => {
  const seen = [];
  globalThis.fetch = backend('ok', [YOU], seen);
  const res = await worker.fetch(reachReq(await token(ME)), env(LK), ctx);
  const body = await res.json();
  assert.deepEqual(body, { state: 'live' });
  assert.deepEqual(Object.keys(body), ['state']);
  assert.equal(seen.filter((u) => u.includes('ListParticipants')).length, 4);
});

test('reach: whoever hides being online is not shown as live', async () => {
  const seen = [];
  globalThis.fetch = backend('ok', [YOU], seen, false);
  const res = await worker.fetch(reachReq(await token(ME)), env(LK), ctx);
  assert.deepEqual(await res.json(), { state: 'free' });
  assert.equal(seen.filter((u) => u.includes('ListParticipants')).length, 0);
});

test('reach: an anonymous identity in the live room does not count', async () => {
  globalThis.fetch = backend('ok', [`anon-${YOU}`]);
  const res = await worker.fetch(reachReq(await token(ME)), env(LK), ctx);
  assert.deepEqual(await res.json(), { state: 'free' });
});

test('reach: a caller who may not ring learns nothing', async () => {
  const seen = [];
  globalThis.fetch = backend('no', [YOU], seen);
  const res = await worker.fetch(reachReq(await token(ME)), env(LK), ctx);
  assert.deepEqual(await res.json(), { state: 'free' });
  assert.equal(seen.filter((u) => u.includes('ListParticipants')).length, 0);
});

test('reach: anonymous accounts are refused', async () => {
  globalThis.fetch = backend('dnd', [YOU]);
  const res = await worker.fetch(reachReq(await token2({ sub: ME, is_anonymous: true })), env(LK), ctx);
  assert.equal(res.status, 403);
  assert.equal((await res.json()).state, undefined);
});

test('reach: limited per caller, per pair and per person', async () => {
  globalThis.fetch = backend('dnd', [YOU]);
  const keys = [];
  const limiter = (blocked) => ({ limit: async ({ key }) => { keys.push(key); return { success: key !== blocked }; } });
  let res = await worker.fetch(reachReq(await token(ME)), env({ ...LK, LIVE_GUEST_LIMITER: limiter('') }), ctx);
  assert.deepEqual(await res.json(), { state: 'dnd' });
  assert.deepEqual(keys, [`reach:${ME}`, `reach:${ME}:${YOU}`, `reachto:${YOU}`]);
  res = await worker.fetch(reachReq(await token(ME)), env({ ...LK, LIVE_GUEST_LIMITER: limiter(`reachto:${YOU}`) }), ctx);
  assert.deepEqual(await res.json(), { state: 'free' });
  res = await worker.fetch(reachReq(await token(ME)), env({ ...LK, LIVE_GUEST_LIMITER: limiter(`reach:${ME}:${YOU}`) }), ctx);
  assert.deepEqual(await res.json(), { state: 'free' });
});

test('reach never blocks a call: failures read as free', async () => {
  globalThis.fetch = async () => { throw new Error('down'); };
  const res = await worker.fetch(reachReq(await token(ME)), env(), ctx);
  assert.deepEqual(await res.json(), { state: 'free' });
});

test('reach needs a signed-in person', async () => {
  const res = await worker.fetch(new Request(`https://w.test/api/call/reach?id=${YOU}`), env(), ctx);
  assert.equal(res.status, 401);
});
