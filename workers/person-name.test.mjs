// Run: node --test workers/person-name.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { hasOwnName, isAutoName, personLabel } from './src/lib/person-name.js';

test('automatic account names are recognised', () => {
  assert.ok(isAutoName('user_1734567890123_456789'));
  assert.ok(isAutoName('user_3f2a9c1e'));
  assert.ok(isAutoName('user_0f1e2d3c4b5a69788796a5b4c3d2e1f0'));
  assert.ok(!isAutoName('user_anna'));
  assert.ok(!isAutoName('Manuel'));
});

test('the chosen name is shown, never a long number', () => {
  assert.equal(personLabel('user_1734567890123_456789', 'Anna'), 'Anna');
  assert.equal(personLabel('user_1734567890123_456789', ''), 'Mitglied');
  assert.equal(personLabel('Manuel', null), 'Manuel');
  assert.equal(personLabel('Manuel', 'Manu'), 'Manu');
  assert.ok(!hasOwnName('user_1734567890123_456789', null));
  assert.ok(hasOwnName('user_1734567890123_456789', 'Anna'));
});
