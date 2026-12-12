// Spurensuche-Zeitleiste: everything with a date about one person or company,
// from open sources, each point with the place it comes from.
//
// GET /api/spurensuche?topic=<name>
// Answer: { topic, entity, events: [...], undated: [...], sources: [...] }
// Event: { id, date, end, kind, title, detail, source: { name, url } }
// date and end are 'YYYY', 'YYYY-MM' or 'YYYY-MM-DD'.
// kind: leben | amt | firma | partei | geld | abstimmung | artikel | ereignis
//
// A source that fails is named in `sources` with ok: false; the others still
// answer. Nothing about the reader is stored; answers are cached per name.

import { NO_MATCH } from '../lib/dispatch.js';
import { errorResponse, jsonResponse } from '../lib/http.js';
import { fetchSource, normalizeTopicForSearch, parseTagesschau } from '../lib/research.js';
import { AW, awPolitician, resolveEntity, tedNotices, wikidataQuery } from './kb-sources.js';

const enc = encodeURIComponent;
const HOUR = 3600;
const MAX_EVENTS = 400;

/// Wikidata time to our date. Wikidata stores a year as January 1st, so
/// a 01-01 date counts as a year only.
export function wdDate(v) {
  const m = String(v || '').match(/^\+?(-?\d{1,4})-(\d\d)-(\d\d)/);
  if (!m) return null;
  const year = m[1].padStart(4, '0');
  if (m[2] === '00' || (m[2] === '01' && m[3] === '01')) return year;
  if (m[3] === '00') return `${year}-${m[2]}`;
  return `${year}-${m[2]}-${m[3]}`;
}

// How a statement reads, by property and direction.
// out: the topic has this property; in: another item points at the topic.
const WD_OUT = {
  P39: ['amt', (v) => v, 'Amt'],
  P108: ['firma', (v) => `Arbeit bei ${v}`, 'Arbeitgeber'],
  P102: ['partei', (v) => `Partei: ${v}`, 'Mitgliedschaft'],
  P463: ['firma', (v) => `Mitglied: ${v}`, 'Mitgliedschaft'],
  P69: ['leben', (v) => `Ausbildung: ${v}`, 'Ausbildung'],
  P166: ['ereignis', (v) => `Auszeichnung: ${v}`, 'Auszeichnung'],
  P169: ['firma', (v) => `${v} leitet die Firma`, 'Geschäftsführung'],
  P488: ['firma', (v) => `${v} hat den Vorsitz`, 'Vorsitz'],
  P3320: ['firma', (v) => `${v} im Leitungsgremium`, 'Leitungsgremium'],
  P127: ['geld', (v) => `Eigentümer: ${v}`, 'Eigentum'],
  P749: ['firma', (v) => `Mutterfirma: ${v}`, 'Mutterfirma'],
  P1830: ['geld', (v) => `Besitzt ${v}`, 'Eigentum'],
  P793: ['ereignis', (v) => v, 'Ereignis'],
};
const WD_IN = {
  P169: ['firma', (v) => `Leitet ${v}`, 'Geschäftsführung'],
  P488: ['firma', (v) => `Vorsitz bei ${v}`, 'Vorsitz'],
  P3320: ['firma', (v) => `Im Leitungsgremium von ${v}`, 'Leitungsgremium'],
  P112: ['firma', (v) => `Gründet ${v}`, 'Gründung'],
};
const WD_LIFE = {
  P569: 'Geboren',
  P570: 'Gestorben',
  P571: 'Gegründet',
  P576: 'Aufgelöst',
};

const values = (o) => Object.keys(o).map((p) => `p:${p}`).join(' ');

