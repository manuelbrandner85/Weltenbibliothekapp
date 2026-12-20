import { aiJson } from './ai.js';
import { SUPABASE_URL } from './http.js';


// ── Modul-Werkstatt: Welt-Schema (Top-Level, von Endpunkten + Cron geteilt) ──
export const WORKSHOP_BRANCHES = {
  materie: ['Recherche-Grundlagen', 'Netzwerk-Analyse', 'Quellenkritik', 'Geopolitik & Macht', 'Wirtschaft & Finanzen', 'Desinformation erkennen'],
  energie: ['Energiearbeit', 'Meditation & Stille', 'Chakren & Aura', 'Manifestation', 'Intuition & Wahrnehmung', 'Heilung & Balance'],
  vorhang: ['Machtpsychologie', 'Manipulationserkennung', 'Verhandlung & Überzeugung', 'Körpersprache & Nonverbales', 'Strategisches Denken', 'Schattenarbeit'],
  ursprung: ['gateway_foundation', 'focus_levels', 'energy_tools', 'patterning_manifestation', 'remote_viewing', 'kosmologie_und_astrophysik'],
};
export const WORKSHOP_WORLDS = ['materie', 'energie', 'vorhang', 'ursprung'];
export const WORLD_CODE_PREFIX = { materie: 'M-', energie: 'E-', vorhang: 'V-', ursprung: 'U-' };
// Thematischer Kontext je Welt -- damit die KI WELT-PASSENDE Tool-Vorschlaege macht
// (nicht nur generisch nach dem Welt-Namen). Wird in tools/idea + tools/scan genutzt.
export const WORLD_TOOL_CONTEXT = {
  vorhang: 'die "Vorhang"-Welt: Machtpsychologie, Manipulationserkennung, Verhandlung & Ueberzeugung, Koerpersprache, strategisches Denken, Schattenarbeit. Passende Tools: interaktive Analysen, Selbsttests, Checklisten, Trainer, Detektoren.',
  ursprung: 'die "Ursprung"-Welt: Bewusstsein, Gateway-Erfahrungen, Focus-Levels, Remote Viewing, Hermetik/Mystik, Manifestation, holografisches Universum/Simulation. Passende Tools: gefuehrte Sessions, Timer, Protokoll-/Journal-Tools, Wahrnehmungs-Trainer, Rechner.',
  materie: 'die "Materie"-Welt: Recherche/OSINT, Netzwerk-Analyse, Quellenkritik, Geopolitik & Macht, Wirtschaft & Finanzen, Desinformation erkennen. Passende Tools: Recherche-Helfer, Daten-Lookups, Live-Monitore, Verifikations-Tools.',
  energie: 'die "Energie"-Welt: Energiearbeit, Meditation, Chakren & Aura, Numerologie/Astrologie, Manifestation, Intuition, Heilung & Balance. Passende Tools: Rechner, Orakel, Meditations-/Timer-Tools, Kalender, Selbstreflexion.',
};
export function normWorld(w) { return WORKSHOP_WORLDS.includes(w) ? w : 'vorhang'; }
export function tableForWorld(w) { return `${normWorld(w)}_modules`; }

// Quiz questions in the form the app reads: {question, options, correct_index,
// explanation}. Older data says answer_index or correct. A question without a
// valid solution is dropped: guessing index 0 would teach a wrong answer.
export function normTestQuestions(raw) {
  if (!Array.isArray(raw)) return [];
  return raw.slice(0, 15).map((q) => {
    const options = Array.isArray(q?.options) ? q.options.map((o) => String(o).trim()).slice(0, 6) : [];
    const solution = q?.correct_index ?? q?.answer_index ?? q?.correct;
    const index = typeof solution === 'string' && /^\d+$/.test(solution.trim()) ? Number(solution) : solution;
    return {
      question: String(q?.question || q?.q || '').trim().slice(0, 400),
      options,
      correct_index: index,
      explanation: String(q?.explanation || '').trim().slice(0, 600),
    };
  }).filter((q) => q.question && q.options.length >= 2 && q.options.every(Boolean)
    && Number.isInteger(q.correct_index) && q.correct_index >= 0 && q.correct_index < q.options.length);
}

