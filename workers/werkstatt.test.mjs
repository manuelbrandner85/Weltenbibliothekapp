import test from 'node:test';
import assert from 'node:assert/strict';
import { cleanAnswers, cleanImagePaths, isSafeStoragePath } from './src/routes/admin/werkstatt.js';
import { entscheide, liveUrteil } from './src/cron/werkstatt-wache.js';

test('only Werkstatt storage paths are served', () => {
  assert.equal(isSafeStoragePath('uploads/0f8fad5b-d9cb-469f-a165-70867728950e.jpg'), true);
  assert.equal(isSafeStoragePath('412/shots/9876543210/wissen_start.png'), true);
  assert.equal(isSafeStoragePath('../avatars/x.png'), false);
  assert.equal(isSafeStoragePath('uploads/../../secret.jpg'), false);
  assert.equal(isSafeStoragePath('412/shots/1/x.jpg'), false);
  assert.equal(isSafeStoragePath('uploads/abc.jpg'), false);
  assert.equal(isSafeStoragePath(''), false);
});

test('images keep only own uploads, at most six', () => {
  const ok = 'uploads/0f8fad5b-d9cb-469f-a165-70867728950e.png';
  const list = cleanImagePaths([ok, { path: ok }, '412/shots/1/a.png', 'http://evil/x.png', 7, null,
    ok, ok, ok, ok, ok]);
  assert.equal(list.length, 6);
  assert.deepEqual(list[0], { path: ok });
  assert.equal(cleanImagePaths('nope').length, 0);
});

test('answers are trimmed, limited and need both parts', () => {
  const a = cleanAnswers([
    { frage: '  Farbe? ', antwort: ' Gold ' },
    { frage: 'Leer', antwort: '' },
    { frage: 'x'.repeat(500), antwort: 'y'.repeat(2000) },
    'kaputt',
  ]);
  assert.equal(a.length, 2);
  assert.deepEqual(a[0], { frage: 'Farbe?', antwort: 'Gold' });
  assert.equal(a[1].frage.length, 300);
  assert.equal(a[1].antwort.length, 1000);
});

test('watch restarts stuck orders, leaves living ones alone', () => {
  const now = Date.parse('2026-12-13T18:00:00Z');
  const vor = (min) => new Date(now - min * 60_000).toISOString();
  const bau = { status: 'building', heartbeat_at: vor(30), attempts: 0 };
  assert.equal(entscheide(bau, null, now), 'neu');
  assert.equal(entscheide({ ...bau, heartbeat_at: vor(3) }, null, now), null);
  assert.equal(entscheide(bau, { status: 'in_progress' }, now), null);
  assert.equal(entscheide(bau, { status: 'completed' }, now), 'neu');
  assert.equal(entscheide({ ...bau, attempts: 2 }, null, now), 'fehler');
  assert.equal(entscheide({ status: 'planning', created_at: vor(900) }, null, now), 'fehler');
  assert.equal(entscheide({ status: 'paused', resume_at: vor(1) }, null, now), 'weiter');
  assert.equal(entscheide({ status: 'paused', resume_at: vor(-60) }, null, now), null);
  assert.equal(entscheide({ status: 'paused', resume_at: null }, null, now), null);
  assert.equal(entscheide({ status: 'ready', heartbeat_at: vor(900) }, null, now), null);
});

test('an update counts as delivered only when every run is done and fine', () => {
  const now = Date.parse('2026-12-13T18:00:00Z');
  const vor = (min) => new Date(now - min * 60_000).toISOString();
  const lauf = (status, conclusion) => ({ event: 'push', status, conclusion });
  assert.equal(liveUrteil([lauf('completed', 'success'), lauf('completed', 'skipped')], vor(20), now), 'ok');
  assert.equal(liveUrteil([lauf('completed', 'success'), lauf('in_progress', null)], vor(20), now), null);
  assert.equal(liveUrteil([lauf('completed', 'failure'), lauf('in_progress', null)], vor(20), now), 'fehler');
  assert.equal(liveUrteil([], vor(5), now), null);
  assert.equal(liveUrteil([], vor(100), now), 'fehler');
  assert.equal(liveUrteil([lauf('completed', 'success')], vor(1), now), null);
});
