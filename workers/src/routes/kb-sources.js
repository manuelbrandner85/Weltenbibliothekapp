import { fetchNewsRss } from '../lib/ai.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import {
  asWebAddress, fetchSource, getEnglishTopic, normalizeTopicForSearch, parseAbgeordnete, parseArchive, parseAwSidejobs,
  parseAwVotes, parseCore, parseCrossref, parseCuria, parseDestatisFind, parseDocumentCloud, parseEpMeps, parseEurostatToc,
  parseEuVotes, parseFec, parseGdelt, parseGleif, parseGleifRelations, parseHudoc,
  parseLittleSisEntities, parseLittleSisRelations, parseLobbyRegister, parseOffshore, parseOpenAlex,
  parseEuropePmc, parsePubmed, parseSemanticScholar, parseTagesschau, parseTed, parseUsaSpending, parseWaybackCdx,
  parseWikidataNetwork, parseWikiSearch, parseWorldBank, pickEntity, pickPolitician,
  safePhrase, searchUnSanctions, stripHtml,
} from '../lib/research.js';
import { translateItems } from '../lib/translate.js';

// Keyless research sources behind GET /api/kaninchenbau/<name>?topic=&page=
//
// Answer: { topic, <list>: [...], total, page, hasMore, searchUrl }
// A source that does not deliver answers with HTTP 200, an empty list,
// `error` and `unavailable: true`. 5xx is reserved for our own server,
// because the apps treat it as an outage of the whole service.
// Sources without open data answer with kind: 'links' and `links`.

const enc = encodeURIComponent;
const HOUR = 3600;

// Runs the loaders in order and returns the first one that delivers.
async function firstOf(...loaders) {
  let lastError;
  for (const load of loaders) {
    try { return await load(); } catch (e) { lastError = e; }
  }
  throw lastError;
}

const archiveSearch = async (query, { start, size, sort = '' }, extra) => parseArchive(await fetchSource(
  `https://archive.org/advancedsearch.php?q=${enc(query)}&output=json&rows=${size}&start=${start}`
  + ['identifier', 'title', 'description', 'date', 'creator', 'mediatype'].map((f) => `&fl%5B%5D=${f}`).join('')
  + (sort ? `&sort%5B%5D=${enc(sort)}` : ''),
), start, size, extra);

const phrase = (q) => `"${safePhrase(q)}"`;
// Archive.org: the topic itself must stand in the title or the description.
const about = (q) => `(title:${phrase(q)} OR description:${phrase(q)})`;

// DocumentCloud pages with cursors, the apps with numbers: 100 hits are
// fetched once (cached) and served in slices.
async function documentCloud(query, { start, size }) {
  const d = await fetchSource(
    `https://api.www.documentcloud.org/api/documents/search/?q=${enc(query)}&per_page=100&format=json`,
    { ttl: HOUR, timeout: 15000 },
  );
  const all = parseDocumentCloud(d);
  return { items: all.items.slice(start, start + size), total: all.total, hasMore: start + size < all.items.length };
}

// LittleSis refuses bursts, so its requests are repeated after a pause.
const littleSis = (target) => fetchSource(`https://littlesis.org/api/entities/${target}`, { ttl: HOUR, retries: 3 });

async function littleSisRelations(topic, pageNo, category) {
  const q = getEnglishTopic(topic);
  const found = await littleSis(`search?q=${enc(q)}&page=1`);
  const entity = pickEntity(parseLittleSisEntities(found).items, q);
  if (!entity) return { items: [], total: 0, hasMore: false, entity: null };
  const cat = category ? `&category_id=${category}` : '';
  const d = await littleSis(`${entity.id}/relationships?page=${pageNo}${cat}`);
  return { ...parseLittleSisRelations(d), entity: { id: entity.id, name: entity.name, url: entity.url } };
}

// OpenAlex: a free key raises the daily budget; without it the shared budget applies.
const openAlexKey = (env) => (env?.OPENALEX_API_KEY ? `&api_key=${enc(env.OPENALEX_API_KEY)}` : '');

const openAlex = async ({ topic, start, size, pageNo, env }, sort) => parseOpenAlex(await fetchSource(
  `https://api.openalex.org/works?filter=title_and_abstract.search:${enc(safePhrase(topic).replace(/[,|:!]/g, ' '))}&per_page=${size}&page=${pageNo}${sort ? `&sort=${sort}` : ''}`
  + `&select=id,title,doi,publication_year,cited_by_count,authorships,open_access${openAlexKey(env)}`,
), start, size);

const crossref = async ({ topic, start, size }, sort) => parseCrossref(await fetchSource(
  `https://api.crossref.org/works?query=${enc(topic)}&rows=${size}&offset=${start}${sort ? `&sort=${sort}&order=desc` : ''}`
  + '&select=DOI,title,author,issued,is-referenced-by-count,abstract,URL',
  { timeout: 15000 },
), start, size);

// The translated title stands next to the original one.
async function translateTitles(result, fields, env) {
  const items = await translateItems(result.items, fields, env);
  return { ...result, items: items.map((it, i) => ({ ...it, titleOriginal: result.items[i].title })) };
}

async function usaSpending({ q, pageNo, size }) {
  const d = await fetchSource('https://api.usaspending.gov/api/v2/search/spending_by_award/', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    timeout: 20000,
    body: JSON.stringify({
      filters: {
        keywords: [q.padEnd(3)],
        award_type_codes: ['A', 'B', 'C', 'D'],
        time_period: [{ start_date: '2007-10-01', end_date: new Date().toISOString().slice(0, 10) }],
      },
      fields: ['Award ID', 'Recipient Name', 'Award Amount', 'Awarding Agency', 'Contract Award Type', 'Description', 'Start Date'],
      page: pageNo,
      limit: size,
      sort: 'Award Amount',
      order: 'desc',
    }),
  });
  return parseUsaSpending(d, pageNo, size);
}

const worldBank = async ({ q, start, size }) => parseWorldBank(await fetchSource(
  `https://search.worldbank.org/api/v2/projects?format=json&qterm=${enc(q)}&rows=${size}&os=${start}`
  + '&fl=id,project_name,pdo,project_abstract,countryshortname,totalamt,status,boardapprovaldate,url,sector1',
  { timeout: 15000 },
), start, size);

const lobbyRegisterV1 = async ({ topic, start, size }) => parseLobbyRegister(await fetchSource(
  `https://www.lobbyregister.bundestag.de/sucheJson?q=${enc(topic)}`,
  { timeout: 15000, ttl: 6 * HOUR },
), start, size);