/** The first thing that is wrong with a quiz, in German, or null. */
export function quizProblem(raw) {
  if (!Array.isArray(raw)) return 'Die Fragen haben nicht die richtige Form.';
  if (raw.length > 15) return 'Bitte höchstens 15 Fragen.';
  for (let i = 0; i < raw.length; i++) {
    const q = raw[i] || {};
    const n = `Frage ${i + 1}`;
    if (!String(q.question || q.q || '').trim()) return `${n}: Der Fragetext fehlt.`;
    const options = Array.isArray(q.options) ? q.options.map((o) => String(o ?? '').trim()) : [];
    if (options.length < 2) return `${n}: Es braucht mindestens zwei Antworten.`;
    if (options.length > 6) return `${n}: Bitte höchstens sechs Antworten.`;
    if (options.some((o) => !o)) return `${n}: Eine Antwort ist leer.`;
    if (new Set(options.map((o) => o.toLowerCase())).size < options.length) return `${n}: Zwei Antworten sind gleich.`;
    if (normTestQuestions([q]).length === 0) return `${n}: Bitte die richtige Antwort ankreuzen.`;
  }
  return null;
}

// W8: Quellen normalisieren -> [{title, url}].
export function normSources(raw) {
  if (!Array.isArray(raw)) return [];
  return raw.slice(0, 8).map((s) => ({
    title: String(s?.title || s?.name || '').slice(0, 200),
    url: String(s?.url || s?.link || '').slice(0, 500),
  })).filter((s) => s.title);
}

