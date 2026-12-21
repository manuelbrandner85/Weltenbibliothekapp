// Shared helpers and pure parsers for the keyless research sources.
// Parsers take the raw answer of a source and return
// { items, total, hasMore } and never touch the network.

export const USER_AGENT = 'WeltenbibliothekApp/1.0 (+https://weltenbibliothek-web.pages.dev)';

// Fetch a source. Throws when the source does not deliver, so that a failure
// can never look like an empty result.
export async function fetchSource(target, { timeout = 12000, as = 'json', headers = {}, ttl = 0, retries = 0, ...init } = {}) {
  const cache = ttl > 0 && typeof caches !== 'undefined' ? caches.default : null;
  // A request body (POST search) belongs to the cache key, so different
  // searches never share one cached answer.
  const cacheKey = init.body == null
    ? target
    : `${target}${target.includes('?') ? '&' : '?'}__body=${encodeURIComponent(String(init.body))}`;
  const hit = cache ? await cache.match(cacheKey).catch(() => null) : null;
  if (hit) return as === 'json' ? hit.json() : hit.text();
  const request = () => fetch(target, {
    ...init,
    headers: { 'User-Agent': USER_AGENT, Accept: as === 'json' ? 'application/json' : '*/*', ...headers },
    signal: AbortSignal.timeout(timeout),
  });
  let r = await request();
  for (let i = 1; i <= retries && (r.status === 429 || r.status === 503); i++) {
    await new Promise((done) => setTimeout(done, i * 1000 + Math.random() * 1000));
    r = await request();
  }
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  const body = await r.text();
  const parsed = as === 'json' ? JSON.parse(body) : body;
  if (cache) {
    await cache.put(cacheKey, new Response(body, { headers: { 'Cache-Control': `max-age=${ttl}` } })).catch(() => {});
  }
  return parsed;
}

const STOPWORDS = new Set([
  'akten', 'akte', 'affäre', 'affaere', 'verschwörung', 'verschwoerung',
  'skandal', 'theorie', 'theorien', 'aufdeckung', 'enthüllung', 'enthuellung',
  'geheimnis', 'geheimdokumente', 'dokumente', 'files', 'papers', 'report',
  'leaks', 'leak', 'exposure', 'whistleblower', 'classified', 'declassified',
  'geheimdienstakten', 'freigegebene', 'freigegebenen', 'vertuscht', 'vertuschung',
  'komplott', 'netzwerk', 'operation', 'programm', 'projekt', 'plan',
]);

// "JFK Akten" -> "JFK", "Chemtrails Verschwörung" -> "Chemtrails"
export function normalizeTopicForSearch(raw) {
  const words = raw.trim().split(/\s+/);
  while (words.length > 1 && STOPWORDS.has(words[words.length - 1].toLowerCase())) words.pop();
  while (words.length > 1 && STOPWORDS.has(words[0].toLowerCase())) words.shift();
  return words.join(' ');
}

const DE_TO_EN = {
  'jfk': 'John F. Kennedy assassination',
  'jfk akten': 'JFK assassination',
  'mondlandung': 'Moon landing conspiracy theory',
  'chemtrails': 'chemtrail conspiracy theory',
  '9/11': 'September 11 attacks',
  'nsa': 'National Security Agency',
  'cia': 'Central Intelligence Agency',
  'bilderberg': 'Bilderberg meeting',
  'freimaurer': 'freemasonry',
  'illuminaten': 'illuminati',
  'trilaterale kommission': 'Trilateral Commission',
  'tiefenstaat': 'deep state',
  'deep state': 'deep state',
  'wef': 'World Economic Forum',
  'who': 'World Health Organization',
  'gates': 'Bill Gates',
  'great reset': 'Great Reset',
  'agenda 2030': 'Agenda 2030',
  'agenda 21': 'Agenda 21',
  'mkultra': 'Project MKUltra',
  'mk ultra': 'Project MKUltra',
  'area 51': 'Area 51',
  'roswell': 'Roswell UFO incident',
  'snowden': 'Edward Snowden',
  'assange': 'Julian Assange',
  'wikileaks': 'WikiLeaks',
  'pfizer': 'Pfizer',
  'blackrock': 'BlackRock',
  'vanguard': 'Vanguard Group',
  'rothschild': 'Rothschild family',
  'rockefeller': 'Rockefeller family',
};

export function getEnglishTopic(topic) {
  return DE_TO_EN[topic.trim().toLowerCase()] || normalizeTopicForSearch(topic);
}

const first = (v) => (Array.isArray(v) ? v[0] : v) ?? '';
const list = (v) => (Array.isArray(v) ? v : []);
export const stripHtml = (s) => String(s ?? '').replace(/<[^>]*>/g, ' ')
  .replace(/&nbsp;/g, ' ').replace(/&quot;/g, '"').replace(/&#0?39;|&apos;/g, "'")
  .replace(/&lt;/g, '<').replace(/&gt;/g, '>')
  .replace(/&#(x[0-9a-f]{1,6}|\d{1,7});/gi, (all, n) => {
    const code = /^x/i.test(n) ? parseInt(n.slice(1), 16) : Number(n);
    return code > 31 && code <= 0x10ffff ? String.fromCodePoint(code) : ' ';
  })
  .replace(/&amp;/g, '&')
  .replace(/\s+/g, ' ').trim();
const page = (items, total, hasMore) => ({ items, total: total ?? items.length, hasMore: !!hasMore });

// "104,000,000" -> 104000000
export function parseAmount(v) {
  const n = typeof v === 'number' ? v : Number(String(v ?? '').replace(/,/g, ''));
  return Number.isFinite(n) ? n : 0;
}

