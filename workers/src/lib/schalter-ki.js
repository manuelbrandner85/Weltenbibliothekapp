// AI suggestions for the admin's notice texts (Schalter page). Uses the app's
// free AI chain (aiJson -> frageKis: Workers AI and free providers). Nothing
// is stored; the admin picks a suggestion and may still edit it.
import { AI_BUSY_MSG, aiJson } from './ai.js';

export const NOTICE_TEXT_MAX = 300;
export const NOTICE_KINDS = ['info', 'warn', 'good', 'maintenance'];
export const NOTICE_WORLDS = ['energie', 'materie', 'ursprung', 'vorhang', 'alle'];

const KIND_TEXT = {
  info: 'eine sachliche Info',
  warn: 'eine Warnung (Achtung), ruhig und ohne Panik',
  good: 'eine gute Nachricht, freundlich und warm',
  maintenance: 'einen Wartungshinweis: Einiges kann kurz nicht funktionieren',
};
const WORLD_TEXT = {
  energie: 'Welt "Energie" (Spiritualitaet, Meditation, Energiearbeit)',
  materie: 'Welt "Materie" (Recherche, Geschichte, Fakten)',
  ursprung: 'Welt "Ursprung" (Mythen, Herkunft, alte Kulturen)',
  vorhang: 'Welt "Vorhang" (verborgenes Wissen, Lektionen)',
  alle: 'alle vier Welten der App',
};

/** Checks the request body. Returns { ok, kind, world, text } or { ok:false, error }. */
export function parseSuggestRequest(body) {
  const b = body && typeof body === 'object' ? body : {};
  const kind = NOTICE_KINDS.includes(b.kind) ? b.kind : null;
  if (!kind) return { ok: false, error: 'Unbekannte Art des Hinweises' };
  let world = b.world == null || b.world === '' ? null : b.world;
  if (world !== null && !NOTICE_WORLDS.includes(world)) return { ok: false, error: 'Unbekannte Welt' };
  if (kind === 'maintenance') world = null;
  if (b.text != null && typeof b.text !== 'string') return { ok: false, error: 'text muss Text sein' };
  const text = (b.text || '').trim();
  if (text.length > NOTICE_TEXT_MAX) return { ok: false, error: `Text zu lang (max. ${NOTICE_TEXT_MAX} Zeichen)` };
  return { ok: true, kind, world, text };
}

/** System and user message for the AI. */
export function buildSuggestPrompt({ kind, world, text }) {
  const system =
    'Du schreibst kurze Hinweise fuer die App "Weltenbibliothek". Sie erscheinen als Karte oben ' +
    'in der App und werden von allen Nutzern gelesen. Schreibe auf Deutsch, klar, freundlich, ' +
    'per du, ohne Emojis, ohne Markdown, ohne Anfuehrungszeichen um den Text. Jeder Vorschlag ' +
    `hoechstens ${NOTICE_TEXT_MAX} Zeichen, am besten ein bis zwei Saetze. Erfinde keine Uhrzeiten, ` +
    'Daten oder Fakten, die nicht im Entwurf stehen. ' +
    'Antworte als JSON: {"vorschlaege":["...","...","..."]} mit genau drei verschiedenen Vorschlaegen.';
  const where = world ? WORLD_TEXT[world] : 'die ganze App (Startseite und alle Welten)';
  const user = [
    `Art: ${KIND_TEXT[kind]}.`,
    `Ort: ${where}.`,
    text
      ? `Entwurf des Admins (verbessere ihn, Inhalt beibehalten): ${text}`
      : 'Noch kein Entwurf: schlage drei typische, passende Hinweise vor.',
  ].join('\n');
  return { system, user };
}

/** Plain text, one line, trimmed, at most NOTICE_TEXT_MAX characters. */
export function cleanSuggestion(raw) {
  if (typeof raw !== 'string') return '';
  let s = raw
    .replace(/<[^>]*>/g, ' ')
    .replace(/[`*_#>]+/g, ' ')
    .replace(/[\u0000-\u001f\u007f\u2028\u2029\u2063]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .replace(/^(?:\d+[.)]|[-\u2022])\s*/, '')
    .replace(/^["'\u201e\u201c\u201d\u00bb\u00ab]+|["'\u201e\u201c\u201d\u00bb\u00ab]+$/g, '')
    .trim();
  if (s.length > NOTICE_TEXT_MAX) {
    const cut = s.slice(0, NOTICE_TEXT_MAX - 1);
    const at = cut.lastIndexOf(' ');
    s = `${(at > 200 ? cut.slice(0, at) : cut).trim()}\u2026`;
  }
  return s;
}

/** At most three different, cleaned suggestions from the AI answer. */
export function pickSuggestions(answer) {
  const list = Array.isArray(answer) ? answer : Array.isArray(answer?.vorschlaege) ? answer.vorschlaege : [];
  const out = [];
  for (const item of list) {
    const s = cleanSuggestion(item);
    if (s && !out.some((o) => o.toLowerCase() === s.toLowerCase())) out.push(s);
    if (out.length === 3) break;
  }
  return out;
}

/** Asks the free AI chain. [ask] is replaceable for tests. Throws AI_BUSY_MSG. */
export async function suggestNoticeTexts(env, req, ask = aiJson) {
  const { system, user } = buildSuggestPrompt(req);
  const answer = await ask(env, system, user, 700, { offen: true, gesamt: 25_000 });
  const list = pickSuggestions(answer);
  if (!list.length) throw new Error(AI_BUSY_MSG);
  return list;
}
