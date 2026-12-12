// Run: node --test workers/spurensuche.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import worker from './api-worker.js';
import {
  articleEvents, buildTimeline, mergeEvents, parseSidejobEvents, parseVoteEvents, parseWikidataTimeline,
  tedEvents, wdDate,
} from './src/routes/spurensuche.js';

const lit = (value) => ({ value });

test('Wikidata dates: January 1st means a year', () => {
  assert.equal(wdDate('1958-06-14T00:00:00Z'), '1958-06-14');
  assert.equal(wdDate('2001-01-01T00:00:00Z'), '2001');
  assert.equal(wdDate('+1847-10-00T00:00:00Z'), '1847-10');
  assert.equal(wdDate(''), null);
});

test('Wikidata rows become dated events with their proof', () => {
  const st = 'http://www.wikidata.org/entity/statement/X-1';
  const out = parseWikidataTimeline({ results: { bindings: [
    { dir: lit('out'), prop: lit('http://www.wikidata.org/prop/P39'), st: lit(st), valLabel: lit('Bundesminister'), start: lit('2007-11-21T00:00:00Z'), end: lit('2009-10-28T00:00:00Z') },
    // Same statement again with a web reference: the reference is kept.
    { dir: lit('out'), prop: lit('http://www.wikidata.org/prop/P39'), st: lit(st), valLabel: lit('Bundesminister'), ref: lit('https://www.bundestag.de/x') },
    { dir: lit('in'), prop: lit('http://www.wikidata.org/prop/P112'), st: lit(`${st}2`), valLabel: lit('Beispiel AG'), point: lit('1990-01-01T00:00:00Z') },
    { dir: lit('out'), prop: lit('http://www.wikidata.org/prop/P108'), st: lit(`${st}3`), valLabel: lit('Q12345') },
    { dir: lit('out'), prop: lit('http://www.wikidata.org/prop/P108'), st: lit(`${st}4`), valLabel: lit('Stadtwerke') },
    { dir: lit('life'), prop: lit('http://www.wikidata.org/prop/direct/P569'), point: lit('1958-06-14T00:00:00Z') },
  ] } }, 'Q1');
  assert.deepEqual(out.events.map((e) => [e.date, e.kind, e.title]), [
    ['2007-11-21', 'amt', 'Bundesminister'],
    ['1990', 'firma', 'Gründet Beispiel AG'],
    ['1958-06-14', 'leben', 'Geboren'],
  ]);
  assert.equal(out.events[0].end, '2009-10-28');
  assert.deepEqual(out.events[0].source, { name: 'bundestag.de', url: 'https://www.bundestag.de/x' });
  assert.equal(out.events[1].source.url, 'https://www.wikidata.org/wiki/Q1');
  // A bare id label is dropped, an undated statement is kept apart.
  assert.deepEqual(out.undated.map((e) => e.title), ['Arbeit bei Stadtwerke']);
});

test('side jobs take the income year', () => {
  const ev = parseSidejobEvents({ data: [
    { id: 1, label: 'Beirat', sidejob_organization: { label: 'Bank X' }, income: '4000', job_title_extra: 'Einkommen im Jahr 2025', data_change_date: '2026-12-01' },
    { id: 2, label: 'Vortrag', income: null, data_change_date: '2026-03-04' },
  ] }, 'https://www.abgeordnetenwatch.de/profile/x');
  assert.equal(ev[0].date, '2025');
  assert.match(ev[0].detail, /4\.000 € im Jahr 2025/);
  assert.equal(ev[1].date, '2026-03-04');
  assert.equal(ev[1].detail, 'Nebentätigkeit');
});

test('votes get the poll date, undated votes are left out', () => {
  const ev = parseVoteEvents(
    { data: [
      { id: 1, vote: 'yes', poll: { id: 7, label: 'Haushalt', abgeordnetenwatch_url: 'https://api.abgeordnetenwatch.de/bundestag/x' } },
      { id: 2, vote: 'no', poll: { id: 8, label: 'Ohne Datum', abgeordnetenwatch_url: 'https://api.abgeordnetenwatch.de/y' } },
    ] },
    { data: [{ id: 7, field_poll_date: '2026-11-27' }] },
  );
  assert.equal(ev.length, 1);
  assert.equal(ev[0].detail, 'Stimme: Ja');
  assert.equal(ev[0].source.url, 'https://www.abgeordnetenwatch.de/bundestag/x');
});

test('contracts and articles must really name the topic', () => {
  const ted = tedEvents([
    { id: 'a', title: 'Züge', winner: 'Siemens Mobility GmbH', buyer: 'DB', date: '2026-01-02', url: 'u' },
    { id: 'b', title: 'Brot', winner: 'Bäckerei', buyer: 'Stadt', date: '2026-01-03', url: 'v' },
  ], 'Siemens');
  assert.deepEqual(ted.map((e) => e.id), ['ted-a']);
  const art = articleEvents([
    { title: 'Scholz in Paris', snippet: 'Olaf Scholz trifft …', date: '2026-01-01', url: 'x' },
    { title: 'Wetter', snippet: 'Sonne', date: '2026-01-01', url: 'y' },
  ], 'Olaf Scholz');
  assert.equal(art.length, 1);
});

test('merge sorts old to new and drops doubles', () => {
  const ev = mergeEvents([
    [{ date: '2020', title: 'B' }, { date: '1999-05-01', title: 'A' }],
    [{ date: '2020', title: 'b' }],
  ]);
  assert.deepEqual(ev.map((e) => e.date), ['1999-05-01', '2020']);
});

test('a failing source is named, the rest still answers', async () => {
  const r = await buildTimeline('Test', [
    ['Wikidata', async () => ({ entity: { id: 'Q1', name: 'Test' }, events: [{ date: '2000', title: 'X', kind: 'amt' }], undated: [] })],
    ['tagesschau.de', async () => { throw new Error('down'); }],
  ]);
  assert.equal(r.events.length, 1);
  assert.deepEqual(r.sources.map((s) => s.ok), [true, false]);
  assert.equal(r.unavailable, false);
});

test('the route wants a name', async () => {
  const res = await worker.fetch(new Request('https://api.example/api/spurensuche?topic=ab'), {}, { waitUntil() {} });
  assert.equal(res.status, 400);
  const post = await worker.fetch(new Request('https://api.example/api/spurensuche?topic=abc', { method: 'POST' }), {}, { waitUntil() {} });
  assert.equal(post.status, 405);
});
