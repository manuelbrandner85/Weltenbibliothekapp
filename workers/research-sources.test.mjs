// Run: node --test workers/research-sources.test.mjs
// Normalizers and routes of the research sources added on 11.12.2026.
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import {
  asWebAddress, parseAwSidejobs, parseAwVotes, parseCore, parseDestatisFind, parseEpMeps, parseEurostatToc,
  parseGleifRelations, parseLobbyRegister, parseTed, parseWaybackCdx, parseWikidataNetwork, pickPolitician,
} from './src/lib/research.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const answer = (handler) => {
  const calls = [];
  globalThis.fetch = async (target, init) => {
    calls.push({ target: String(target), init });
    return handler(String(target), init);
  };
  return calls;
};
const get = async (path, env = {}) => {
  const r = await worker.fetch(new Request(`https://api.example${path}`), env, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
};
const json = (data, status = 200) => new Response(JSON.stringify(data), { status });

test('abgeordnetenwatch: exact politician, side jobs and votes', () => {
  const list = { meta: { result: { total: 2 } }, data: [
    { id: 1, label: 'Karla Lauterbach' },
    { id: 2, label: 'Karl Lauterbach', party: { label: 'SPD' }, abgeordnetenwatch_url: 'https://api.abgeordnetenwatch.de/profile/karl' },
  ] };
  assert.deepEqual(pickPolitician(list, 'karl lauterbach'), { id: 2, name: 'Karl Lauterbach', party: 'SPD', url: 'https://www.abgeordnetenwatch.de/profile/karl' });
  assert.equal(pickPolitician(list, 'Lauterbach'), null);
  assert.equal(pickPolitician({ meta: { result: { total: 1 } }, data: [{ id: 3, label: 'Eine Person' }] }, 'Person').id, 3);

  const s = parseAwSidejobs({ meta: { result: { total: 3 } }, data: [{
    id: 9, label: 'Mitglied des Kuratoriums', sidejob_organization: { label: 'Stiftung X' }, income: null,
    field_city: { label: 'Hamburg' }, field_topics: [{ label: 'Bildung' }], data_change_date: '2026-01-14',
  }] }, 0, 1, 'https://www.abgeordnetenwatch.de/profile/karl');
  assert.deepEqual([s.items[0].organization, s.items[0].city, s.items[0].topics, s.items[0].income, s.total, s.hasMore],
    ['Stiftung X', 'Hamburg', ['Bildung'], null, 3, true]);

  const v = parseAwVotes({ meta: { result: { total: 1 } }, data: [{
    id: 5, vote: 'no_show', poll: { label: 'Reform ', abgeordnetenwatch_url: 'https://api.abgeordnetenwatch.de/bundestag/21/abstimmungen/reform' },
    fraction: { label: 'SPD' },
  }] }, 0, 20);
  assert.deepEqual([v.items[0].title, v.items[0].vote, v.items[0].url], ['Reform', 'Nicht abgestimmt', 'https://www.abgeordnetenwatch.de/bundestag/21/abstimmungen/reform']);
});

test('European Parliament: every word of the name, accents ignored', () => {
  const d = { data: [
    { identifier: '1909', givenName: 'Bernd', familyName: 'Lange', 'api:country-of-representation': 'DE', 'api:political-group': 'S&D' },
    { identifier: '1', givenName: 'José', familyName: 'Langeweg' },
    { identifier: '2', givenName: 'José', familyName: 'Pérez' },
  ] };
  assert.deepEqual(parseEpMeps(d, 'Lange', 0, 20).items.map((m) => [m.name, m.url]), [['Bernd Lange', 'https://www.europarl.europa.eu/meps/de/1909']]);
  assert.equal(parseEpMeps(d, 'jose perez', 0, 20).items[0].id, '2');
  assert.equal(parseEpMeps(d, '', 0, 20).total, 0);
});

test('GLEIF level 2 becomes edges, parents point at the company', () => {
  const rec = (lei, name) => ({ data: { id: lei, attributes: { lei, entity: { legalName: { name }, jurisdiction: 'DE', legalAddress: { country: 'DE' } } } } });
  const r = parseGleifRelations({ lei: 'SELF', name: 'Muster AG' }, {
    directParent: rec('P1', 'Holding GmbH'),
    ultimateParent: rec('P1', 'Holding GmbH'),
    children: { meta: { pagination: { total: 1 } }, data: [rec('C1', 'Tochter GmbH').data, rec('SELF', 'Muster AG').data] },
  });
  assert.deepEqual(r.items.map((e) => [e.type, e.from, e.to]), [
    ['Direkte Muttergesellschaft', 'Holding GmbH', 'Muster AG'],
    ['Tochtergesellschaft', 'Muster AG', 'Tochter GmbH'],
  ]);
  assert.equal(r.items[0].url, 'https://search.gleif.org/#/record/P1');
  assert.deepEqual(parseGleifRelations({ lei: 'X', name: 'X' }, {}).items, []);
});

test('Wikidata network: direction, labels, LEI and no unnamed nodes', () => {
  const b = (dir, p, q, label) => ({ dir: { value: dir }, prop: { value: `http://www.wikidata.org/prop/direct/${p}` }, other: { value: `http://www.wikidata.org/entity/${q}` }, otherLabel: { value: label } });
  const r = parseWikidataNetwork({ results: { bindings: [
    { self: { value: 'http://www.wikidata.org/entity/Q81230' }, selfLabel: { value: 'Siemens' } },
    { lei: { value: 'W38RGI023J3WT1HWRP32' } },
    b('out', 'P127', 'Q1', 'BlackRock'),
    b('in', 'P108', 'Q2', 'Anna Beispiel'),
    b('out', 'P1830', 'Q3', 'Q3'),
    b('out', 'P127', 'Q1', 'BlackRock'),
  ] } }, 'Q81230', 'siemens');
  assert.deepEqual(r.leis, ['W38RGI023J3WT1HWRP32']);
  assert.deepEqual(r.items.map((e) => [e.from, e.relation, e.to]), [
    ['Siemens', 'gehört (teilweise) zu', 'BlackRock'],
    ['Anna Beispiel', 'arbeitet/arbeitete für', 'Siemens'],
  ]);
});

test('TED notices in German where possible', () => {
  const r = parseTed({ totalNoticeCount: 45, notices: [{
    'publication-number': '864220-2026', 'publication-date': '2026-12-11+01:00', 'notice-type': 'can-standard',
    'notice-title': { swe: 'Sv', deu: 'Lieferung' }, 'buyer-name': { deu: ['ÖBB'] }, 'winner-name': { deu: ['Siemens', 'Siemens'] },
  }] }, 2, 20);
  assert.deepEqual([r.items[0].title, r.items[0].buyer, r.items[0].winner, r.items[0].date, r.hasMore], ['Lieferung', 'ÖBB', 'Siemens', '2026-12-11', true]);
  assert.match(r.items[0].url, /ted\.europa\.eu\/de\/notice\/-\/detail\/864220-2026$/);
});

test('statistics: Destatis tables and Eurostat table of contents', () => {
  const d = parseDestatisFind({ Tables: [{ Code: '13211-0001', Content: 'Arbeitslose:\nDeutschland, Monate', Time: '' }] });
  assert.deepEqual([d.items[0].title, d.items[0].url], ['Arbeitslose: Deutschland, Monate', 'https://genesis.destatis.de/datenbank/online/table/13211-0001']);
  assert.deepEqual(parseDestatisFind({ Tables: null }).items, []);
  const toc = ['"title"\t"code"\t"type"', '"  Arbeitslosenquote nach Region"\t"tgs00010"\t"table"\t"10.12.2026"\t" "\t"2014"\t"2025"\t1',
    '"  Arbeitslosenquote nach Region"\t"tgs00010"\t"table"', '"Arbeit"\t"lab"\t"folder"'].join('\n');
  const e = parseEurostatToc(toc, 'Arbeitslosenquote');
  assert.deepEqual(e.items.map((i) => [i.code, i.period]), [['tgs00010', '2014–2025']]);
});

test('Wayback: only web addresses, newest snapshot first', () => {
  assert.equal(asWebAddress('https://www.Bundestag.de/presse'), 'www.bundestag.de/presse');
  assert.equal(asWebAddress('bundestag.de'), 'bundestag.de');
  assert.equal(asWebAddress('Angela Merkel'), null);
  const r = parseWaybackCdx([['timestamp', 'original', 'statuscode'], ['19961019115026', 'http://bundestag.de/', '200'], ['20261210030358', 'https://bundestag.de/', '200']], 0, 1);
  assert.deepEqual([r.items[0].date, r.items[0].archiveUrl, r.total, r.hasMore], ['2026-12-10', 'https://web.archive.org/web/20261210030358/https://bundestag.de/', 2, true]);
});

test('CORE papers and the V2 lobby register total', () => {
  const c = parseCore({ totalHits: 41656, results: [{ id: 1, title: 'Microplastics', yearPublished: 2023, authors: [{ name: 'A' }], doi: '10.1/x', links: [{ type: 'display', url: 'https://core.ac.uk/works/1' }] }] }, 0, 10);
  assert.deepEqual([c.items[0].year, c.items[0].authors, c.items[0].url, c.items[0].source, c.hasMore], [2023, ['A'], 'https://core.ac.uk/works/1', 'CORE', true]);
  assert.equal(parseLobbyRegister({ totalResultCount: 120, resultCount: 50, results: [] }, 0, 20).total, 120);
});

test('lobby register: V1 without key, V2 with the key from env', async () => {
  const entry = { registerNumber: 'R1', lobbyistIdentity: { name: 'Muster AG' } };
  let calls = answer(() => json({ resultCount: 1, results: [entry] }));
  assert.equal((await get('/api/kaninchenbau/lobbying?topic=Muster')).body.entries[0].name, 'Muster AG');
  assert.ok(calls.every((c) => c.target.startsWith('https://www.lobbyregister.bundestag.de/sucheJson')));

  calls = answer(() => json({ totalResultCount: 1, resultCount: 1, cursor: 'c1', results: [entry] }));
  const { body } = await get('/api/kaninchenbau/lobbying?topic=Muster2', { LOBBYREGISTER_API_KEY: 'test-key' });
  assert.equal(body.entries[0].name, 'Muster AG');
  assert.match(calls[0].target, /^https:\/\/api\.lobbyregister\.bundestag\.de\/rest\/v2\/registerentries\?q=Muster2/);
  assert.equal(calls[0].init.headers.Authorization, 'ApiKey test-key');
});

test('OpenAlex gets the key only when it is set', async () => {
  let calls = answer(() => json({ meta: { count: 0 }, results: [] }));
  await get('/api/kaninchenbau/openalex?topic=Klima');
  assert.ok(!calls[0].target.includes('api_key'));
  calls = answer(() => json({ meta: { count: 0 }, results: [] }));
  await get('/api/kaninchenbau/openalex?topic=Klima2', { OPENALEX_API_KEY: 'k1' });
  assert.match(calls[0].target, /&api_key=k1$/);
});

test('wayback route explains that it needs a web address and asks nobody', async () => {
  const calls = answer(() => assert.fail('no request expected'));
  const { body } = await get('/api/kaninchenbau/wayback?topic=Angela%20Merkel');
  assert.deepEqual([body.items, body.unavailable], [[], undefined]);
  assert.ok(body.note);
  assert.equal(calls.length, 0);
});

test('ownership keeps GLEIF edges when LittleSis fails', async () => {
  const rec = (lei, name) => ({ id: lei, attributes: { lei, entity: { legalName: { name }, jurisdiction: 'DE' } } });
  answer((target) => {
    if (target.includes('littlesis')) return new Response('', { status: 404 });
    if (target.includes('wikipedia.org')) return json({ wikibase_item: 'Q1', type: 'standard' });
    if (target.includes('query.wikidata.org')) {
      return json({ results: { bindings: [{ self: { value: 'http://www.wikidata.org/entity/Q1' }, selfLabel: { value: 'Muster AG' } }, { lei: { value: 'SELF' } }] } });
    }
    if (target.endsWith('/direct-parent')) return json({ data: rec('P1', 'Holding GmbH') });
    if (target.endsWith('/ultimate-parent')) return json({ errors: [] }, 404);
    if (target.includes('/direct-children')) return json({ meta: { pagination: { total: 0 } }, data: [] });
    return new Response('', { status: 500 });
  });
  const { body } = await get('/api/kaninchenbau/openownership?topic=Muster');
  assert.deepEqual(body.items.map((i) => [i.source, i.from, i.to]), [['GLEIF', 'Holding GmbH', 'Muster AG']]);
  assert.deepEqual(body.failedSources, ['LittleSis']);
});
