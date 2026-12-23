// Interactive browsing in the private chat with the search bot: channel ->
// topic -> kind (videos, books, audio, pictures, texts) -> pages of ten links,
// all with buttons and without typing. Every reader gets their own message,
// so one person's taps never change what others see.
// Callback data (max 64 bytes): s | k:<kanal> | t:<kanal>:<thema> | a:<kanal>:<thema>:<art>:<seite>
// kanal 0-6 = channel, 9 = all channels; thema 0-11, 12 = without topic, 13 = all;
// art 0-4, 9 = all kinds.
import { SUPABASE_URL } from '../lib/http.js';

export const KANAL_LISTE = [
  ['weltenbibliothek', '📖 Hauptkanal'], ['ArchivWeltenBibliothek', '🎥 Videoarchiv'],
  ['weltenbibliothekbilder', '🖼 Bilder'], ['weltenbibliothekhoerbuch', '🎧 Hörbücher'],
  ['weltenbibliothekpdf', '📕 PDF-Bücher'], ['WeltenbibliothekWachauf', '🎙 Podcast'],
  ['Weltenbibliothekinfo', 'ℹ️ Info'],
];
export const THEMA_LISTE = [
  ['Spiritualität', '🧠'], ['Hermetik', '🧘'], ['Religion', '⚜️'], ['Hochkulturen', '🔱'], ['Archäologie', '💀'],
  ['Geschichte', '📜'], ['Erde', '🌍'], ['FreieEnergie', '⚡'], ['Kosmos', '🟢'], ['Gesundheit', '💚'],
  ['Macht', '🔥'], ['Recht', '⚖️'],
];
export const ART_LISTE = [
  ['video', '🎥 Videos'], ['pdf', '📕 Bücher'], ['audio', '🎧 Hörbücher & Audio'], ['bild', '🖼 Bilder'],
  ['text', '📄 Texte'],
];
const ALLE = 9;
const OHNE = 12;
const JEDES = 13;
const PRO_SEITE = 10;

const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const btn = (text, data) => ({ text, callback_data: data });
const reihen = (k, je = 2) => Array.from({ length: Math.ceil(k.length / je) }, (_, i) => k.slice(i * je, i * je + je));
const kanalName = (ki) => (ki === ALLE ? '🗂 Alle Kanäle' : KANAL_LISTE[ki][1]);
const themaName = (ti) => (ti === OHNE ? '📚 Ohne Thema' : ti === JEDES ? '📚 Alle Themen' : `${THEMA_LISTE[ti][1]} ${THEMA_LISTE[ti][0]}`);

/** Parses callback data; null for anything unexpected. */
export function lies(data) {
  const m = String(data ?? '').match(/^(s|k|t|a)(?::(\d{1,2}))?(?::(\d{1,2}))?(?::(\d))?(?::(\d{1,3}))?$/);
  if (!m) return null;
  const [, art, k, t, a, s] = m;
  const ki = k === undefined ? null : Number(k);
  const ti = t === undefined ? null : Number(t);
  const okK = (x) => x === ALLE || (x >= 0 && x < KANAL_LISTE.length);
  const okT = (x) => x === OHNE || x === JEDES || (x >= 0 && x < THEMA_LISTE.length);
  if (art === 's') return { art };
  if (art === 'k' && okK(ki) && ti === null) return { art, ki };
  if (art === 't' && okK(ki) && okT(ti) && a === undefined) return { art, ki, ti };
  if (art === 'a' && okK(ki) && okT(ti) && a !== undefined && s !== undefined) {
    const ai = Number(a);
    if (ai === ALLE || ai < ART_LISTE.length) return { art, ki, ti, ai, seite: Number(s) };
  }
  return null;
}

/** '/start k3' from a channel menu opens that channel directly. */
export function startZiel(payload) {
  const m = String(payload ?? '').match(/^k(\d)$/);
  const ki = m ? Number(m[1]) : null;
  return ki !== null && ki < KANAL_LISTE.length ? { art: 'k', ki } : { art: 's' };
}

function filter(rows, ki, ti, ai) {
  return rows.filter((r) => (ki === ALLE || r.kanal === KANAL_LISTE[ki][0])
    && (ti === JEDES || (ti === OHNE ? !(r.themen?.length) : r.themen?.includes(THEMA_LISTE[ti][0])))
    && (ai === ALLE || ai === undefined || r.art === ART_LISTE[ai][0]));
}

export function startSeite() {
  return {
    text: '🧭 <b>Stöbern in der Weltenbibliothek</b>\n━━━━━━━━━━━━━━\nWähle einen Kanal, dann ein Thema und die Art. '
      + 'Jeder Titel öffnet direkt den Beitrag.\n\n<i>Lieber suchen? Schreib /suche und ein Stichwort.</i>',
    keyboard: [...reihen(KANAL_LISTE.map(([, n], i) => btn(n, `k:${i}`))), [btn('🗂 Alle Kanäle zusammen', `k:${ALLE}`)]],
  };
}

export function kanalSeite(rows, ki) {
  const eigene = filter(rows, ki, JEDES);
  const knoepfe = THEMA_LISTE.map(([t, e], i) => [i, `${e} ${t}`, eigene.filter((r) => r.themen?.includes(t)).length])
    .filter(([, , n]) => n > 0).map(([i, label, n]) => btn(`${label} · ${n}`, `t:${ki}:${i}`));
  const ohne = eigene.filter((r) => !(r.themen?.length)).length;
  if (ohne) knoepfe.push(btn(`📚 Ohne Thema · ${ohne}`, `t:${ki}:${OHNE}`));
  return {
    text: `${esc(kanalName(ki))}\n━━━━━━━━━━━━━━\n<b>${eigene.length} Beiträge.</b> Wähle ein Thema 👇`,
    keyboard: [...reihen(knoepfe), [btn(`📚 Alles A–Z · ${eigene.length}`, `t:${ki}:${JEDES}`)], [btn('🏠 Start', 's')]],
  };
}

