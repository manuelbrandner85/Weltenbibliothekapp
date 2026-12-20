// Run: node --test workers/call-extras.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import {
  AI_FREE_BUSY, AUDIO_MAX_B64, TRANSCRIPT_MAX, WHISPER_MODEL, cleanReply, isBase64,
} from './src/routes/call_extras.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const ME = '11111111-1111-4111-8111-111111111111';
const YOU = '22222222-2222-4222-8222-222222222222';
const CALL = '33333333-3333-4333-8333-333333333333';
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
    ...extra,
  };
}
const ctx = { waitUntil: () => {} };

/** A call Anna (YOU) started to Ben (ME). */
function view({ mine = 'accepted', status = 'active', createdBy = YOU, ago = 60_000, answered = true } = {}) {
  return {
    id: CALL, room_name: `call_${'a'.repeat(32)}`, video: false, status, created_by: createdBy,
    created_at: new Date(Date.now() - ago).toISOString(),
    answered_at: answered ? new Date(Date.now() - ago + 5000).toISOString() : null,
    members: [
      { id: YOU, state: 'calling', name: 'Anna', avatar: null },
      { id: ME, state: mine, name: 'Ben', avatar: null },
    ],
  };
}

/** Database stub: answers call_state and call_ai_take, records every request. */
function database(answer, take = 'ok') {
  const seen = [];
  globalThis.fetch = async (url, init) => {
    if (/\/(profiles|user_restrictions)\?/.test(String(url))) return new Response('[]');
    seen.push({ url: String(url), body: init?.body ? JSON.parse(init.body) : null });
    if (String(url).endsWith('/rest/v1/rpc/call_state')) {
      return new Response(JSON.stringify(answer), { status: 200 });
    }
    if (String(url).endsWith('/rest/v1/rpc/call_ai_take')) {
      return new Response(JSON.stringify(take), { status: 200 });
    }
    return new Response('[]', { status: 200 });
  };
  return seen;
}

async function post(path, body, e = env(), who = ME) {
  return worker.fetch(new Request(`https://w.test${path}`, {
    method: 'POST',
    headers: { 'X-Supabase-Token': await token(who), 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  }), e, ctx);
}

test('quick replies are one clean line of at most 160 characters', () => {
  assert.equal(cleanReply('  Bin\n\tunterwegs  '), 'Bin unterwegs');
  assert.equal(cleanReply('\u0000\u0007'), '');
  assert.equal(Array.from(cleanReply('ä'.repeat(400))).length, 160);
});

test('only plain base64 counts as sound', () => {
  assert.equal(isBase64('QUJD'), true);
  assert.equal(isBase64('data:audio/aac;base64,QUJD'), false);
  assert.equal(isBase64('QUJ'), false);
  assert.equal(isBase64(42), false);
});

test('every extra needs a signed-in person', async () => {
  for (const path of ['/api/call/reply', '/api/call/transcribe', '/api/call/summary']) {
    const res = await worker.fetch(new Request(`https://w.test${path}`, {
      method: 'POST', body: JSON.stringify({ call_id: CALL }),
    }), env(), ctx);
    assert.equal(res.status, 401, path);
  }
});

test('people outside the call get nothing', async () => {
  database(null);
  const run = { called: 0, run: async () => { run.called++; return { text: 'x' }; } };
  const res = await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI: run }));
  assert.equal(res.status, 404);
  assert.equal(run.called, 0);
});

