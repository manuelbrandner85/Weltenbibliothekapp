// "Gedaechtnis der Bibliothek": shared knowledge memory of the four worlds.
//
// Pure helpers (chunking, keys, prompt building, answer checking) plus the
// indexer that fills the v153 tables. Routes live in src/routes/wissen.js.
//
// Free only: embeddings with Workers AI '@cf/baai/bge-m3' (1024 dims,
// multilingual), text work through the free chain aiJson/aiText.
// The indexer works in small portions so one cron run stays far below the
// free limits (subrequests, neurons).

import { aiJson } from './ai.js';
import { SUPABASE_URL } from './http.js';

export const WISSEN_EMBED_MODEL = '@cf/baai/bge-m3';
export const WISSEN_WELTEN = ['materie', 'energie', 'vorhang', 'ursprung'];

/** Below this cosine similarity a passage does not count as a hit. */
export const WISSEN_SCHWELLE = 0.45;

/** Evidence levels, same words as the app widget BelegStaerke. */
export const BELEG_STUFEN = ['belegt', 'berichtet', 'umstritten', 'offen'];

/** Kinds of terms in the graph. */
export const BEGRIFF_ARTEN = ['person', 'firma', 'ort', 'ereignis', 'begriff'];

const MAX_ABSCHNITT = 1200;
const MAX_ABSCHNITTE = 12;

// ── Text helpers ────────────────────────────────────────────────────────────

