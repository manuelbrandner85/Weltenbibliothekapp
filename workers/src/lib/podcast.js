// Podcast per world: prompt, script parsing and the fixed Weltenbibliothek
// mention. Pure functions, tested in workers/podcast.test.mjs.
// The speaker list must match tools/podcast/sprecher.json (the voices the
// GitHub workflow builds); the test checks that.

export const PODCAST_WELTEN = ['materie', 'energie', 'vorhang', 'ursprung'];
export const WELT_NAME = { materie: 'Materie', energie: 'Energie', vorhang: 'Vorhang', ursprung: 'Ursprung' };
export const SPRECHER = ['Lena', 'Jonas', 'Mira', 'Paul', 'Manuel', 'Trendonix'];
// The owner's own voice under two names. Its recording lives only in the
// private storage bucket "stimmen", never in this public repository.
export const EIGENE_STIMMEN = ['Manuel', 'Trendonix'];
export const FORMATE = {
  gespraech: 'ein lockeres Zwiegespräch, in dem sich die Sprecher Fragen stellen und abwechselnd erklären',
  interview: 'ein Interview: die erste Person fragt, die anderen antworten als gut vorbereitete Kenner',
  pro_contra: 'ein faires Pro und Contra: eine Seite stellt die Behauptungen vor, die andere die Gegenbelege, am Ende eine ruhige Einordnung',
  nachrichten: 'eine ruhige Nachrichtensendung mit kurzen Meldungen und einer kurzen Einordnung je Meldung',
  erzaehlung: 'eine ruhige Erzählung von einer einzigen Person, die die Hörer direkt anspricht und Schritt für Schritt erklärt',
};
export const WOERTER_JE_MINUTE = 130;
// Mood of a line; the voice uses a reference spoken in that mood (same timbre).
export const GEFUEHLE = ['neutral', 'freudig', 'lachend', 'schmunzelnd', 'ernst', 'nachdenklich', 'ueberrascht', 'ruhig'];
const GEFUEHL_WORT = { 'überrascht': 'ueberrascht', 'lacht': 'lachend', 'schmunzelt': 'schmunzelnd', 'froh': 'freudig', 'fröhlich': 'freudig' };
const ENGLISCH = /«([^«»]{1,60})»/g;
const MARKE = /weltenbibliothek/i;

/** Speaker names for an episode: 2 to 4 known names in the given order, or one own voice alone.
 *  Manuel and Trendonix are the same voice, so an episode has at most one of them. */
export function waehleSprecher(liste) {
  let eigen = false;
  const namen = (Array.isArray(liste) ? liste : [])
    .map((s) => String((s && s.name) || s || '').trim())
    .filter((n, i, a) => SPRECHER.includes(n) && a.indexOf(n) === i)
    .filter((n) => {
      if (!EIGENE_STIMMEN.includes(n)) return true;
      if (eigen) return false;
      eigen = true;
      return true;
    });
  if (namen.length === 1 && EIGENE_STIMMEN.includes(namen[0])) return namen;
  return namen.length >= 2 ? namen.slice(0, 4) : SPRECHER.slice(0, 2);
}

/** Format that fits the speakers: one voice alone always tells, never talks to itself. */
export function passendesFormat(format, sprecher) {
  if (sprecher.length === 1) return 'erzaehlung';
  return FORMATE[format] && format !== 'erzaehlung' ? format : 'gespraech';
}

/** Cleans admin input for sources: links (http/https) and pasted texts. */
export function bereinigeQuellen(liste) {
  return (Array.isArray(liste) ? liste : [])
    .map((q) => {
      const art = q && q.art === 'text' ? 'text' : 'link';
      const wert = String((q && q.wert) || '').trim();
      if (!wert) return null;
      if (art === 'link') {
        if (!/^https?:\/\/[^\s]{3,}$/i.test(wert) || wert.length > 600) return null;
        return { art, wert, titel: String((q && q.titel) || '').slice(0, 160) };
      }
      return { art, wert: wert.slice(0, 12000), titel: String((q && q.titel) || wert.split('\n')[0]).slice(0, 160) };
    })
    .filter(Boolean)
    .slice(0, 8);
}