// API V2 of the register pages with a cursor; it is only used when the
// LOBBYREGISTER_API_KEY secret is set. Same record shape as the search download.
async function lobbyRegisterV2({ topic, start, size, env }) {
  const base = `https://api.lobbyregister.bundestag.de/rest/v2/registerentries?q=${enc(topic)}&format=json`;
  const headers = { Authorization: `ApiKey ${env.LOBBYREGISTER_API_KEY}` };
  const results = [];
  let cursor = '';
  let total = null;
  for (let i = 0; i < 4 && results.length < start + size; i++) {
    const d = await fetchSource(`${base}${cursor ? `&cursor=${enc(cursor)}` : ''}`, { timeout: 15000, ttl: 6 * HOUR, headers });
    results.push(...(Array.isArray(d.results) ? d.results : []));
    total = d.totalResultCount ?? total;
    if (!d.cursor || d.cursor === cursor || !d.results?.length) { cursor = ''; break; }
    cursor = d.cursor;
  }
  const r = parseLobbyRegister({ results, totalResultCount: total ?? results.length }, start, size);
  return { ...r, hasMore: r.hasMore || (!!cursor && results.length >= start + size) };
}

const lobbyRegister = (p) => (p.env?.LOBBYREGISTER_API_KEY
  ? firstOf(() => lobbyRegisterV2(p), () => lobbyRegisterV1(p))
  : lobbyRegisterV1(p));

// Money flows: only amounts that a named source documents, each with a link.
async function moneyFlows({ topic, q, env }) {
  const part = { topic, q, start: 0, size: 20, pageNo: 1, env };
  const loaders = {
    LittleSis: async () => {
      const donations = await littleSisRelations(topic, 1, 5);
      const business = await littleSisRelations(topic, 1, 6);
      return [...donations.items, ...business.items].map((r) => ({
        from: r.entity1, to: r.entity2, amount: r.amount, currency: r.currency,
        purpose: r.relationType, year: r.endDate || r.startDate, url: r.url,
      }));
    },
    'USAspending.gov': async () => (await usaSpending(part)).items.map((a) => ({
      from: a.agency, to: a.recipientName, amount: a.amount, currency: 'USD',
      purpose: a.description || 'US-Regierungsauftrag', year: a.date, url: a.url,
    })),
    'Lobbyregister Bundestag': async () => (await lobbyRegister(part)).items.map((e) => ({
      from: e.name, to: 'Interessenvertretung (Deutschland)', amount: e.budget, currency: 'EUR',
      purpose: 'Lobbyausgaben laut Register, höchstens diese Summe', year: e.year, url: e.url,
    })),
    Weltbank: async () => (await worldBank(part)).items.map((p) => ({
      from: 'Weltbank', to: p.country, amount: p.amount, currency: 'USD',
      purpose: p.name, year: p.date, url: p.url,
    })),
  };
  const names = Object.keys(loaders);
  const results = await Promise.allSettled(names.map((n) => loaders[n]()));
  const failedSources = names.filter((_, i) => results[i].status === 'rejected');
  if (failedSources.length === names.length) throw results[0].reason;
  const items = results.flatMap((r, i) => (r.value || []).map((f) => ({
    ...f, source: names[i], year: Number(String(f.year || '').slice(0, 4)) || null,
  }))).filter((f) => f.amount > 0 && f.from && f.to && f.url);
  return { items, total: items.length, hasMore: false, failedSources };
}

export const wikidataQuery = (sparql, opts = {}) => fetchSource(`https://query.wikidata.org/sparql?format=json&query=${enc(sparql)}`, {
  timeout: 20000, headers: { Accept: 'application/sparql-results+json' }, ...opts,
});

async function politicians({ q, start, size }) {
  const s = await fetchSource(
    `https://www.wikidata.org/w/api.php?action=query&list=search&srsearch=${enc(`${q} haswbstatement:P106=Q82955`)}`
    + `&srlimit=${size}&sroffset=${start}&format=json`,
  );
  if (s.error) throw new Error(s.error.code || 'Wikidata');
  const ids = (s.query?.search || []).map((h) => h.title).filter((t) => /^Q\d+$/.test(t));
  const total = s.query?.searchinfo?.totalhits ?? ids.length;
  if (!ids.length) return { items: [], total, hasMore: false };
  const d = await wikidataQuery(`SELECT ?person ?personLabel (GROUP_CONCAT(DISTINCT ?c;separator=", ") AS ?country)
 (GROUP_CONCAT(DISTINCT ?p;separator=", ") AS ?party) (GROUP_CONCAT(DISTINCT ?o;separator=", ") AS ?position) WHERE {
 VALUES ?person { ${ids.map((i) => `wd:${i}`).join(' ')} }
 OPTIONAL { ?person wdt:P27 ?cx. ?cx rdfs:label ?c. FILTER(LANG(?c)="de") }
 OPTIONAL { ?person wdt:P102 ?px. ?px rdfs:label ?p. FILTER(LANG(?p)="de") }
 OPTIONAL { ?person wdt:P39 ?ox. ?ox rdfs:label ?o. FILTER(LANG(?o)="de") }
 SERVICE wikibase:label { bd:serviceParam wikibase:language "de,mul,en". }
} GROUP BY ?person ?personLabel`);
  const byId = new Map((d.results?.bindings || []).map((b) => [b.person.value.split('/').pop(), b]));
  const items = ids.map((id) => [id, byId.get(id)])
    .filter(([, b]) => b?.personLabel && !/^Q\d+$/.test(b.personLabel.value))
    .map(([id, b]) => ({
      id,
      name: b.personLabel.value,
      country: b.country?.value || '',
      party: b.party?.value || '',
      position: b.position?.value || '',
      url: `https://www.wikidata.org/wiki/${id}`,
    }));
  return { items, total, hasMore: start + size < total };
}

