// Pure helpers for the deep research routes (recherche_tief.js): sentences,
// figures, quotes, page diffs, subtitles and the evidence strength.
// No network here, so everything below is covered by plain unit tests.

import { stripHtml } from './research.js';

// ── Evidence strength ──────────────────────────────────────────────────────
// belegt: a primary source (law, ruling, study, archive record, statistic).
// berichtet: a report about it (news, encyclopedia).
// umstritten: two sources say different things.
// offen: nothing that carries it yet, or only a machine suggestion.
export const STRENGTHS = ['belegt', 'berichtet', 'umstritten', 'offen'];
const PRIMARY = new Set(['gesetz', 'urteil', 'studie', 'archiv', 'statistik', 'register']);
const REPORT = new Set(['bericht', 'lexikon', 'faktencheck']);

export function strengthOf(kind) {
  if (PRIMARY.has(kind)) return 'belegt';
  if (REPORT.has(kind)) return 'berichtet';
  return 'offen';
}

export function isPrimary(kind) {
  return PRIMARY.has(kind);
}

// Primary sources first, then reports; inside a group the order stays.
export function primaryFirst(items) {
  const rank = (k) => (PRIMARY.has(k) ? 0 : REPORT.has(k) ? 1 : 2);
  return items.map((x, i) => [x, i]).sort((a, b) => rank(a[0].kind) - rank(b[0].kind) || a[1] - b[1]).map((p) => p[0]);
}

// ── Text ───────────────────────────────────────────────────────────────────
const ENTITIES = { '&nbsp;': ' ', '&amp;': '&', '&lt;': '<', '&gt;': '>', '&quot;': '"', '&#39;': "'", '&apos;': "'" };

const SKIP_TAGS = new Set(['script', 'style', 'noscript', 'svg', 'iframe', 'template', 'sup']);
const FRAME_TAGS = new Set(['nav', 'header', 'footer', 'form']);
const LINE_TAGS = new Set(['p', 'div', 'li', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'tr', 'section', 'article', 'blockquote', 'br']);
const TAG_START = /[a-z/!]/;
const NAME = /^[a-z][a-z0-9]*/;
export const PAGE_TEXT_LIMIT = 2_000_000;

