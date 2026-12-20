// Run: node --test workers/saved.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { NO_MATCH } from './src/lib/dispatch.js';
import { areaOf } from './src/lib/area-gate.js';
import { MAX_ENTRIES, MAX_ENTRY_CHARS, SAVED_PATH, cleanEntries, handleSavedRoutes } from './src/routes/saved.js';

const ME = '11111111-1111-4111-8111-111111111111';
const OTHER = '22222222-2222-4222-8222-222222222222';
const env = { SUPABASE_SERVICE_ROLE_KEY: 'test' };
const json = (v, status = 200) => new Response(JSON.stringify(v), { status });

async function call(method, body, { username = 'Anna', profileId = ME, answer = () => json({}), environment = env } = {}) {
  const real = globalThis.fetch;
  const calls = [];
  globalThis.fetch = async (url, init = {}) => {
    calls.push({ url: String(url), method: init.method || 'GET', body: init.body ? JSON.parse(init.body) : null });
    return answer(String(url), init);
  };
  const url = new URL(`https://w.example${SAVED_PATH}`);
  const request = new Request(url, { method, ...(body === undefined ? {} : { body: typeof body === 'string' ? body : JSON.stringify(body) }) });
  try {
    const res = await handleSavedRoutes(request, environment, {}, url, SAVED_PATH, method, {
      requireActor: async () => (profileId === 'none'
        ? { actor: null, response: json({ code: 'auth_required' }, 401) }
        : { actor: { uid: OTHER, profileId, username }, response: null }),
    });
    return { status: res.status, out: await res.json(), calls };
  } finally {
    globalThis.fetch = real;
  }
}

const entry = (over = {}) => ({ k: 'tresor', i: '7', d: { x: 'Text' }, t: 1766224800000, ...over });

test('other paths are left alone', async () => {
  assert.equal(await handleSavedRoutes(new Request('https://w.example/x'), env, {}, null, '/x', 'GET'), NO_MATCH);
});

test('only a signed-in account with a chosen name', async () => {
  assert.equal((await call('POST', {}, { profileId: 'none' })).status, 401);
  for (const username of [null, 'user_1234567890ab']) {
    const r = await call('POST', { entries: [entry()] }, { username });
    assert.equal(r.status, 403);
    assert.equal(r.out.code, 'name_needed');
    assert.equal(r.calls.length, 0);
  }
  assert.equal((await call('POST', {}, { profileId: null })).status, 403);
});

test('the account comes from the sign-in, never from the request', async () => {
  const r = await call('POST', { p_profile: OTHER, profile: ME, epoch: 3, since: 12, entries: [entry()] },
    { answer: () => json({ on: true, epoch: 3, cursor: 13, more: false, refused: [], entries: [] }) });
  assert.equal(r.status, 200);
  assert.ok(r.calls[0].url.endsWith('/rpc/saved_sync'));
  assert.equal(r.calls[0].body.p_profile, ME);
  assert.equal(r.calls[0].body.p_since, 12);
  assert.equal(r.calls[0].body.p_turn_on, false);
  assert.deepEqual(r.calls[0].body.p_entries, [entry()]);
  assert.equal(r.out.cursor, 13);
});

test('what belongs to another account is not mixed in', async () => {
  const r = await call('POST', { profile: OTHER, entries: [entry()] });
  assert.equal(r.out.other, true);
  assert.equal(r.calls.length, 0);
});

test('entries are checked one by one', () => {
  const { entries, refused } = cleanEntries([
    entry(), entry({ i: '8', x: true }), entry({ k: 'quatsch' }), entry({ i: '' }), entry({ t: 'x' }),
    entry({ i: '9', d: 'kein Objekt' }), entry({ i: '10', d: { x: 'a'.repeat(MAX_ENTRY_CHARS) } }),
    entry({ i: '11', d: { x: 'a\u0000b', y: '\\u0000' } }),
  ]);
  assert.deepEqual(entries.map((e) => e.i), ['7', '8', '11']);
  assert.equal(entries[1].d, undefined);
  assert.deepEqual(entries[2].d, { x: 'ab', y: '\\u0000' });
  assert.deepEqual(refused.map((e) => e.why), ['invalid', 'invalid', 'invalid', 'invalid', 'too_long']);
  assert.equal(cleanEntries(Array(MAX_ENTRIES + 1).fill(entry())), null);
  assert.equal(cleanEntries('x'), null);
  assert.deepEqual(cleanEntries(undefined), { entries: [], refused: [] });
});

test('refused entries reach the phone', async () => {
  const r = await call('POST', { entries: [entry({ k: 'quatsch' })] },
    { answer: () => json({ on: true, epoch: 1, refused: [{ k: 'karte', i: '1', why: 'full' }], entries: [] }) });
  assert.deepEqual(r.out.refused.map((e) => e.why), ['full', 'invalid']);
});

test('broken requests and a database that is away', async () => {
  assert.equal((await call('POST', '{')).status, 400);
  assert.equal((await call('POST', { entries: 'x' })).status, 400);
  assert.equal((await call('PUT', {})).status, 405);
  const r = await call('POST', { entries: [] }, { answer: () => new Response('', { status: 500 }) });
  assert.equal(r.status, 502);
  assert.match(r.out.error, /bleibt auf deinem Handy/);
});

test('switching off deletes, the export lists everything', async () => {
  const off = await call('DELETE', undefined, { answer: () => json(4) });
  assert.ok(off.calls[0].url.endsWith('/rpc/saved_clear'));
  assert.deepEqual(off.calls[0].body, { p_profile: ME });
  assert.equal(off.out.deleted, 4);
  let page = 0;
  const all = await call('GET', undefined, { answer: () => json(Array(page++ === 0 ? 1000 : 2).fill({ kind: 'karte' })) });
  assert.equal(all.out.count, 1002);
  assert.ok(all.calls.every((c) => c.url.includes(`profile_id=eq.${ME}`) && c.url.includes('deleted=is.false')));
});

test('a closed account can still take its things along or delete them', () => {
  assert.equal(areaOf('DELETE', SAVED_PATH), null);
});

test('the tables are closed and go with the account', () => {
  const sql = readFileSync(fileURLToPath(new URL('../supabase/migrations/20261220_v227_saved_with_account.sql', import.meta.url)), 'utf8');
  for (const t of ['user_saved_state', 'user_saved_entries']) {
    assert.ok(sql.includes(`ALTER TABLE public.${t} ENABLE ROW LEVEL SECURITY`));
  }
  assert.equal(sql.match(/REFERENCES public\.profiles\(id\) ON DELETE CASCADE/g).length, 2);
  assert.match(sql, /REVOKE ALL ON public\.user_saved_state, public\.user_saved_entries FROM PUBLIC, anon, authenticated/);
  assert.ok(!/GRANT[^;]*TO[^;]*(anon|authenticated)/.test(sql));
});
