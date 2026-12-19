// "Beobachten": members follow a person or topic (table research_watches,
// migration v154). A few watches are checked per cron tick, each at most every
// six hours. The first check only remembers what is there; later checks send
// a push for new votes, rulings, documents and articles.
//
// Kind 'bibliothek' (migration v200, "Intelligente Themenbeobachtung") watches
// the library's own content instead: new passages of lessons, books, files
// and articles in the library memory (wissen_quellen) that mention the topic.
// Calm by design: at most MAX_PER_DAY watch pushes per member and day.

import { enqueuePush } from '../lib/admin-helpers.js';
import { SUPABASE_URL } from '../lib/http.js';
import { newestFor } from '../routes/recherche_tief.js';

const PER_TICK = 3;
const EVERY_MS = 6 * 3600e3;
const KEEP_SEEN = 200;
export const MAX_PER_DAY = 3;

const WELT_NAME = { materie: 'Materie', energie: 'Energie', vorhang: 'Vorhang', ursprung: 'Ursprung' };

/// Words of a topic for a plain text search; with and without umlauts.
export function topicWords(topic) {
  const out = new Set();
  for (const raw of String(topic || '').toLowerCase().split(/[^\p{L}\p{N}]+/u)) {
    if (raw.length < 4) continue;
    out.add(raw);
    const plain = raw.replace(/ä/g, 'ae').replace(/ö/g, 'oe').replace(/ü/g, 'ue').replace(/ß/g, 'ss');
    if (plain !== raw) out.add(plain);
    if (out.size >= 6) break;
  }
  return [...out];
}

/// Newest passages of the library memory that mention the topic.
export async function libraryNewest(topic, { http = fetch, auth = {} } = {}) {
  const words = topicWords(topic);
  if (!words.length) return { items: [] };
  const or = words.map((w) => `titel.ilike.*${w}*,text.ilike.*${w}*`).join(',');
  const res = await http(
    `${SUPABASE_URL}/rest/v1/wissen_quellen?select=id,welt,titel&or=(${encodeURIComponent(or)})&order=id.desc&limit=20`,
    { headers: auth },
  );
  if (!res.ok) throw new Error(`wissen_quellen ${res.status}`);
  const rows = await res.json();
  return {
    items: (Array.isArray(rows) ? rows : []).filter((r) => r && r.id != null && r.titel).map((r) => ({
      key: `w${r.id}`,
      kind: 'bibliothek',
      title: WELT_NAME[r.welt] ? `${r.titel} (${WELT_NAME[r.welt]})` : String(r.titel),
      url: '',
    })),
  };
}

/// Watch pushes this member got in the last 24 hours (capped read).
export async function pushesToday(userId, now, { http = fetch, auth = {} } = {}) {
  const since = new Date(now - 24 * 3600e3).toISOString();
  const res = await http(
    // notification_queue, not notifications: the type check of notifications
    // may reject 'research_watch', the queue row always exists.
    `${SUPABASE_URL}/rest/v1/notification_queue?user_id=eq.${encodeURIComponent(userId)}`
    + `&data->>type=eq.research_watch&created_at=gte.${since}&select=id&limit=${MAX_PER_DAY}`,
    { headers: auth },
  );
  if (!res.ok) return MAX_PER_DAY; // unknown: stay quiet rather than spam
  const rows = await res.json().catch(() => []);
  return Array.isArray(rows) ? rows.length : MAX_PER_DAY;
}

const KIND_WORD = {
  artikel: ['Artikel', 'Artikel'],
  urteil: ['Urteil', 'Urteile'],
  dokument: ['Dokument', 'Dokumente'],
  abstimmung: ['Abstimmung', 'Abstimmungen'],
  bibliothek: ['neue Stelle in der Bibliothek', 'neue Stellen in der Bibliothek'],
};

/// What is new compared with the keys seen before.
export function newItems(items, seen) {
  const known = new Set(Array.isArray(seen) ? seen : []);
  const out = [];
  const keys = new Set();
  for (const it of items) {
    if (!it?.key || known.has(it.key) || keys.has(it.key)) continue;
    keys.add(it.key);
    out.push(it);
  }
  return out;
}

/// Push text: what is new, in plain words.
export function watchMessage(topic, fresh) {
  const counts = {};
  for (const f of fresh) counts[f.kind] = (counts[f.kind] || 0) + 1;
  const parts = Object.entries(counts).map(([k, n]) => {
    const w = KIND_WORD[k] || ['Eintrag', 'Einträge'];
    return `${n} ${w[n > 1 ? 1 : 0]}`;
  });
  const first = fresh[0];
  return {
    title: `Neu zu „${topic}“`,
    body: `${parts.join(', ')} neu. ${first.title}`.slice(0, 220),
  };
}

export async function runResearchWatches(env, pushAuth, {
  now = Date.now(), load = newestFor, push = enqueuePush, http = fetch,
  loadLibrary = (topic) => libraryNewest(topic, { http, auth: pushAuth }),
  countToday = (userId) => pushesToday(userId, now, { http, auth: pushAuth }),
} = {}) {
  const rest = `${SUPABASE_URL}/rest/v1`;
  const json = { ...pushAuth, 'Content-Type': 'application/json' };
  const due = new Date(now - EVERY_MS).toISOString();
  const res = await http(
    `${rest}/research_watches?or=(last_checked_at.is.null,last_checked_at.lt.${due})`
    + `&select=id,user_id,topic,kind,seen,last_checked_at&order=last_checked_at.asc.nullsfirst&limit=${PER_TICK}`,
    { headers: pushAuth },
  );
  if (!res.ok) throw new Error(`research_watches ${res.status}`);
  const rows = await res.json();
  const results = new Map();
  let sent = 0;
  for (const w of Array.isArray(rows) ? rows : []) {
    // Marked first, so a slow source never makes two ticks check the same row.
    await http(`${rest}/research_watches?id=eq.${w.id}`, {
      method: 'PATCH', headers: { ...json, Prefer: 'return=minimal' },
      body: JSON.stringify({ last_checked_at: new Date(now).toISOString() }),
    });
    const key = `${w.kind}|${String(w.topic).toLowerCase()}`;
    if (!results.has(key)) {
      const loader = w.kind === 'bibliothek' ? loadLibrary(w.topic) : load(w.topic, w.kind);
      results.set(key, await Promise.resolve(loader).catch(() => null));
    }
    const r = results.get(key);
    if (!r || !r.items?.length) continue;
    const fresh = newItems(r.items, w.seen);
    if (!fresh.length) continue;
    const seen = [...fresh.map((f) => f.key), ...(w.seen || [])].slice(0, KEEP_SEEN);
    await http(`${rest}/research_watches?id=eq.${w.id}`, {
      method: 'PATCH', headers: { ...json, Prefer: 'return=minimal' },
      body: JSON.stringify({ seen, ...(w.last_checked_at ? { last_hit_at: new Date(now).toISOString() } : {}) }),
    });
    // The first check only learns what already exists.
    if (!w.last_checked_at) continue;
    // Calm: no more than MAX_PER_DAY watch pushes a day per member.
    if ((await countToday(w.user_id)) >= MAX_PER_DAY) continue;
    const msg = watchMessage(w.topic, fresh);
    await push(pushAuth, w.user_id, 'research_watch', msg.title, msg.body, {
      type: 'research_watch', topic: w.topic, kind: w.kind, url: fresh[0].url,
    });
    sent++;
  }
  return { checked: Array.isArray(rows) ? rows.length : 0, sent };
}