// Liefert die in der Welt tatsaechlich vorhandenen Bereiche (Branches).
export async function fetchExistingBranches(tbl, svcHeaders) {
  try {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/${tbl}?select=branch`, { headers: svcHeaders });
    if (!r.ok) return [];
    const rows = await r.json().catch(() => []);
    return [...new Set((Array.isArray(rows) ? rows : []).map((x) => String(x.branch || '').trim()).filter(Boolean))];
  } catch (_) { return []; }
}

// Intelligente Bereich-Zuordnung: matched den KI-Branch case-insensitiv auf einen
// bestehenden Bereich (damit Themen die zu Machtpsychologie passen DORT landen,
// statt einen fast gleichen neuen Bereich anzulegen).
export function matchExistingBranch(branch, existing) {
  const b = String(branch || '').trim().toLowerCase();
  if (!b) return null;
  for (const e of existing) {
    if (String(e).trim().toLowerCase() === b) return e; // exakter Treffer (Case)
  }
  return null;
}

// Stellt sicher, dass ein Modul Quiz-Fragen hat (Pflicht fuer Vorhang/Ursprung).
// Generiert sie bei Bedarf in einem fokussierten Zweitschritt aus der Theorie.
export async function ensureTestQuestions(env, existing, ctx, ai = aiJson) {
  const cur = normTestQuestions(existing);
  if (cur.length >= 3) return cur;
  try {
    const sys = 'Erstelle 4 Multiple-Choice-Quiz-Fragen zum Lern-Modul. ' +
      'Antworte AUSSCHLIESSLICH als JSON-Array, je { "question", "options": [4 Antworten], "correct_index": 0-3, "explanation": "ein Satz, warum die Antwort stimmt" }. Deutsch.';
    const user = `Titel: ${ctx.title || ''}\n\nTheorie:\n${(ctx.theory_content || '').slice(0, 3000)}`;
    const arr = await ai(env, sys, user, 1200);
    const q = normTestQuestions(Array.isArray(arr) ? arr : (arr.test_questions || arr.questions));
    return q.length >= 3 ? q : cur;
  } catch (_) { return cur; }
}

// W5: Snapshot des aktuellen Modulstands in module_versions sichern (vor Edit).
// Best-effort -- ein Fehler hier darf das Speichern nicht blockieren.
export async function snapshotModule(world, tbl, code, svcHeaders, username) {
  try {
    const r = await fetch(
      `${SUPABASE_URL}/rest/v1/${tbl}?module_code=eq.${encodeURIComponent(code)}&limit=1`,
      { headers: svcHeaders });
    if (!r.ok) return;
    const arr = await r.json().catch(() => []);
    const cur = Array.isArray(arr) && arr[0];
    if (!cur) return; // existiert noch nicht -> nichts zu sichern
    await fetch(`${SUPABASE_URL}/rest/v1/module_versions`, {
      method: 'POST',
      headers: { ...svcHeaders, 'Prefer': 'return=minimal' },
      body: JSON.stringify({ world, module_code: code, snapshot: cur, created_by: username || null }),
    });
  } catch (_) { /* best-effort */ }
}

// ── Release check ────────────────────────────────────────────────────────
// A lesson only goes live when the app can show it and a reader can check it.
export const MIN_LENGTH = { theory_content: 1200, case_study: 300, exercise_description: 200 };
const FIELD_NAME = {
  title: 'Titel', subtitle: 'Untertitel', theory_content: 'Theorie', case_study: 'Fallstudie',
  exercise_description: 'Übung',
};
const PLACEHOLDER = /(\[einf(ü|ue)gen\]|\[bitte erg(ä|ae)nzen\]|\.\.\.tbd|TODO|XXX|Lorem ipsum)/i;

export function contentErrors(world, mod) {
  const errors = [];
  const text = (f) => String(mod?.[f] ?? '').trim();
  if (text('title').length < 3) errors.push('Der Titel fehlt oder ist zu kurz.');
  if (!WORKSHOP_BRANCHES[normWorld(world)].includes(text('branch'))) {
    errors.push(`Den Bereich „${text('branch')}“ kennt die App nicht. Die Lektion wäre unsichtbar.`);
  }
  for (const [f, min] of Object.entries(MIN_LENGTH)) {
    const n = text(f).length;
    if (n < min) errors.push(`${FIELD_NAME[f]}: ${n} Zeichen, nötig sind mindestens ${min}.`);
  }
  for (const f of Object.keys(FIELD_NAME)) {
    if (PLACEHOLDER.test(text(f))) errors.push(`${FIELD_NAME[f]} enthält noch einen Platzhalter.`);
  }
  if (normTestQuestions(mod?.test_questions).length < 3) {
    errors.push('Es fehlen Testfragen: mindestens drei mit markierter richtiger Antwort.');
  }
  return errors;
}

// Dead means: not a public https address, no answer, or 404/410/5xx. Sites
// that only refuse robots (401, 403, 429 …) exist and count as reachable.
export async function linkIsDead(url, fetcher = fetch) {
  let u;
  try { u = new URL(url); } catch (_) { return true; }
  if (u.protocol !== 'https:' || !u.hostname.includes('.') || u.username
    || /^[\d.]+$|^\[|\.(local|internal|localhost)$/i.test(u.hostname)) return true;
  for (const method of ['HEAD', 'GET']) {
    try {
      const r = await fetcher(u.href, {
        method, redirect: 'follow', signal: AbortSignal.timeout(8000),
        headers: { 'User-Agent': 'Mozilla/5.0 (compatible; LinkCheck/1.0)' },
      });
      await r.body?.cancel?.();
      if (r.status !== 404 && r.status !== 410 && r.status < 500) return false;
    } catch (_) { /* try the next method */ }
  }
  return true;
}

export async function sourceErrors(rawSources, fetcher = fetch) {
  const sources = normSources(rawSources);
  if (sources.length === 0) return ['Es fehlt eine Quelle mit Link.'];
  const dead = await Promise.all(sources.map((s) => linkIsDead(s.url, fetcher)));
  return sources.filter((_, i) => dead[i])
    .map((s) => `Die Quelle „${s.title}“ ist nicht erreichbar: ${s.url || 'kein Link'}`);
}

export async function releaseErrors(world, mod, fetcher = fetch) {
  return [...contentErrors(world, mod), ...await sourceErrors(mod?.sources, fetcher)];
}

// Real articles for a lesson: the AI only names terms, the links come from
// Wikipedia itself.
async function wikipediaQuellen(env, mod, ai, fetcher) {
  let begriffe = [];
  try {
    const a = await ai(env, 'Nenne 3 Begriffe, unter denen das Thema in der deutschen Wikipedia steht. Antworte AUSSCHLIESSLICH als JSON-Array aus 3 kurzen Texten.',
      `Titel: ${mod.title}\n\n${String(mod.theory_content || '').slice(0, 800)}`, 200);
    begriffe = (Array.isArray(a) ? a : []).map((x) => String(x).trim()).filter((x) => x.length > 2);
  } catch (_) { /* the title is the fallback */ }
  const out = [];
  for (const b of [...begriffe.slice(0, 3), String(mod.title || '')]) {
    if (out.length >= 2 || !b) break;
    try {
      const r = await fetcher(`https://de.wikipedia.org/w/api.php?action=opensearch&redirects=resolve&limit=1&format=json&search=${encodeURIComponent(b)}`,
        { headers: { 'User-Agent': 'LessonSourceCheck/1.0' }, signal: AbortSignal.timeout(8000) });
      const d = r.ok ? await r.json() : null;
      const title = d?.[1]?.[0];
      const url = d?.[3]?.[0];
      if (title && url && !out.some((s) => s.url === url)) out.push({ title: `Wikipedia: ${title}`, url });
    } catch (_) { /* try the next term */ }
  }
  return out;
}