async function euCourt({ topic, start, size }) {
  const words = safePhrase(normalizeTopicForSearch(topic));
  const sparql = `PREFIX cdm: <http://publications.europa.eu/ontology/cdm#>
SELECT DISTINCT ?celex ?title ?date WHERE {
 ?e cdm:expression_title ?title . ?title bif:contains '"${words}"' .
 ?e cdm:expression_uses_language <http://publications.europa.eu/resource/authority/language/DEU> .
 ?e cdm:expression_belongs_to_work ?w . ?w cdm:resource_legal_id_celex ?celex .
 FILTER(STRSTARTS(STR(?celex),"6")) OPTIONAL { ?w cdm:work_date_document ?date }
} ORDER BY DESC(?date) LIMIT ${size} OFFSET ${start}`;
  const d = await fetchSource(
    `https://publications.europa.eu/webapi/rdf/sparql?query=${enc(sparql)}&format=${enc('application/sparql-results+json')}`,
    { timeout: 25000, headers: { Accept: 'application/sparql-results+json' } },
  );
  return parseCuria(d, start, size);
}

// Wikidata id for a topic: the Wikipedia article decides, so that "NASA" is
// the space agency and not the first entity with that label.
export async function resolveEntity(topic) {
  const failures = [];
  for (const [lang, q] of [['de', normalizeTopicForSearch(topic)], ['en', getEnglishTopic(topic)]]) {
    try {
      const d = await fetchSource(
        `https://${lang}.wikipedia.org/api/rest_v1/page/summary/${enc(q.replace(/ /g, '_'))}`, { ttl: 24 * HOUR },
      );
      if (d.wikibase_item && d.type !== 'disambiguation') return d.wikibase_item;
    } catch (e) {
      if (e.message !== 'HTTP 404') failures.push(e);
    }
  }
  const s = await fetchSource(
    `https://www.wikidata.org/w/api.php?action=wbsearchentities&search=${enc(normalizeTopicForSearch(topic))}&language=de&limit=1&format=json`,
  ).catch((e) => { failures.push(e); return {}; });
  if (/^Q\d+$/.test(s.search?.[0]?.id || '')) return s.search[0].id;
  if (failures.length) throw failures[0];
  return null;
}

async function keyPersons({ topic }) {
  const entityId = await resolveEntity(topic);
  if (!entityId) return { items: [], total: 0, hasMore: false };
  const d = await wikidataQuery(`SELECT DISTINCT ?person ?personLabel ?personDescription ?rolePropLabel ?image WHERE {
  VALUES ?role { wdt:P488 wdt:P169 wdt:P112 wdt:P3320 wdt:P1037 wdt:P35 wdt:P6 wdt:P1308 wdt:P2828 wdt:P3975 }
  wd:${entityId} ?role ?person. ?person wdt:P31 wd:Q5.
  ?roleProp wikibase:directClaim ?role.
  OPTIONAL { ?person wdt:P18 ?image. }
  SERVICE wikibase:label { bd:serviceParam wikibase:language "de,mul,en". }
} LIMIT 200`);
  const seen = new Set();
  const items = (d.results?.bindings || []).map((b) => ({
    id: (b.person?.value || '').split('/').pop(),
    name: b.personLabel?.value || '',
    description: b.personDescription?.value || '',
    role: b.rolePropLabel?.value || '',
    image: b.image?.value || null,
    url: b.person?.value || '',
  })).filter((p) => p.name && !/^Q\d+$/.test(p.name) && !seen.has(p.id) && seen.add(p.id));
  return { items, total: items.length, hasMore: false, entityId };
}

// ── Network edges from Wikidata ──
// Outgoing: board members, owners, holdings, party, offices, employers.
// Incoming: holdings and boards that point at the entity, companies it owns,
// people it employs. Each branch has its own limit so the query stays fast.
async function wikidataNetwork(topic) {
  const entityId = await resolveEntity(topic);
  if (!entityId) return { entityId: null, name: '', leis: [], items: [] };
  const e = `wd:${entityId}`;
  const d = await wikidataQuery(`SELECT ?dir ?prop ?other ?otherLabel ?lei ?self ?selfLabel WHERE {
 { SELECT ?dir ?prop ?other WHERE { VALUES ?prop { wdt:P3320 wdt:P127 wdt:P1830 wdt:P102 wdt:P39 wdt:P108 } ${e} ?prop ?other. FILTER(isIRI(?other)) BIND("out" AS ?dir) } LIMIT 150 }
 UNION { SELECT ?dir ?prop ?other WHERE { VALUES ?prop { wdt:P3320 wdt:P1830 } ?other ?prop ${e}. BIND("in" AS ?dir) } LIMIT 80 }
 UNION { SELECT ?dir ?prop ?other WHERE { ?other wdt:P127 ${e}. FILTER(EXISTS { ?other wdt:P159 [] } || EXISTS { ?other wdt:P1454 [] } || EXISTS { ?other wdt:P452 [] }) BIND(wdt:P127 AS ?prop) BIND("in" AS ?dir) } LIMIT 80 }
 UNION { SELECT ?dir ?prop ?other WHERE { ?other wdt:P108 ${e}. ?other wdt:P31 wd:Q5. BIND(wdt:P108 AS ?prop) BIND("in" AS ?dir) } LIMIT 40 }
 UNION { ${e} wdt:P1278 ?lei. }
 UNION { BIND(${e} AS ?self) }
 SERVICE wikibase:label { bd:serviceParam wikibase:language "de,mul,en". }
}`, { ttl: 6 * HOUR });
  return parseWikidataNetwork(d, entityId, normalizeTopicForSearch(topic));
}

// ── GLEIF level 2: parents and children of one LEI ──
const gleif = (path, opts = {}) => fetchSource(`https://api.gleif.org/api/v1/${path}`, {
  headers: { Accept: 'application/vnd.api+json' }, ttl: 6 * HOUR, ...opts,
});
const unless404 = (p) => p.catch((e) => { if (e.message === 'HTTP 404') return null; throw e; });

async function gleifRelations(self) {
  const [directParent, ultimateParent, children] = await Promise.all([
    unless404(gleif(`lei-records/${self.lei}/direct-parent`)),
    unless404(gleif(`lei-records/${self.lei}/ultimate-parent`)),
    unless404(gleif(`lei-records/${self.lei}/direct-children?page%5Bsize%5D=50`)),
  ]);
  return parseGleifRelations(self, { directParent, ultimateParent, children });
}

// The LEI comes from Wikidata (P1278) and otherwise from a GLEIF record
// whose legal name is the topic itself.
async function gleifSelf(topic, network) {
  const lei = network?.leis?.[0];
  if (lei) return { lei, name: network.name || normalizeTopicForSearch(topic) };
  const q = normalizeTopicForSearch(topic);
  const found = parseGleif(await gleif(`lei-records?filter%5Bfulltext%5D=${enc(q)}&page%5Bsize%5D=50`));
  const hit = pickEntity(found.items.filter((c) => c.status === 'ACTIVE'), q) || pickEntity(found.items, q);
  return hit ? { lei: hit.lei, name: hit.name } : null;
}