/** Normalised key: lower case, umlauts spelled out, only letters/digits. */
export function schluessel(name) {
  return String(name || '')
    .toLowerCase()
    .replace(/ä/g, 'ae').replace(/ö/g, 'oe').replace(/ü/g, 'ue').replace(/ß/g, 'ss')
    .normalize('NFKD').replace(/[\u0300-\u036f]/g, '')
    .replace(/[.'\u2019]/g, '')
    .replace(/[^a-z0-9]+/g, ' ')
    .trim()
    .slice(0, 120);
}

/** Markdown to plain text, enough for embeddings and prompts. */
export function klartext(text) {
  return String(text || '')
    .replace(/```[\s\S]*?```/g, ' ')
    .replace(/!\[[^\]]*\]\([^)]*\)/g, ' ')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/[*_`>#|]+/g, ' ')
    .replace(/[ \t]+/g, ' ')
    .replace(/\n{3,}/g, '\n\n')
    .trim();
}

/**
 * Splits a text into passages of at most [max] characters along paragraphs.
 * Very long paragraphs are cut at sentence ends.
 */
export function abschnitte(text, max = MAX_ABSCHNITT, limit = MAX_ABSCHNITTE) {
  const plain = klartext(text);
  if (!plain) return [];
  const teile = [];
  for (const absatz of plain.split(/\n\s*\n|\n(?=\S)/)) {
    const a = absatz.trim();
    if (!a) continue;
    if (a.length <= max) { teile.push(a); continue; }
    let rest = a;
    while (rest.length > max) {
      let cut = rest.lastIndexOf('. ', max);
      if (cut < max / 2) cut = max;
      teile.push(rest.slice(0, cut + 1).trim());
      rest = rest.slice(cut + 1).trim();
    }
    if (rest) teile.push(rest);
  }
  const out = [];
  let cur = '';
  for (const t of teile) {
    if (cur && cur.length + t.length + 1 > max) { out.push(cur); cur = t; }
    else cur = cur ? `${cur}\n${t}` : t;
  }
  if (cur) out.push(cur);
  return out.slice(0, limit);
}

/** Short stable hash (FNV-1a, 32 bit, hex) to notice changed passages. */
/// FNV-1a, 32 bit. Only for change detection in the indexer, never as a key
/// that separates users' data (use cacheSchluessel for that).
export function textHash(text) {
  let h = 0x811c9dc5;
  const s = String(text || '');
  for (let i = 0; i < s.length; i++) {
    h ^= s.charCodeAt(i);
    h = Math.imul(h, 0x01000193) >>> 0;
  }
  return h.toString(16).padStart(8, '0');
}

/// Full SHA-256 (hex) over every prompt input, for shared cache keys.
export async function cacheSchluessel(teile) {
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(JSON.stringify(teile)));
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

/// Full text of one indexed source, loaded by the server (never from the client).
export async function quelleText(env, tabelle, id) {
  const rows = await sb(env,
    `wissen_quellen?select=titel,text,abschnitt&quelle_tabelle=eq.${encodeURIComponent(tabelle)}&quelle_id=eq.${encodeURIComponent(id)}&order=abschnitt.asc&limit=12`);
  if (!rows?.length) return null;
  return { titel: String(rows[0].titel || ''), text: rows.map((r) => r.text || '').join('\n\n') };
}

/** Paragraphs of a chapter, numbered from 1 for "Fundstellen" in summaries. */
export function absaetze(text, limit = 60) {
  return klartext(text)
    .split(/\n+/)
    .map((a) => a.trim())
    .filter((a) => a.length > 25)
    .slice(0, limit);
}

// ── Content sources ─────────────────────────────────────────────────────────

const BUCH_WELT = {
  cia: 'materie', geschichte: 'materie', wissenschaft: 'materie',
  hermetik: 'vorhang', alchemie: 'vorhang', macht: 'vorhang', geheimbuende: 'vorhang',
  mystik: 'energie', spiritualitaet: 'energie', meditation: 'energie',
  quantenphysik: 'ursprung', philosophie: 'ursprung', kosmologie: 'ursprung', mythologie: 'ursprung',
};
const liste = (v) => (Array.isArray(v) ? v.map(String).join('\n') : (v ? String(v) : ''));
const welt = (w) => (WISSEN_WELTEN.includes(String(w || '').toLowerCase()) ? String(w).toLowerCase() : null);

/**
 * Content tables of the app. Each entry turns one row into documents:
 * { id, welt, titel, text, ort, url } -- ort tells the app where to jump.
 */
export const WISSEN_QUELLEN = [
  {
    tabelle: 'vorhang_modules',
    abfrage: 'select=*&order=module_code',
    docs: (r) => [{
      id: String(r.module_code || r.id),
      // The lessons about the shadow are shown in Energie.
      welt: r.branch === 'Schattenarbeit' ? 'energie' : 'vorhang',
      titel: `${r.module_code ? `${r.module_code}: ` : ''}${r.title || ''}`,
      text: [r.subtitle, r.theory_content, r.case_study, r.exercise_description].filter(Boolean).join('\n\n'),
      ort: { art: 'vorhang_modul', code: String(r.module_code || '') }, url: null,
    }],
  },
  {
    tabelle: 'ursprung_modules',
    abfrage: 'select=*&order=module_code',
    docs: (r) => [{
      id: String(r.module_code || r.id), welt: 'ursprung',
      titel: `${r.module_code ? `${r.module_code}: ` : ''}${r.title || ''}`,
      text: [r.subtitle, r.theory_content, r.case_study, r.exercise_description,
        r.cia_source ? `Quelle: ${r.cia_source}` : ''].filter(Boolean).join('\n\n'),
      ort: { art: 'ursprung_modul', code: String(r.module_code || '') },
      url: r.cia_source_url || null,
    }],
  },
  {
    tabelle: 'bibliothek_books',
    abfrage: 'select=*',
    docs: (r) => [{
      id: String(r.id), welt: BUCH_WELT[String(r.category || '').toLowerCase()] || 'ursprung',
      titel: `${r.title || ''}${r.author ? ` (${r.author})` : ''}`,
      text: [r.summary, liste(r.key_insights)].filter(Boolean).join('\n\n'),
      ort: { art: 'buch', id: String(r.id) }, url: r.external_url || null,
    }],
  },
  {
    tabelle: 'articles',
    abfrage: 'select=id,title,slug,content,world,is_published&is_published=eq.true',
    docs: (r) => (welt(r.world) ? [{
      id: String(r.id), welt: welt(r.world), titel: r.title || '',
      text: r.content || '', ort: { art: 'artikel', id: String(r.id) }, url: null,
    }] : []),
  },
  {
    tabelle: 'cross_world_topics',
    abfrage: 'select=*',
    // One document per world lens, all pointing to the same topic page.
    docs: (r) => WISSEN_WELTEN
      .filter((w) => r[`${w}_ref`])
      .map((w) => ({
        id: `${r.slug}:${w}`, welt: w, titel: `${r.title || r.slug} (${w[0].toUpperCase()}${w.slice(1)})`,
        text: `${r.subtitle || ''}\n${r[`${w}_ref`]}`, ort: { art: 'thema', id: String(r.slug) }, url: null,
      })),
  },
  {
    tabelle: 'ursprung_timeline',
    abfrage: 'select=*',
    docs: (r) => [{
      id: String(r.slug || r.id), welt: 'ursprung', titel: r.title || '',
      text: [r.year_label, r.summary, r.details].filter(Boolean).join('\n'),
      ort: { art: 'zeitleiste', id: String(r.slug || r.id) }, url: null,
    }],
  },
  {
    tabelle: 'vorhang_symbols',
    abfrage: 'select=*',
    docs: (r) => [{
      id: String(r.slug || r.id), welt: 'vorhang', titel: r.name || '',
      text: [r.short_meaning, liste(r.meanings), r.origin].filter(Boolean).join('\n'),
      ort: { art: 'symbol', id: String(r.slug || r.id) }, url: null,
    }],
  },
];

/** All passage rows of one content row, ready for wissen_quellen. */
export function zeilenAus(quelle, row) {
  const out = [];
  for (const d of quelle.docs(row)) {
    if (!d.welt || !d.titel) continue;
    abschnitte(d.text).forEach((text, i) => {
      out.push({
        quelle_tabelle: quelle.tabelle,
        quelle_id: d.id,
        abschnitt: i,
        welt: d.welt,
        titel: String(d.titel).slice(0, 200),
        ort: d.ort,
        text,
        quelle_url: d.url,
        text_hash: textHash(`${d.titel}\n${text}`),
      });
    });
  }
  return out;
}

// ── Supabase / Workers AI access ────────────────────────────────────────────

export function sbHeaders(env, extra = {}) {
  const key = env.SUPABASE_SERVICE_ROLE_KEY || env.SUPABASE_ANON_KEY || '';
  return { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json', ...extra };
}

export async function sb(env, path, init = {}) {
  const res = await fetch(`${SUPABASE_URL}/rest/v1/${path}`, {
    ...init,
    headers: sbHeaders(env, init.headers || {}),
  });
  if (!res.ok) {
    const t = await res.text().catch(() => '');
    throw new Error(`Supabase ${res.status}: ${t.slice(0, 160)}`);
  }
  if (res.status === 204) return null;
  const t = await res.text();
  return t ? JSON.parse(t) : null;
}

export async function rpc(env, name, args) {
  return sb(env, `rpc/${name}`, { method: 'POST', body: JSON.stringify(args) });
}

/** Embeddings for a few texts, or null when Workers AI is missing/busy. */
export async function einbetten(env, texte) {
  if (!env.AI || !texte.length) return null;
  try {
    const res = await env.AI.run(WISSEN_EMBED_MODEL, { text: texte.map((t) => String(t).slice(0, 2000)) });
    const data = res?.data;
    if (!Array.isArray(data) || data.length !== texte.length) return null;
    return data;
  } catch (_) {
    return null;
  }
}

const vec = (v) => `[${v.map((x) => Number(x).toFixed(6)).join(',')}]`;

/** Public shape of a passage for the app. */
export function treffer(r) {
  return {
    id: r.id,
    welt: r.welt,
    titel: r.titel,
    ort: r.ort || {},
    auszug: String(r.text || '').slice(0, 280),
    quelle_url: r.quelle_url || null,
    beleg: r.beleg_stufe ? { stufe: r.beleg_stufe, grund: r.beleg_grund || '' } : null,
    aehnlichkeit: typeof r.aehnlichkeit === 'number' ? Math.round(r.aehnlichkeit * 1000) / 1000 : null,
  };
}

/**
 * Meaning search. Falls back to a plain word search when embeddings are
 * not available, then the result says art: 'stichwort'.
 */
/// [ohneKi]: keyword search only, without Workers AI (used when the search
/// limiter is missing or says no, so the search stays usable).
export async function suchen(env, frage, { anzahl = 8, nurWelt = null, schwelle = WISSEN_SCHWELLE, ohneKi = false } = {}) {
  const q = String(frage || '').trim().slice(0, 500);
  if (!q) return { art: 'leer', treffer: [] };
  const emb = ohneKi ? null : await einbetten(env, [q]);
  if (emb) {
    const rows = await rpc(env, 'wissen_suche', {
      frage_embedding: vec(emb[0]), anzahl, nur_welt: nurWelt,
    });
    return { art: 'bedeutung', treffer: (rows || []).filter((r) => r.aehnlichkeit >= schwelle).map(treffer) };
  }
  const woerter = schluessel(q).split(' ').filter((w) => w.length > 3).slice(0, 4);
  if (!woerter.length) return { art: 'stichwort', treffer: [] };
  const or = woerter.map((w) => `text.ilike.*${w}*,titel.ilike.*${w}*`).join(',');
  const rows = await sb(env,
    `wissen_quellen?select=id,welt,titel,ort,text,quelle_url,beleg_stufe,beleg_grund&or=(${encodeURIComponent(or)})${nurWelt ? `&welt=eq.${nurWelt}` : ''}&limit=${anzahl}`);
  return { art: 'stichwort', treffer: (rows || []).map(treffer) };
}

// ── Prompts and answer checks ───────────────────────────────────────────────

/** Numbered passage list for prompts: [1] Titel (Welt): Text */
export function fundstellenBlock(liste_, maxZeichen = 700) {
  return liste_.map((t, i) =>
    `[${i + 1}] ${t.titel} (${t.welt || 'offene Quelle'}): ${String(t.text || t.auszug || '').slice(0, maxZeichen)}`,
  ).join('\n\n');
}

export const FRAGE_SYSTEM = `Du bist die Bibliothekarin der Weltenbibliothek.
Beantworte die Frage NUR mit dem, was in den nummerierten Fundstellen steht.
Regeln:
- Kurze, klare Saetze auf Deutsch, Alltagssprache, hoechstens 6 Saetze.
- Jeder Satz nennt in "quellen" die Nummern der Fundstellen, auf die er sich stuetzt.
- Nichts hinzuerfinden. Wenn die Fundstellen die Frage nicht beantworten, gib "saetze": [] zurueck.
- In "text" steht, wer etwas sagt ("X berichtet, dass ..."), aber kein Urteil ueber wahr oder falsch.
- Schaetze ein, wie gut die Antwort belegt ist: "belegt" (Akten, Messungen, gesicherte Fakten),
  "berichtet" (Zeugen, Erzaehlungen, einzelne Quellen), "umstritten" (Fachleute widersprechen sich),
  "offen" (ungeklaert). Begruende kurz in einem Satz.
Format: {"saetze":[{"text":"...","quellen":[1]}],"beleg":{"stufe":"berichtet","grund":"..."}}`;

/** Keeps only sentences that cite existing passages. */
export function pruefeAntwort(json, anzahlFundstellen) {
  const saetze = [];
  for (const s of Array.isArray(json?.saetze) ? json.saetze : []) {
    const text = String(s?.text || '').trim();
    const quellen = [...new Set((Array.isArray(s?.quellen) ? s.quellen : [])
      .map((n) => parseInt(n, 10))
      .filter((n) => n >= 1 && n <= anzahlFundstellen))];
    if (text && quellen.length) saetze.push({ text, quellen });
  }
  return { saetze: saetze.slice(0, 8), beleg: pruefeBeleg(json?.beleg) };
}

export function pruefeBeleg(b) {
  const stufe = String(b?.stufe || '').toLowerCase();
  if (!BELEG_STUFEN.includes(stufe)) return null;
  return { stufe, grund: String(b?.grund || '').trim().slice(0, 240) };
}

export const BEGRIFFE_SYSTEM = `Lies den Text und nenne die wichtigsten Namen und Begriffe daraus.
Arten: "person", "firma" (auch Behoerde, Verein, Geheimdienst, Bund), "ort", "ereignis", "begriff" (Idee, Lehre, Methode).
Hoechstens 8 Eintraege, nur was im Text wirklich vorkommt, Namen in der ueblichen deutschen Schreibweise.
"beschreibung": ein kurzer Satz, was das ist, nur aus dem Text.
Schaetze dazu ein, wie gut der Inhalt des Textes belegt ist: "belegt", "berichtet", "umstritten" oder "offen", mit kurzer Begruendung.
Format: {"begriffe":[{"name":"...","art":"person","beschreibung":"..."}],"beleg":{"stufe":"berichtet","grund":"..."}}`;

export function pruefeBegriffe(json) {
  const seen = new Set();
  const out = [];
  for (const b of Array.isArray(json?.begriffe) ? json.begriffe : []) {
    const name = String(b?.name || '').trim().replace(/\s+/g, ' ');
    const key = schluessel(name);
    if (name.length < 2 || name.length > 80 || key.length < 2 || seen.has(key)) continue;
    seen.add(key);
    const art = BEGRIFF_ARTEN.includes(b?.art) ? b.art : 'begriff';
    out.push({ schluessel: key, name, art, beschreibung: String(b?.beschreibung || '').trim().slice(0, 240) });
  }
  return out.slice(0, 8);
}

// ── Indexer ─────────────────────────────────────────────────────────────────

const SYNC_ALLE_MS = 6 * 3600e3;

/** Brings one content table into wissen_quellen (the one due longest). */
export async function synchronisiere(env, quelle) {
  const rows = await sb(env, `${quelle.tabelle}?${quelle.abfrage}&limit=500`);
  const neu = (rows || []).flatMap((r) => zeilenAus(quelle, r));
  const alt = await sb(env,
    `wissen_quellen?select=id,quelle_id,abschnitt,text_hash&quelle_tabelle=eq.${quelle.tabelle}&limit=5000`) || [];
  const altKey = new Map(alt.map((a) => [`${a.quelle_id}#${a.abschnitt}`, a]));
  const geaendert = neu.filter((z) => altKey.get(`${z.quelle_id}#${z.abschnitt}`)?.text_hash !== z.text_hash)
    .map((z) => ({ ...z, embedding: null, begriffe_am: null, updated_at: new Date().toISOString() }));
  for (let i = 0; i < geaendert.length; i += 100) {
    await sb(env, 'wissen_quellen?on_conflict=quelle_tabelle,quelle_id,abschnitt', {
      method: 'POST',
      headers: { Prefer: 'resolution=merge-duplicates,return=minimal' },
      body: JSON.stringify(geaendert.slice(i, i + 100)),
    });
  }
  // Passages whose source row is gone or got shorter leave the index.
  const neuKeys = new Set(neu.map((z) => `${z.quelle_id}#${z.abschnitt}`));
  const weg = alt.filter((a) => !neuKeys.has(`${a.quelle_id}#${a.abschnitt}`)).map((a) => a.id);
  if (weg.length && rows) {
    await sb(env, `wissen_quellen?id=in.(${weg.slice(0, 200).join(',')})`, { method: 'DELETE' });
  }
  await sb(env, 'wissen_index_stand?on_conflict=quelle_tabelle', {
    method: 'POST',
    headers: { Prefer: 'resolution=merge-duplicates,return=minimal' },
    body: JSON.stringify({ quelle_tabelle: quelle.tabelle, zuletzt: new Date().toISOString(), anzahl: neu.length }),
  });
  return { tabelle: quelle.tabelle, abschnitte: neu.length, neu: geaendert.length, entfernt: weg.length };
}

/** Embeds passages that have no vector yet. */
export async function bette(env, max = 16) {
  const rows = await sb(env,
    `wissen_quellen?select=id,quelle_tabelle,quelle_id,abschnitt,welt,titel,ort,text,quelle_url,text_hash&embedding=is.null&order=id&limit=${max}`) || [];
  if (!rows.length) return 0;
  const emb = await einbetten(env, rows.map((r) => `${r.titel}\n${r.text}`));
  if (!emb) return 0;
  await sb(env, 'wissen_quellen?on_conflict=id', {
    method: 'POST',
    headers: { Prefer: 'resolution=merge-duplicates,return=minimal' },
    body: JSON.stringify(rows.map((r, i) => ({ ...r, embedding: vec(emb[i]) }))),
  });
  return rows.length;
}

/** Extracts terms (and the evidence level) of a few passages. */
export async function begriffeLernen(env, max = 2) {
  const rows = await sb(env,
    `wissen_quellen?select=id,welt,titel,text&begriffe_am=is.null&order=id&limit=${max}`) || [];
  let n = 0;
  for (const r of rows) {
    let json;
    try {
      json = await aiJson(env, BEGRIFFE_SYSTEM, `Titel: ${r.titel}\n\n${r.text}`, 700);
    } catch (_) {
      break; // AI busy: try again next run.
    }
    await rpc(env, 'wissen_begriffe_merken', {
      p_quelle: r.id,
      p_welt: r.welt,
      p_begriffe: pruefeBegriffe(json),
      p_beleg: pruefeBeleg(json?.beleg),
    });
    n++;
  }
  return n;
}

/**
 * One indexer step: sync the most overdue table, embed a batch, learn terms.
 * Called by the cron every 15 minutes and by POST /api/wissen/index.
 */
export async function runWissenIndex(env, { maxEmbed = 16, maxBegriffe = 2, now = Date.now() } = {}) {
  const out = { sync: null, eingebettet: 0, begriffe: 0 };
  const stand = await sb(env, 'wissen_index_stand?select=quelle_tabelle,zuletzt') || [];
  const zuletzt = new Map(stand.map((s) => [s.quelle_tabelle, Date.parse(s.zuletzt) || 0]));
  const faellig = WISSEN_QUELLEN
    .map((q) => ({ q, t: zuletzt.get(q.tabelle) ?? 0 }))
    .filter((x) => now - x.t >= SYNC_ALLE_MS)
    .sort((a, b) => a.t - b.t)[0];
  if (faellig) {
    try {
      out.sync = await synchronisiere(env, faellig.q);
    } catch (e) {
      out.sync = { tabelle: faellig.q.tabelle, fehler: e.message };
      // Noted as tried, so one broken source never blocks the others.
      await sb(env, 'wissen_index_stand?on_conflict=quelle_tabelle', {
        method: 'POST',
        headers: { Prefer: 'resolution=merge-duplicates,return=minimal' },
        body: JSON.stringify({ quelle_tabelle: faellig.q.tabelle, zuletzt: new Date(now).toISOString(), anzahl: 0 }),
      });
    }
  }
  out.eingebettet = await bette(env, maxEmbed);
  out.begriffe = await begriffeLernen(env, maxBegriffe);
  return out;
}

/** Context for the mentors: a few passages that fit the question. */
export async function wissenKontext(env, frage, welt, kontext) {
  const anfrage = [kontext?.titel, frage].filter(Boolean).join('\n').slice(0, 600);
  try {
    const r = await suchen(env, anfrage, { anzahl: 4 });
    return r.art === 'bedeutung' ? r.treffer : [];
  } catch (_) {
    return [];
  }
}
