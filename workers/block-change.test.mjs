// Run: node --test workers/block-change.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import { _hmacSha256Hex } from './src/lib/auth.js';
import { blockRuns, mergeBlocks, readChange, untilText } from './src/routes/admin/block-change.js';
import worker from './api-worker.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const ENV = { ADMIN_AUTH_SECRET: 's', SUPABASE_SERVICE_ROLE_KEY: 'k', SUPABASE_URL: 'https://db.invalid' };
const ID = (n) => `00000000-0000-4000-8000-00000000000${n}`;
const inDays = (d) => new Date(Date.now() + d * 86400000).toISOString();
const GUILD = ID(8);

function server({ rows = [], ban = null, uli = {}, leader = ID(4) } = {}) {
  const people = [
    { id: ID(1), username: 'Root', role: 'root_admin' },
    { id: ID(2), username: 'Ada', role: 'admin' },
    { id: ID(3), username: 'Mo', role: 'moderator' },
    { id: ID(4), username: 'Uli', role: 'user', auth_uid: ID(9), ...uli },
    { id: ID(5), username: 'Ed', role: 'content_editor' },
  ];
  const calls = [];
  globalThis.fetch = async (input, init = {}) => {
    const url = decodeURIComponent(String(input.url || input));
    const method = init.method || 'GET';
    if (method !== 'GET') calls.push({ method, url, body: init.body ? JSON.parse(init.body) : null });
    if (url.includes('/guilds?') && url.includes(GUILD)) {
      return Response.json([{ id: GUILD, name: 'Böser Name', world: 'materie', leader_id: leader, member_count: 3 }]);
    }
    if (url.includes('/profiles?') && method === 'GET') {
      return Response.json(people.filter((p) => url.includes(`username=eq.${p.username}&`) || url.includes(`eq.${p.id}`)
        || (p.auth_uid && url.includes(`auth_uid.eq.${p.auth_uid}`))));
    }
    if (method === 'GET' && url.includes('/user_restrictions?')) return Response.json(rows);
    if (method === 'GET' && url.includes('/admin_bans?')) return Response.json(ban ? [ban] : []);
    return Response.json([]);
  };
  return calls;
}
async function as(name, path, body, method = 'POST') {
  const r = await worker.fetch(new Request(`https://w${path}`, {
    method,
    headers: {
      'Content-Type': 'application/json', 'X-Admin-Username': name,
      'X-Admin-Token': await _hmacSha256Hex('s', name.toLowerCase()),
    },
    body: method === 'GET' ? undefined : JSON.stringify(body),
  }), ENV, { waitUntil() {} });
  return { status: r.status, data: await r.json() };
}
const change = (name, id, body) => as(name, `/api/admin/users/${id}/block-change`, body);
const chat = (extra = {}) => ({ id: 'r1', scope: 'chat', reason: 'Streit', is_permanent: false, expires_at: inDays(1), created_by: 'Ada', created_at: inDays(-1), ...extra });

test('a block runs until its end', () => {
  assert.equal(blockRuns(null), false);
  assert.equal(blockRuns(chat()), true);
  assert.equal(blockRuns(chat({ expires_at: inDays(-1) })), false);
  assert.equal(blockRuns(chat({ is_permanent: true, expires_at: null })), true);
});

test('ban and mutes of the profile appear as blocks', () => {
  const ban = { reason: 'Spam', is_permanent: false, expires_at: inDays(3), banned_by: 'Ada' };
  const all = mergeBlocks([], ban, { is_banned: true, muted_until: inDays(1), shadow_banned: true });
  assert.deepEqual(all.map((r) => r.scope).sort(), ['all', 'chat', 'shadow_mute']);
  assert.equal(all.find((r) => r.scope === 'all').reason, 'Spam');
  assert.equal(mergeBlocks([], ban, { is_banned: true }).length, 1);
  // Without a ban row the ban has no end.
  assert.equal(mergeBlocks([], null, { is_banned: true })[0].is_permanent, true);
  // The stored row wins, nothing appears twice.
  assert.equal(mergeBlocks([chat()], null, { muted_until: inDays(9) }).length, 1);
  assert.equal(mergeBlocks([], null, { muted_until: inDays(-1) }).length, 0);
});

test('what is left out stays, nonsense is refused', () => {
  const now = chat();
  assert.equal(readChange({ reason: 'Neu' }, now).until, now.expires_at);
  assert.equal(readChange({ permanent: true }, now).reason, 'Streit');
  assert.equal(readChange({ permanent: true }, now).until, null);
  assert.match(readChange({ expires_at: inDays(-1) }, now).error, /Zukunft/);
  assert.match(readChange({ expires_at: 'morgen' }, now).error, /lesbar/);
  assert.match(readChange({ expires_at: inDays(4000) }, now).error, /fünf Jahre/);
  assert.match(readChange({}, now).error, /nichts geändert/);
  assert.match(readChange({ permanent: true }, chat({ is_permanent: true, expires_at: null })).error, /nichts geändert/);
});

test('the end is written in German time', () => {
  assert.equal(untilText(null), 'dauerhaft');
  assert.equal(untilText('2026-12-27T17:30:00Z'), 'bis 27.12.2026, 18:30 Uhr');
});

