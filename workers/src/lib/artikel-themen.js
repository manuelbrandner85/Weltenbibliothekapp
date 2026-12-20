// Topic ideas for new articles, per world. Nothing that the library already
// has, and questions people asked without getting an answer come first.

import { aiJson } from './ai.js';

/** What belongs into which world. */
export const WELT_THEMEN = {
  materie: 'nachprüfbare Fakten: Geld, Firmen, Politik, Geheimdienste, freigegebene Akten, Technik, Zeitgeschichte',
  energie: 'eigene spirituelle Praxis: Meditation, Chakren, Atem, Rituale, Astrologie, Träume, innere Entwicklung',
  vorhang: 'was hinter den Kulissen wirkt: Manipulation, Machtpsychologie, Körpersprache, Symbole, Geheimbünde, Übernatürliches',
  ursprung: 'Natur und Herkunft: alte Kulturen, Schöpfungsmythen, Bewusstsein, Heilpflanzen, Sternenhimmel, frühe Menschheit',
};

export const MAX_THEMEN = 8;
const FUELL = new Set(['der', 'die', 'das', 'und', 'von', 'vom', 'für', 'mit', 'den', 'dem', 'des', 'ein', 'eine',
  'wie', 'was', 'war', 'sind', 'ist', 'über', 'aus', 'auf', 'bei', 'nach', 'wer', 'warum', 'hinter', 'geschichte']);

/** The words that make a title: lower case, without filler words. */
export function kernWorte(titel) {
  return new Set(String(titel ?? '').toLowerCase().normalize('NFKD').replace(/[\u0300-\u036f]/g, '')
    .split(/[^a-z0-9ß]+/).filter((w) => w.length > 2 && !FUELL.has(w)));
}

/** Two titles about the same thing: most words of the shorter one are shared. */
export function gleichesThema(a, b) {
  const x = kernWorte(a), y = kernWorte(b);
  const klein = Math.min(x.size, y.size);
  if (!klein) return false;
  const gleich = [...x].filter((w) => y.has(w)).length;
  return gleich / klein >= 0.67;
}

/** A list of titles sent by the app, trimmed to a sane size. */
export function titelListe(roh, max = 200) {
  return (Array.isArray(roh) ? roh : []).filter((t) => typeof t === 'string' && t.trim())
    .slice(0, max).map((t) => t.trim().slice(0, 120));
}

const glatt = (t, max) => String(typeof t === 'string' ? t : '').replace(/<[^>]*>/g, ' ').replace(/[*_#`]/g, '')
  .replace(/\s+/g, ' ').replace(/^["„“\s\d.\-)]+(?=\D)/, '').replace(/["“”]$/, '').trim().slice(0, max);

/** New topics only: nothing that is there already, nothing twice. */
export function waehleThemen(antwort, vorhanden = []) {
  const liste = Array.isArray(antwort) ? antwort : antwort?.themen;
  const out = [];
  for (const t of Array.isArray(liste) ? liste : []) {
    const titel = glatt(typeof t === 'string' ? t : t?.titel, 100);
    if (titel.length < 4) continue;
    if ([...vorhanden, ...out.map((o) => o.titel)].some((v) => gleichesThema(v, titel))) continue;
    out.push({ titel, warum: glatt(t?.warum, 160), gefragt: t?.gefragt === true });
    if (out.length >= MAX_THEMEN) break;
  }
  return out;
}

export function themenAuftrag({ world, vorhanden = [], fragen = [] }) {
  return {
    system: [
      'Du planst die nächsten Artikel der App Weltenbibliothek.',
      `Alle Themen gehören in die Welt ${world}: ${WELT_THEMEN[world]}.`,
      'Schlage 12 verschiedene, konkrete Themen vor, über die es belegbares Wissen gibt.',
      'Jedes Thema ist ein eigener Fall, Ort, Gegenstand, Mensch oder Gedanke, kein Sammelthema.',
      'Nimm nichts, was es schon gibt, auch nicht mit anderen Worten.',
      'Passt eine offene Frage der Leser in diese Welt, dann mache daraus ein Thema und setze "gefragt" auf true.',
      'Einfache Sprache, richtige Umlaute, keine reißerischen Titel.',
      'Antworte als JSON: { "themen": [ { "titel" (höchstens 80 Zeichen), "warum" (ein kurzer Satz, was daran spannend ist), "gefragt" (true oder false) } ] }.',
    ].join('\n'),
    user: [
      `Das gibt es schon:\n${vorhanden.map((t) => `- ${t}`).join('\n') || '- noch nichts'}`,
      `Offene Fragen der Leser:\n${fragen.map((t) => `- ${t}`).join('\n') || '- keine'}`,
    ].join('\n\n'),
  };
}

export async function schlageThemenVor(env, auftrag, ki = aiJson) {
  const a = { ...auftrag, vorhanden: titelListe(auftrag.vorhanden, 300), fragen: titelListe(auftrag.fragen, 15) };
  const { system, user } = themenAuftrag(a);
  const themen = waehleThemen(await ki(env, system, user, 1600), a.vorhanden);
  // What people asked for goes first.
  return [...themen.filter((t) => t.gefragt), ...themen.filter((t) => !t.gefragt)];
}