test('a quick reply goes only from the called person to the caller, nothing is stored', async () => {
  const seen = database(view({ mine: 'declined' }));
  const res = await post('/api/call/reply', { call_id: CALL, text: 'Bin unterwegs' },
    env({ CALL_RING_LIMITER: { limit: async () => ({ success: true }) } }));
  assert.equal(res.status, 200);
  const body = await res.json();
  assert.equal(body.ok, true);
  // Without the push secret nobody is reached, and nothing pretends so.
  assert.equal(body.reached, 0);
  // Only the membership was read; no table was written.
  assert.deepEqual(seen.map((s) => s.url.replace(/^.*\/rest\/v1\//, '')), ['rpc/call_state']);
});

test('the caller cannot send a quick reply to herself', async () => {
  database(view({ mine: 'calling', createdBy: ME }));
  const res = await post('/api/call/reply', { call_id: CALL, text: 'Hallo' });
  assert.equal(res.status, 403);
});

test('a quick reply long after the call is refused', async () => {
  database(view({ mine: 'missed', ago: 60 * 60 * 1000 }));
  const res = await post('/api/call/reply', { call_id: CALL, text: 'Hallo' });
  assert.equal(res.status, 409);
});

test('quick replies are rate limited', async () => {
  database(view({ mine: 'declined' }));
  const res = await post('/api/call/reply', { call_id: CALL, text: 'Hallo' },
    env({ CALL_RING_LIMITER: { limit: async () => ({ success: false }) } }));
  assert.equal(res.status, 429);
});

test('transcribing sends the piece to whisper in German and stores nothing', async () => {
  const seen = database(view());
  const calls = [];
  const AI = { run: async (model, input) => { calls.push({ model, input }); return { text: '  Wir treffen uns   morgen. ' }; } };
  const res = await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI }));
  assert.equal(res.status, 200);
  assert.equal((await res.json()).text, 'Wir treffen uns morgen.');
  assert.equal(calls[0].model, WHISPER_MODEL);
  assert.equal(calls[0].input.language, 'de');
  // Membership read and one piece counted; nothing else written.
  assert.deepEqual(seen.map((s) => s.url.replace(/^.*\/rest\/v1\//, '')), ['rpc/call_state', 'rpc/call_ai_take']);
  assert.equal(seen[1].body.p_kind, 'piece');
});

test('a call that never connected gets no transcription or summary', async () => {
  const AI = { called: 0, run: async () => { AI.called++; return { text: 'x', response: 'x' }; } };
  database(view({ answered: false, mine: 'calling', createdBy: ME, status: 'ringing' }));
  assert.equal((await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI }))).status, 403);
  database(view({ answered: false, mine: 'left', status: 'ended' }));
  assert.equal((await post('/api/call/summary', { call_id: CALL, transcript: 'Anna: Hallo' }, env({ AI }))).status, 403);
  // The database says the other person never joined.
  database(view({ status: 'ended', mine: 'left' }), 'forbidden');
  assert.equal((await post('/api/call/summary', { call_id: CALL, transcript: 'Anna: Hallo' }, env({ AI }))).status, 403);
  assert.equal(AI.called, 0);
});

test('group calls get no summary', async () => {
  const v = view({ status: 'ended', mine: 'left' });
  v.members.push({ id: '44444444-4444-4444-8444-444444444444', state: 'left', name: 'C' });
  database(v);
  const AI = { called: 0, run: async () => { AI.called++; return { response: 'x' }; } };
  assert.equal((await post('/api/call/summary', { call_id: CALL, transcript: 'Anna: Hallo' }, env({ AI }))).status, 403);
  assert.equal(AI.called, 0);
});

test('the summary only shortly after the end, transcription only while it runs', async () => {
  const AI = { called: 0, run: async () => { AI.called++; return { response: 'x', text: 'x' }; } };
  database(view({ status: 'ended', mine: 'left' }), 'window');
  const late = await post('/api/call/summary', { call_id: CALL, transcript: 'Anna: Hallo' }, env({ AI }));
  assert.equal(late.status, 403);
  assert.match((await late.json()).error, /kurz nach dem Anruf/);
  database(view());
  assert.equal((await post('/api/call/summary', { call_id: CALL, transcript: 'Anna: Hallo' }, env({ AI }))).status, 403);
  database(view(), 'window');
  assert.equal((await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI }))).status, 403);
  assert.equal(AI.called, 0);
});