// ── abgeordnetenwatch.de: side jobs and votes of one politician (CC0, 30 requests a minute) ──
export const AW = 'https://api.abgeordnetenwatch.de/api/v2';
const AW_LICENSE = { license: 'CC0 1.0', attribution: 'abgeordnetenwatch.de' };

export async function awPolitician(topic) {
  const name = normalizeTopicForSearch(topic);
  const politician = pickPolitician(await fetchSource(`${AW}/politicians?label%5Bcn%5D=${enc(name)}&range_end=10`, { ttl: HOUR }), name);
  if (!politician) return null;
  const m = await fetchSource(
    `${AW}/candidacies-mandates?politician=${politician.id}&type=mandate&sort_by=id&sort_direction=desc&range_end=5`, { ttl: HOUR },
  );
  return { ...politician, mandates: (Array.isArray(m.data) ? m.data : []).map((x) => ({ id: x.id, label: x.label || '' })) };
}

async function awSidejobs({ topic, start, size }) {
  const politician = await awPolitician(topic);
  if (!politician?.mandates.length) return { items: [], total: 0, hasMore: false, politician, ...AW_LICENSE };
  const ids = politician.mandates.map((m) => m.id).join(',');
  const d = await fetchSource(`${AW}/sidejobs?mandates%5Bin%5D=%5B${ids}%5D&range_start=${start}&range_end=${size}`);
  return { ...parseAwSidejobs(d, start, size, politician.url), politician, ...AW_LICENSE };
}

async function awVotes({ topic, start, size }) {
  const politician = await awPolitician(topic);
  const mandate = politician?.mandates[0];
  if (!mandate) return { items: [], total: 0, hasMore: false, politician, ...AW_LICENSE };
  const d = await fetchSource(`${AW}/votes?mandate=${mandate.id}&range_start=${start}&range_end=${size}&sort_by=id&sort_direction=desc`);
  return { ...parseAwVotes(d, start, size), politician, mandate: mandate.label, ...AW_LICENSE };
}

// ── European Parliament: current MEPs, filtered here (no name search in the API) ──
const europarlMeps = async ({ q, start, size }) => ({
  ...parseEpMeps(await fetchSource(
    'https://data.europarl.europa.eu/api/v2/meps/show-current?format=application%2Fld%2Bjson&offset=0&limit=1000',
    { timeout: 20000, ttl: 24 * HOUR, headers: { Accept: 'application/ld+json' } },
  ), q, start, size),
  license: 'CC BY 4.0',
  attribution: 'Europäisches Parlament, Open Data Portal',
});

// ── TED: EU public procurement notices where the topic won or bought ──
export async function tedNotices({ q, pageNo, size }) {
  const name = safePhrase(q);
  const d = await fetchSource('https://api.ted.europa.eu/v3/notices/search', {
    method: 'POST',
    timeout: 20000,
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      query: `(winner-name~"${name}" OR buyer-name~"${name}") SORT BY publication-date DESC`,
      fields: ['publication-number', 'notice-title', 'publication-date', 'buyer-name', 'winner-name', 'notice-type'],
      limit: size,
      page: pageNo,
    }),
  });
  return { ...parseTed(d, pageNo, size), attribution: 'TED – Tenders Electronic Daily, Amt für Veröffentlichungen der EU' };
}

// ── Official statistics: table codes and titles only, no data pulls ──
async function statisticsTables({ topic, q }) {
  const loaders = {
    Destatis: async () => parseDestatisFind(await fetchSource('https://genesis.destatis.de/genesisWS/rest/2020/find/find', {
      method: 'POST',
      timeout: 15000,
      ttl: 24 * HOUR,
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: `term=${enc(normalizeTopicForSearch(topic))}&category=tables&pagelength=20&language=de`,
    })).items,
    Eurostat: async () => parseEurostatToc(await fetchSource(
      'https://ec.europa.eu/eurostat/api/dissemination/catalogue/toc/txt?lang=de',
      { as: 'text', timeout: 20000, ttl: 24 * HOUR },
    ), normalizeTopicForSearch(topic)).items,
  };
  const names = Object.keys(loaders);
  const results = await Promise.allSettled(names.map((n) => loaders[n]()));
  const failedSources = names.filter((_, i) => results[i].status === 'rejected');
  if (failedSources.length === names.length) throw results[0].reason;
  const items = results.flatMap((r) => r.value || []);
  return { items, total: items.length, hasMore: false, failedSources, query: q };
}

// ── Wayback Machine: snapshot dates of a web address ──
async function waybackSnapshots({ topic, start, size }) {
  const address = asWebAddress(topic);
  if (!address) {
    return { items: [], total: 0, hasMore: false, note: 'Die Archivsuche braucht eine Webadresse, zum Beispiel bundestag.de.' };
  }
  const rows = await fetchSource(
    `https://web.archive.org/cdx/search/cdx?url=${enc(address)}&output=json&limit=-300&collapse=digest`
    + '&filter=statuscode:200&fl=timestamp,original,statuscode',
    { timeout: 20000, ttl: HOUR },
  );
  return { ...parseWaybackCdx(rows, start, size), address };
}

// ── CORE: open access full texts (without key 5 requests in 10 s) ──
const corePapers = async ({ topic, start, size, env }) => parseCore(await fetchSource(
  `https://api.core.ac.uk/v3/search/works/?q=${enc(safePhrase(topic))}&limit=${size}&offset=${start}`,
  { timeout: 20000, retries: 1, headers: env?.CORE_API_KEY ? { Authorization: `Bearer ${env.CORE_API_KEY}` } : {} },
), start, size);