/**
 * Fills in what keeps a lesson from going live: short or missing texts, an
 * unknown branch, quiz questions, dead sources. Good parts stay untouched.
 * Returns { mod, errors }, errors being what is still open.
 */
export async function ergaenzeModul(env, world, quelle, { ai = aiJson, fetcher = fetch } = {}) {
  const mod = { ...quelle };
  const text = (f) => String(mod[f] ?? '').trim();
  const branches = WORKSHOP_BRANCHES[normWorld(world)];
  mod.branch = matchExistingBranch(mod.branch, branches) || text('branch');
  if (!branches.includes(mod.branch)) {
    try {
      const a = await ai(env, `Ordne die Lektion einem Bereich zu. Erlaubt sind nur: ${branches.join(' | ')}. Antworte AUSSCHLIESSLICH als JSON: {"branch": "..."}`,
        `Titel: ${text('title')}\n${text('theory_content').slice(0, 600)}`, 100);
      mod.branch = matchExistingBranch(a?.branch, branches) || mod.branch;
    } catch (_) { /* reported below */ }
  }
  const offen = () => Object.entries(MIN_LENGTH).filter(([f, min]) => text(f).length < min || PLACEHOLDER.test(text(f)));
  for (let versuch = 0; versuch < 2 && offen().length; versuch++) {
    const felder = offen();
    try {
      const a = await ai(env, [
        'Du bist Lehrredaktion der Weltenbibliothek und baust einzelne Texte einer Lektion aus.',
        'Behalte Thema und richtige Aussagen bei, erfinde keine Zitate, Studien oder Zahlen. Deutsch, klar und verständlich.',
        `Antworte AUSSCHLIESSLICH als JSON-Objekt mit genau diesen Feldern: ${felder.map(([f, min]) => `${f} (${FIELD_NAME[f]}, mindestens ${Math.round(min * 1.4)} Zeichen)`).join(', ')}.`,
      ].join('\n'), `Titel: ${text('title')}\nBereich: ${mod.branch}\n\n${Object.keys(MIN_LENGTH).map((f) => `${FIELD_NAME[f]}: ${text(f) || '(leer)'}`).join('\n\n')}`, 3000);
      for (const [f] of felder) {
        const neu = String(a?.[f] ?? '').trim();
        if (neu.length > text(f).length || PLACEHOLDER.test(text(f))) mod[f] = neu || mod[f];
      }
    } catch (_) { /* second try, then reported below */ }
  }
  mod.test_questions = await ensureTestQuestions(env, mod.test_questions, mod, ai);
  const alle = normSources(mod.sources);
  const tot = await Promise.all(alle.map((s) => linkIsDead(s.url, fetcher)));
  mod.sources = alle.filter((_, i) => !tot[i]);
  if (!mod.sources.length) mod.sources = await wikipediaQuellen(env, mod, ai, fetcher);
  const errors = contentErrors(world, mod);
  if (!mod.sources.length) errors.push('Es fehlt eine Quelle mit Link, der funktioniert.');
  return { mod, errors };
}