export function themaSeite(rows, ki, ti) {
  const liste = filter(rows, ki, ti);
  const arten = ART_LISTE.map(([a, label], i) => [i, label, liste.filter((r) => r.art === a).length])
    .filter(([, , n]) => n > 0);
  // Only one kind: straight to the list.
  if (arten.length === 1) return listenSeite(rows, ki, ti, arten[0][0], 0);
  return {
    text: `${esc(kanalName(ki))} › ${esc(themaName(ti))}\n━━━━━━━━━━━━━━\n<b>${liste.length} Beiträge.</b> Was möchtest du sehen? 👇`,
    keyboard: [...reihen(arten.map(([i, label, n]) => btn(`${label} · ${n}`, `a:${ki}:${ti}:${i}:0`))),
      [btn(`📚 Alles zusammen · ${liste.length}`, `a:${ki}:${ti}:${ALLE}:0`)],
      [btn('◀ Zurück', `k:${ki}`), btn('🏠 Start', 's')]],
  };
}

export function listenSeite(rows, ki, ti, ai, seite) {
  const liste = filter(rows, ki, ti, ai).sort((a, b) => sortTitel(a.titel).localeCompare(sortTitel(b.titel), 'de'));
  const seiten = Math.max(1, Math.ceil(liste.length / PRO_SEITE));
  const s = Math.min(Math.max(0, seite), seiten - 1);
  const icon = Object.fromEntries(ART_LISTE.map(([a, l]) => [a, l.split(' ')[0]]));
  const zeilen = liste.slice(s * PRO_SEITE, (s + 1) * PRO_SEITE).map((r) => {
    const wo = ki === ALLE ? ` · <i>${esc(KANAL_LISTE.find(([k]) => k === r.kanal)?.[1] ?? r.kanal)}</i>` : '';
    return `${icon[r.art] ?? '📄'} <a href="https://t.me/${r.kanal}/${r.msg_id}">${esc(r.titel)}</a>${wo}`;
  });
  const artName = ai === ALLE ? 'Alles' : ART_LISTE[ai][1];
  const nav = [];
  if (s > 0) nav.push(btn('◀', `a:${ki}:${ti}:${ai}:${s - 1}`));
  nav.push(btn(`${s + 1} / ${seiten}`, `a:${ki}:${ti}:${ai}:${s}`));
  if (s < seiten - 1) nav.push(btn('▶', `a:${ki}:${ti}:${ai}:${s + 1}`));
  const spruenge = [];
  if (seiten > 5) {
    for (const z of [0, Math.floor(seiten / 4), Math.floor(seiten / 2), Math.floor((3 * seiten) / 4), seiten - 1]) {
      if (z !== s && !spruenge.some((b) => b.callback_data.endsWith(`:${z}`))) spruenge.push(btn(`${z + 1}`, `a:${ki}:${ti}:${ai}:${z}`));
    }
  }
  return {
    text: `${esc(kanalName(ki))} › ${esc(themaName(ti))} › ${esc(artName)}\n━━━━━━━━━━━━━━\n`
      + (zeilen.length ? `<blockquote>${zeilen.join('\n')}</blockquote>` : 'Hier ist noch nichts.')
      + `\n<i>${liste.length} Beiträge · A–Z · Seite ${s + 1} von ${seiten}</i>`,
    keyboard: [nav, ...(spruenge.length ? [spruenge] : []), [btn('◀ Zurück', `t:${ki}:${ti}`), btn('🏠 Start', 's')]],
  };
}

function sortTitel(t) {
  return String(t).normalize('NFKD').replace(/[^\p{L}\p{N} ]/gu, '').trim().toLowerCase();
}

export function seiteFuer(ziel, rows) {
  if (ziel.art === 'k') return kanalSeite(rows, ziel.ki);
  if (ziel.art === 't') return themaSeite(rows, ziel.ki, ziel.ti);
  if (ziel.art === 'a') return listenSeite(rows, ziel.ki, ziel.ti, ziel.ai, ziel.seite);
  return startSeite();
}

// The index changes once a week; ten minutes of caching per worker is plenty.
let cache = { zeit: 0, rows: null };
export async function alleZeilen(env) {
  if (cache.rows && Date.now() - cache.zeit < 600_000) return cache.rows;
  const key = env.SUPABASE_ANON_KEY || '';
  const rows = [];
  for (let off = 0; off < 20000; off += 1000) {
    const res = await fetch(`${SUPABASE_URL}/rest/v1/telegram_beitraege?select=kanal,msg_id,titel,themen,art`
      + `&order=kanal,msg_id&limit=1000&offset=${off}`, { headers: { apikey: key, Authorization: `Bearer ${key}` } });
    if (!res.ok) throw new Error(`index ${res.status}`);
    const teil = await res.json();
    rows.push(...teil);
    if (teil.length < 1000) break;
  }
  cache = { zeit: Date.now(), rows };
  return rows;
}

export function _cacheLeeren() {
  cache = { zeit: 0, rows: null };
}