async function scandals({ topic, size, pageNo }) {
  const tagesschau = async () => ({
    ...parseTagesschau(await fetchSource(
      `https://www.tagesschau.de/api2u/search/?searchText=${enc(`${topic} Vorwürfe`)}&pageSize=${size}&resultPage=${pageNo - 1}`,
    ), pageNo, size),
    source: 'tagesschau.de',
  });
  if (pageNo > 1) return tagesschau();
  return firstOf(
    async () => {
      const r = parseGdelt(await fetchSource(
        `https://api.gdeltproject.org/api/v2/doc/doc?query=${enc(`${phrase(topic)} sourcelang:german tone<-3`)}&mode=ArtList&maxrecords=75&format=json&timespan=90d&sort=ToneAsc`,
        { timeout: 5000, ttl: HOUR },
      ));
      if (!r.items.length) throw new Error('GDELT ohne Treffer');
      return { ...r, source: 'GDELT' };
    },
    async () => {
      const news = await fetchNewsRss(`${topic} Skandal OR Affäre OR Vorwürfe when:180d`, { max: 60 });
      if (!news.length) throw new Error('Google News ohne Antwort');
      return { items: news.map((n) => ({ ...n, tone: 0 })), total: news.length, hasMore: false, source: 'Google News' };
    },
    async () => {
      const r = await tagesschau();
      if (!r.items.length) throw new Error('tagesschau ohne Treffer');
      return r;
    },
    async () => ({
      ...parseWikiSearch(await fetchSource(
        `https://de.wikipedia.org/w/api.php?action=query&list=search&srlimit=20&format=json&srsearch=${enc(`${phrase(topic)} (Skandal OR Affäre OR Vorwürfe)`)}`,
        { ttl: HOUR },
      )),
      source: 'Wikipedia',
    }),
  );
}

// "Nur Verborgenes": archives and databases whose contents general search
// engines hardly reach. Every hit leads straight to the record.
async function hiddenArchives({ topic, q, pageNo, size }) {
  const part = Math.max(4, Math.ceil(size / 4));
  const from = (pageNo - 1) * part;
  const day = (d) => String(d || '').slice(0, 10);
  const short = (s) => stripHtml(s).slice(0, 260);
  const row = (title, date, text, url) => ({ title: stripHtml(title), date, snippet: short(text), url });
  // These two also answer with reports that only resemble the topic: kept is
  // what names every word of it.
  const words = safePhrase(q).toLowerCase().split(' ');
  const named = (pairs) => {
    const items = pairs.filter(([x]) => {
      const text = `${x.title} ${x.description || x.abstract || ''}`.toLowerCase();
      return words.every((w) => text.includes(w));
    }).map(([, r]) => r);
    return { total: items.length, items };
  };
  const loaders = {
    'CIA-Lesesaal': async () => {
      const r = await archiveSearch(
        `${about(q)} AND mediatype:texts AND (creator:"Central Intelligence Agency" OR creator:CIA OR subject:CIA)`,
        { start: from, size: part },
      );
      return { total: r.total, items: r.items.map((x) => row(x.title, x.date, x.snippet, x.url)) };
    },
    DocumentCloud: async () => {
      const r = await documentCloud(phrase(q), { start: from, size: part });
      return { total: r.total, items: r.items.map((x) => row(x.title, x.date, x.description, x.url)) };
    },
    FragDenStaat: async () => {
      const d = await fetchSource(
        `https://fragdenstaat.de/api/v1/request/search/?q=${enc(phrase(topic))}&limit=${part}&offset=${from}`, { timeout: 15000 },
      );
      return {
        total: d.meta?.total_count || 0,
        items: (d.objects || []).filter((x) => x.public !== false && x.url)
          .map((x) => row(x.title, day(x.created_at || x.first_message), x.public_body?.name || x.jurisdiction_name || '', `https://fragdenstaat.de${x.url}`)),
      };
    },
    'Britisches Nationalarchiv': async () => {
      const d = await fetchSource(
        `https://discovery.nationalarchives.gov.uk/API/search/records?sps.searchQuery=${enc(phrase(q))}&sps.resultsPageSize=${part}&sps.page=${pageNo - 1}`,
        { timeout: 15000 },
      );
      return {
        total: d.count || 0,
        items: (d.records || []).map((x) => row(
          x.title || x.description, x.coveringDates || '', [x.reference, x.description, x.context].filter(Boolean).join(' · '),
          `https://discovery.nationalarchives.gov.uk/details/r/${enc(x.id)}`,
        )),
      };
    },
    'US-Energieministerium (OSTI)': async () => {
      const d = await fetchSource(`https://www.osti.gov/api/v1/records?q=${enc(phrase(q))}&rows=${part}&page=${pageNo}`, { timeout: 15000 });
      return named((Array.isArray(d) ? d : [])
        .map((x) => [x, row(x.title, day(x.publication_date), x.description, `https://www.osti.gov/biblio/${enc(x.osti_id)}`)]));
    },
    'NASA-Berichte': async () => {
      const d = await fetchSource(
        `https://ntrs.nasa.gov/api/citations/search?q=${enc(phrase(q))}&page.size=${part}&page.from=${from}`, { timeout: 15000 },
      );
      return named((d.results || []).map((x) => [x, row(
        x.title, day(x.publications?.[0]?.publicationDate || x.distributionDate), x.abstract, `https://ntrs.nasa.gov/citations/${enc(x.id)}`,
      )]));
    },
    'Menschenrechtsgerichtshof': async () => {
      const r = await SOURCES.hudoc.load({ q, start: from, size: part });
      return { total: r.total, items: r.items.map((x) => row(x.title, x.date, x.conclusion, x.url)) };
    },
  };
  const names = Object.keys(loaders);
  const results = await Promise.allSettled(names.map((n) => loaders[n]()));
  const failedSources = names.filter((_, i) => results[i].status === 'rejected');
  if (failedSources.length === names.length) throw results[0].reason;
  const lists = results.map((r, i) => (r.value?.items || []).filter((x) => x.title).map((x) => ({ ...x, source: names[i] })));
  // Taken in turns, so that no archive buries the others.
  const items = [];
  for (let i = 0; i < part; i += 1) for (const l of lists) if (l[i]) items.push(l[i]);
  return {
    items,
    total: results.reduce((n, r) => n + (r.value?.total || 0), 0),
    hasMore: results.some((r) => (r.value?.items.length || 0) > 0 && from + part < (r.value?.total || 0)),
    sources: names.map((n, i) => ({ name: n, total: results[i].value?.total ?? null })),
    failedSources,
  };
}

const link = (title, url, description) => ({ title, url, description });

