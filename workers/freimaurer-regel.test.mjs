import test from 'node:test';
import assert from 'node:assert/strict';
import { mitFreimaurerRegel, FREIMAURER_REGEL } from './src/lib/freimaurer-regel.js';

test('adds the rule when Freemasons are mentioned', () => {
  const m = mitFreimaurerRegel([{ role: 'user', content: 'Steuern die Freimaurer die Welt?' }]);
  assert.equal(m.length, 2);
  assert.equal(m[1].content, FREIMAURER_REGEL);
});

test('leaves other topics untouched', () => {
  const orig = [{ role: 'user', content: 'Wer waren die Templer?' }];
  assert.equal(mitFreimaurerRegel(orig), orig);
});

test('does not match words like Logik or Prolog', () => {
  const orig = [{ role: 'user', content: 'Logik und Prolog im Dialog' }];
  assert.equal(mitFreimaurerRegel(orig), orig);
});
