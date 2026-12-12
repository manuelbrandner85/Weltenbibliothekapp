import test from 'node:test';
import assert from 'node:assert/strict';
import { cleanAnswers, cleanImagePaths, isSafeStoragePath } from './src/routes/admin/werkstatt.js';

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