/** Plain text out of an HTML page, without scripts, styles and tags. */
export function htmlZuText(html) {
  return String(html || '')
    .replace(/<(script|style|noscript|nav|footer|header)[\s\S]*?<\/\1>/gi, ' ')
    .replace(/<br\s*\/?>|<\/p>|<\/h\d>|<\/li>/gi, '\n')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/g, ' ').replace(/&amp;/g, '&').replace(/&quot;/g, '"')
    .replace(/&#39;|&apos;/g, "'").replace(/&lt;/g, '<').replace(/&gt;/g, '>')
    .replace(/[ \t]+/g, ' ')
    .replace(/\n\s*\n+/g, '\n')
    .trim();
}

/** The chat messages that ask an AI for the script. */
export function baueSkriptAnfrage({ welt, thema, folge, format, minuten, ton, sprecher, quellenText, vorher, naechstes }) {
  const woerter = Math.round(minuten * WOERTER_JE_MINUTE);
  const weltName = WELT_NAME[welt] || welt;
  const sendung = `Podcast der Weltenbibliothek, Welt ${weltName}`;
  const vorstellen = sprecher.length > 1
    ? 'die Sprecher stellen sich mit Namen vor'
    : `${sprecher[0]} stellt sich mit Namen vor`;
  // Like a professional show: a hook before the greeting, then the intro.
  const haken = 'Beginne mit einem Aufhänger: ein bis zwei Sätze mit einer überraschenden Frage oder Tatsache ' +
    'zum Thema, noch vor der Begrüßung. Danach ';
  const einstieg = folge <= 1
    ? `Das ist Folge 1 zum Thema "${thema}". ${haken}das Intro wie bei einem typischen Podcast: ${sprecher[0]} ` +
      `begrüßt die Hörer herzlich beim ${sendung}, ${vorstellen}, dann ein kurzer Überblick, worum es geht. ` +
      'Es ist die erste Folge: sag nie „weitere Folge“, „neue Folge“, „willkommen zurück“ oder „wie letztes Mal“.'
    : `Das ist Folge ${folge} zum Thema "${thema}". ${haken}„Willkommen zurück beim ${sendung}“, Folge ${folge}; ` +
      'die Sprecher begrüßen sich und die Hörer kurz, ohne sich lange vorzustellen. Dann ein Rückblick auf die letzte ' +
      'Folge in zwei bis drei Sätzen' + (vorher ? ` ("${vorher.titel}": ${vorher.zusammenfassung})` : '') +
      '. Danach ein Überblick, worum es in dieser Folge geht.';
  const schluss = 'Zum Schluss eine kurze Zusammenfassung der wichtigsten Punkte, dann ein Ausblick' +
    (naechstes ? ` auf die nächste Folge: ${naechstes}` : ' darauf, wie es in der Reihe weitergeht') +
    '. Die letzte Zeile sagt ausdrücklich, dass das ein Podcast der Weltenbibliothek war, und verabschiedet sich herzlich.';
  const system = [
    'Du schreibst Skripte für den Podcast der Weltenbibliothek wie ein erfahrener Podcast-Autor. Sprache: Deutsch,',
    'natürlich gesprochen, kurze Sätze, wie echte Menschen reden, mit kleinen Rückfragen, Reaktionen und Übergängen',
    'zwischen den Abschnitten; ein roter Faden von Anfang bis Ende. Keine Regieanweisungen, keine Geräusche, keine Musik,',
    'keine Klammern, keine Emojis, kein Markdown. Zahlen und Jahreszahlen so, wie man sie spricht.',
    'Die Sprecher klingen wie echte Menschen mit Gefühl: sie freuen sich, lachen kurz („Haha, ja genau!“), schmunzeln,',
    'staunen („Oh, wirklich?“), werden ernst oder nachdenklich („Hm, das ist schwierig.“), wenn es passt; nicht übertrieben.',
    'Schreib hinter den Namen in eckigen Klammern das Gefühl der Zeile, eines von: ' + GEFUEHLE.join(', ') + '.',
    'Setz jedes englische Wort und jeden englischen Namen in «» (zum Beispiel «Deep State», «Area 51»), deutsche Wörter nie.',
    'Halte dich an die Quellen. Erfinde keine Zitate, Zahlen oder Namen. Was unsicher oder umstritten ist, sag ehrlich so.',
    'Stelle Behauptungen als Behauptungen dar und nenne, was dafür und was dagegen spricht. Keine Urteile über Gruppen von Menschen.',
  ].join(' ');
  const user = [
    `Format: ${FORMATE[format] || FORMATE.gespraech}.`,
    `Ton: ${ton || 'ruhig'}. Länge: etwa ${woerter} Wörter (rund ${minuten} Minuten).`,
    `Sprecher: ${sprecher.join(', ')}. Jede Zeile beginnt mit dem Namen, dem Gefühl und einem Doppelpunkt, zum Beispiel "${sprecher[0]} [freudig]: ...".` +
      (sprecher.length === 1 ? ' Schreib jeden Absatz als eigene Zeile mit dem Namen davor, mindestens acht Zeilen.' : ''),
    einstieg,
    schluss,
    'Antworte genau so:',
    'TITEL: <kurzer Titel der Folge>',
    'ZUSAMMENFASSUNG: <zwei bis drei Sätze für die Shownotes>',
    'SKRIPT:',
    `${sprecher[0]} [freudig]: ...`,
    `${sprecher[1] || sprecher[0]} [neutral]: ...`,
    '',
    'Quellen:',
    quellenText || '(keine Quellen angegeben, bleib bei gesichertem Allgemeinwissen)',
  ].join('\n');
  return [{ role: 'system', content: system }, { role: 'user', content: user }];
}