// list: key of the result list that the apps read.
// size: hits per page. ttl: how long an answer is kept.
export const SOURCES = {
  keypersons: { list: 'persons', load: keyPersons },
  lobbying: {
    list: 'entries',
    load: lobbyRegister,
    searchUrl: (q) => `https://www.lobbyregister.bundestag.de/suche?q=${enc(q)}`,
  },
  abgeordnete: {
    list: 'politicians',
    load: async ({ topic, start, size }) => parseAbgeordnete(await fetchSource(
      `${AW}/politicians?label%5Bcn%5D=${enc(topic)}&range_start=${start}&range_end=${size}`,
    ), start, size),
    searchUrl: (q) => `https://www.abgeordnetenwatch.de/profile?politician_search_keys=${enc(q)}`,
  },
  skandale: { list: 'items', load: scandals, ttl: HOUR },
  offshore: {
    list: 'entities',
    load: async ({ q }) => parseOffshore(await fetchSource(
      `https://offshoreleaks.icij.org/api/v1/reconcile/suggest/entity?prefix=${enc(q)}`,
    )),
    searchUrl: (q) => `https://offshoreleaks.icij.org/search?q=${enc(q)}`,
  },
  companies: {
    list: 'companies',
    load: async ({ topic, pageNo, size }) => parseGleif(await fetchSource(
      `https://api.gleif.org/api/v1/lei-records?filter%5Bfulltext%5D=${enc(normalizeTopicForSearch(topic))}&page%5Bsize%5D=${size}&page%5Bnumber%5D=${pageNo}`,
      { headers: { Accept: 'application/vnd.api+json' } },
    )),
    searchUrl: (q) => `https://opencorporates.com/companies?q=${enc(q)}`,
  },
  opensanctions: {
    list: 'results',
    ttl: 12 * HOUR,
    load: async ({ topic }) => ({
      ...searchUnSanctions(await fetchSource('https://scsanctions.un.org/resources/xml/en/consolidated.xml', {
        as: 'text', timeout: 25000, ttl: 24 * HOUR,
      }), topic),
      note: 'Geprüft wird nur die Sanktionsliste des UN-Sicherheitsrats. Listen der EU, der USA und anderer Länder bitte über die Suchlinks prüfen. Gleicher Name heißt nicht gleiche Person.',
    }),
    searchUrl: (q) => `https://www.opensanctions.org/search/?q=${enc(q)}`,
    links: (q) => [
      link('OpenSanctions', `https://www.opensanctions.org/search/?q=${enc(q)}`, 'Sanktionslisten und politisch exponierte Personen weltweit'),
      link('OFAC (USA)', 'https://sanctionssearch.ofac.treas.gov/', 'Amtliche Suche des US-Finanzministeriums'),
      link('EU-Sanktionskarte', 'https://www.sanctionsmap.eu/', 'Sanktionen der Europäischen Union'),
    ],
  },
  pubmed: {
    list: 'papers',
    size: 10,
    load: ({ topic, start, size, env }) => firstOf(async () => {
      const base = 'https://eutils.ncbi.nlm.nih.gov/entrez/eutils';
      const s = await fetchSource(`${base}/esearch.fcgi?db=pubmed&term=${enc(topic)}&retmax=${size}&retstart=${start}&retmode=json&sort=relevance`);
      const ids = s.esearchresult?.idlist;
      if (!ids) throw new Error('PubMed ohne Antwort');
      const sum = ids.length ? await fetchSource(`${base}/esummary.fcgi?db=pubmed&id=${ids.join(',')}&retmode=json`) : null;
      return translateTitles(parsePubmed(s, sum, start, size), ['title'], env);
    }, async () => {
      // Same records at the European mirror, first page only.
      if (start > 0) throw new Error('PubMed ohne Antwort');
      return translateTitles(parseEuropePmc(await fetchSource(
        `https://www.ebi.ac.uk/europepmc/webservices/rest/search?query=${enc(`${phrase(topic)} AND SRC:MED`)}&format=json&resultType=lite&pageSize=${size}`,
      )), ['title'], env);
    }),
    searchUrl: (q) => `https://pubmed.ncbi.nlm.nih.gov/?term=${enc(q)}`,
  },
  semanticpapers: {
    list: 'papers',
    size: 10,
    load: async (p) => {
      const r = await firstOf(
        async () => parseSemanticScholar(await fetchSource(
          `https://api.semanticscholar.org/graph/v1/paper/search?query=${enc(p.topic)}&limit=${p.size}&offset=${p.start}`
          + '&fields=title,authors,year,citationCount,influentialCitationCount,externalIds,openAccessPdf,abstract',
        ), p.start, p.size),
        () => openAlex(p),
        () => crossref(p),
      );
      const t = await translateTitles(r, ['title', 'abstract'], p.env);
      return { ...t, items: t.items.map((i) => ({ ...i, authors: i.authors.join(', ') })) };
    },
    searchUrl: (q) => `https://www.semanticscholar.org/search?q=${enc(q)}`,
  },
  openalex: {
    list: 'results',
    size: 10,
    load: async (p) => translateTitles(
      await firstOf(() => openAlex(p, 'cited_by_count:desc'), () => crossref(p)), ['title'], p.env,
    ),
    searchUrl: (q) => `https://openalex.org/works?search=${enc(q)}`,
  },
  archive: {
    list: 'docs',
    load: ({ topic, start, size }) => archiveSearch(safePhrase(topic), { start, size, sort: 'downloads desc' }),
    searchUrl: (q) => `https://archive.org/search?query=${enc(q)}`,
  },
  euvotes: {
    list: 'votes',
    load: async ({ q, pageNo, size }) => parseEuVotes(await fetchSource(
      `https://howtheyvote.eu/api/votes/search?q=${enc(q)}&page_size=${size}&page=${pageNo}`,
    )),
    searchUrl: (q) => `https://howtheyvote.eu/votes?q=${enc(q)}`,
  },
  usaspending: { list: 'items', load: usaSpending, searchUrl: () => 'https://www.usaspending.gov/search' },
  worldbank: {
    list: 'items',
    load: worldBank,
    searchUrl: (q) => `https://projects.worldbank.org/en/projects-operations/projects-list?searchTerm=${enc(q)}`,
  },
  littlesis: {
    list: 'items',
    load: async ({ q, pageNo }) => parseLittleSisEntities(await littleSis(`search?q=${enc(q)}&page=${pageNo}`)),
    searchUrl: (q) => `https://littlesis.org/search?q=${enc(q)}`,
  },
  relations: {
    list: 'items',
    load: ({ topic, pageNo }) => littleSisRelations(topic, pageNo),
    searchUrl: (q) => `https://littlesis.org/search?q=${enc(q)}`,
  },
  moneyflows: { list: 'items', load: moneyFlows },
  // Owners and subsidiaries as documented by LittleSis.
  // Owners and subsidiaries as edges: LittleSis, GLEIF level 2 and Wikidata.
  // GLEIF and Wikidata answer in full on the first page.
  openownership: {
    list: 'items',
    load: async ({ topic, pageNo }) => {
      const network = pageNo === 1 ? wikidataNetwork(topic) : null;
      const loaders = {
        LittleSis: async () => {
          const parts = [await littleSisRelations(topic, pageNo, 10), await littleSisRelations(topic, pageNo, 11)];
          const own = String(parts[0].entity?.id ?? '');
          const items = parts.flatMap((p) => p.items).map((r) => ({
            id: r.id,
            name: r.entity1Id === own ? r.entity2 : r.entity1,
            type: r.relationType,
            country: '',
            jurisdiction: r.share ? `${r.share} %` : '',
            controlChain: r.description,
            from: r.entity1,
            to: r.entity2,
            relation: r.relationType,
            source: 'LittleSis',
            url: r.url,
          }));
          return { items, hasMore: parts.some((p) => p.hasMore) };
        },
      };
      if (network) {
        loaders.GLEIF = async () => {
          const self = await gleifSelf(topic, await network.catch(() => null));
          return { items: self ? (await gleifRelations(self)).items : [], hasMore: false };
        };
        loaders.Wikidata = async () => ({
          items: (await network).items.filter((e) => e.property === 'P127' || e.property === 'P1830').map((e) => ({
            ...e, type: e.relation, country: '', jurisdiction: '', controlChain: `${e.from} ${e.relation} ${e.to}`,
          })),
          hasMore: false,
        });
      }
      const names = Object.keys(loaders);
      const results = await Promise.allSettled(names.map((n) => loaders[n]()));
      const failedSources = names.filter((_, i) => results[i].status === 'rejected');
      if (failedSources.length === names.length) throw results[0].reason;
      const items = results.flatMap((r) => r.value?.items || []);
      const hasMore = results.some((r) => r.value?.hasMore);
      return { items, total: hasMore || pageNo > 1 ? null : items.length, hasMore, failedSources };
    },
    searchUrl: (q) => `https://littlesis.org/search?q=${enc(q)}`,
  },
  // Board seats, owners, holdings, party, offices and employers from Wikidata.
  'wikidata-network': {
    list: 'items',
    load: async ({ topic }) => {
      const r = await wikidataNetwork(topic);
      return { ...r, total: r.items.length, hasMore: false, license: 'CC0 1.0', attribution: 'Wikidata' };
    },
    searchUrl: (q) => `https://www.wikidata.org/w/index.php?search=${enc(q)}`,
  },
  // Positions in companies and boards as documented by LittleSis.
  'oc-network': {
    list: 'items',
    load: async ({ topic, pageNo }) => {
      const r = await littleSisRelations(topic, pageNo, 1);
      return {
        ...r,
        items: r.items.map((x) => ({
          id: x.id,
          name: x.entity1,
          officerName: x.entity1,
          company: x.entity2,
          companyName: x.entity2,
          position: x.role || 'Position',
          startDate: x.startDate,
          endDate: x.endDate,
          otherCompanies: [],
          url: x.url,
        })),
      };
    },
    searchUrl: (q) => `https://opencorporates.com/officers?q=${enc(q)}`,
  },
  documentcloud: {
    list: 'items',
    load: (p) => documentCloud(phrase(p.q), p),
    searchUrl: (q) => `https://www.documentcloud.org/documents/?q=${enc(q)}`,
  },
  // Released files of MuckRock requests, published on DocumentCloud.
  muckrock: {
    list: 'items',
    load: (p) => documentCloud(`${phrase(p.q)} AND (source:MuckRock OR description:MuckRock)`, p),
    searchUrl: (q) => `https://www.muckrock.com/search/?q=${enc(q)}`,
  },
  ciacrest: {
    list: 'items',
    load: ({ q, start, size }) => archiveSearch(
      `${about(q)} AND mediatype:texts AND (creator:"Central Intelligence Agency" OR creator:CIA OR subject:CIA)`,
      { start, size }, { source: 'Internet Archive / CIA' },
    ),
    searchUrl: (q) => `https://www.cia.gov/readingroom/search/site/${enc(q)}`,
  },
  snowden: {
    list: 'items',
    load: ({ q, start, size }) => archiveSearch(
      `${about(q)} AND mediatype:texts AND (subject:NSA OR subject:Snowden OR subject:"National Security Agency")`, { start, size },
    ),
    searchUrl: (q) => `https://search.ddosecrets.com/?q=${enc(q)}`,
  },
  verborgen: {
    list: 'items',
    size: 20,
    load: hiddenArchives,
  },
  wikileaks: {
    list: 'items',
    load: ({ q, start, size }) => archiveSearch(
      `${about(q)} AND mediatype:texts AND (subject:WikiLeaks OR creator:WikiLeaks)`, { start, size }, { collection: 'WikiLeaks via Archive.org' },
    ),
    searchUrl: (q) => `https://search.wikileaks.org/?q=${enc(q)}`,
  },
  hudoc: {
    list: 'items',
    load: async ({ q, start, size }) => parseHudoc(await fetchSource(
      `https://hudoc.echr.coe.int/app/query/results?query=${enc(`contentsitename:ECHR AND (${phrase(q)})`)}`
      + `&select=itemid,docname,kpdate,respondent,article,conclusion&sort=${enc('kpdate Descending')}&start=${start}&length=${size}`,
      { timeout: 18000 },
    ), start, size),
    searchUrl: (q) => `https://hudoc.echr.coe.int/eng#${enc(JSON.stringify({ fulltext: [q] }))}`,
  },
  eucuria: {
    list: 'items',
    load: euCourt,
    searchUrl: (q) => `https://eur-lex.europa.eu/search.html?scope=EURLEX&text=${enc(q)}&lang=de&type=quick`,
  },
  fec: {
    list: 'items',
    load: async ({ q, pageNo, size }) => parseFec(await fetchSource(
      `https://api.open.fec.gov/v1/candidates/search/?q=${enc(q)}&per_page=${size}&page=${pageNo}&api_key=DEMO_KEY`,
    )),
    searchUrl: (q) => `https://www.fec.gov/search/?query=${enc(q)}&type=candidates`,
  },
  everypolitician: {
    list: 'items',
    load: politicians,
    searchUrl: (q) => `https://www.wikidata.org/w/index.php?search=${enc(`${q} haswbstatement:P106=Q82955`)}`,
  },

  nebentaetigkeiten: {
    list: 'sidejobs',
    load: awSidejobs,
    searchUrl: (q) => `https://www.abgeordnetenwatch.de/profile?politician_search_keys=${enc(q)}`,
  },
  abstimmungen: {
    list: 'votes',
    load: awVotes,
    searchUrl: (q) => `https://www.abgeordnetenwatch.de/profile?politician_search_keys=${enc(q)}`,
  },
  'eu-abgeordnete': {
    list: 'meps',
    load: europarlMeps,
    searchUrl: (q) => `https://www.europarl.europa.eu/meps/de/search/advanced?name=${enc(q)}`,
  },
  ted: {
    list: 'items',
    load: tedNotices,
    searchUrl: (q) => `https://ted.europa.eu/de/search/result?FT=${enc(q)}`,
  },
  statistik: {
    list: 'items',
    ttl: 24 * HOUR,
    load: statisticsTables,
    searchUrl: () => 'https://genesis.destatis.de/datenbank/online/',
  },
  wayback: {
    list: 'items',
    ttl: HOUR,
    load: waybackSnapshots,
    searchUrl: (q) => (asWebAddress(q) ? `https://web.archive.org/web/*/${asWebAddress(q)}` : `https://web.archive.org/search?query=${enc(q)}`),
  },
  core: {
    list: 'papers',
    size: 10,
    load: async (p) => translateTitles(await corePapers(p), ['title'], p.env),
    searchUrl: (q) => `https://core.ac.uk/search?q=${enc(q)}`,
  },

  // ── No open data without a key: honest search links ──
  aleph: {
    list: 'results',
    links: (q) => [link('OCCRP Aleph', `https://aleph.occrp.org/search?q=${enc(q)}`, 'Dokumente und Leaks aus Recherchen des OCCRP')],
  },
  nara: {
    list: 'items',
    links: (q) => [link('US-Nationalarchiv', `https://catalog.archives.gov/search?q=${enc(q)}`, 'Katalog der National Archives (USA)')],
  },
  courtlistener: {
    list: 'items',
    links: (q) => [link('CourtListener', `https://www.courtlistener.com/?q=${enc(q)}`, 'US-Urteile und Gerichtsakten')],
  },
  openspending: {
    list: 'items',
    links: (q) => [
      link('TED', `https://ted.europa.eu/de/search/result?FT=${enc(q)}`, 'Öffentliche Aufträge in der EU'),
      link('EU-Finanztransparenz', 'https://ec.europa.eu/budget/financial-transparency-system/', 'Empfänger von EU-Geldern'),
    ],
  },
  opensecrets: {
    list: 'items',
    links: (q) => [
      link('OpenSecrets', `https://www.opensecrets.org/search?q=${enc(q)}`, 'Wahlkampfspenden und Lobbygelder in den USA'),
      link('FEC', `https://www.fec.gov/search/?query=${enc(q)}`, 'Amtliche Daten zur US-Wahlkampffinanzierung'),
    ],
  },
  corpwatch: {
    list: 'items',
    links: (q) => [
      link('Violation Tracker', `https://violationtracker.goodjobsfirst.org/?company_op=starts&company=${enc(q)}`, 'Strafen gegen Unternehmen in den USA'),
      link('CorpWatch', `https://www.corpwatch.org/search/node?keys=${enc(q)}`, 'Kritische Berichte über Konzerne'),
    ],
  },
};