// A phrase that is safe inside a double-quoted SPARQL / search literal.
export const safePhrase = (s) => s.replace(/["'\\\n\r{}<>]/g, ' ').replace(/\s+/g, ' ').trim();

export function parseEuVotes(d) {
  return page(list(d.results).map((v) => ({
    id: String(v.id ?? ''),
    title: v.display_title || v.description || '',
    description: v.description || '',
    reference: v.reference || '',
    date: String(v.timestamp || '').slice(0, 10),
    result: v.result || '',
    forCount: v.stats?.total?.FOR ?? null,
    againstCount: v.stats?.total?.AGAINST ?? null,
    abstainCount: v.stats?.total?.ABSTENTION ?? null,
    url: `https://howtheyvote.eu/votes/${v.id}`,
  })).filter((v) => v.title), d.total, d.has_next);
}

export function parseHudoc(d, start, size) {
  const items = list(d.results).map(({ columns: c = {} }) => ({
    id: c.itemid || '',
    docId: c.itemid || '',
    title: c.docname || '',
    country: c.respondent || '',
    date: hudocDate(c.kpdate),
    articles: c.article || '',
    conclusion: c.conclusion || '',
    url: `https://hudoc.echr.coe.int/?i=${c.itemid}`,
  })).filter((c) => c.title);
  return page(items, d.resultcount, start + size < (d.resultcount || 0));
}

function hudocDate(v) {
  const s = String(v || '');
  const iso = s.match(/^\d{4}-\d\d-\d\d/);
  if (iso) return iso[0];
  const dmy = s.match(/^(\d\d)\/(\d\d)\/(\d{4})/);
  return dmy ? `${dmy[3]}-${dmy[2]}-${dmy[1]}` : s;
}

export function parseGleif(d) {
  const p = d.meta?.pagination || {};
  return page(list(d.data).map((r) => {
    const e = r.attributes?.entity || {};
    const lei = r.attributes?.lei || r.id || '';
    return {
      name: e.legalName?.name || '',
      jurisdiction: e.jurisdiction || '',
      companyNumber: e.registeredAs || '',
      status: e.status || '',
      registered: String(e.creationDate || '').slice(0, 10),
      type: e.legalForm?.other || '',
      country: e.headquartersAddress?.country || e.legalAddress?.country || '',
      lei,
      url: `https://search.gleif.org/#/record/${lei}`,
      source: 'GLEIF',
    };
  }).filter((c) => c.name), p.total, (p.currentPage || 0) < (p.lastPage || 0));
}

const OFFSHORE_TYPES = { Address: 'Adresse', Entity: 'Firma', Officer: 'Person/Beteiligter', Intermediary: 'Vermittler', Other: 'Sonstiges' };

export function parseOffshore(d) {
  const items = list(d.result).map((n) => {
    const type = n.notables?.[0]?.name || '';
    return {
      name: n.name || '',
      type: OFFSHORE_TYPES[type] || type,
      jurisdiction: '',
      country: '',
      status: '',
      linkedTo: '',
      sourceId: String(n.id ?? ''),
      leakType: (String(n.description || '').match(/from the (.+?)\.?$/) || [])[1] || 'ICIJ',
      url: `https://offshoreleaks.icij.org/nodes/${n.id}`,
    };
  }).filter((n) => n.name);
  // Companies and people first, plain address records last.
  return page([...items.filter((i) => i.type !== 'Adresse'), ...items.filter((i) => i.type === 'Adresse')]);
}

export function parseDocumentCloud(d) {
  return page(list(d.results).map((x) => ({
    id: String(x.id ?? ''),
    title: x.title || '',
    source: x.source || '',
    organization: x.source || '',
    agency: x.source || '',
    description: stripHtml(x.description),
    date: String(x.created_at || '').slice(0, 10),
    dateUploaded: String(x.created_at || '').slice(0, 10),
    dateRequested: String(x.created_at || '').slice(0, 10),
    status: 'Dokument veröffentlicht',
    hasDocuments: true,
    pages: x.page_count || 0,
    pageCount: x.page_count || 0,
    language: x.language || '',
    url: x.canonical_url || `https://www.documentcloud.org/documents/${x.id}`,
    pdf: x.asset_url && x.slug ? `${x.asset_url}documents/${x.id}/${x.slug}.pdf` : '',
    article: x.related_article || '',
  })).filter((x) => x.title), d.count, d.next);
}

export function parseWorldBank(d, start, size) {
  const total = Number(d.total) || 0;
  const items = Object.values(d.projects || {}).filter((p) => p && p.project_name).map((p) => ({
    id: p.id || '',
    name: p.project_name,
    description: stripHtml(typeof p.pdo === 'string' ? p.pdo : p.project_abstract?.['cdata!']),
    country: first(p.countryshortname) || first(p.countryname),
    amount: parseAmount(p.totalamt),
    status: p.status || '',
    date: String(p.boardapprovaldate || '').slice(0, 10),
    approved: String(p.boardapprovaldate || '').slice(0, 10),
    sector: p.sector1?.Name || '',
    url: `https://projects.worldbank.org/en/projects-operations/project-detail/${p.id}`,
  }));
  return page(items, total, start + size < total);
}

export function parseLobbyRegister(d, start, size) {
  const all = list(d.results).map((r) => {
    const id = r.lobbyistIdentity || {};
    const cost = r.financialExpenses?.financialExpensesEuro || {};
    const fte = r.employeesInvolvedInLobbying?.employeeFTE;
    return {
      name: id.name || [id.commonFirstName, id.lastName].filter(Boolean).join(' '),
      country: id.address?.country?.code || 'DE',
      category: r.activitiesAndInterests?.activity?.de || '',
      budget: cost.to ?? null,
      budgetFrom: cost.from ?? null,
      fullTimeStaff: typeof fte === 'number' ? Math.round(fte) : null,
      lobbyists: id.entrustedPersonsCount ?? null,
      meetings: null,
      year: String(r.financialExpenses?.relatedFiscalYearEnd || '').slice(0, 4),
      registerNumber: r.registerNumber || '',
      url: r.registerEntryDetails?.detailsPageUrl
        || `https://www.lobbyregister.bundestag.de/suche/${r.registerNumber}`,
    };
  }).filter((e) => e.name);
  return page(all.slice(start, start + size), d.totalResultCount ?? d.resultCount ?? all.length, start + size < all.length);
}

export function parseArchive(d, start, size, extra = {}) {
  const total = d.response?.numFound || 0;
  const items = list(d.response?.docs).map((x) => {
    const description = stripHtml(list(x.description).length ? x.description.join(' ') : x.description);
    return {
      id: x.identifier || '',
      title: String(first(x.title)),
      creator: String(first(x.creator)),
      date: String(first(x.date)).slice(0, 10),
      mediatype: x.mediatype || '',
      description,
      snippet: description.slice(0, 300),
      source: 'Internet Archive',
      url: `https://archive.org/details/${x.identifier}`,
      ...extra,
    };
  }).filter((x) => x.title);
  return page(items, total, start + size < total);
}

export function parsePubmed(search, summary, start, size) {
  const total = Number(search.esearchresult?.count) || 0;
  const items = list(search.esearchresult?.idlist).map((id) => [id, summary?.result?.[id]]).filter(([, s]) => s?.title)
    .map(([id, s]) => ({
      pmid: String(id),
      title: stripHtml(s.title),
      authors: list(s.authors).map((a) => a.name).join(', '),
      journal: s.source || '',
      year: String(s.pubdate || '').slice(0, 4),
      doi: list(s.articleids).find((a) => a.idtype === 'doi')?.value || '',
      url: `https://pubmed.ncbi.nlm.nih.gov/${id}/`,
    }));
  return page(items, total, start + size < total);
}

export function parseSemanticScholar(d, start, size) {
  return page(list(d.data).map((p) => paper({
    id: p.paperId, title: p.title, authors: list(p.authors).map((a) => a.name), year: p.year,
    citations: p.citationCount, influential: p.influentialCitationCount, doi: p.externalIds?.DOI,
    openAccess: p.openAccessPdf?.url, abstract: p.abstract,
    url: `https://www.semanticscholar.org/paper/${p.paperId}`, source: 'Semantic Scholar',
  })).filter((p) => p.title), d.total, start + size < (d.total || 0));
}

// Every paper source ends up in this shape.
function paper(p) {
  const abstract = stripHtml(p.abstract);
  return {
    paperId: String(p.id || p.doi || ''),
    title: stripHtml(p.title),
    authors: p.authors.filter(Boolean),
    year: Number.isInteger(p.year) ? p.year : null,
    citations: p.citations || 0,
    influential: p.influential || 0,
    doi: p.doi || '',
    openAccess: p.openAccess || null,
    abstract: abstract.slice(0, 250),
    abstractFull: abstract,
    url: p.url || '',
    source: p.source,
  };
}

export function parseOpenAlex(d, start, size) {
  const total = d.meta?.count || 0;
  return page(list(d.results).map((m) => paper({
    id: m.id, title: m.title || m.display_name, year: m.publication_year, citations: m.cited_by_count,
    authors: list(m.authorships).map((a) => a?.author?.display_name),
    doi: String(m.doi || '').replace('https://doi.org/', ''),
    openAccess: m.open_access?.oa_url, url: m.doi || m.id, source: 'OpenAlex',
  })).filter((p) => p.title), total, start + size < total);
}

export function parseCrossref(d, start, size) {
  const total = d.message?.['total-results'] || 0;
  return page(list(d.message?.items).map((m) => paper({
    id: m.DOI, title: first(m.title), year: m.issued?.['date-parts']?.[0]?.[0],
    authors: list(m.author).map((a) => [a.given, a.family].filter(Boolean).join(' ') || a.name),
    citations: m['is-referenced-by-count'], doi: m.DOI, abstract: m.abstract,
    url: m.URL || `https://doi.org/${m.DOI}`, source: 'Crossref',
  })).filter((p) => p.title), total, start + size < total);
}

export function parseCuria(d, start, size) {
  const seen = new Set();
  const rows = list(d.results?.bindings);
  const items = rows.map((b) => {
    const celex = b.celex?.value || '';
    // CELLAR joins the parts of a court title with "#".
    const parts = (b.title?.value || '').split('#').map((p) => p.trim().replace(/\.$/, '')).filter(Boolean);
    return {
      id: celex,
      title: parts.slice(0, 2).join(' · '),
      description: parts.slice(2).join(' · '),
      author: 'Gerichtshof der Europäischen Union',
      journal: celex,
      date: String(b.date?.value || '').slice(0, 10),
      year: String(b.date?.value || '').slice(0, 4),
      doi: '',
      type: 'Entscheidung',
      source: 'EUR-Lex',
      url: `https://eur-lex.europa.eu/legal-content/DE/TXT/?uri=CELEX:${encodeURIComponent(celex)}`,
    };
  }).filter((c) => c.title && !/_(INF|SUM|RES|REC)/.test(c.id) && !seen.has(c.id) && seen.add(c.id));
  // The register gives no total, so the count is only known on the last page.
  const hasMore = rows.length >= size;
  return { items, total: hasMore ? null : start + items.length, hasMore };
}

export function parseFec(d) {
  const p = d.pagination || {};
  return page(list(d.results).map((c) => ({
    id: c.candidate_id || '',
    candidateId: c.candidate_id || '',
    name: c.name || '',
    party: c.party_full || '',
    office: c.office_full || '',
    state: c.state || '',
    district: c.district || '',
    cycles: list(c.election_years),
    url: `https://www.fec.gov/data/candidate/${c.candidate_id}/`,
  })).filter((c) => c.name), p.count, (p.page || 1) < (p.pages || 1));
}

export function parseUsaSpending(d, pageNo, size) {
  const items = list(d.results).map((a) => ({
    awardId: a['Award ID'] || '',
    piid: a['Award ID'] || '',
    recipient: a['Recipient Name'] || '',
    recipientName: a['Recipient Name'] || '',
    amount: parseAmount(a['Award Amount']),
    awardAmount: parseAmount(a['Award Amount']),
    agency: a['Awarding Agency'] || '',
    type: a['Contract Award Type'] || '',
    awardType: a['Contract Award Type'] || '',
    description: a.Description || '',
    date: a['Start Date'] || '',
    url: a.generated_internal_id
      ? `https://www.usaspending.gov/award/${encodeURIComponent(a.generated_internal_id)}`
      : 'https://www.usaspending.gov/search',
  })).filter((i) => i.recipient);
  const hasMore = !!d.page_metadata?.hasNext;
  return { items, total: hasMore ? null : (pageNo - 1) * size + items.length, hasMore };
}

export function parseAbgeordnete(d, start, size) {
  const total = d.meta?.result?.total ?? 0;
  return page(list(d.data).map((p) => ({
    id: p.id,
    name: p.label || `${p.first_name || ''} ${p.last_name || ''}`.trim(),
    party: p.party?.label || '',
    birthYear: p.year_of_birth ?? null,
    profession: p.occupation ?? null,
    url: String(p.abgeordnetenwatch_url || '').replace('://api.abgeordnetenwatch.de', '://www.abgeordnetenwatch.de'),
  })), total, start + size < total);
}

// ── LittleSis ──────────────────────────────────────────────────────────────
const LS_CATEGORIES = {
  1: 'Position', 2: 'Ausbildung', 3: 'Mitgliedschaft', 4: 'Familie', 5: 'Spende',
  6: 'Geschäft', 7: 'Lobbying', 8: 'Persönliche Beziehung', 9: 'Berufliche Beziehung',
  10: 'Eigentum', 11: 'Hierarchie', 12: 'Verbindung',
};

// ".../org/45124-Siemens_AG" -> "Siemens AG"
export function littleSisName(link) {
  const slug = (String(link || '').match(/\/(?:org|person|entities)\/\d+-([^/?#]+)/) || [])[1] || '';
  try { return decodeURIComponent(slug).replace(/_/g, ' ').trim(); } catch (_) { return slug.replace(/_/g, ' ').trim(); }
}

// "1980-00-00" -> "1980", "2015-04-00" -> "2015-04"
const lsDate = (v) => String(v || '').replace(/(-00)+$/, '');

export function parseLittleSisRelations(d) {
  const m = d.meta || {};
  const items = list(d.data).map((r) => {
    const a = r.attributes || {};
    const categoryId = a.category_id || 0;
    return {
      id: String(r.id ?? a.id ?? ''),
      entity1Id: String(a.entity1_id ?? ''),
      entity2Id: String(a.entity2_id ?? ''),
      entity1: littleSisName(r.entity),
      entity2: littleSisName(r.related),
      entity1Type: /\/person\//.test(r.entity || '') ? 'person' : 'org',
      entity2Type: /\/person\//.test(r.related || '') ? 'person' : 'org',
      categoryId,
      relationType: LS_CATEGORIES[categoryId] || 'Verbindung',
      role: a.description1 || a.description2 || '',
      description: String(a.description || '').replace(/\s+/g, ' ').trim(),
      amount: typeof a.amount === 'number' ? Math.round(a.amount) : null,
      currency: (a.currency || 'usd').toUpperCase(),
      share: a.category_attributes?.percent_stake ?? null,
      startDate: lsDate(a.start_date),
      endDate: lsDate(a.end_date),
      url: r.self || `https://littlesis.org/relationships/${r.id}`,
    };
  }).filter((r) => r.entity1 && r.entity2);
  const more = (m.currentPage || 1) < (m.pageCount || 1);
  return { items, total: (m.pageCount || 1) > 1 ? null : items.length, hasMore: more };
}

export function parseLittleSisEntities(d) {
  const m = d.meta || {};
  const items = list(d.data).map((e) => {
    const a = e.attributes || {};
    const id = a.id ?? e.id;
    const kind = a.primary_ext === 'Person' ? 'person' : 'org';
    return {
      id,
      name: a.name || '',
      type: a.primary_ext || '',
      blurb: a.blurb || '',
      summary: a.summary || a.blurb || '',
      aliases: list(a.aliases),
      url: e.links?.self || `https://littlesis.org/${kind}/${id}`,
      relCount: 0,
    };
  }).filter((e) => e.name);
  return { items, total: (m.pageCount || 1) > 1 ? null : items.length, hasMore: (m.currentPage || 1) < (m.pageCount || 1) };
}

// Only an entity whose name or alias really is the search term counts;
// relations of a similarly named person must not be shown for the topic.
export function pickEntity(entities, topic) {
  const norm = (s) => String(s).toLowerCase()
    .replace(/\b(ag|se|gmbh|inc|corp|corporation|company|co|ltd|llc|plc|group)\b\.?/g, '')
    .replace(/[^\p{L}\p{N}]+/gu, ' ').trim();
  const t = norm(topic) || topic.toLowerCase();
  return entities.find((e) => e.name.toLowerCase() === topic.toLowerCase())
    || entities.find((e) => [e.name, ...(e.aliases || [])].some((n) => norm(n) === t))
    || null;
}

// ── UN sanctions list ──────────────────────────────────────────────────────
const tag = (xml, name) => stripHtml((xml.match(new RegExp(`<${name}>([\\s\\S]*?)</${name}>`)) || [])[1]);
const tags = (xml, name) => [...xml.matchAll(new RegExp(`<${name}>([\\s\\S]*?)</${name}>`, 'g'))].map((m) => stripHtml(m[1])).filter(Boolean);

// Every word of the query must appear as a whole word in one name or alias.
export function searchUnSanctions(xml, query) {
  if (!xml.includes('</INDIVIDUALS>')) throw new Error('Liste unvollständig');
  const words = query.split(/[^\p{L}\p{N}]+/u).filter((w) => w.length > 1);
  if (!words.length) return page([]);
  const word = (w, flags) => new RegExp(`(?<![\\p{L}\\p{N}])${w}(?![\\p{L}\\p{N}])`, flags);
  const longest = [...words].sort((a, b) => b.length - a.length)[0];
  const checks = words.map((w) => word(w, 'iu'));
  // A plain scan for the longest word keeps the CPU time low on 2 MB of XML.
  const scan = new RegExp(longest, 'gi');
  const entitiesAt = xml.indexOf('</INDIVIDUALS>');
  const seen = new Set();
  const items = [];
  for (let m = scan.exec(xml); m; m = scan.exec(xml)) {
    const isPerson = m.index < entitiesAt;
    const start = xml.lastIndexOf(isPerson ? '<INDIVIDUAL>' : '<ENTITY>', m.index);
    if (start < 0) continue;
    const end = xml.indexOf(isPerson ? '</INDIVIDUAL>' : '</ENTITY>', start);
    if (end < 0 || seen.has(start)) continue;
    seen.add(start);
    scan.lastIndex = end;
    const rec = xml.slice(start, end);
    const name = ['FIRST_NAME', 'SECOND_NAME', 'THIRD_NAME', 'FOURTH_NAME'].map((t) => tag(rec, t)).filter(Boolean).join(' ');
    const aliases = tags(rec, 'ALIAS_NAME');
    if (![name, ...aliases].some((n) => checks.every((c) => c.test(n)))) continue;
    const ref = tag(rec, 'REFERENCE_NUMBER');
    items.push({
      id: ref,
      name,
      aliases,
      schema: isPerson ? 'Person' : 'Organisation',
      topics: ['sanction'],
      countries: [...new Set(tags((rec.match(/<NATIONALITY>[\s\S]*?<\/NATIONALITY>/) || [''])[0], 'VALUE'))],
      birthDate: tag(rec, 'YEAR') || tag(rec, 'DATE') || null,
      notes: tag(rec, 'COMMENTS1') || null,
      listedOn: tag(rec, 'LISTED_ON').slice(0, 10),
      listType: tag(rec, 'UN_LIST_TYPE'),
      datasets: ['UN-Sicherheitsrat'],
      score: 0,
      url: 'https://main.un.org/securitycouncil/en/content/un-sc-consolidated-list',
    });
  }
  return page(items);
}

// ── News ───────────────────────────────────────────────────────────────────
export function parseTagesschau(d, pageNo, size) {
  const total = d.totalItemCount || 0;
  return page(list(d.searchResults).map((a) => ({
    title: [a.topline, a.title].filter(Boolean).join(': '),
    url: a.shareURL || a.detailsweb || '',
    domain: 'tagesschau.de',
    date: String(a.date || '').slice(0, 10),
    tone: 0,
    snippet: a.firstSentence || '',
  })).filter((a) => a.title && a.url), total, pageNo * size < total);
}

export function parseGdelt(d) {
  return page(list(d.articles).map((a) => ({
    title: a.title || '',
    url: a.url || '',
    domain: a.domain || '',
    country: a.sourcecountry || '',
    date: String(a.seendate || '').replace(/^(\d{4})(\d\d)(\d\d).*$/, '$1-$2-$3'),
    tone: Number(a.tone) || 0,
  })).filter((a) => a.title && a.url));
}

// RSS/Atom entries whose title or teaser contains the topic as a word, for a
// feed with `full` the whole entry. `topic` is one word or a list of variants.
export function parseFeed(xml, topic, feed) {
  const clean = (s) => stripHtml(stripHtml(String(s || '').replace(/<!\[CDATA\[|\]\]>/g, '')));
  const word = (list, flags) => new RegExp(`(?<![\\p{L}\\p{N}])(?:${list.length ? list
    .map((t) => t.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|') : '(?!)'})`, flags);
  // In whole articles "WHO" must not find every "who".
  const words = [].concat(topic);
  const short = feed.full ? words.filter((t) => /^\p{L}{2,3}$/u.test(t)) : [];
  const re = word(words.filter((t) => !short.includes(t)), 'iu');
  const caps = word(short.flatMap((t) => [t.toUpperCase(), ...(t === t.toLowerCase() ? [] : [t])]), 'u');
  const hit = (t) => re.test(t) || caps.test(t);
  return [...xml.matchAll(/<(item|entry)[\s>][\s\S]*?<\/\1>/g)].filter(([block]) => !feed.full || hit(block)).map(([block]) => {
    const pick = (t) => (block.match(new RegExp(`<(?:${t})[^>]*>([\\s\\S]*?)</(?:${t})>`)) || [])[1];
    const link = clean(pick('link')) || (block.match(/<link[^>]*href="([^"]+)"/) || [])[1] || '';
    // MuckRock gives no date, but its addresses do: /2026/dec/16/.
    const [, y, m, d] = link.match(/\/(\d{4})\/([a-z]{3})\/(\d\d?)\//) || [];
    const when = Date.parse(clean(pick('pubDate|published|updated|dc:date')) || (y ? `${d} ${m} ${y} 00:00 UTC` : ''));
    const title = clean(pick('title'));
    const snippet = clean(pick('description|summary'));
    return {
      title,
      snippet: feed.full ? snippet.slice(0, 400) : snippet,
      url: link,
      date: Number.isNaN(when) ? '' : new Date(when).toISOString(),
      source: feed.name,
      lens: feed.lens,
      hit: feed.full || hit(title) || hit(snippet),
    };
  }).filter((i) => i.title && i.url && i.hit).map(({ hit: _, ...i }) => i);
}

// Spellings under which a feed is searched: as typed, without filler words
// and, for English sites, translated ("Mondlandung" -> "Moon landing").
export function feedTopics(topic, en = false) {
  const words = [topic, normalizeTopicForSearch(topic)];
  if (en) words.push(getEnglishTopic(topic).replace(/ (conspiracy theory|assassination|attacks|meeting)$/i, ''));
  const seen = new Set();
  return words.filter((w) => w && !seen.has(w.toLowerCase()) && seen.add(w.toLowerCase()));
}

// Entries of one news feed that mention the topic, at most 30.
export async function loadTopicFeed(feed, topic) {
  const topics = feedTopics(topic, feed.en);
  const target = feed.search ? feed.search + encodeURIComponent(topics[topics.length - 1]) : feed.url;
  const xml = await fetchSource(target, { as: 'text', timeout: 8000, ttl: feed.ttl || 900 });
  return parseFeed(xml, topics, feed).slice(0, 30);
}

// Items of several feeds, newest first. A feed with `only` covers many
// subjects and contributes just the matching entries. Fails when no feed answers.
export async function loadFeeds(feeds, max = 60) {
  const answers = await Promise.allSettled(feeds.map(async (f) => parseFeed(
    await fetchSource(f.url, { as: 'text', timeout: 9000, ttl: 900 }), '', f,
  ).filter((i) => !f.only || f.only.test(`${i.title} ${i.snippet}`))));
  if (answers.every((a) => a.status === 'rejected')) throw answers[0].reason;
  const seen = new Set();
  return answers.flatMap((a) => a.value || [])
    .filter((i) => !seen.has(i.url) && seen.add(i.url))
    .sort((a, b) => b.date.localeCompare(a.date))
    .slice(0, max)
    .map((i) => ({ title: i.title, snippet: i.snippet, url: i.url, domain: i.source, country: '', date: i.date.slice(0, 10) }));
}

// Kp index of NOAA: rows were lists with a header row, now they are objects.
export function parseKpIndex(rows) {
  return list(rows).map((r) => (Array.isArray(r)
    ? { time: r[0], kp: parseFloat(r[1]) }
    : { time: r?.time_tag, kp: parseFloat(r?.Kp ?? r?.kp) }))
    .filter((r) => r.time && Number.isFinite(r.kp))
    .slice(-24).reverse()
    .map(({ time, kp }) => ({
      time: String(time).replace('T', ' ').slice(0, 16),
      kp,
      level: kp >= 8 ? 'Schwerer Sturm (G4-G5)'
        : kp >= 7 ? 'Starker Sturm (G3)'
          : kp >= 6 ? 'Sturm (G2)'
            : kp >= 5 ? 'Geomagn. Sturm (G1)'
              : kp >= 4 ? 'Unruhig' : 'Ruhig',
    }));
}

export function parseEuropePmc(d) {
  return page(list(d.resultList?.result).filter((r) => r.title && r.pmid).map((r) => ({
    pmid: String(r.pmid),
    title: stripHtml(r.title),
    authors: r.authorString || '',
    journal: r.journalTitle || '',
    year: String(r.pubYear || ''),
    doi: r.doi || '',
    url: `https://pubmed.ncbi.nlm.nih.gov/${r.pmid}/`,
  })), Number(d.hitCount) || 0, false);
}

export function parseWikiSearch(d) {
  return page(list(d.query?.search).map((s) => ({
    title: s.title,
    url: `https://de.wikipedia.org/wiki/${encodeURIComponent(s.title.replace(/ /g, '_'))}`,
    domain: 'de.wikipedia.org',
    date: '',
    tone: 0,
    snippet: stripHtml(s.snippet || ''),
  })));
}

export function parseIodaEvents(d) {
  return list(d.data).map((e) => {
    const [type = 'country', code = ''] = String(e.location || '').split('/');
    return {
      id: `${e.location}-${e.start}-${e.datasource}`,
      asn: 0,
      asnName: type === 'asn' ? e.location_name || '' : '',
      location: e.location_name || code,
      country: type === 'country' ? e.location_name || code : '',
      startDate: new Date(e.start * 1000).toISOString().slice(0, 10),
      endDate: new Date((e.start + (e.duration || 0)) * 1000).toISOString().slice(0, 10),
      start: e.start,
      durationMinutes: Math.round((e.duration || 0) / 60),
      description: `Signal ${e.datasource || 'bgp'}, Dauer ${Math.round((e.duration || 0) / 60)} Minuten, Stärke ${Math.round(e.score || 0)}`,
      scope: type,
      eventType: 'outage',
    };
  }).sort((a, b) => b.start - a.start);
}

// ── abgeordnetenwatch.de (CC0) ─────────────────────────────────────────────
const awWeb = (u) => String(u || '').replace('://api.abgeordnetenwatch.de', '://www.abgeordnetenwatch.de');

// Only a politician whose name is the search term, or the single hit.
export function pickPolitician(d, name) {
  const all = list(d.data).filter((p) => p && p.id);
  const want = String(name).trim().toLowerCase();
  const p = all.find((x) => String(x.label || '').trim().toLowerCase() === want)
    || (all.length === 1 && (d.meta?.result?.total ?? 1) === 1 ? all[0] : null);
  if (!p) return null;
  return { id: p.id, name: p.label || '', party: p.party?.label || '', url: awWeb(p.abgeordnetenwatch_url) };
}

export function parseAwSidejobs(d, start, size, profileUrl = '') {
  const total = d.meta?.result?.total ?? 0;
  return page(list(d.data).map((s) => ({
    id: s.id,
    title: s.label || '',
    organization: s.sidejob_organization?.label || '',
    category: s.category || '',
    income: typeof s.income === 'number' ? s.income : null,
    incomeLevel: s.income_level ?? null,
    interval: s.interval ?? null,
    city: s.field_city?.label || '',
    country: s.field_country?.label || '',
    topics: list(s.field_topics).map((t) => t.label).filter(Boolean),
    date: String(s.data_change_date || '').slice(0, 10),
    url: profileUrl || awWeb(s.api_url),
    source: 'abgeordnetenwatch.de',
  })).filter((s) => s.title), total, start + size < total);
}

const AW_VOTES = { yes: 'Ja', no: 'Nein', abstain: 'Enthaltung', no_show: 'Nicht abgestimmt' };

export function parseAwVotes(d, start, size) {
  const total = d.meta?.result?.total ?? 0;
  return page(list(d.data).map((v) => ({
    id: v.id,
    title: String(v.poll?.label || '').trim(),
    vote: AW_VOTES[v.vote] || v.vote || '',
    voteRaw: v.vote || '',
    fraction: v.fraction?.label || '',
    mandate: v.mandate?.label || '',
    url: awWeb(v.poll?.abgeordnetenwatch_url),
    source: 'abgeordnetenwatch.de',
  })).filter((v) => v.title), total, start + size < total);
}

// ── European Parliament Open Data (CC BY 4.0) ──────────────────────────────
const fold = (s) => String(s || '').normalize('NFD').replace(/\p{M}/gu, '').toLowerCase();

// The API has no name filter: every word of the query must occur in the name.
export function parseEpMeps(d, query, start, size) {
  const words = fold(query).split(/[^\p{L}\p{N}]+/u).filter((w) => w.length > 1);
  if (!words.length) return page([], 0, false);
  const all = list(d.data).map((m) => ({
    id: String(m.identifier || String(m.id || '').split('/').pop()),
    name: [m.givenName, m.familyName].filter(Boolean).join(' ') || m.label || '',
    country: m['api:country-of-representation'] || '',
    group: m['api:political-group'] || '',
    source: 'Europäisches Parlament',
  })).filter((m) => m.name && words.every((w) => fold(m.name).split(/[^\p{L}\p{N}]+/u).includes(w)))
    .map((m) => ({ ...m, url: `https://www.europarl.europa.eu/meps/de/${m.id}` }));
  return page(all.slice(start, start + size), all.length, start + size < all.length);
}

// ── GLEIF level 2: parents and children as edges ───────────────────────────
function gleifNode(r) {
  const e = r?.attributes?.entity || {};
  const lei = r?.attributes?.lei || r?.id || '';
  return {
    lei,
    name: e.legalName?.name || '',
    country: e.headquartersAddress?.country || e.legalAddress?.country || '',
    jurisdiction: e.jurisdiction || '',
  };
}

// self: { lei, name }. Each relation is { data } of the GLEIF answer or null.
export function parseGleifRelations(self, { directParent, ultimateParent, children }) {
  const edges = [];
  const add = (node, type, parentIsOther) => {
    if (!node.name || !node.lei || node.lei === self.lei) return;
    const from = parentIsOther ? node.name : self.name;
    const to = parentIsOther ? self.name : node.name;
    edges.push({
      id: `gleif-${type}-${node.lei}`,
      name: node.name,
      type: { direct: 'Direkte Muttergesellschaft', ultimate: 'Oberste Muttergesellschaft', child: 'Tochtergesellschaft' }[type],
      country: node.country,
      jurisdiction: node.jurisdiction,
      controlChain: `${from} → ${to}`,
      from, to, fromLei: parentIsOther ? node.lei : self.lei, toLei: parentIsOther ? self.lei : node.lei,
      relation: 'kontrolliert (Konsolidierung laut GLEIF)',
      lei: node.lei,
      source: 'GLEIF',
      url: `https://search.gleif.org/#/record/${node.lei}`,
    });
  };
  const direct = directParent?.data ? gleifNode(directParent.data) : null;
  const ultimate = ultimateParent?.data ? gleifNode(ultimateParent.data) : null;
  if (direct) add(direct, 'direct', true);
  if (ultimate && ultimate.lei !== direct?.lei) add(ultimate, 'ultimate', true);
  for (const c of list(children?.data)) add(gleifNode(c), 'child', false);
  const p = children?.meta?.pagination || {};
  return { items: edges, childrenTotal: p.total ?? list(children?.data).length };
}

// ── Wikidata network edges ─────────────────────────────────────────────────
export const WIKIDATA_RELATIONS = {
  P3320: 'hat im Leitungsgremium',
  P127: 'gehört (teilweise) zu',
  P1830: 'besitzt',
  P102: 'Mitglied der Partei',
  P39: 'hat/hatte das Amt',
  P108: 'arbeitet/arbeitete für',
};

export function parseWikidataNetwork(d, entityId, fallbackName = '') {
  const rows = list(d.results?.bindings);
  const qid = (v) => String(v || '').split('/').pop();
  const label = (b, k) => {
    const s = b[`${k}Label`]?.value || '';
    return /^Q\d+$/.test(s) ? '' : s;
  };
  const selfRow = rows.find((b) => b.self);
  const selfName = (selfRow && label(selfRow, 'self')) || fallbackName;
  const leis = [...new Set(rows.map((b) => b.lei?.value).filter(Boolean))];
  const seen = new Set();
  const edges = rows.filter((b) => b.prop && b.other).map((b) => {
    const property = qid(b.prop.value);
    const otherId = qid(b.other.value);
    const otherName = label(b, 'other');
    const out = b.dir?.value !== 'in';
    return {
      id: `wd-${out ? entityId : otherId}-${property}-${out ? otherId : entityId}`,
      from: out ? selfName : otherName,
      fromId: out ? entityId : otherId,
      to: out ? otherName : selfName,
      toId: out ? otherId : entityId,
      property,
      relation: WIKIDATA_RELATIONS[property] || property,
      name: otherName,
      url: `https://www.wikidata.org/wiki/${otherId}`,
      source: 'Wikidata',
    };
  }).filter((e) => e.from && e.to && !seen.has(e.id) && seen.add(e.id));
  return { entityId, name: selfName, leis, items: edges };
}

// ── TED – Tenders Electronic Daily ─────────────────────────────────────────
// Multilingual fields: { deu: [...], eng: [...] } -> German, English or first.
function tedText(v) {
  if (!v) return '';
  if (typeof v === 'string') return v;
  if (Array.isArray(v)) return v.filter(Boolean).join(', ');
  const pick = v.deu ?? v.DEU ?? v.eng ?? v.ENG ?? Object.values(v)[0];
  return Array.isArray(pick) ? [...new Set(pick.filter(Boolean))].join(', ') : String(pick ?? '');
}

export function parseTed(d, pageNo, size) {
  const total = Number(d.totalNoticeCount) || 0;
  return page(list(d.notices).map((n) => {
    const id = n['publication-number'] || '';
    return {
      id,
      title: tedText(n['notice-title']),
      buyer: tedText(n['buyer-name']),
      winner: tedText(n['winner-name']),
      date: String(n['publication-date'] || '').slice(0, 10),
      type: n['notice-type'] || '',
      url: `https://ted.europa.eu/de/notice/-/detail/${id}`,
      source: 'TED',
    };
  }).filter((n) => n.id && n.title), total, pageNo * size < total);
}

// ── Official statistics: table search only ─────────────────────────────────
export function parseDestatisFind(d) {
  return page(list(d.Tables).map((t) => ({
    code: t.Code || '',
    title: String(t.Content || '').replace(/\s+/g, ' ').trim(),
    period: t.Time || '',
    url: `https://genesis.destatis.de/datenbank/online/table/${t.Code}`,
    source: 'Destatis (GENESIS-Online)',
    license: 'Datenlizenz Deutschland – Namensnennung – Version 2.0',
  })).filter((t) => t.code && t.title));
}

// Eurostat table of contents as tab separated text, one row per table.
export function parseEurostatToc(text, query, max = 20) {
  const words = fold(query).split(/[^\p{L}\p{N}]+/u).filter((w) => w.length > 2);
  if (!words.length) return page([]);
  const seen = new Set();
  const items = [];
  for (const line of String(text).split('\n')) {
    if (items.length >= max) break;
    const [title, code, type, updated, , from, to] = line.split('\t').map((c) => c.replace(/^"|"$/g, '').trim());
    if (!code || (type !== 'dataset' && type !== 'table') || seen.has(code)) continue;
    const t = fold(title);
    if (!words.every((w) => t.includes(w))) continue;
    seen.add(code);
    items.push({
      code,
      title,
      period: from && to ? `${from}–${to}` : '',
      updated: updated || '',
      url: `https://ec.europa.eu/eurostat/databrowser/view/${code}/default/table?lang=de`,
      source: 'Eurostat',
      license: 'CC BY 4.0',
    });
  }
  return page(items);
}

// ── Wayback Machine CDX ────────────────────────────────────────────────────
// "spiegel.de" or "https://www.spiegel.de/x" -> "spiegel.de/x", else null.
export function asWebAddress(topic) {
  const s = String(topic || '').trim();
  const m = s.match(/^(?:https?:\/\/)?((?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,63})(\/[^\s]*)?$/i);
  return m ? `${m[1].toLowerCase()}${m[2] || ''}` : null;
}

// CDX rows with a header row; newest first.
export function parseWaybackCdx(rows, start, size) {
  const [head, ...data] = list(rows);
  const col = (name) => list(head).indexOf(name);
  const [ts, orig, status] = [col('timestamp'), col('original'), col('statuscode')];
  if (ts < 0 || orig < 0) return page([], 0, false);
  const all = data.filter((r) => Array.isArray(r) && /^\d{8,14}$/.test(r[ts] || '')).map((r) => ({
    timestamp: r[ts],
    date: `${r[ts].slice(0, 4)}-${r[ts].slice(4, 6)}-${r[ts].slice(6, 8)}`,
    url: r[orig],
    archiveUrl: `https://web.archive.org/web/${r[ts]}/${r[orig]}`,
    statusCode: Number(r[status]) || 200,
    source: 'Internet Archive Wayback Machine',
  })).sort((a, b) => b.timestamp.localeCompare(a.timestamp));
  return page(all.slice(start, start + size), all.length, start + size < all.length);
}

// ── CORE: open access full texts ───────────────────────────────────────────
export function parseCore(d, start, size) {
  const total = Number(d.totalHits) || 0;
  return page(list(d.results).map((w) => paper({
    id: w.id, title: w.title, year: w.yearPublished,
    authors: list(w.authors).map((a) => a?.name), citations: w.citationCount,
    doi: w.doi, abstract: w.abstract,
    openAccess: w.downloadUrl || list(w.sourceFulltextUrls)[0] || null,
    url: list(w.links).find((l) => l?.type === 'display')?.url || `https://core.ac.uk/works/${w.id}`,
    source: 'CORE',
  })).filter((p) => p.title), total, start + size < total);
}