test('summaries and pieces per call are capped', async () => {
  const AI = { called: 0, run: async () => { AI.called++; return { response: 'x', text: 'x' }; } };
  database(view({ status: 'ended', mine: 'left' }), 'limit');
  assert.equal((await post('/api/call/summary', { call_id: CALL, transcript: 'Anna: Hallo' }, env({ AI }))).status, 429);
  database(view(), 'limit');
  assert.equal((await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI }))).status, 429);
  assert.equal(AI.called, 0);
});

test('without the usage check nothing goes to the AI', async () => {
  const AI = { called: 0, run: async () => { AI.called++; return { text: 'x' }; } };
  globalThis.fetch = async (url) => String(url).endsWith('/rpc/call_state')
    ? new Response(JSON.stringify(view()), { status: 200 })
    : new Response('nope', { status: 500 });
  assert.equal((await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI }))).status, 503);
  assert.equal(AI.called, 0);
});

test('transcribing needs a running call and the person in it', async () => {
  const AI = { run: async () => ({ text: 'x' }) };
  database(view({ status: 'ended', mine: 'left' }));
  assert.equal((await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI }))).status, 409);
  database(view({ mine: 'ringing' }));
  assert.equal((await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI }))).status, 403);
});

test('too big or broken sound pieces are refused before the AI', async () => {
  database(view());
  const AI = { called: 0, run: async () => { AI.called++; return { text: 'x' }; } };
  const big = 'A'.repeat(AUDIO_MAX_B64 + 4);
  assert.equal((await post('/api/call/transcribe', { call_id: CALL, audio: big }, env({ AI }))).status, 413);
  assert.equal((await post('/api/call/transcribe', { call_id: CALL, audio: 'n!cht' }, env({ AI }))).status, 400);
  assert.equal(AI.called, 0);
});

test('transcribing is rate limited per person', async () => {
  database(view());
  const AI = { run: async () => ({ text: 'x' }) };
  const keys = [];
  const CALL_AI_LIMITER = { limit: async ({ key }) => { keys.push(key); return { success: false }; } };
  const res = await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI, CALL_AI_LIMITER }));
  assert.equal(res.status, 429);
  assert.equal((await res.json()).error, AI_FREE_BUSY);
  assert.deepEqual(keys, [`tr:${ME}`]);
});

test('a used-up free quota becomes a friendly German message', async () => {
  database(view());
  const AI = { run: async () => { throw new Error('4006: you have used up your daily free allocation of 10,000 neurons'); } };
  const res = await post('/api/call/transcribe', { call_id: CALL, audio: 'QUJD' }, env({ AI }));
  assert.equal(res.status, 429);
  assert.equal((await res.json()).error, AI_FREE_BUSY);

  database(view({ status: 'ended', mine: 'left' }));
  const sum = await post('/api/call/summary', { call_id: CALL, transcript: 'Anna: Hallo' }, env({ AI }));
  assert.equal(sum.status, 429);
  assert.equal((await sum.json()).error, AI_FREE_BUSY);
});

test('the summary asks in German what it was about and what is to do', async () => {
  database(view({ status: 'ended', mine: 'left' }));
  let asked = null;
  const AI = { run: async (model, input) => { asked = input; return { response: 'Worum ging es?\n- Treffen\n\nWas ist zu tun?\n- Ben bringt Kuchen' }; } };
  const res = await post('/api/call/summary', { call_id: CALL, transcript: 'Anna: Kommst du morgen?\nBen: Ja, mit Kuchen.' }, env({ AI }));
  assert.equal(res.status, 200);
  assert.match((await res.json()).summary, /Was ist zu tun\?/);
  assert.match(asked.messages[0].content, /Worum ging es\?/);
  assert.match(asked.messages[1].content, /Kuchen/);
});

test('an over-long transcript is refused', async () => {
  database(view({ status: 'ended', mine: 'left' }));
  const AI = { run: async () => ({ response: 'x' }) };
  const res = await post('/api/call/summary', { call_id: CALL, transcript: 'x'.repeat(TRANSCRIPT_MAX + 1) }, env({ AI }));
  assert.equal(res.status, 413);
});
