// Run: node --test workers/feature-flags.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { FLAG_VALUE_MAX, parseFlagValue } from './src/routes/admin/misc.js';

test('empty flag values clear the text', () => {
  assert.deepEqual(parseFlagValue(undefined), { ok: true, value: null });
  assert.deepEqual(parseFlagValue(null), { ok: true, value: null });
  assert.deepEqual(parseFlagValue(''), { ok: true, value: null });
});

test('text with settings trailer is kept as it is', () => {
  const v = 'Server-Umzug\n\u2063wb:{"type":"warn","until":"2026-12-19T21:00:00.000Z"}';
  assert.deepEqual(parseFlagValue(v), { ok: true, value: v });
  const longest = 'x'.repeat(FLAG_VALUE_MAX);
  assert.equal(parseFlagValue(longest).ok, true);
});

test('wrong types and too long values are refused', () => {
  assert.equal(parseFlagValue({ text: 'a' }).ok, false);
  assert.equal(parseFlagValue(5).ok, false);
  assert.equal(parseFlagValue('x'.repeat(FLAG_VALUE_MAX + 1)).ok, false);
});