// Link entries in the shape of result items, for app versions that only
// know the result list.
function linkItem(l, q, i) {
  const title = `Suchlink ${l.title}: ${q}`;
  return {
    id: `link-${i + 1}`, kind: 'link', title, name: title, orgname: title, caseName: title,
    description: l.description, snippet: l.description, source: l.title, domain: l.title, type: 'Suche', date: '', url: l.url,
  };
}

const intParam = (url, key, fallback, max) => Math.min(Math.max(parseInt(url.searchParams.get(key) || '', 10) || fallback, 1), max);

export async function handleKbSourceRoutes(request, env, ctx, url, path, method) {
  const name = path.startsWith('/api/kaninchenbau/') ? path.slice('/api/kaninchenbau/'.length) : '';
  if (method !== 'GET' || !Object.hasOwn(SOURCES, name)) return NO_MATCH;
  const src = SOURCES[name];
  const topic = (url.searchParams.get('topic') || '').trim().slice(0, 200);
  if (!topic) return errorResponse('topic fehlt', 400);
  const q = getEnglishTopic(topic);
  const links = src.links?.(q);
  const searchUrl = src.searchUrl?.(q) || links?.[0]?.url || null;
  if (!src.load) {
    return jsonResponse({
      topic, kind: 'links', links, searchUrl, total: 0, page: 1, hasMore: false,
      [src.list]: links.map((l, i) => linkItem(l, q, i)),
    });
  }

  const pageNo = intParam(url, 'page', 1, 100);
  const size = intParam(url, 'limit', src.size || 20, 50);
  const extra = { searchUrl, ...(links ? { links } : {}) };
  const cache = typeof caches !== 'undefined' ? caches.default : null;
  const cacheKey = `https://cache.invalid/kb1/${name}?t=${enc(topic.toLowerCase())}&p=${pageNo}&s=${size}`;
  const cached = cache ? await cache.match(cacheKey).catch(() => null) : null;
  if (cached) return jsonResponse(await cached.json());
  try {
    const { items, ...rest } = await src.load({ topic, q, pageNo, size, start: (pageNo - 1) * size, env });
    const body = { topic, [src.list]: items, count: items.length, page: pageNo, ...extra, ...rest };
    if (cache && !rest.failedSources?.length) {
      const put = cache.put(cacheKey, new Response(JSON.stringify(body), {
        headers: { 'Cache-Control': `max-age=${src.ttl || 6 * HOUR}` },
      })).catch(() => {});
      if (ctx?.waitUntil) ctx.waitUntil(put);
      else await put;
    }
    return jsonResponse(body);
  } catch (e) {
    console.warn(`kaninchenbau/${name}: ${e.message}`);
    return jsonResponse({
      topic, [src.list]: [], page: pageNo, hasMore: false, ...extra,
      error: 'Quelle gerade nicht erreichbar', detail: String(e.message).slice(0, 120), unavailable: true,
    });
  }
}
