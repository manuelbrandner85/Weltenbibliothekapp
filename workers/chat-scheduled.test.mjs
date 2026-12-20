import { test } from 'node:test';
import assert from 'node:assert/strict';

import { dropPlanned, plannedTime, planMessage, sendDuePlanned, MAX_PLANNED } from './src/lib/chat-scheduled.js';

const ME = '11111111-1111-4111-8111-111111111111';
const ID = '33333333-3333-4333-8333-333333333333';
const NOW = Date.parse('2026-12-20T10:00:00Z');
const json = (v, status = 200) => new Response(JSON.stringify(v), { status });

async function withFetch(handler, run) {
  const real = globalThis.fetch;
  const calls = [];
  globalThis.fetch = async (url, init = {}) => {
    calls.push({ url: String(url), method: init.method || 'GET', body: init.body ? JSON.parse(init.body) : null });
    return handler(String(url), init);
  };
  try {
    return { out: await run(), calls };
  } finally {
    globalThis.fetch = real;
  }
}

test('only a time between one minute and seven days is taken', () => {
  assert.ok(plannedTime('quatsch', NOW).error);
  assert.ok(plannedTime('2026-12-20T10:00:10Z', NOW).error);
  assert.ok(plannedTime('2026-12-28T10:00:00Z', NOW).error);
  assert.equal(plannedTime('2026-12-20T12:05:00+01:00', NOW).at, '2026-12-20T11:05:00.000Z');
});

test('there is a limit per person', async () => {
  const full = Array.from({ length: MAX_PLANNED }, (_, i) => ({ id: i }));
  const { out, calls } = await withFetch(() => json(full), () => planMessage({}, { user_id: ME }));
  assert.match(out.error, /schon 20/);
  assert.equal(calls.length, 1);
});

test('only the own message can be taken back', async () => {
  const { out, calls } = await withFetch(() => json([]), () => dropPlanned({}, ME, ID));
  assert.equal(out, false);
  assert.ok(calls[0].url.includes(`user_id=eq.${ME}`));
  const bad = await withFetch(() => json([]), () => dropPlanned({}, ME, 'x&user_id=neq.0'));
  assert.equal(bad.out, false);
  assert.equal(bad.calls.length, 0);
});

const row = (over = {}) => ({ id: ID, user_id: ME, room_id: 'materie-chat', username: 'Anna', message: 'Hallo', send_at: '2026-12-20T09:59:00Z', ...over });

test('due messages go out, blocked people send nothing', async () => {
  const other = '22222222-2222-4222-8222-222222222222';
  const { out, calls } = await withFetch((url, init) => {
    if (init.method === 'DELETE') return json([row(), row({ user_id: other })]);
    if (url.includes('member_blocked')) return json(JSON.parse(init.body).member === other);
    return new Response(null, { status: 201 });
  }, () => sendDuePlanned({}, NOW));
  assert.equal(out, 1);
  const posted = calls.filter((c) => c.url.endsWith('/chat_messages'));
  assert.equal(posted.length, 1);
  assert.equal(posted[0].body.user_id, ME);
  assert.equal(posted[0].body.message, 'Hallo');
});

test('a message comes back into the list when the database is away', async () => {
  const { out, calls } = await withFetch((url, init) => {
    if (init.method === 'DELETE') return json([row()]);
    if (url.includes('member_blocked')) return json(false);
    if (url.endsWith('/chat_messages')) return new Response('', { status: 503 });
    return new Response(null, { status: 201 });
  }, () => sendDuePlanned({}, NOW));
  assert.equal(out, 0);
  assert.equal(calls.at(-1).body.id, ID);
});
