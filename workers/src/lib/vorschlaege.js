// Ideas for the Werkstatt. Asks several free AIs at once with fixed time
// limits, keeps what is complete in a cut-off answer, and names the reason
// when none of them delivers.
import { frageEine, kandidaten } from './ki-kette.js';

export const VORSCHLAG_TYPEN = new Set(['bug', 'neuerung', 'erweiterung', 'verbesserung', 'performance', 'ux']);
export const VORSCHLAG_KATEGORIEN = new Set(['ui_ux', 'feature', 'module', 'bugfix', 'performance', 'other']);

const schluessel = (t) => String(t || '').toLowerCase().replace(/[^a-zäöüß0-9]+/g, ' ').trim();

/** Every complete {...} inside [text] from [ab] on; a cut-off last one is left out. */
function ganzeObjekte(text, ab) {
  const teile = [];
  let tiefe = 0, start = -1, inText = false, esc = false;
  for (let i = ab; i < text.length; i++) {
    const c = text[i];
    if (esc) { esc = false; continue; }
    if (inText) { if (c === '\\') esc = true; else if (c === '"') inText = false; continue; }
    if (c === '"') inText = true;
    else if (c === '{') { if (tiefe++ === 0) start = i; }
    else if (c === '}' && tiefe > 0 && --tiefe === 0) {
      try { teile.push(JSON.parse(text.slice(start, i + 1))); } catch (_) { /* damaged one */ }
    } else if (c === ']' && tiefe === 0) break;
  }
  return teile;
}

/** Reads suggestions from an AI answer, also from a cut-off one. null if there are none. */
export function liesVorschlaege(roh) {
  const text = String(roh || '');
  const feld = text.search(/"suggestions"\s*:\s*\[/);
  const ab = feld >= 0 ? text.indexOf('[', feld) + 1 : text.indexOf('[') + 1;
  const stufe = (v) => {
    const n = parseInt(v, 10);
    return Number.isFinite(n) ? Math.max(1, Math.min(5, n)) : 3;
  };
  const gesehen = new Set();
  const liste = ganzeObjekte(text, ab).map((s) => ({
    type: VORSCHLAG_TYPEN.has(String(s.type || '').trim()) ? String(s.type).trim() : 'verbesserung',
    category: VORSCHLAG_KATEGORIEN.has(String(s.category || '').trim()) ? String(s.category).trim() : 'other',
    title: String(s.title || '').trim().slice(0, 120),
    description: String(s.description || '').trim().slice(0, 600),
    reason: String(s.reason || '').trim().slice(0, 300),
    impact: stufe(s.impact),
    effort: stufe(s.effort),
  })).filter((s) => {
    const k = schluessel(s.title);
    if (!k || !s.description || gesehen.has(k)) return false;
    gesehen.add(k);
    return true;
  });
  if (!liste.length) return null;
  let themen = [];
  const t = text.match(/"learnedTopics"\s*:\s*(\[[^\]]*\])/);
  if (t) { try { themen = JSON.parse(t[1]).map((x) => String(x).trim()).filter(Boolean).slice(0, 5); } catch (_) { /* optional */ } }
  return { suggestions: liste, learnedTopics: themen };
}

/** Leaves out what exists already or is in progress. */
export function ohneBekannte(liste, bekannt) {
  const alt = new Set((bekannt || []).map((t) => schluessel(String(t).replace(/^\[[^\]]*\]\s*/, '').replace(/^(Neues Tool|Tool-Erweiterung): /, ''))));
  return liste.filter((s) => !alt.has(schluessel(s.title)));
}

/**
 * Two AIs at once, the first usable answer wins; if both fail, the next two.
 * With [mehrere] the answers of the first pair that delivers are combined, best
 * first. Returns { suggestions, learnedTopics, source } or { gruende }.
 */
export async function holeVorschlaege(env, sys, user, { bekannt = [], mehrere = false, ms = 25_000, gesamt = 75_000, kis } = {}) {
  kis ||= await kandidaten(env, { offen: true });
  const ende = Date.now() + gesamt;
  const gruende = [];
  const messages = [{ role: 'system', content: sys }, { role: 'user', content: user }];
  const frage = async (ki) => {
    try {
      const gelesen = liesVorschlaege(await frageEine(ki, messages, { ms, maxTokens: 2500, temperature: 0.9 }));
      const neu = gelesen ? ohneBekannte(gelesen.suggestions, bekannt) : [];
      if (!neu.length) throw new Error(gelesen ? 'nur schon Bekanntes' : 'Antwort unbrauchbar');
      return { suggestions: neu, learnedTopics: gelesen.learnedTopics, source: ki.name };
    } catch (e) {
      gruende.push(`${ki.name}: ${e.grund || e.message}`);
      throw e;
    }
  };
  for (let i = 0; i < kis.length && Date.now() < ende; i += 2) {
    const paar = kis.slice(i, i + 2).map(frage);
    if (mehrere) {
      const gut = (await Promise.allSettled(paar)).filter((p) => p.status === 'fulfilled').map((p) => p.value);
      if (!gut.length) continue;
      const beste = gut.flatMap((g) => g.suggestions).sort((a, b) => (b.impact * 2 - b.effort) - (a.impact * 2 - a.effort));
      return { suggestions: ohneDoppelte(beste).slice(0, 5), learnedTopics: gut[0].learnedTopics, source: gut.length > 1 ? 'voting' : gut[0].source };
    }
    const erste = await Promise.any(paar).catch(() => null);
    if (erste) return { ...erste, suggestions: erste.suggestions.slice(0, 5) };
  }
  return { gruende: [...new Set(gruende)] };
}

function ohneDoppelte(liste) {
  const gesehen = new Set();
  return liste.filter((s) => !gesehen.has(schluessel(s.title)) && gesehen.add(schluessel(s.title)));
}
