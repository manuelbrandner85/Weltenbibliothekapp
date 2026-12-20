// Run: node --test workers/community-safety.test.mjs
// Blocking, reporting comments, removing by the team, and what the person
// who reported hears.
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import { _hmacSha256Hex } from './src/lib/auth.js';
import { notBlocked } from './src/lib/blocks.js';
import { reporterNotice } from './src/lib/reports.js';
import worker from './api-worker.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const ENV = {
  ADMIN_AUTH_SECRET: 's', SUPABASE_SERVICE_ROLE_KEY: 'k', SUPABASE_JWT_SECRET: 'jwt-secret',
  IDENTITY_LOOKUP_LIMITER: { limit: async () => ({ success: true }) },
};
const ID = (n) => `00000000-0000-4000-8000-00000000000${n}`;
const PEOPLE = [
  { id: ID(1), username: 'Root', role: 'root_admin' },
  { id: ID(2), username: 'Ada', role: 'admin' },
  { id: ID(3), username: 'Mo', role: 'moderator' },
  { id: ID(4), username: 'Uli', role: 'user', auth_uid: ID(9) },
  { id: ID(5), username: 'Red', role: 'content_editor' },
];
const b64 = (s) => Buffer.from(s).toString('base64url');
async function token(sub) {
  const head = `${b64('{"alg":"HS256","typ":"JWT"}')}.${b64(JSON.stringify({ sub, exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode('jwt-secret'), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}

function server(answer = () => null) {
  const calls = [];
  globalThis.fetch = async (input, init = {}) => {
    const url = decodeURIComponent(String(input.url || input));
    const method = init.method || 'GET';
    const call = { method, url, body: typeof init.body === 'string' ? JSON.parse(init.body) : null };
    calls.push(call);
    const own = answer(call);
    if (own) return own;
    if (method === 'GET' && url.includes('/profiles?')) {
      return Response.json(PEOPLE.filter((p) => url.includes(`username=eq.${p.username}&`) || url.includes(`eq.${p.id}`)
        || (p.auth_uid && url.includes(`auth_uid.eq.${p.auth_uid}`))));
    }
    return Response.json([]);
  };
  return calls;
}
const ctx = { waitUntil() {} };
const staff = async (name, path, body) => worker.fetch(new Request(`https://w${path}`, {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json', 'X-Admin-Username': name,
    'X-Admin-Token': await _hmacSha256Hex('s', name.toLowerCase()),
  },
  body: JSON.stringify(body),
}), ENV, ctx);
const member = async (uid, path, body) => worker.fetch(new Request(`https://w${path}`, {
  method: body ? 'POST' : 'GET',
  headers: { 'Content-Type': 'application/json', ...(uid ? { 'X-Supabase-Token': await token(uid) } : {}) },
  body: body ? JSON.stringify(body) : undefined,
}), ENV, ctx);

test('the block list belongs to the signed-in person', async () => {
  const calls = server((c) => (c.url.includes('/rpc/user_block_set')
    ? Response.json({ blocks: [{ id: ID(2), name: 'Ada' }] }) : null));
  assert.equal((await member(null, '/api/blocks')).status, 401);
  const r = await member(ID(9), '/api/blocks', { id: ID(2), blocked: true, me: ID(1) });
  assert.equal(r.status, 200);
  assert.equal((await r.json()).blocks[0].name, 'Ada');
  const call = calls.find((c) => c.url.includes('/rpc/user_block_set'));
  assert.deepEqual(call.body, { p_me: ID(4), p_id: ID(2), p_name: null, p_on: true });
  assert.equal((await member(ID(9), '/api/blocks', { id: ID(2) })).status, 400);
  assert.equal((await member(ID(9), '/api/blocks', { blocked: true })).status, 400);
});

test('a refused block comes back in words', async () => {
  server((c) => (c.url.includes('/rpc/user_block_set') ? Response.json({ error: 'Dich selbst kannst du nicht blockieren.' }) : null));
  const r = await member(ID(9), '/api/blocks', { name: 'Uli', blocked: true });
  assert.equal(r.status, 409);
  assert.match((await r.json()).error, /Dich selbst/);
});

