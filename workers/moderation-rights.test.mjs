// Run: node --test workers/moderation-rights.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import { outOfReach } from './src/lib/admin-helpers.js';
import { _hmacSha256Hex } from './src/lib/auth.js';
import { chatModerationAccess } from './src/routes/chat.js';
import worker from './api-worker.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const ENV = {
  ADMIN_AUTH_SECRET: 's', SUPABASE_SERVICE_ROLE_KEY: 'k', SUPABASE_URL: 'https://db.invalid',
  LIVEKIT_API_KEY: 'key', LIVEKIT_API_SECRET: 'secret', LIVEKIT_URL: 'wss://lk.invalid',
};
const ID = (n) => `00000000-0000-4000-8000-00000000000${n}`;
const PEOPLE = [
  { id: ID(1), username: 'Root', role: 'root_admin' },
  { id: ID(2), username: 'Ada', role: 'admin' },
  { id: ID(3), username: 'Mo', role: 'moderator' },
  { id: ID(4), username: 'Uli', role: 'user', auth_uid: ID(9) },
  { id: ID(5), username: 'Ed', role: 'content_editor' },
];
const c = (n) => ({ userId: PEOPLE[n].id, username: PEOPLE[n].username, role: PEOPLE[n].role, isRootAdmin: n === 0 });

test('rank: root acts on everybody, others only below themselves', () => {
  assert.equal(outOfReach(c(0), 'admin', ID(2)), false);
  assert.equal(outOfReach(c(1), 'root_admin', ID(1)), true);
  assert.equal(outOfReach(c(1), 'moderator', ID(3)), false);
  assert.equal(outOfReach(c(2), 'admin', ID(2)), true);
  assert.equal(outOfReach(c(2), 'user', ID(4)), false);
  assert.equal(outOfReach(c(2), undefined, undefined), false);
  assert.equal(outOfReach(c(2), 'moderator', ID(3)), false); // own things
});

test('a moderator does not remove a message of the main admin', async () => {
  const req = new Request('https://x');
  const of = async () => PEOPLE[0];
  const r = await chatModerationAccess(req, ENV, { isAdmin: true }, { user_id: ID(1) }, null, async () => c(2), of);
  assert.equal(r.allowed, false);
  assert.equal(r.status, 403);
  const ok = await chatModerationAccess(req, ENV, { isAdmin: true }, { user_id: ID(1) }, null, async () => c(0), of);
  assert.equal(ok.allowed, true);
});

// Database and live server of the routes below; collects the writes.
function server() {
  const calls = [];
  globalThis.fetch = async (input, init = {}) => {
    const url = decodeURIComponent(String(input.url || input));
    const method = init.method || 'GET';
    if (method !== 'GET') calls.push({ method, url, body: init.body ? JSON.parse(init.body) : null });
    if (url.includes('/profiles?') && method === 'GET') {
      const hit = PEOPLE.filter((p) => url.includes(`username=eq.${p.username}&`) || url.includes(`eq.${p.id}`)
        || (p.auth_uid && url.includes(`auth_uid.eq.${p.auth_uid}`)));
      return Response.json(hit);
    }
    return Response.json([]);
  };
  return calls;
}
async function as(name, path, body) {
  return worker.fetch(new Request(`https://w${path}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json', 'X-Admin-Username': name,
      'X-Admin-Token': await _hmacSha256Hex('s', name.toLowerCase()),
    },
    body: JSON.stringify(body),
  }), ENV, { waitUntil() {} });
}

test('pinning: the team only, editors not', async () => {
  const calls = server();
  const body = { room_id: 'materie-allgemein', message_id: ID(7), preview: 'Hallo' };
  assert.equal((await as('Uli', '/api/moderation/pin', body)).status, 403);
  assert.equal((await as('Ed', '/api/moderation/pin', body)).status, 403);
  assert.equal(calls.some((x) => x.url.includes('pinned_messages')), false);
  assert.equal((await as('Mo', '/api/moderation/pin', body)).status, 200);
  const w = calls.find((x) => x.url.includes('pinned_messages'));
  assert.equal(w.body.pinned_by, 'Mo');
  assert.equal((await as('Mo', '/api/moderation/pin', { ...body, off: true })).status, 200);
  assert.ok(calls.some((x) => x.method === 'DELETE' && x.url.includes('pinned_messages')));
});

test('a block from the chat reaches the bound profile', async () => {
  const calls = server();
  const r = await as('Mo', `/api/admin/users/${ID(9)}/restrict?uid=1`, { scopes: ['chat'], duration_h: 24 });
  assert.equal(r.status, 200);
  const w = calls.find((x) => x.url.includes('user_restrictions'));
  assert.equal(w.body[0].user_id, ID(4));
  assert.equal((await as('Mo', `/api/admin/users/${ID(1)}/restrict?uid=1`, { scopes: ['chat'] })).status, 403);
});

test('live: a moderator does not mute an admin', async () => {
  const calls = server();
  const body = { roomName: 'wb-materie-live', identity: ID(2), action: 'mute' };
  assert.equal((await as('Mo', '/api/livekit/moderate', body)).status, 403);
  assert.equal(calls.some((x) => x.url.includes('twirp')), false);
});
