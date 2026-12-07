import { aiJson } from './ai.js';
import { SUPABASE_URL } from './http.js';


// ── Modul-Werkstatt: Welt-Schema (Top-Level, von Endpunkten + Cron geteilt) ──
export const WORKSHOP_BRANCHES = {
  materie: ['Recherche-Grundlagen', 'Netzwerk-Analyse', 'Quellenkritik', 'Geopolitik & Macht', 'Wirtschaft & Finanzen', 'Desinformation erkennen'],
  energie: ['Energiearbeit', 'Meditation & Stille', 'Chakren & Aura', 'Manifestation', 'Intuition & Wahrnehmung', 'Heilung & Balance'],
  vorhang: ['Machtpsychologie', 'Manipulationserkennung', 'Verhandlung & Überzeugung', 'Körpersprache & Nonverbales', 'Strategisches Denken', 'Schattenarbeit'],
  ursprung: ['gateway_foundation', 'focus_levels', 'energy_tools', 'patterning_manifestation', 'remote_viewing'],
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

// W1: Quiz-Fragen normalisieren -> [{question, options:[4], answer_index}].
export function normTestQuestions(raw) {
  if (!Array.isArray(raw)) return [];
  return raw.slice(0, 8).map((q) => {
    const opts = Array.isArray(q?.options) ? q.options.map((o) => String(o)).slice(0, 6) : [];
    let ai = Number.isInteger(q?.answer_index) ? q.answer_index : 0;
    if (ai < 0 || ai >= opts.length) ai = 0;
    return { question: String(q?.question || '').slice(0, 400), options: opts, answer_index: ai };
  }).filter((q) => q.question && q.options.length >= 2);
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
export async function ensureTestQuestions(env, existing, ctx) {
  const cur = normTestQuestions(existing);
  if (cur.length >= 3) return cur;
  try {
    const sys = 'Erstelle 4 Multiple-Choice-Quiz-Fragen zum Lern-Modul. ' +
      'Antworte AUSSCHLIESSLICH als JSON-Array, je { "question", "options": [4 Antworten], "answer_index": 0-3 }. Deutsch.';
    const user = `Titel: ${ctx.title || ''}\n\nTheorie:\n${(ctx.theory_content || '').slice(0, 3000)}`;
    const arr = await aiJson(env, sys, user, 1200);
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
