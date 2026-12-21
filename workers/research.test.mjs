// Run: node --test workers/research.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import { NEWS_FEEDS } from './src/lib/news_feeds.js';
import {
  feedTopics, littleSisName, normalizeTopicForSearch, parseAmount, parseCuria, parseEuVotes, parseFeed, parseGleif, parseHudoc,
  parseIodaEvents, parseKpIndex, parseLittleSisRelations, parseLobbyRegister, parseOffshore, parseWorldBank, pickEntity,
  safePhrase, searchUnSanctions, USER_AGENT,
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
const get = async (path) => {
  const r = await worker.fetch(new Request(`https://api.example${path}`), {}, { waitUntil() {} });
  return { status: r.status, headers: r.headers, body: await r.json() };
};
const json = (data, status = 200) => new Response(JSON.stringify(data), { status });

const RELATION = {
  id: 1743400,
  attributes: {
    entity1_id: 45124, entity2_id: 400234, category_id: 10, amount: null, start_date: '2012-00-00', end_date: '2015-04-00',
    description: 'Siemens AG  was an owner of  Marine Current Turbines Ltd ', category_attributes: { percent_stake: 90 },
  },
  self: 'https://littlesis.org/relationships/1743400',
  entity: 'https://littlesis.org/org/45124-Siemens_AG',
  related: 'https://littlesis.org/org/400234-Marine_Current_Turbines_Ltd',
};

test('LittleSis relations take their names from the entity links', () => {
  assert.equal(littleSisName('https://littlesis.org/person/1-J%C3%B6rg_M%C3%BCller'), 'Jörg Müller');
  const { items, hasMore, total } = parseLittleSisRelations({ meta: { currentPage: 1, pageCount: 3 }, data: [RELATION] });
  assert.equal(items[0].entity1, 'Siemens AG');
  assert.equal(items[0].entity2, 'Marine Current Turbines Ltd');
  assert.equal(items[0].relationType, 'Eigentum');
  assert.equal(items[0].startDate, '2012');
  assert.equal(items[0].endDate, '2015-04');
  assert.equal(items[0].amount, null);
  assert.equal(hasMore, true);
  assert.equal(total, null);
});

test('only an entity with the same name or alias is picked', () => {
  const list = [{ name: 'Siemens Energy' }, { name: 'Siemens AG', aliases: [] }];
  assert.equal(pickEntity(list, 'siemens').name, 'Siemens AG');
  assert.equal(pickEntity([{ name: 'Nasrin Nasa' }], 'NASA'), null);
});

test('EU votes: id stays a string, unknown counts stay unknown', () => {
  const { items, total, hasMore } = parseEuVotes({
    total: 645, has_next: true, results: [{ id: 184178, timestamp: '2026-02-10T13:06:11', display_title: 'Framework', description: 'Am 69', result: 'ADOPTED' }],
  });
  assert.deepEqual([items[0].id, items[0].title, items[0].date, items[0].forCount], ['184178', 'Framework', '2026-02-10', null]);
  assert.deepEqual([total, hasMore], [645, true]);
});

test('HUDOC reads results[].columns', () => {
  const r = parseHudoc({ resultcount: 25, results: [{ columns: { itemid: '001-1', docname: 'CASE OF X', kpdate: '2022-12-20T00:00:00', respondent: 'GRC' } }] }, 0, 20);
  assert.equal(r.items[0].date, '2022-12-20');
  assert.equal(r.items[0].country, 'GRC');
  assert.equal(r.hasMore, true);
});

test('GLEIF, World Bank, lobby register and ICIJ fields', () => {
  const g = parseGleif({
    meta: { pagination: { total: 968, currentPage: 1, lastPage: 49 } },
    data: [{ attributes: { lei: 'L1', entity: { legalName: { name: 'Siemens AG' }, jurisdiction: 'DE', headquartersAddress: { country: 'DE' }, registeredAs: 'HRB 1', status: 'ACTIVE' } } }],
  });
  assert.deepEqual([g.total, g.hasMore, g.items[0].jurisdiction, g.items[0].companyNumber], [968, true, 'DE', 'HRB 1']);

  assert.equal(parseAmount('104,000,000'), 104000000);
  const w = parseWorldBank({ total: '1', projects: { P1: { id: 'P1', project_name: 'Water', totalamt: '104,000,000', sector1: { Name: 'Supply' }, boardapprovaldate: '2009-07-09T00:00:00Z' }, facets: {} } }, 0, 20);
  assert.deepEqual([w.items.length, w.items[0].amount, w.items[0].sector, w.items[0].approved], [1, 104000000, 'Supply', '2009-07-09']);

  const l = parseLobbyRegister({
    resultCount: 1,
    results: [{ registerNumber: 'R1', lobbyistIdentity: { name: 'Muster AG', entrustedPersonsCount: 3 }, employeesInvolvedInLobbying: { employeeFTE: 2.4 }, financialExpenses: { financialExpensesEuro: { from: 10001, to: 20000 } } }],
  }, 0, 20);
  assert.deepEqual([l.items[0].budget, l.items[0].fullTimeStaff, l.items[0].lobbyists], [20000, 2, 3]);

  const o = parseOffshore({
    result: [
      { id: '1', name: 'Siemensstr. 1', description: 'Address node extracted from the Paradise Papers - Malta corporate registry data.', notables: [{ name: 'Address' }] },
      { id: '2', name: 'Siemens X', description: 'Entity node extracted from the Panama Papers.', notables: [{ name: 'Entity' }] },
    ],
  });
  assert.deepEqual(o.items.map((i) => [i.name, i.leakType]), [['Siemens X', 'Panama Papers'], ['Siemensstr. 1', 'Paradise Papers - Malta corporate registry data']]);
});

test('EU court titles are split and duplicate documents dropped', () => {
  const b = (celex) => ({ celex: { value: celex }, title: { value: 'Urteil vom 1. Oktober 2025.#A gegen B.#Rechtssache T-1/23.' }, date: { value: '2025-10-01' } });
  const r = parseCuria({ results: { bindings: [b('62023TJ0001'), b('62023TJ0001_SUM'), b('62023TJ0001')] } }, 0, 20);
  assert.equal(r.items.length, 1);
  assert.equal(r.items[0].title, 'Urteil vom 1. Oktober 2025 · A gegen B');
  assert.equal(r.total, 1);
});

const UN_LIST = `<CONSOLIDATED_LIST><INDIVIDUALS><INDIVIDUAL><FIRST_NAME>ANNA</FIRST_NAME><SECOND_NAME>BEISPIEL</SECOND_NAME>
<REFERENCE_NUMBER>X.1</REFERENCE_NUMBER><LISTED_ON>2001-01-25</LISTED_ON><COMMENTS1>Worked with Muster Bank</COMMENTS1>
<NATIONALITY><VALUE>Nowhere</VALUE></NATIONALITY></INDIVIDUAL></INDIVIDUALS><ENTITIES><ENTITY><FIRST_NAME>MUSTERBANK</FIRST_NAME>
<REFERENCE_NUMBER>E.1</REFERENCE_NUMBER><ENTITY_ALIAS><ALIAS_NAME>Beispiel Holding</ALIAS_NAME></ENTITY_ALIAS></ENTITY></ENTITIES></CONSOLIDATED_LIST>`;

test('UN list: whole words in names and aliases only', () => {
  assert.deepEqual(searchUnSanctions(UN_LIST, 'anna beispiel').items.map((i) => [i.id, i.schema, i.countries[0]]), [['X.1', 'Person', 'Nowhere']]);
  assert.deepEqual(searchUnSanctions(UN_LIST, 'Beispiel').items.map((i) => i.id), ['X.1', 'E.1']);
  // "Muster" stands only in a comment and inside another word.
  assert.equal(searchUnSanctions(UN_LIST, 'Muster').total, 0);
  // A cut-off download must never count as "not listed".
  assert.throws(() => searchUnSanctions('<html>maintenance</html>', 'Anna'));
});

test('news feeds: topic in title or teaser, readable text and dates', () => {
  const xml = `<rss><item><title><![CDATA[Neues von der NASA &amp; mehr]]></title><link>https://a.example/1</link><pubDate>Mon, 07 Dec 2026 10:00:00 GMT</pubDate></item>
<item><title>Anderes</title><description>Die NASA startet</description><link>https://a.example/2</link></item>
<item><title>Nichts</title><link>https://a.example/3</link></item></rss>`;
  const items = parseFeed(xml, 'nasa', { name: 'Feed', lens: 'alt' });
  assert.deepEqual(items.map((i) => i.url), ['https://a.example/1', 'https://a.example/2']);
  assert.equal(items[0].title, 'Neues von der NASA & mehr');
  assert.equal(items[0].date, '2026-12-07T10:00:00.000Z');
});

test('news feeds: whole articles, several spellings, numeric entities, date from the address', () => {
  const xml = `<rss><item><title>Records &amp;#x27;released&amp;#x27; &#8211; part 2</title><link>https://m.example/news/2026/dec/16/x/</link><content:encoded>About the Moon landing</content:encoded></item></rss>`;
  assert.deepEqual(feedTopics('Mondlandung Akten'), ['Mondlandung Akten', 'Mondlandung']);
  assert.deepEqual(feedTopics('Mondlandung', true), ['Mondlandung', 'Moon landing']);
  assert.equal(parseFeed(xml, 'moon landing', { name: 'M', lens: 'archiv' }).length, 0);
  const [i] = parseFeed(xml, feedTopics('Mondlandung', true), { name: 'M', lens: 'archiv', full: true });
  assert.equal(parseFeed(xml.replace('About', 'who knows'), 'who', { name: 'M', lens: 'archiv', full: true }).length, 0);
  assert.equal(parseFeed(xml.replace('About', 'The WHO'), 'who', { name: 'M', lens: 'archiv', full: true }).length, 1);
  assert.deepEqual([i.title, i.date, 'hit' in i], ["Records 'released' \u2013 part 2", '2026-12-16T00:00:00.000Z', false]);
});

test('news groups: other voices and archives are asked on their own, old apps get the media', async () => {
  const calls = answer((target) => (target.includes('tagesschau')
    ? json({ searchResults: [] })
    : new Response('<rss><item><title>CIA papers</title><link>https://x.test/1</link></item></rss>')));
  const names = (b) => [...new Set(b.items.map((i) => i.source))].sort();
  const old = (await get('/api/rss/aggregate?topic=CIA')).body;
  assert.equal(calls.length, NEWS_FEEDS.medien.length + 1);
  assert.deepEqual(names(old), NEWS_FEEDS.medien.map((f) => f.name).sort());
  for (const [gruppe, lens] of [['stimmen', 'stimmen'], ['archive', 'archiv']]) {
    const { body } = await get(`/api/rss/aggregate?topic=CIA&gruppe=${gruppe}`);
    assert.deepEqual(names(body), NEWS_FEEDS[gruppe].map((f) => f.name).sort());
    assert.ok(body.items.every((i) => i.lens === lens));
  }
  assert.ok(calls.some((c) => c.target === 'https://corbettreport.com/?feed=rss2&s=Central%20Intelligence%20Agency'));
  assert.equal((await get('/api/rss/aggregate?topic=CIA&gruppe=toString')).status, 400);
  answer(() => new Response('', { status: 500 }));
  assert.equal((await get('/api/rss/aggregate?topic=CIA&gruppe=archive')).body.unavailable, true);
});

test('outage events carry place and duration', () => {
  const [e] = parseIodaEvents({ data: [{ location: 'country/ML', location_name: 'Mali', start: 1796177400, duration: 3000, datasource: 'bgp', score: 1279.4 }] });
  assert.deepEqual([e.country, e.durationMinutes, e.scope], ['Mali', 50, 'country']);
});

test('topic helpers', () => {
  assert.equal(normalizeTopicForSearch('JFK Akten'), 'JFK');
  assert.equal(safePhrase('a"b\'c\\d'), 'a b c d');
});

test('a source that fails is reported and is not an empty result', async () => {
  const calls = answer(() => new Response('nope', { status: 403 }));
  const { status, body } = await get('/api/kaninchenbau/hudoc?topic=Siemens');
  assert.equal(status, 200);
  assert.equal(body.unavailable, true);
  assert.deepEqual(body.items, []);
  assert.ok(body.error && body.searchUrl);
  assert.equal(calls[0].init.headers['User-Agent'], USER_AGENT);
});

test('a source without hits is not reported as a failure', async () => {
  answer(() => json({ total: 0, has_next: false, results: [] }));
  const { body } = await get('/api/kaninchenbau/euvotes?topic=xyz');
  assert.equal(body.unavailable, undefined);
  assert.equal(body.total, 0);
});

test('sources without open data answer with search links', async () => {
  const calls = answer(() => assert.fail('no request expected'));
  const { body } = await get('/api/kaninchenbau/courtlistener?topic=NASA');
  assert.equal(body.kind, 'links');
  assert.match(body.links[0].url, /courtlistener\.com\/\?q=NASA$/);
  assert.equal(body.items[0].kind, 'link');
  assert.equal(calls.length, 0);
});

test('money flows hold only documented amounts with a link', async () => {
  answer((target) => {
    if (target.includes('/search?')) return json({ data: [{ id: 1, attributes: { id: 1, name: 'Siemens AG', primary_ext: 'Org' } }] });
    if (target.includes('category_id=5')) return json({ data: [{ ...RELATION, attributes: { ...RELATION.attributes, category_id: 5, amount: 5000 } }] });
    if (target.includes('littlesis')) return json({ data: [RELATION] });
    return new Response('', { status: 500 });
  });
  const { body } = await get('/api/kaninchenbau/moneyflows?topic=Siemens');
  assert.equal(body.items.length, 1);
  assert.deepEqual([body.items[0].amount, body.items[0].source, body.items[0].url], [5000, 'LittleSis', RELATION.self]);
  assert.deepEqual(body.failedSources, ['USAspending.gov', 'Lobbyregister Bundestag', 'Weltbank']);
});

test('the tool routes answer before the table tools', async () => {
  const { body } = await get('/api/tools/phone?number=%2B4915112345678');
  assert.deepEqual([body.country, body.lineType], ['Deutschland', 'Mobilfunk']);
});

test('forwarding is limited to the listed sources, redirects included', async () => {
  answer(() => assert.fail('no request expected'));
  for (const u of ['https://example.com/', 'http://www.gdacs.org/', 'https://www.gdacs.org:8443/', 'https://www.gdacs.org.example.com/', 'x']) {
    const r = await get(`/api/osint/proxy?url=${encodeURIComponent(u)}`);
    assert.ok([400, 403].includes(r.status), u);
  }
  const calls = answer(() => new Response('', { status: 302, headers: { location: 'https://example.com/' } }));
  assert.equal((await get(`/api/osint/proxy?url=${encodeURIComponent('https://www.gdacs.org/a')}`)).status, 424);
  assert.equal(calls.length, 1);
});

test('space weather reads both NOAA formats and never shows empty rows', () => {
  const want = [{ time: '2026-12-07 03:00', kp: 5.33, level: 'Geomagn. Sturm (G1)' }, { time: '2026-12-07 00:00', kp: 1, level: 'Ruhig' }];
  assert.deepEqual(parseKpIndex([
    { time_tag: '2026-12-07T00:00:00', Kp: 1 }, { time_tag: '2026-12-07T03:00:00', Kp: 5.33 }, {},
  ]), want);
  assert.deepEqual(parseKpIndex([
    ['time_tag', 'Kp'], ['2026-12-07 00:00:00.000', '1.00'], ['2026-12-07 03:00:00.000', '5.33'],
  ]), want);
});

test('lobby radar keeps all of LobbyControl and only matching reports elsewhere', async () => {
  const rss = (...titles) => new Response(titles.map((t, i) => `<item><title>${t}</title><link>https://x.test/${encodeURIComponent(t)}</link><pubDate>Mon, 0${i + 1} Dec 2026 10:00:00 +0000</pubDate></item>`).join(''));
  answer((target) => {
    if (target.includes('lobbycontrol')) return rss('Register');
    if (target.includes('netzpolitik')) return rss('Wetter', 'Lobbytreffen');
    return new Response('', { status: 500 });
  });
  const { body } = await get('/api/intel/lobby');
  assert.deepEqual(body.items.map((i) => i.title), ['Lobbytreffen', 'Register']);
  answer(() => new Response('', { status: 500 }));
  assert.equal((await get('/api/intel/leaks')).body.unavailable, true);
});