test('a failing block check does not stop every call', async () => {
  server(() => new Response('', { status: 500 }));
  assert.deepEqual(await notBlocked(ENV, ID(4), [ID(2)]), [ID(2)]);
  server(() => Response.json([ID(3)]));
  assert.deepEqual(await notBlocked(ENV, ID(4), [ID(2), ID(3)]), [ID(3)]);
  assert.deepEqual(await notBlocked(ENV, ID(4), []), []);
});

test('a comment report keeps what was really written', async () => {
  const calls = server((c) => (c.url.includes('/community_post_comments?')
    ? Response.json([{ id: ID(7), post_id: ID(8), user_id: ID(2), username: 'Ada', content: 'echt', community_posts: { world: 'materie' } }])
    : null));
  assert.equal((await member(null, '/api/moderation/report-comment', { comment_id: ID(7) })).status, 401);
  const r = await member(ID(9), '/api/moderation/report-comment', { comment_id: ID(7), reason: 'hate', content: 'gelogen' });
  assert.equal(r.status, 200);
  const row = calls.find((c) => c.method === 'POST' && c.url.endsWith('/reported_comments')).body;
  assert.equal(row.content_snapshot, 'echt');
  assert.equal(row.world, 'materie');
  assert.equal(row.reporter_id, ID(9));
  assert.equal(row.reason, 'hate');
});

test('reporting the same comment twice is one report', async () => {
  server((c) => {
    if (c.url.includes('/community_post_comments?')) return Response.json([{ id: ID(7), content: 'x' }]);
    return c.url.endsWith('/reported_comments') ? new Response('', { status: 409 }) : null;
  });
  const r = await member(ID(9), '/api/moderation/report-comment', { comment_id: ID(7) });
  assert.equal((await r.json()).already, true);
});

function withItem(author) {
  return server((c) => {
    if (!c.url.includes('/community_posts?')) return null;
    const row = { id: ID(8), user_id: author, username: 'X', content: 'Text', world: 'energie' };
    return Response.json([row]);
  });
}

test('the team removes a post: reason, notice for the author, protocol', async () => {
  const calls = withItem(ID(9));
  assert.equal((await staff('Mo', '/api/moderation/remove-content', { kind: 'post', id: ID(8) })).status, 400);
  const r = await staff('Mo', '/api/moderation/remove-content', { kind: 'post', id: ID(8), reason: 'Werbung' });
  assert.equal(r.status, 200);
  assert.ok(calls.some((c) => c.method === 'DELETE' && c.url.includes(`/community_posts?id=eq.${ID(8)}`)));
  const note = calls.find((c) => c.method === 'POST' && c.url.endsWith('/notifications')).body;
  assert.equal(note.user_id, ID(9));
  assert.match(note.body, /Werbung/);
  const log = calls.find((c) => c.method === 'POST' && c.url.includes('/admin_audit_log')).body;
  assert.equal(log.action, 'community_post_remove');
});

test('nobody removes something of the same or a higher rank', async () => {
  for (const [who, author] of [['Mo', ID(2)], ['Ada', ID(1)], ['Red', ID(9)], ['Uli', ID(2)]]) {
    const calls = withItem(author);
    const r = await staff(who, '/api/moderation/remove-content', { kind: 'post', id: ID(8), reason: 'Werbung' });
    assert.equal(r.status, 403, who);
    assert.equal(calls.some((c) => c.method === 'DELETE'), false, who);
  }
  const root = withItem(ID(2));
  assert.equal((await staff('Root', '/api/moderation/remove-content', { kind: 'post', id: ID(8), reason: 'Werbung' })).status, 200);
  assert.ok(root.some((c) => c.method === 'DELETE'));
});

test('who reported hears how it ended, only at the end', () => {
  assert.match(reporterNotice('comment', 'resolved').body, /Kommentar/);
  assert.match(reporterNotice('chat', 'dismissed').body, /keinen Verstoß/);
  assert.equal(reporterNotice('post', 'reviewing'), null);
});
