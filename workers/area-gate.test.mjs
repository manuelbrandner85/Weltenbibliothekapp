// Run: node --test workers/area-gate.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { areaGate, areaOf } from './src/lib/area-gate.js';
import { getActiveRestrictionScopes, scopesFromProfileFlags } from './src/lib/admin-helpers.js';

const env = { SUPABASE_SERVICE_ROLE_KEY: 'k' };
const anna = async () => ({ uid: 'u', profileId: 'p', username: 'anna' });
const gate = (path, scopes, { method = 'POST', body = {}, actor = anna } = {}) => areaGate(
  new Request(`https://x${path}`, { method, body: method === 'GET' ? undefined : JSON.stringify(body) }),
  env, path, method, { actor, scopes: async () => scopes });

test('every area maps to its routes', () => {
  assert.equal(areaOf('POST', '/api/chat/messages'), 'chat');
  assert.equal(areaOf('GET', '/api/chat/messages'), null);
  assert.equal(areaOf('POST', '/api/livekit/token', 'wb-energie-live'), 'livestream');
  assert.equal(areaOf('POST', '/api/livekit/token', 'call_1'), 'direct_messages');
  assert.equal(areaOf('POST', '/voice/raum/join'), 'livestream');
  assert.equal(areaOf('POST', '/api/private/send'), 'direct_messages');
  assert.equal(areaOf('GET', '/api/private/messages'), 'direct_messages');
  for (const p of ['/api/dm/send', '/api/dm/edit', '/api/dm/group', '/api/friends/ask', '/api/friends/answer']) {
    assert.equal(areaOf('POST', p), 'direct_messages', p);
  }
  assert.equal(areaOf('GET', '/api/dm/messages'), 'direct_messages');
  for (const p of ['/api/dm/report', '/api/dm/delete', '/api/dm/group-leave', '/api/friends/remove', '/api/friends/settings']) {
    assert.equal(areaOf('POST', p), null, p);
  }
  assert.equal(areaOf('POST', '/api/community/comment'), 'comment');
  assert.equal(areaOf('POST', '/api/gamification/add-xp'), 'earn_xp');
  assert.equal(areaOf('GET', '/api/recherche-tief/x'), null);
  assert.equal(areaOf('POST', '/api/recherche/x'), 'research_tools');
  assert.equal(areaOf('POST', '/api/ai/ask'), 'all');
  for (const p of ['/api/account/appeal', '/api/admin/users', '/errors/report', '/api/call/leave']) {
    assert.equal(areaOf('POST', p), null, p);
  }
});

test('a closed area answers 403, open ones pass', async () => {
  const r = await gate('/api/private/send', ['direct_messages']);
  assert.equal(r.status, 403);
  assert.equal((await r.json()).code, 'direct_messages_restricted');
  assert.equal(await gate('/api/private/send', ['chat']), null);
  assert.equal(await gate('/api/private/send', []), null);
});

test('a full block closes every write, but never the appeal', async () => {
  for (const p of ['/api/ai/ask', '/api/call/start', '/api/livekit/token', '/api/chat/messages']) {
    const r = await gate(p, ['all']);
    assert.equal(r.status, 403, p);
    assert.equal((await r.json()).code, 'account_restricted');
  }
  assert.equal(await gate('/api/account/appeal', ['all']), null);
});

test('a live guest is found by the shown name, other guests pass', async () => {
  const guest = async () => null;
  const r = await gate('/api/livekit/token', ['livestream'],
    { actor: guest, body: { roomName: 'wb-energie-live', displayName: 'anna' } });
  assert.equal(r.status, 403);
  assert.equal(await gate('/api/ai/ask', ['all'], { actor: guest }), null);
});

test('a private call stays possible when only the livestream is closed', async () => {
  assert.equal(await gate('/api/livekit/token', ['livestream'], { body: { roomName: 'call_1' } }), null);
});

test('banned profile counts as full block, hidden mute never shows', async () => {
  assert.deepEqual(scopesFromProfileFlags({ is_banned: true }), ['all']);
  const real = globalThis.fetch;
  try {
    globalThis.fetch = async (u) => String(u).includes('/profiles?')
      ? new Response(JSON.stringify([{ is_banned: true }]))
      : new Response(JSON.stringify([{ scope: 'shadow_mute' }, { scope: 'comment' }]));
    assert.deepEqual((await getActiveRestrictionScopes({}, { username: 'a', hideShadowFlag: true })).sort(), ['all', 'comment']);
    globalThis.fetch = async (u) => String(u).includes('/profiles?')
      ? new Response(JSON.stringify([{ is_banned: true }])) : new Response('', { status: 500 });
    assert.deepEqual(await getActiveRestrictionScopes({}, { username: 'a' }), ['all']);
  } finally { globalThis.fetch = real; }
});