export function wikidataTimelineQuery(id) {
  const e = `wd:${id}`;
  return `SELECT ?dir ?prop ?st ?val ?valLabel ?start ?end ?point ?ref WHERE {
 { VALUES ?prop { ${values(WD_OUT)} } ${e} ?prop ?st. ?pe wikibase:claim ?prop; wikibase:statementProperty ?ps.
   ?st ?ps ?val. FILTER(isIRI(?val)) BIND("out" AS ?dir)
   OPTIONAL { ?st pq:P580 ?start } OPTIONAL { ?st pq:P582 ?end } OPTIONAL { ?st pq:P585 ?point }
   OPTIONAL { ?st prov:wasDerivedFrom/pr:P854 ?ref } }
 UNION { VALUES ?prop { ${values(WD_IN)} } ?val ?prop ?st. ?pe wikibase:claim ?prop; wikibase:statementProperty ?ps.
   ?st ?ps ${e}. BIND("in" AS ?dir)
   OPTIONAL { ?st pq:P580 ?start } OPTIONAL { ?st pq:P582 ?end } OPTIONAL { ?st pq:P585 ?point }
   OPTIONAL { ?st prov:wasDerivedFrom/pr:P854 ?ref } }
 UNION { VALUES ?prop { ${Object.keys(WD_LIFE).map((p) => `wdt:${p}`).join(' ')} } ${e} ?prop ?point. BIND("life" AS ?dir) }
 SERVICE wikibase:label { bd:serviceParam wikibase:language "de,mul,en". }
} LIMIT 600`;
}

const last = (iri) => String(iri || '').split('/').pop();

/// Wikidata rows to events. One event per statement; the first web
/// reference of the statement is its proof, otherwise the Wikidata page.
export function parseWikidataTimeline(d, id) {
  const page = `https://www.wikidata.org/wiki/${id}`;
  const byStatement = new Map();
  for (const b of d?.results?.bindings || []) {
    const dir = b.dir?.value;
    const prop = last(b.prop?.value);
    const key = dir === 'life' ? `${prop}:${b.point?.value}` : b.st?.value;
    if (!key || byStatement.has(key)) {
      const seen = key && byStatement.get(key);
      if (seen && !seen.ref && b.ref?.value) seen.ref = b.ref.value;
      continue;
    }
    byStatement.set(key, {
      dir, prop,
      val: b.valLabel?.value || '',
      start: wdDate(b.start?.value),
      end: wdDate(b.end?.value),
      point: wdDate(b.point?.value),
      ref: b.ref?.value || '',
    });
  }
  const events = [];
  const undated = [];
  let n = 0;
  for (const s of byStatement.values()) {
    n += 1;
    if (s.dir === 'life') {
      if (!s.point) continue;
      events.push({
        id: `wd-${n}`, date: s.point, end: null, kind: 'leben', title: WD_LIFE[s.prop], detail: '',
        source: { name: 'Wikidata', url: page },
      });
      continue;
    }
    const spec = (s.dir === 'in' ? WD_IN : WD_OUT)[s.prop];
    // Labels that are still a bare id carry no meaning for a reader.
    if (!spec || !s.val || /^Q\d+$/.test(s.val)) continue;
    const [kind, title, detail] = spec;
    const proof = /^https?:\/\//.test(s.ref)
      ? { name: hostOf(s.ref), url: s.ref }
      : { name: 'Wikidata', url: page };
    const ev = {
      id: `wd-${n}`, date: s.start || s.point, end: s.end, kind, title: title(s.val), detail, source: proof,
    };
    if (ev.date) events.push(ev);
    else undated.push({ ...ev, date: null });
  }
  return { events, undated };
}

function hostOf(url) {
  try {
    return new URL(url).hostname.replace(/^www\./, '');
  } catch (_) {
    return 'Quelle';
  }
}

/// abgeordnetenwatch side jobs: the year of the income when it is named,
/// otherwise the day the entry was last changed.
export function parseSidejobEvents(d, profileUrl) {
  return (Array.isArray(d?.data) ? d.data : []).map((s) => {
    const year = String(s.job_title_extra || '').match(/\b(19|20)\d\d\b/)?.[0];
    const income = Number(s.income);
    const org = s.sidejob_organization?.label || '';
    return {
      id: `aw-job-${s.id}`,
      date: year || String(s.data_change_date || '').slice(0, 10) || null,
      end: null,
      kind: 'geld',
      title: org ? `${s.label}: ${org}` : String(s.label || ''),
      detail: Number.isFinite(income) && income > 0
        ? `Nebeneinkunft, ${income.toLocaleString('de-DE')} €${year ? ` im Jahr ${year}` : ''}`
        : 'Nebentätigkeit',
      source: { name: 'abgeordnetenwatch.de', url: profileUrl },
    };
  }).filter((e) => e.title && e.date);
}