/// Readable text of an HTML page: scripts, styles, footnote marks and page
/// frames go. One pass over the page: every search only moves forward, so
/// the work grows linearly with the page, also for broken or hostile HTML.
export function pageText(html) {
  const h = String(html || '').slice(0, PAGE_TEXT_LIMIT);
  const low = h.toLowerCase();
  // Each needle is searched at most once per position it is found at.
  const seen = new Map();
  const find = (needle, from) => {
    const last = seen.get(needle);
    if (last !== undefined && (last === -1 || last >= from)) return last;
    const at = low.indexOf(needle, from);
    seen.set(needle, at);
    return at;
  };
  // The main part of the page, when it is marked, is what changes matter in.
  let start = 0;
  let end = h.length;
  for (let at = find('<main', 0); at >= 0; at = find('<main', at + 5)) {
    if (/[\s>]/.test(low[at + 5] || '')) {
      const close = low.lastIndexOf('</main>');
      if (close > at) { start = at; end = close; }
      break;
    }
  }
  const afterTag = (at) => {
    const gt = find('>', at);
    return gt < 0 || gt >= end ? end : gt + 1;
  };
  const out = [];
  let i = start;
  while (i < end) {
    const lt = find('<', i);
    if (lt < 0 || lt >= end) { out.push(h.slice(i, end)); break; }
    out.push(h.slice(i, lt));
    if (!TAG_START.test(low[lt + 1] || '')) { out.push('<'); i = lt + 1; continue; }
    if (low.startsWith('<!--', lt)) {
      const c = find('-->', lt + 4);
      out.push(' ');
      i = c < 0 || c >= end ? end : c + 3;
      continue;
    }
    // End of the tag; a ">" inside a quoted attribute value does not count.
    let j = lt + 1;
    let quote = '';
    let prev = '';
    for (; j < end; j++) {
      const ch = h[j];
      if (quote) { if (ch === quote) quote = ''; continue; }
      if (ch === '>') break;
      if ((ch === '"' || ch === "'") && prev === '=') quote = ch;
      if (ch !== ' ') prev = ch;
    }
    const closing = low[lt + 1] === '/';
    const name = (low.slice(closing ? lt + 2 : lt + 1, Math.min(j, lt + 24)).match(NAME) || [''])[0];
    let next = j >= end ? end : j + 1;
    if (!closing && (SKIP_TAGS.has(name) || FRAME_TAGS.has(name))) {
      const c = find(`</${name}`, next);
      // A page frame without a near end would take the whole page with it.
      if (c >= 0 && c < end && (SKIP_TAGS.has(name) || c - lt < 20000)) next = afterTag(c);
      else if (SKIP_TAGS.has(name)) next = end;
      out.push(' ');
    } else {
      out.push(name === 'br' || (closing && LINE_TAGS.has(name)) ? '\n' : ' ');
    }
    i = next;
  }
  return out.join('')
    .replace(/\[\s*\d+(?:\.\d+)?\s*\]/g, ' ')
    .replace(/&(nbsp|amp|lt|gt|quot|#39|apos);/g, (m) => ENTITIES[m] || ' ')
    .replace(/&#(\d{1,7});/g, (_, n) => safeChar(Number(n)))
    .replace(/&#x([0-9a-f]{1,6});/gi, (_, n) => safeChar(parseInt(n, 16)))
    .replace(/[\uFEFF\u200B\u2191]/g, ' ')
    .replace(/[ \t\r\f\v\u00a0\u2009\u202f]+/g, ' ')
    .replace(/\n\s*/g, '\n')
    .trim();
}

const safeChar = (n) => (n > 31 && n <= 0x10ffff ? String.fromCodePoint(n) : ' ');

// Abbreviations that end with a dot but not a sentence.
const ABBR = /(?:\b(?:z\.B|u\.a|d\.h|e\.V|bzw|ca|Nr|Dr|Prof|St|Abs|Art|vgl|ggf|inkl|Mio|Mrd|Jh|Jan|Feb|Mär|Apr|Jun|Jul|Aug|Sep|Sept|Okt|Nov|Dez|etc|usw|Bd|Hrsg|evtl|sog|[A-ZÄÖÜ])|\d)$/;

/// Sentences of a text, at least `min` characters each.
export function splitSentences(text, { min = 25, max = 500 } = {}) {
  const out = [];
  const emit = (parts) => {
    const s = parts.join(' ').trim();
    if (s.length >= min) out.push(s.length > max ? `${s.slice(0, max - 1)}…` : s);
  };
  for (const block of String(text || '').split(/\n+/)) {
    // Parts of the current sentence, their length and the last few characters:
    // only the end decides about an abbreviation, so long blocks stay linear.
    let parts = [];
    let size = 0;
    let tail = '';
    for (const p of block.split(/(?<=[.!?])\s+(?=["„»(]?[A-ZÄÖÜ0-9])/u)) {
      parts.push(p);
      size += p.length + 1;
      tail = `${tail} ${p}`.slice(-17);
      if (size < max * 4 && ABBR.test(tail.replace(/[.!?]$/, ''))) continue;
      emit(parts);
      parts = [];
      size = 0;
      tail = '';
    }
    if (parts.length) emit(parts);
  }
  return out;
}

export const normText = (s) => String(s || '')
  .toLowerCase()
  .normalize('NFKD').replace(/[\u0300-\u036f]/g, '')
  .replace(/ß/g, 'ss')
  .replace(/[^a-z0-9]+/g, ' ')
  .trim();

const words = (s) => normText(s).split(' ').filter((w) => w.length > 2);

/// Share of the words of the smaller text that the other one has too.
export function overlap(a, b) {
  const wa = new Set(words(a));
  const wb = new Set(words(b));
  if (!wa.size || !wb.size) return 0;
  let n = 0;
  for (const w of wa) if (wb.has(w)) n++;
  return n / Math.min(wa.size, wb.size);
}

/// True when the quote really stands in the text (case, accents and
/// punctuation do not count). Machine answers are checked with this, so a
/// quote that was made up never reaches the reader.
export function quoteFound(quote, text) {
  const q = normText(quote);
  if (q.length < 12) return false;
  return normText(text).includes(q);
}

export function extractUrls(text) {
  const out = [];
  for (const m of String(text || '').matchAll(/https?:\/\/[^\s<>"'()]+[^\s<>"'().,;:!?]/g)) {
    if (!out.includes(m[0])) out.push(m[0]);
  }
  return out;
}

export function hostOf(url) {
  try {
    return new URL(url).hostname.replace(/^www\./, '');
  } catch (_) {
    return '';
  }
}

// ── Figures and contradictions ─────────────────────────────────────────────
const SCALE = { tausend: 1e3, million: 1e6, millionen: 1e6, mio: 1e6, milliarde: 1e9, milliarden: 1e9, mrd: 1e9 };
const FILLER = new Set(['etwa', 'rund', 'ca', 'circa', 'mehr', 'als', 'uber', 'knapp', 'fast', 'mindestens', 'bis', 'zu', 'der', 'die', 'das', 'den', 'dem', 'des', 'und', 'von', 'im', 'jahr', 'jahre', 'jahren']);
const UNIT_ALIAS = { prozent: '%', '%': '%', eur: 'euro', '€': 'euro', usd: 'dollar', '$': 'dollar' };

/// German number text to a value: "1.234,5" -> 1234.5, "3,2 Millionen" -> 3.2e6.
export function parseGermanNumber(raw, scaleWord = '') {
  let s = String(raw).trim();
  if (/^\d{1,3}(\.\d{3})+(,\d+)?$/.test(s)) s = s.replace(/\./g, '').replace(',', '.');
  else if (/^\d+,\d+$/.test(s)) s = s.replace(',', '.');
  else if (/^\d{1,3}(,\d{3})+(\.\d+)?$/.test(s)) s = s.replace(/,/g, '');
  const n = Number(s);
  if (!Number.isFinite(n)) return null;
  return n * (SCALE[normText(scaleWord)] || 1);
}

/// Figures in a sentence with the word they count: "3.000 Tote" -> { value: 3000, unit: 'tote' }.
/// Years carry the word before them: "gegründet 1998" -> { unit: 'jahr:gegrundet' }.
const EVENT_WORD = /^(gegrund|grundung|geboren|geburt|gestorben|tod|eroffn|gebaut|erbaut|errichtet|unterzeichn|verabschied|beschloss|entdeck|erfund|veroffentlich|ausgerufen|eingefuhrt|abgeschafft|begonn|beendet|gesturzt|gewahlt|founded|born|died|built|signed|established|published)/;

export function extractFigures(sentence) {
  const out = [];
  // A figure stands on its own ("5EuroBek" is a name) and its unit is a separate word.
  const re = /(?<![\p{L}\d])(\d{1,3}(?:[.,]\d{3})+(?:,\d+)?|\d+(?:,\d+)?)(?:\s*(Tausend|Millionen|Million|Mio\.?|Milliarden|Milliarde|Mrd\.?))?\s*(%|€|\$)?(?:\s+([A-Za-zÄÖÜäöüß-]{2,30}))?(?![\p{L}\d])/gu;
  const text = String(sentence || '');
  for (const m of text.matchAll(re)) {
    const [whole, num, scale = '', sign = '', next = ''] = m;
    const before = text.slice(0, m.index);
    // Parts of dates, times and paragraphs are not figures.
    if (/\d[.:]$/.test(before.trimEnd()) || /^\d+\.\s*(Januar|Februar|März|April|Mai|Juni|Juli|August|September|Oktober|November|Dezember)/i.test(whole)) continue;
    if (/(§|Art\.?|Nr\.?|Abs\.?)\s*$/.test(before)) continue;
    const value = parseGermanNumber(num, scale.replace('.', ''));
    if (value == null) continue;
    const isYear = !scale && !sign && /^(1[5-9]|20)\d\d$/.test(num);
    if (isYear) {
      const prev = words(before).filter((w) => !FILLER.has(w)).pop();
      // A year only counts as a date of something when an event names it.
      if (prev && EVENT_WORD.test(prev)) out.push({ value, unit: `jahr:${prev}`, raw: whole.trim(), year: true });
      continue;
    }
    let unit = UNIT_ALIAS[sign] || '';
    if (!unit) {
      const nw = normText(next);
      unit = UNIT_ALIAS[nw] || (nw && !FILLER.has(nw) ? nw : '');
    }
    if (!unit) continue;
    out.push({ value, unit, raw: whole.trim(), year: false });
  }
  return out;
}

/// Pairs of sentences from different sources that give different figures
/// for the same thing. Snippet: { id, source, url, kind, text }.
/// Each answer carries both quotes literally, so the reader sees them side by side.
export function findNumberConflicts(snippets, { max = 6 } = {}) {
  const facts = [];
  for (const s of snippets) {
    for (const sentence of splitSentences(s.text, { min: 20 })) {
      for (const f of extractFigures(sentence)) facts.push({ ...f, sentence, snippet: s });
    }
  }
  const out = [];
  const seenUnits = new Set();
  for (let i = 0; i < facts.length && out.length < max; i++) {
    for (let j = i + 1; j < facts.length; j++) {
      const a = facts[i];
      const b = facts[j];
      if (a.snippet.id === b.snippet.id || a.unit !== b.unit || seenUnits.has(a.unit)) continue;
      if (a.snippet.url && a.snippet.url === b.snippet.url) continue;
      // Two documents of one register (two laws, two coins) differ by design.
      if (a.snippet.source && a.snippet.source === b.snippet.source) continue;
      const diff = Math.abs(a.value - b.value) / Math.max(Math.abs(a.value), Math.abs(b.value), 1);
      if (a.year ? a.value === b.value : diff < 0.05) continue;
      // Both sentences must talk about the same thing, not only share a unit.
      if (overlap(a.sentence, b.sentence) < 0.25) continue;
      // Different years in the two sentences mean a change over time, not a contradiction.
      if (!a.year && !sameYears(a.sentence, b.sentence)) continue;
      // Different amounts next to different years are a change over time as well.
      if (a.year && amountsOf(a.sentence) !== amountsOf(b.sentence)) continue;
      seenUnits.add(a.unit);
      out.push({
        kind: a.year ? 'datum' : 'zahl',
        about: a.unit.replace(/^jahr:/, ''),
        a: side(a),
        b: side(b),
        method: 'zahlenabgleich',
      });
      break;
    }
  }
  return out;
}

const yearsIn = (s) => [...String(s).matchAll(/(?<!\d)(1[5-9]\d\d|20\d\d)(?!\d)/g)].map((m) => m[1]).sort().join(',');
const sameYears = (a, b) => yearsIn(a) === yearsIn(b);
const amountsOf = (s) => extractFigures(s).filter((f) => !f.year).map((f) => `${f.unit}=${f.value}`).sort().join(',');

const side = (f) => ({
  quote: f.sentence,
  figure: f.raw,
  source: f.snippet.source,
  url: f.snippet.url,
  kind: f.snippet.kind,
  strength: strengthOf(f.snippet.kind),
});

/// Keeps only machine-found contradictions whose two quotes really stand in
/// the named snippets. pairs: [{ a: { id, quote }, b: { id, quote }, about }].
export function verifiedPairs(pairs, snippets) {
  const byId = new Map(snippets.map((s) => [String(s.id), s]));
  const out = [];
  for (const p of Array.isArray(pairs) ? pairs : []) {
    const sa = byId.get(String(p?.a?.id));
    const sb = byId.get(String(p?.b?.id));
    if (!sa || !sb || sa === sb) continue;
    if (!quoteFound(p.a.quote, sa.text) || !quoteFound(p.b.quote, sb.text)) continue;
    out.push({
      kind: 'aussage',
      about: String(p.about || '').slice(0, 120),
      a: { quote: String(p.a.quote).slice(0, 400), source: sa.source, url: sa.url, kind: sa.kind, strength: strengthOf(sa.kind) },
      b: { quote: String(p.b.quote).slice(0, 400), source: sb.source, url: sb.url, kind: sb.kind, strength: strengthOf(sb.kind) },
      method: 'ki-geprueft',
    });
  }
  return out;
}

// ── Search words ───────────────────────────────────────────────────────────
const STOP = new Set(('aber alle allem allen aller alles also auch auf aus bei beim bin bis bist dabei damit dann darum das dass dein dem den der des deshalb die dies diese diesem diesen dieser dieses doch dort du durch ein eine einem einen einer eines er es etwas euch für gegen gibt hat hatte haben hier ich ihr ihre im in ins ist jede jeder jetzt kann kein keine man mehr mein mit muss nach nicht noch nun nur ob oder ohne schon sehr sein seine sich sie sind so soll sollen über um und uns unser vom von vor war waren was weil wenn wer werden wie wieder will wir wird wurde wurden zu zum zur zwar stimmt wahr behauptet angeblich heißt laut sagen sagt worden immer'.split(' ')));

/// Up to four search words of a claim: names and nouns first.
export function claimKeywords(text, max = 4) {
  const tokens = String(text || '').replace(/https?:\/\/\S+/g, ' ').match(/[\p{L}\p{N}][\p{L}\p{N}-]*/gu) || [];
  const seen = new Set();
  const picked = [];
  for (const t of tokens) {
    const k = t.toLowerCase();
    if (t.length < 3 || STOP.has(k) || seen.has(k)) continue;
    seen.add(k);
    picked.push({ t, score: (/^\p{Lu}/u.test(t) ? 2 : 0) + (/\d/.test(t) ? 1 : 0) + Math.min(t.length, 12) / 12 });
  }
  return picked.map((p, i) => [p, i]).sort((a, b) => b[0].score - a[0].score || a[1] - b[1]).slice(0, max)
    .sort((a, b) => a[1] - b[1]).map((p) => p[0].t);
}

const ARTICLE = new Set(['der', 'die', 'das', 'den', 'dem', 'des', 'ein', 'eine', 'einer', 'eines', 'im', 'am', 'beim', 'vom', 'zum', 'zur', 'the', 'a', 'an', 'in', 'on', 'for', 'and', 'with', 'nach', 'laut', 'auch', 'seit', 'wie', 'als', 'bei', 'mit', 'für', 'auf', 'aus', 'von', 'über', 'unter', 'neue', 'neuer', 'neues']);

const NOUN_BEFORE = new Set(['je', 'pro', 'der', 'die', 'das', 'den', 'dem', 'des', 'ein', 'eine', 'einer', 'einem', 'einen', 'eines', 'kein', 'keine', 'im', 'am', 'zum', 'zur', 'beim', 'vom', 'the', 'a', 'an', 'per']);

/// Names that several sources mention but the reader has not looked at yet.
export function frequentNames(snippets, exclude = [], max = 5) {
  const skip = new Set(exclude.flatMap((e) => words(e)));
  const count = new Map();
  for (const s of snippets) {
    const seen = new Set();
    for (const m of String(s.text || '').matchAll(/\b(\p{Lu}[\p{Ll}]+(?:[ -]\p{Lu}[\p{Ll}]+){0,2})\b/gu)) {
      const name = m[1];
      const k = normText(name);
      const firstWord = name.split(/[ -]/)[0].toLowerCase();
      // "je Liter Wasser", "die Deutsche Bahn": nouns after an article or a measure word are no names.
      const before = String(s.text).slice(Math.max(0, m.index - 12), m.index).trim().split(/\s+/).pop()?.toLowerCase() || '';
      if (NOUN_BEFORE.has(before)) continue;
      if (k.length < 4 || STOP.has(firstWord) || ARTICLE.has(firstWord) || k.split(' ').some((w) => skip.has(w)) || seen.has(k)) continue;
      // A single capitalised word is often a noun; names of two words count more.
      if (!name.includes(' ') && !name.includes('-')) continue;
      seen.add(k);
      const c = count.get(k) || { name, sources: new Set(), n: 0 };
      c.sources.add(s.source);
      c.n++;
      count.set(k, c);
    }
  }
  return [...count.values()].filter((c) => c.sources.size >= 2)
    .sort((a, b) => b.sources.size - a.sources.size || b.n - a.n)
    .slice(0, max)
    .map((c) => ({ name: c.name, sources: [...c.sources], mentions: c.n }));
}

// ── Page changes ───────────────────────────────────────────────────────────
/// Sentence by sentence: same, removed, added and changed (a sentence that
/// stayed but was reworded). Inputs are lists of sentences.
export const DIFF_CAP = 1000;

// Text without signs and without leading back-link numbers ("1 2 Geschätzt …").
const lettersOf = (s) => normText(s).replace(/[^\p{L}\d ]/gu, ' ').replace(/^[\d\s]+(?=\p{L})/u, '').replace(/\s+/g, ' ').trim();

export function diffSentences(oldList, newList, { cap = DIFF_CAP } = {}) {
  const a = oldList.slice(0, cap);
  const b = newList.slice(0, cap);
  const na = a.map(normText);
  const nb = b.map(normText);
  const n = a.length;
  const m = b.length;
  // LCS table as rows of Uint16: at most 1000 x 1000 cells, about 2 MB.
  const dp = Array.from({ length: n + 1 }, () => new Uint16Array(m + 1));
  for (let i = n - 1; i >= 0; i--) {
    for (let j = m - 1; j >= 0; j--) {
      dp[i][j] = na[i] === nb[j] ? dp[i + 1][j + 1] + 1 : Math.max(dp[i + 1][j], dp[i][j + 1]);
    }
  }
  const raw = [];
  let i = 0;
  let j = 0;
  while (i < n && j < m) {
    if (na[i] === nb[j]) { raw.push({ op: 'gleich', old: a[i], new: b[j] }); i++; j++; }
    else if (dp[i + 1][j] >= dp[i][j + 1]) { raw.push({ op: 'entfernt', old: a[i] }); i++; }
    else { raw.push({ op: 'neu', new: b[j] }); j++; }
  }
  while (i < n) raw.push({ op: 'entfernt', old: a[i++] });
  while (j < m) raw.push({ op: 'neu', new: b[j++] });
  // Inside a run of removed and new sentences, a removed sentence with a
  // similar new one was reworded.
  const out = [];
  for (let k = 0; k < raw.length;) {
    if (raw[k].op === 'gleich') { out.push(raw[k++]); continue; }
    const run = [];
    while (k < raw.length && raw[k].op !== 'gleich') run.push(raw[k++]);
    const added = run.filter((r) => r.op === 'neu');
    const used = new Set();
    for (const r of run) {
      if (r.op === 'neu') {
        if (!used.has(r)) out.push(r);
        continue;
      }
      let best = null;
      let score = 0.5;
      for (const c of added) {
        if (used.has(c)) continue;
        const o = overlap(r.old, c.new);
        if (o >= score) { best = c; score = o; }
      }
      if (best) {
        used.add(best);
        // Only numbering or signs differ: the text itself stayed the same.
        const same = lettersOf(r.old) === lettersOf(best.new);
        out.push(same ? { op: 'gleich', old: r.old, new: best.new } : { op: 'geaendert', old: r.old, new: best.new });
      } else {
        out.push(r);
      }
    }
  }
  return out;
}

export function diffSummary(ops) {
  const c = { gleich: 0, entfernt: 0, neu: 0, geaendert: 0 };
  for (const o of ops) c[o.op] = (c[o.op] || 0) + 1;
  return c;
}

/// Wayback timestamp: 8 to 14 digits.
export const isWaybackStamp = (s) => /^\d{8,14}$/.test(String(s || ''));

// ── Subtitles and chapters ─────────────────────────────────────────────────
/// "1:02:03" or "02:03" -> seconds.
export function clockToSeconds(s) {
  const parts = String(s).trim().split(':').map((p) => Number(p.replace(',', '.')));
  if (parts.length < 2 || parts.length > 3 || parts.some((p) => !Number.isFinite(p))) return null;
  return Math.floor(parts.reduce((acc, p) => acc * 60 + p, 0));
}

export function secondsToClock(sec) {
  const s = Math.max(0, Math.floor(sec));
  const h = Math.floor(s / 3600);
  const m = Math.floor((s % 3600) / 60);
  const r = String(s % 60).padStart(2, '0');
  return h ? `${h}:${String(m).padStart(2, '0')}:${r}` : `${m}:${r}`;
}

/// Cues from WebVTT, SRT or a transcript copied out of a video app
/// ("0:12" on its own line or before the text). Each cue: { start, text }.
export function parseTranscript(raw) {
  const text = String(raw || '').replace(/\r/g, '');
  const cues = [];
  const arrow = /(\d{1,2}:)?\d{1,2}:\d{2}[.,]\d{1,3}\s*-->/;
  if (arrow.test(text)) {
    for (const block of text.split(/\n{2,}/)) {
      const lines = block.split('\n').filter((l) => l.trim());
      const at = lines.findIndex((l) => l.includes('-->'));
      if (at < 0) continue;
      const start = clockToSeconds(lines[at].split('-->')[0].trim().replace(/[.,]\d+$/, ''));
      const body = stripHtml(lines.slice(at + 1).join(' ')).replace(/\s+/g, ' ').trim();
      if (start != null && body) cues.push({ start, text: body });
    }
  } else {
    let pending = null;
    for (const line of text.split('\n')) {
      const l = line.trim();
      if (!l) continue;
      const m = l.match(/^\[?((?:\d{1,2}:)?\d{1,2}:\d{2})\]?\s*(.*)$/);
      if (m) {
        pending = { start: clockToSeconds(m[1]), text: m[2].trim() };
        cues.push(pending);
      } else if (pending) {
        pending.text = pending.text ? `${pending.text} ${l}` : l;
      }
    }
  }
  // Rolling captions repeat the line before; only new words stay.
  const out = [];
  for (const c of cues) {
    if (c.start == null || !c.text) continue;
    const prev = out[out.length - 1];
    if (prev && prev.text === c.text) continue;
    out.push({ start: c.start, text: c.text.slice(0, 600) });
  }
  return out.sort((x, y) => x.start - y.start);
}

/// Chapters a creator put into the video description: "00:00 Einleitung".
export function descriptionChapters(desc) {
  const out = [];
  for (const line of String(desc || '').split(/\n/)) {
    const m = line.trim().match(/^(?:[-–•▶︎►]\s*)?\(?((?:\d{1,2}:)?\d{1,2}:\d{2})\)?\s*[-–:|]?\s*(.{2,100})$/)
      || line.trim().match(/^(.{2,100}?)\s*[-–:|]?\s*\(?((?:\d{1,2}:)?\d{1,2}:\d{2})\)?$/);
    if (!m) continue;
    const [clock, title] = /\d:\d\d$/.test(m[1]) ? [m[1], m[2]] : [m[2], m[1]];
    const start = clockToSeconds(clock);
    if (start == null) continue;
    out.push({ start, title: title.trim() });
  }
  out.sort((a, b) => a.start - b.start);
  // YouTube only takes description chapters that start at 0:00 and count three or more.
  return out.length >= 3 && out[0].start === 0 ? out : [];
}

/// Transcript as numbered lines for the model, cut at `maxChars`.
export function transcriptForModel(cues, maxChars = 14000) {
  const lines = [];
  let used = 0;
  for (const c of cues) {
    const l = `[${secondsToClock(c.start)}] ${c.text}`;
    if (used + l.length > maxChars) break;
    lines.push(l);
    used += l.length + 1;
  }
  return lines.join('\n');
}

/// The cue that contains a quote, to jump to the right second.
export function cueOf(quote, cues) {
  const q = normText(quote);
  if (q.length < 8) return null;
  let best = null;
  let bestScore = 0;
  const own = cues.find((c) => normText(c.text).includes(q));
  if (own) return own;
  for (let i = 0; i < cues.length; i++) {
    // Look at a cue together with the next one, quotes cross cue borders.
    const window = normText(`${cues[i].text} ${cues[i + 1]?.text || ''}`);
    if (window.includes(q)) return cues[i];
    const score = overlap(q, window);
    if (score > bestScore) { bestScore = score; best = cues[i]; }
  }
  return bestScore >= 0.6 ? best : null;
}

// ── Live summary ───────────────────────────────────────────────────────────
/// Links shared in the chat during a live talk: each once, with who shared it and when.
export function sharedSources(messages) {
  const out = [];
  const seen = new Set();
  for (const msg of Array.isArray(messages) ? messages : []) {
    for (const url of extractUrls(msg?.text)) {
      const key = url.replace(/[#?].*$/, '').replace(/\/$/, '');
      if (seen.has(key)) continue;
      seen.add(key);
      out.push({ url, host: hostOf(url), by: String(msg.name || '').slice(0, 60), time: String(msg.time || '') });
    }
  }
  return out.slice(0, 40);
}
