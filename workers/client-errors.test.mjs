// Run: node --test workers/client-errors.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { anonymize, cleanClientError, groupErrors, isOnlyOffline, placeOf, storeClientError } from './src/lib/client-errors.js';
import { handleCoreRoutes } from './src/routes/core.js';

test('nothing that names a person is kept', () => {
  const t = anonymize('anna.b@mail.example 11111111-2222-4333-8444-555555555555 '
    + 'https://x.example/a/b?token=abc&u=1 eyJhbGciOi.abc.def user_0123456789abcdef +49 170 1234567');
  for (const bad of ['anna', '11111111', 'token=', 'eyJ', '0123456789abcdef', '1234567']) assert.ok(!t.includes(bad), bad);
  assert.ok(t.includes('https://x.example/a/b'));
});

test('a row has the version, odd values are dropped', () => {
  const r = cleanClientError({ error: 'Null check', stack_trace: '#0 a', app_version: '5.81.0', build_stamp: 1800000000, timestamp: 'x' });
  assert.equal(r.app_version, '5.81.0');
  assert.equal(r.build_stamp, 1800000000);
  assert.equal(r.stack, '#0 a');
  assert.equal(r.client_timestamp, null);
  assert.equal(cleanClientError({ error: 'x', app_version: '1; drop' }).app_version, null);
  assert.equal(cleanClientError(null), null);
  assert.equal(cleanClientError({ error: '  ' }), null);
});

test('missing internet is not an error of the app', () => {
  assert.ok(isOnlyOffline('ClientException with SocketException: Failed host lookup'));
  assert.equal(cleanClientError({ error: 'TimeoutException after 0:00:10' }), null);
  assert.ok(!isOnlyOffline('RangeError (index): 3'));
});

test('same errors are one line, the place is in our code', () => {
  const g = groupErrors([
    { error: 'RangeError: 3', received_at: '2026-12-20T10:00:00Z', app_version: '5.81.0', stack: '#0 x (dart:core)\n#1 y (package:weltenbibliothek/screens/a.dart:12:3)' },
    { error: 'RangeError: 7', received_at: '2026-12-20T11:00:00Z', app_version: '5.80.0' },
    { error: 'Other', received_at: '2026-12-20T12:00:00Z' },
  ]);
  assert.equal(g.length, 2);
  assert.deepEqual([g[0].count, g[0].last, g[0].place, g[0].versions],
    [2, '2026-12-20T11:00:00Z', 'screens/a.dart:12', ['5.81.0', '5.80.0']]);
  assert.equal(placeOf('#0 (dart:core)'), null);
});

test('both addresses answer, the limiter stops floods', async () => {
  for (const p of ['/api/error-report', '/errors/report']) {
    const jobs = [];
    const req = new Request(`https://x${p}`, { method: 'POST', body: '{}' });
    const r = await handleCoreRoutes(req, {}, { waitUntil: (j) => jobs.push(j) }, new URL(req.url), p, 'POST');
    assert.equal(r.status, 200);
    await Promise.all(jobs);
  }
  const post = () => new Request('https://x/errors/report', { method: 'POST', body: JSON.stringify({ error: 'A' }) });
  let sent = 0;
  const f = async () => { sent++; return new Response(null, { status: 201 }); };
  assert.equal(await storeClientError(post(), { SUPABASE_SERVICE_ROLE_KEY: 'k' }, f), true);
  assert.equal(await storeClientError(post(), { SUPABASE_SERVICE_ROLE_KEY: 'k', UPDATE_REPORT_LIMITER: { limit: async () => ({ success: false }) } }, f), false);
  assert.equal(sent, 1);
});