const AW_VOTE = { yes: 'Ja', no: 'Nein', abstain: 'Enthalten', no_show: 'Nicht abgestimmt' };

/// Votes joined with the dates of their polls.
export function parseVoteEvents(votes, polls) {
  const dates = new Map((Array.isArray(polls?.data) ? polls.data : []).map((p) => [String(p.id), p.field_poll_date]));
  return (Array.isArray(votes?.data) ? votes.data : []).map((v) => {
    const poll = v.poll || {};
    return {
      id: `aw-vote-${v.id}`,
      date: dates.get(String(poll.id)) || null,
      end: null,
      kind: 'abstimmung',
      title: String(poll.label || '').trim(),
      detail: `Stimme: ${AW_VOTE[v.vote] || v.vote || 'unbekannt'}`,
      source: {
        name: 'abgeordnetenwatch.de',
        url: String(poll.abgeordnetenwatch_url || '').replace('://api.abgeordnetenwatch.de', '://www.abgeordnetenwatch.de'),
      },
    };
  }).filter((e) => e.title && e.date && e.source.url);
}

const norm = (s) => String(s || '').toLowerCase().normalize('NFKD').replace(/[̀-ͯ]/g, '').replace(/[^a-z0-9]+/g, ' ').trim();

/// Only contracts where the name really stands as winner or buyer.
export function tedEvents(items, name) {
  const want = norm(name);
  return items.filter((t) => want && (norm(t.winner).includes(want) || norm(t.buyer).includes(want))).map((t) => ({
    id: `ted-${t.id}`,
    date: t.date || null,
    end: null,
    kind: 'geld',
    title: `Öffentlicher Auftrag: ${t.title}`,
    detail: [t.buyer && `Auftraggeber ${t.buyer}`, t.winner && `Zuschlag an ${t.winner}`].filter(Boolean).join(' · '),
    source: { name: 'TED (EU)', url: t.url },
  })).filter((e) => e.date);
}

/// Articles that name the topic in the title or first sentence.
export function articleEvents(items, name) {
  const words = norm(name).split(' ').filter((w) => w.length > 2);
  return items.filter((a) => {
    const text = norm(`${a.title} ${a.snippet}`);
    return words.length && words.every((w) => text.includes(w));
  }).map((a, i) => ({
    id: `ts-${i}-${a.date}`,
    date: a.date || null,
    end: null,
    kind: 'artikel',
    title: a.title,
    detail: a.snippet || '',
    source: { name: 'tagesschau.de', url: a.url },
  })).filter((e) => e.date && e.source.url);
}

/// Newest last, so the line reads like a life. Same title on the same day
/// counts once.
export function mergeEvents(groups) {
  const seen = new Set();
  return groups.flat().filter((e) => {
    const k = `${e.date}|${norm(e.title)}`;
    if (seen.has(k)) return false;
    seen.add(k);
    return true;
  }).sort((a, b) => String(a.date).localeCompare(String(b.date))).slice(-MAX_EVENTS);
}

async function wikidataPart(topic) {
  const id = await resolveEntity(topic);
  if (!id) return { entity: null, events: [], undated: [] };
  const [rows, info] = await Promise.all([
    wikidataQuery(wikidataTimelineQuery(id), { ttl: 6 * HOUR }),
    fetchSource(`https://www.wikidata.org/wiki/Special:EntityData/${id}.json`, { ttl: 24 * HOUR }).catch(() => null),
  ]);
  const ent = info?.entities?.[id] || {};
  const image = ent.claims?.P18?.[0]?.mainsnak?.datavalue?.value;
  const human = (ent.claims?.P31 || []).some((c) => c.mainsnak?.datavalue?.value?.id === 'Q5');
  return {
    entity: {
      id,
      name: ent.labels?.de?.value || ent.labels?.mul?.value || ent.labels?.en?.value || normalizeTopicForSearch(topic),
      description: ent.descriptions?.de?.value || ent.descriptions?.en?.value || '',
      kind: human ? 'person' : 'organisation',
      image: image ? `https://commons.wikimedia.org/wiki/Special:FilePath/${enc(image)}?width=480` : null,
      imagePage: image ? `https://commons.wikimedia.org/wiki/File:${enc(image.replace(/ /g, '_'))}` : null,
      url: `https://www.wikidata.org/wiki/${id}`,
    },
    ...parseWikidataTimeline(rows, id),
  };
}