test('an area block gets a new end: stored, told and logged', async () => {
  const calls = server({ rows: [chat()] });
  const end = inDays(10);
  const r = await change('Mo', ID(4), { scope: 'chat', expires_at: end, reason: 'Wieder Streit' });
  assert.equal(r.status, 200);
  const row = calls.find((c) => c.url.includes('user_restrictions?on_conflict')).body;
  assert.equal(row.user_id, ID(4));
  assert.equal(row.expires_at, end);
  assert.equal(row.is_permanent, false);
  assert.equal(row.created_by, 'Ada');
  assert.ok(calls.some((c) => c.url.includes('/profiles?') && c.body.muted_until === null));
  const note = calls.find((c) => c.url.endsWith('/notifications')).body;
  assert.match(note.body, /Chat.*jetzt bis .* gesperrt\. Grund: Wieder Streit/);
  const log = calls.find((c) => c.url.includes('admin_audit_log')).body;
  assert.equal(log.action, 'restrict_change');
  assert.equal(log.details.old_reason, 'Streit');
  assert.equal(log.details.expires_at, end);
  assert.equal(calls.some((c) => c.url.includes('admin_bans')), false);
});

test('a ban set with the quick action can be changed', async () => {
  const ban = { id: 'b', user_id: ID(4), reason: 'Spam', is_permanent: false, expires_at: inDays(2), banned_by: 'Ada' };
  const calls = server({ ban, uli: { is_banned: true } });
  const r = await change('Ada', ID(4), { scope: 'all', permanent: true });
  assert.equal(r.status, 200);
  const row = calls.find((c) => c.url.includes('admin_bans?on_conflict')).body;
  assert.equal(row.is_permanent, true);
  assert.equal(row.expires_at, null);
  assert.equal(row.reason, 'Spam');
  assert.equal(calls.some((c) => c.url.includes('user_restrictions?')), false);
  assert.equal(calls.find((c) => c.url.includes('admin_audit_log')).body.action, 'ban_change');
});

test('the sign-in of a bound profile leads to the person', async () => {
  const calls = server({ rows: [chat()] });
  assert.equal((await as('Mo', `/api/admin/users/${ID(9)}/block-change?uid=1`, { scope: 'chat', permanent: true })).status, 200);
  assert.equal(calls.find((c) => c.url.includes('user_restrictions?on_conflict')).body.user_id, ID(4));
});

test('a hidden mute is changed without telling the person', async () => {
  const calls = server({ rows: [chat({ scope: 'shadow_mute' })] });
  assert.equal((await change('Mo', ID(4), { scope: 'shadow_mute', permanent: true })).status, 200);
  assert.equal(calls.some((c) => c.url.includes('notif')), false);
});

test('rank, finished blocks and wrong areas', async () => {
  const calls = server({ rows: [chat({ expires_at: inDays(-1) })] });
  assert.equal((await change('Mo', ID(2), { scope: 'chat', permanent: true })).status, 403);
  assert.equal((await change('Uli', ID(5), { scope: 'chat', permanent: true })).status, 403);
  assert.equal((await change('Mo', ID(4), { scope: 'chat', permanent: true })).status, 409);
  assert.equal((await change('Mo', ID(4), { scope: 'keller', permanent: true })).status, 400);
  assert.equal(calls.length, 0);
});

test('the list of blocks shows the ban as well; lifting the chat ends the mute', async () => {
  const calls = server({ uli: { is_banned: true, muted_until: inDays(1) } });
  const r = await as('Mo', `/api/admin/users/${ID(4)}/restrictions`, null, 'GET');
  assert.deepEqual(r.data.restrictions.map((x) => x.scope).sort(), ['all', 'chat']);
  assert.equal((await as('Mo', `/api/admin/users/${ID(4)}/unrestrict`, { scopes: ['chat'] })).status, 200);
  assert.ok(calls.some((c) => c.method === 'PATCH' && c.url.includes('/profiles?') && c.body.muted_until === null));
});

test('a guild is removed by the team only, with reason, notice and log', async () => {
  const path = `/api/admin/guilds/${GUILD}/remove`;
  let calls = server();
  assert.equal((await as('Uli', path, { reason: 'x' })).status, 403);
  assert.equal((await as('Ed', path, { reason: 'x' })).status, 403);
  assert.equal((await as('Mo', path, {})).status, 400);
  assert.equal((await as('Mo', '/api/admin/guilds/abc/remove', { reason: 'x' })).status, 400);
  assert.equal(calls.length, 0);
  assert.equal((await as('Mo', path, { reason: 'Beleidigender Name' })).status, 200);
  assert.ok(calls.some((c) => c.method === 'DELETE' && c.url.includes(`/guilds?id=eq.${GUILD}`)));
  assert.match(calls.find((c) => c.url.endsWith('/notifications')).body.body, /Böser Name.*Beleidigender Name/);
  const log = calls.find((c) => c.url.includes('admin_audit_log')).body;
  assert.equal(log.action, 'guild_remove');
  assert.equal(log.target_username, 'Böser Name');
  // Not against somebody of the same or a higher rank; the own guild is fine.
  calls = server({ leader: ID(2) });
  assert.equal((await as('Mo', path, { reason: 'x' })).status, 403);
  assert.equal(calls.length, 0);
  server({ leader: ID(3) });
  assert.equal((await as('Mo', path, { reason: 'x' })).status, 200);
});
