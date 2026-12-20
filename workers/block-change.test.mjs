// Run: node --test workers/block-change.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import { _hmacSha256Hex } from './src/lib/auth.js';
import { endHiddenMutes } from './src/cron/hidden-mutes.js';
import { scopesFromProfileFlags } from './src/lib/admin-helpers.js';
import { MUTED_FOREVER, blockRuns, mergeBlocks, readChange, untilText } from './src/routes/admin/block-change.js';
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

const flagsOf = (calls) => calls.find((c) => c.method === 'PATCH' && c.url.includes('/profiles?'))?.body;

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
  assert.equal(flagsOf(calls).muted_until, end);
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

test('a mute made shorter or longer ends at the new time in row and profile', async () => {
  // Once as a quick mute that only stands in the profile, once with a row.
  for (const setup of [{ uli: { muted_until: inDays(5) } }, { rows: [chat({ expires_at: inDays(5) })], uli: { muted_until: inDays(5) } }]) {
    for (const days of [1, 20]) {
      const calls = server(setup);
      const end = inDays(days);
      assert.equal((await change('Mo', ID(4), { scope: 'chat', expires_at: end })).status, 200);
      assert.equal(flagsOf(calls).muted_until, end);
      assert.equal(calls.find((c) => c.url.includes('user_restrictions?on_conflict')).body.expires_at, end);
      assert.deepEqual(scopesFromProfileFlags(flagsOf(calls), Date.parse(end) - 1), ['chat']);
      assert.deepEqual(scopesFromProfileFlags(flagsOf(calls), Date.parse(end) + 1), []);
    }
  }
});

test('a permanent mute holds for readers of the profile too', async () => {
  const calls = server({ uli: { muted_until: inDays(1) } });
  assert.equal((await change('Mo', ID(4), { scope: 'chat', permanent: true })).status, 200);
  assert.equal(flagsOf(calls).muted_until, MUTED_FOREVER);
  assert.deepEqual(scopesFromProfileFlags(flagsOf(calls), Date.now() + 50 * 366 * 86400000), ['chat']);
  const shown = mergeBlocks([], null, flagsOf(calls))[0];
  assert.equal(shown.is_permanent, true);
  assert.equal(shown.expires_at, null);
});

test('a changed hidden mute stays in the profile and ends with its time', async () => {
  let calls = server({ uli: { shadow_banned: true } });
  const end = inDays(3);
  assert.equal((await change('Mo', ID(4), { scope: 'shadow_mute', expires_at: end })).status, 200);
  assert.deepEqual(flagsOf(calls), { shadow_banned: true });
  assert.equal(calls.find((c) => c.url.includes('user_restrictions?on_conflict')).body.expires_at, end);
  // The cron job: profile first, then the finished row.
  const later = Date.parse(end) + 60000;
  calls = server({ rows: [{ id: 'r7', user_id: ID(4) }] });
  assert.equal(await endHiddenMutes({}, later), 1);
  assert.deepEqual(calls.map((c) => c.method), ['PATCH', 'DELETE']);
  assert.deepEqual(calls[0].body, { shadow_banned: false });
  assert.ok(calls[0].url.includes(ID(4)));
  assert.ok(calls[1].url.includes('id=in.(r7)') && calls[1].url.includes('expires_at=lte.'));
  calls = server();
  assert.equal(await endHiddenMutes({}, later), 0);
  assert.equal(calls.length, 0);
});

test('a failed profile stops the change before the row', async () => {
  const calls = server({ rows: [chat()] });
  const inner = globalThis.fetch;
  globalThis.fetch = async (u, init = {}) => (init.method === 'PATCH' ? new Response('', { status: 500 }) : inner(u, init));
  assert.equal((await change('Mo', ID(4), { scope: 'chat', permanent: true })).status, 502);
  assert.equal(calls.length, 0);
});

test('lifting ends row and profile, whichever button is used', async () => {
  const gone = (calls, scope) => calls.some((c) => c.method === 'DELETE' && c.url.includes('user_restrictions?') && c.url.includes(scope));
  let calls = server({ rows: [chat({ scope: 'shadow_mute' })] });
  assert.equal((await as('Mo', `/api/admin/users/${ID(4)}/unrestrict`, { scopes: ['shadow_mute'] })).status, 200);
  assert.ok(gone(calls, 'shadow_mute'));
  assert.deepEqual(flagsOf(calls), { shadow_banned: false });
  calls = server();
  assert.equal((await as('Root', `/api/admin/users/${ID(4)}/shadow-ban`, { enable: false })).status, 200);
  assert.ok(gone(calls, 'shadow_mute'));
  assert.deepEqual(flagsOf(calls), { shadow_banned: false });
  for (const [path, body] of [
    [`/api/admin/users/${ID(4)}/temp-mute`, { duration_minutes: 0 }],
    [`/api/admin/users/${ID(4)}/unmute`, {}],
    ['/api/moderation/unmute-user', { user_id: ID(4) }],
  ]) {
    calls = server();
    assert.equal((await as('Mo', path, body)).status, 200, path);
    assert.ok(gone(calls, 'eq.chat'), path);
    assert.deepEqual(flagsOf(calls), { muted_until: null }, path);
  }
  // A new mute leaves a stored block alone.
  calls = server();
  assert.equal((await as('Mo', `/api/admin/users/${ID(4)}/temp-mute`, { duration_minutes: 5 })).status, 200);
  assert.equal(gone(calls, 'eq.chat'), false);
});

test('a new area block replaces the end in the profile', async () => {
  const calls = server({ uli: { muted_until: MUTED_FOREVER } });
  assert.equal((await as('Mo', `/api/admin/users/${ID(4)}/restrict`, { scopes: ['chat', 'shadow_mute'], duration_h: 24 })).status, 200);
  const row = calls.find((c) => c.url.includes('user_restrictions?on_conflict')).body[0];
  assert.deepEqual(flagsOf(calls), { muted_until: row.expires_at, shadow_banned: true });
});

test('undoing a mute does not lift a block changed since', async () => {
  const undo = async (rows) => {
    const calls = server({ rows });
    const inner = globalThis.fetch;
    globalThis.fetch = async (u, init = {}) => (String(u).includes('admin_audit_log?id=eq.') && !init.method
      ? Response.json([{ id: 'a1', undo_payload: { action: 'temp_unmute', user_id: ID(4) } }]) : inner(u, init));
    return { r: await as('Root', '/api/admin/audit-log/a1/undo', {}), calls };
  };
  const kept = await undo([chat()]);
  assert.equal(kept.r.status, 409);
  assert.equal(flagsOf(kept.calls), undefined);
  const done = await undo([]);
  assert.equal(done.r.status, 200);
  assert.deepEqual(flagsOf(done.calls), { muted_until: null });
});