async function awPart(topic) {
  const politician = await awPolitician(topic);
  if (!politician?.mandates.length) return { events: [] };
  const ids = politician.mandates.map((m) => m.id).join(',');
  const [jobs, votes] = await Promise.all([
    fetchSource(`${AW}/sidejobs?mandates%5Bin%5D=%5B${ids}%5D&range_end=100`, { ttl: 6 * HOUR }),
    fetchSource(`${AW}/votes?mandate=${politician.mandates[0].id}&range_end=40&sort_by=id&sort_direction=desc`, { ttl: 6 * HOUR }),
  ]);
  const pollIds = [...new Set((votes.data || []).map((v) => v.poll?.id).filter(Boolean))];
  const polls = pollIds.length
    ? await fetchSource(`${AW}/polls?id%5Bin%5D=%5B${pollIds.join(',')}%5D&range_end=100`, { ttl: 24 * HOUR })
    : null;
  return {
    events: [...parseSidejobEvents(jobs, politician.url), ...parseVoteEvents(votes, polls)],
    party: politician.party,
  };
}

async function tagesschauPart(topic) {
  const name = normalizeTopicForSearch(topic);
  const d = await fetchSource(
    `https://www.tagesschau.de/api2u/search/?searchText=${enc(name)}&pageSize=30&resultPage=0`, { ttl: HOUR },
  );
  return { events: articleEvents(parseTagesschau(d, 1, 30).items, name) };
}

async function tedPart(topic) {
  const name = normalizeTopicForSearch(topic);
  const r = await tedNotices({ q: name, pageNo: 1, size: 25 });
  return { events: tedEvents(r.items, name) };
}

const PARTS = [
  ['Wikidata', wikidataPart],
  ['abgeordnetenwatch.de', awPart],
  ['tagesschau.de', tagesschauPart],
  ['TED (EU)', tedPart],
];

export async function buildTimeline(topic, parts = PARTS) {
  const settled = await Promise.allSettled(parts.map(([, load]) => load(topic)));
  const sources = parts.map(([name], i) => ({
    name,
    ok: settled[i].status === 'fulfilled',
    count: settled[i].value?.events?.length ?? 0,
  }));
  const ok = (i) => settled[i].value || {};
  const wd = ok(0);
  return {
    topic,
    entity: wd.entity || null,
    events: mergeEvents(settled.map((_, i) => ok(i).events || [])),
    undated: (wd.undated || []).slice(0, 40),
    sources,
    unavailable: sources.every((s) => !s.ok),
  };
}

export async function handleSpurensucheRoutes(request, env, ctx, url, path, method) {
  if (path !== '/api/spurensuche') return NO_MATCH;
  if (method !== 'GET') return errorResponse('Nur GET', 405);
  const topic = (url.searchParams.get('topic') || '').trim().slice(0, 120);
  if (topic.length < 3) return errorResponse('Bitte einen Namen mit mindestens drei Zeichen eingeben.', 400);

  const cache = typeof caches !== 'undefined' ? caches.default : null;
  const cacheKey = `https://cache.invalid/spur1?t=${enc(topic.toLowerCase())}`;
  const cached = cache ? await cache.match(cacheKey).catch(() => null) : null;
  if (cached) return jsonResponse(await cached.json());

  const body = await buildTimeline(topic);
  if (cache && body.sources.every((s) => s.ok)) {
    const put = cache.put(cacheKey, new Response(JSON.stringify(body), {
      headers: { 'Cache-Control': `max-age=${6 * HOUR}` },
    })).catch(() => {});
    if (ctx?.waitUntil) ctx.waitUntil(put);
    else await put;
  }
  return jsonResponse(body);
}