const ohneZierrat = (t) => String(t || '')
  .replace(/\*\*|__|`/g, '')
  .replace(/\[[^\]]*\]|\([^)]*(lacht|pause|musik|seufzt|räuspert)[^)]*\)/gi, '')
  .replace(/\s+/g, ' ')
  .trim();

/** Parses the AI answer into {titel, zusammenfassung, zeilen:[{sprecher, text}]}; null if unusable. */
export function leseSkript(text, sprecher) {
  const namen = sprecher.map((n) => n.toLowerCase());
  let titel = '', zusammenfassung = '';
  const zeilen = [];
  for (const roh of String(text || '').split('\n')) {
    const z = roh.replace(/^[\s>*#-]+/, '').trim();
    if (!z) continue;
    const t = z.match(/^titel\s*:\s*(.+)$/i);
    if (t) { titel = ohneZierrat(t[1]).replace(/^["„]|["“]$/g, ''); continue; }
    const s = z.match(/^zusammenfassung\s*:\s*(.+)$/i);
    if (s) { zusammenfassung = ohneZierrat(s[1]); continue; }
    if (/^skript\s*:?\s*$/i.test(z)) continue;
    const m = z.match(/^\**([A-Za-zÄÖÜäöüß]+)\**\s*(?:[[(]\s*([A-Za-zÄÖÜäöüß]+)\s*[\])])?\s*:\s*(.*)$/);
    if (m && namen.includes(m[1].toLowerCase())) {
      const wer = sprecher[namen.indexOf(m[1].toLowerCase())];
      const satz = ohneZierrat(m[3]);
      if (satz) zeilen.push({ sprecher: wer, text: satz, gefuehl: gefuehl(m[2]) });
      continue;
    }
    if (zeilen.length) {
      const satz = ohneZierrat(z);
      if (satz) zeilen[zeilen.length - 1].text += ` ${satz}`;
    }
  }
  if (zeilen.length < (sprecher.length === 1 ? 3 : 6)) return null;
  return { titel: titel.slice(0, 160), zusammenfassung: zusammenfassung.slice(0, 2000), zeilen: zeilen.slice(0, 400) };
}

/** Known mood or 'neutral'. */
export function gefuehl(wort) {
  const w = String(wort || '').trim().toLowerCase();
  const g = GEFUEHL_WORT[w] || w.replace('ü', 'ue');
  return GEFUEHLE.includes(g) ? g : 'neutral';
}

/** English terms marked with «» in the script lines, each once. */
export function englischeBegriffe(zeilen) {
  const set = new Set();
  for (const z of zeilen || []) for (const m of String(z.text || '').matchAll(ENGLISCH)) set.add(m[1].trim());
  return [...set];
}

/** Asks an AI how a German speaker writes the correct English pronunciation of each term. */
export function ausspracheAnfrage(begriffe) {
  return [
    { role: 'system', content: 'Du hilfst einer deutschen Sprachausgabe. Für jeden englischen Begriff schreibst du, wie man ' +
      'ihn mit deutschen Buchstaben schreiben muss, damit ein deutscher Sprecher ihn korrekt englisch ausspricht ' +
      '(zum Beispiel "Deep State" -> "Diep Steit", "Area 51" -> "Äria fifti-wan", "Mind Control" -> "Maind Kontroul"). ' +
      'Zahlen in einem englischen Begriff ebenfalls englisch. ' +
      'Antworte nur mit JSON: {"Begriff": "Lautschrift"}.' },
    { role: 'user', content: JSON.stringify(begriffe) },
  ];
}

/** Reads the pronunciation answer; keeps only asked terms with a plain spelling. */
export function leseAussprache(text, begriffe) {
  const s = String(text || '');
  const a = s.indexOf('{'), b = s.lastIndexOf('}');
  if (a < 0 || b <= a) return null;
  let j;
  try { j = JSON.parse(s.slice(a, b + 1)); } catch (_) { return null; }
  const out = {};
  for (const t of begriffe) {
    const v = String(j[t] || '').trim();
    if (v && v.length <= 120 && /^[\p{L}\p{N} .,'-]+$/u.test(v)) out[t] = v;
  }
  return Object.keys(out).length ? out : null;
}

/** Puts the spoken form of the marked English terms on each line ("aussprache"). */
export function mitAussprache(zeilen, karte) {
  return (zeilen || []).map((z) => {
    const eigene = {};
    for (const m of String(z.text || '').matchAll(ENGLISCH)) {
      const t = m[1].trim();
      if (karte && karte[t]) eigene[t] = karte[t];
    }
    const { aussprache, ...rest } = z;
    return Object.keys(eigene).length ? { ...rest, aussprache: eigene } : rest;
  });
}

/** Guarantees that intro and outro name the Weltenbibliothek. */
export function mitMarke(zeilen, welt, sprecher) {
  const liste = (Array.isArray(zeilen) ? zeilen : []).filter((z) => z && String(z.text || '').trim());
  const weltName = WELT_NAME[welt] || welt;
  const erster = sprecher[0] || SPRECHER[0];
  const vorn = liste.slice(0, 2).some((z) => MARKE.test(z.text));
  const hinten = liste.slice(-2).some((z) => MARKE.test(z.text));
  const neu = [...liste];
  if (!vorn) neu.unshift({ sprecher: erster, text: `Willkommen beim Podcast der Weltenbibliothek, Welt ${weltName}.` });
  if (!hinten) neu.push({ sprecher: erster, text: 'Das war ein Podcast der Weltenbibliothek. Danke fürs Zuhören und bis zum nächsten Mal.' });
  return neu;
}

/** Validates an edited script from the admin screen. */
export function pruefeSkript(zeilen, sprecher) {
  if (!Array.isArray(zeilen) || zeilen.length < 2 || zeilen.length > 400) return null;
  const out = [];
  for (const z of zeilen) {
    const wer = String((z && z.sprecher) || '').trim();
    const text = ohneZierrat(z && z.text).slice(0, 1500);
    if (!sprecher.includes(wer) || !text) return null;
    out.push({ sprecher: wer, text, gefuehl: gefuehl(z && z.gefuehl) });
  }
  return out;
}

/** Rough spoken length in seconds. */
export function geschaetzteDauer(zeilen) {
  const woerter = (zeilen || []).reduce((n, z) => n + String(z.text || '').split(/\s+/).filter(Boolean).length, 0);
  return Math.round((woerter / WOERTER_JE_MINUTE) * 60);
}
