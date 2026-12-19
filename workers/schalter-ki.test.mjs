// Run: node --test workers/schalter-ki.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  NOTICE_TEXT_MAX, buildSuggestPrompt, cleanSuggestion, parseSuggestRequest, pickSuggestions, suggestNoticeTexts,
} from './src/lib/schalter-ki.js';
import { AI_BUSY_MSG } from './src/lib/ai.js';

test('request: kind and world are checked, text is capped', () => {
  assert.deepEqual(parseSuggestRequest({ kind: 'warn', world: 'materie', text: ' Karte langsam ' }),
    { ok: true, kind: 'warn', world: 'materie', text: 'Karte langsam' });
  assert.equal(parseSuggestRequest({ kind: 'boom' }).ok, false);
  assert.equal(parseSuggestRequest({}).ok, false);
  assert.equal(parseSuggestRequest(null).ok, false);
  assert.equal(parseSuggestRequest({ kind: 'info', world: 'mars' }).ok, false);
  assert.equal(parseSuggestRequest({ kind: 'info', text: 5 }).ok, false);
  assert.equal(parseSuggestRequest({ kind: 'info', text: 'x'.repeat(NOTICE_TEXT_MAX + 1) }).ok, false);
  assert.equal(parseSuggestRequest({ kind: 'info', text: 'x'.repeat(NOTICE_TEXT_MAX) }).ok, true);
  // Maintenance is for the whole app.
  assert.equal(parseSuggestRequest({ kind: 'maintenance', world: 'energie' }).world, null);
  assert.equal(parseSuggestRequest({ kind: 'good', world: 'alle' }).world, 'alle');
});

test('prompt names kind, place and the draft', () => {
  const p = buildSuggestPrompt({ kind: 'good', world: 'energie', text: 'Neue Meditation' });
  assert.match(p.system, /JSON/);
  assert.match(p.user, /gute Nachricht/);
  assert.match(p.user, /Energie/);
  assert.match(p.user, /Neue Meditation/);
  const empty = buildSuggestPrompt({ kind: 'maintenance', world: null, text: '' });
  assert.match(empty.user, /ganze App/);
  assert.match(empty.user, /kein Entwurf/i);
});

test('suggestions become short plain text', () => {
  assert.equal(cleanSuggestion('  1. **Heute** <b>Live</b>\n um 20 Uhr  '), 'Heute Live um 20 Uhr');
  assert.equal(cleanSuggestion('"Neue Lektionen sind da."'), 'Neue Lektionen sind da.');
  assert.equal(cleanSuggestion('- Punkt'), 'Punkt');
  assert.equal(cleanSuggestion(42), '');
  const long = cleanSuggestion('Wort '.repeat(100));
  assert.ok(long.length <= NOTICE_TEXT_MAX);
  assert.ok(long.endsWith('\u2026'));
  assert.ok(!cleanSuggestion('a\u2063wb:{"x":1}').includes('\u2063'));
});

test('at most three different suggestions', () => {
  assert.deepEqual(pickSuggestions({ vorschlaege: ['A', 'a', '', 'B', 7, 'C', 'D'] }), ['A', 'B', 'C']);
  assert.deepEqual(pickSuggestions(['X']), ['X']);
  assert.deepEqual(pickSuggestions({ falsch: true }), []);
  assert.deepEqual(pickSuggestions(null), []);
});

test('asks the AI once and reports a busy AI', async () => {
  let calls = 0;
  const ok = await suggestNoticeTexts({}, { kind: 'info', world: 'materie', text: '' }, async (env, sys, user, max) => {
    calls++;
    assert.ok(max <= 1000);
    return { vorschlaege: ['Eins.', 'Zwei.', 'Drei.', 'Vier.'] };
  });
  assert.equal(calls, 1);
  assert.deepEqual(ok, ['Eins.', 'Zwei.', 'Drei.']);
  await assert.rejects(
    suggestNoticeTexts({}, { kind: 'info', world: null, text: '' }, async () => ({ vorschlaege: [] })),
    { message: AI_BUSY_MSG });
  await assert.rejects(
    suggestNoticeTexts({}, { kind: 'info', world: null, text: '' }, async () => { throw new Error(AI_BUSY_MSG); }),
    { message: AI_BUSY_MSG });
});
