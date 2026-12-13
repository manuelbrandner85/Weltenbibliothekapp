// Pure helpers: everything the admin reads is everyday German. No network, no
// files, covered by klartext.test.mjs.

const AREAS = [
  [/^(test_shots|build\/shots)\//, 'Vorschaubilder'],
  [/^(test|workers\/[^/]+\.test)/, 'Tests'],
  [/^supabase\//, 'Datenbank'],
  [/^workers\//, 'Server'],
  [/^android\//, 'Android-Teil'],
  [/^\.github\//, 'Bauablauf'],
  [/^assets\//, 'Bilder und Texte'],
  [/^lib\/.*(werkstatt|godmode)/, 'Werkstatt'],
  [/^lib\/.*admin/, 'Verwaltung'],
  [/^lib\/.*(live|stream)/, 'Livestream'],
  [/^lib\/.*chat/, 'Chat'],
  [/^lib\/.*(profil|avatar)/, 'Profil'],
  [/^lib\/.*(suche|search)/, 'Suche'],
  [/^lib\/.*(wissen|bibliothek|buch|buecher|library)/, 'Bibliothek'],
  [/^lib\/.*materie/, 'Welt Materie'],
  [/^lib\/.*energie/, 'Welt Energie'],
  [/^lib\/.*vorhang/, 'Welt Vorhang'],
  [/^lib\/.*ursprung/, 'Welt Ursprung'],
  [/^lib\/services\//, 'Funktionen im Hintergrund'],
  [/^lib\/widgets\//, 'Bausteine der Oberfläche'],
];

/** Everyday name of the place a file belongs to. */
export function bereich(file, root = '') {
  let p = String(file || '').replace(/\\/g, '/');
  if (root && p.startsWith(root)) p = p.slice(root.length);
  p = p.replace(/^\/+/, '');
  for (const [re, name] of AREAS) if (re.test(p)) return name;
  return 'App';
}

/** What a tool call means for the admin, or null when it is not worth a line. */
export function taetigkeit(tool, input = {}, root = '') {
  const path = String(input.file_path || input.path || input.notebook_path || '').replace(/\\/g, '/');
  if (path.includes('.werkstatt/')) return null;
  const detail = (s) => String(s || '').replace(root, '').replace(/\s+/g, ' ').trim().slice(0, 200);
  switch (tool) {
    case 'Read':
      return { text: `Sieht sich an: ${bereich(path, root)}`, detail: detail(path) };
    case 'Grep':
    case 'Glob':
      return { text: `Sucht in: ${bereich(path || input.glob || input.pattern, root)}`, detail: detail(input.pattern) };
    case 'Edit':
    case 'MultiEdit':
    case 'Write':
      return { text: `Ändert: ${bereich(path, root)}`, detail: detail(path) };
    case 'Bash': {
      const c = String(input.command || '');
      const d = detail(c);
      if (/flutter test[^|;&]*test_shots/.test(c)) return { text: 'Macht Vorschaubilder', detail: d };
      if (/flutter test|node --test/.test(c)) return { text: 'Lässt die Tests laufen', detail: d };
      if (/flutter analyze|check_dart_records/.test(c)) return { text: 'Sucht nach Fehlern im Code', detail: d };
      if (/git commit/.test(c)) return { text: 'Sichert den Zwischenstand', detail: '' };
      return null;
    }
    default:
      return null;
  }
}

const TECH = /[`{}<>;=]|\b(lib|test|test_shots|workers|supabase|assets|docs)\/|\.(dart|m?js|sql|ya?ml|json|png|sh|py)\b|\b\w+_\w+|\b(grep|commit\w*|branch\w*|merge\w*|widget\w*|null|refactor\w*|import\w*|endpoint\w*|migration\w*|parser|callback\w*|json|diff|repo)\b/i;
const CAMEL = /\b([a-zäöü]+[A-Z]\w*|[A-Z][a-z0-9]+[A-Z]\w+)/;

/**
 * Turns what Claude writes into at most three plain sentences. Sentences with
 * file names or code are dropped; '' means nothing is left to show.
 */
export function klartext(raw, max = 320) {
  const text = String(raw || '')
    .replace(/```[\s\S]*?```/g, ' ')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/^#+\s*/gm, '')
    .replace(/^\s*[-*]\s+/gm, '')
    .replace(/\*\*|__/g, '')
    .replace(/[ \t]+/g, ' ');
  const sentences = text.split(/\n+/).flatMap((l) => l.split(/(?<=[^\d\s.]{2}[.!?:])\s+/));
  const keep = [];
  let length = 0;
  for (const s of sentences.map((x) => x.trim())) {
    // A small first letter is the rest of a sentence whose start was dropped.
    if (s.length < 4 || /^[a-zäöü]/.test(s) || CAMEL.test(s) || TECH.test(s)) continue;
    if (length + s.length > max || keep.length >= 3) break;
    keep.push(s.replace(/:$/, '.'));
    length += s.length + 1;
  }
  return keep.join(' ');
}

/** Plain text of a longer answer: keeps everything except markup and code. */
export function ohneMarkup(raw, max = 2400) {
  return String(raw || '')
    .replace(/```[\s\S]*?```/g, '')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/^#+\s*/gm, '')
    .replace(/\*\*|__|`/g, '')
    .replace(/\n{3,}/g, '\n\n')
    .trim()
    .slice(0, max);
}

const str = (v, n) => String(v ?? '').replace(/\s+/g, ' ').trim().slice(0, n);

export function saubereFragen(raw) {
  const list = Array.isArray(raw) ? raw : [];
  return list.map((q) => {
    const vorschlag = str(q?.vorschlag || q?.suggestion, 300);
    const optionen = [...new Set((Array.isArray(q?.optionen) ? q.optionen : [])
      .map((o) => str(o, 160)).filter(Boolean))].slice(0, 4);
    if (optionen.length && vorschlag && !optionen.includes(vorschlag)) optionen.unshift(vorschlag);
    return { frage: str(q?.frage || q?.question, 300), vorschlag: vorschlag || optionen[0] || '', optionen: optionen.slice(0, 4) };
  }).filter((q) => q.frage).slice(0, 6);
}

export function saubereSchritte(raw) {
  const ok = { fertig: 'fertig', done: 'fertig', completed: 'fertig', laeuft: 'laeuft', 'läuft': 'laeuft', in_progress: 'laeuft' };
  return (Array.isArray(raw) ? raw : []).map((s) => ({
    text: str(typeof s === 'string' ? s : s?.text, 160),
    status: ok[String(s?.status || '')] || 'offen',
  })).filter((s) => s.text).slice(0, 15);
}

export function saubereWuensche(raw) {
  const ok = new Set(['erledigt', 'teilweise', 'offen']);
  return (Array.isArray(raw) ? raw : []).map((w) => ({
    wunsch: str(typeof w === 'string' ? w : w?.wunsch, 240),
    status: ok.has(w?.status) ? w.status : 'offen',
    grund: str(w?.grund, 300),
    bild: str(w?.bild, 80),
  })).filter((w) => w.wunsch).slice(0, 20);
}

export function saubereAenderungen(raw) {
  return (Array.isArray(raw) ? raw : []).map((a) => ({
    titel: str(a?.titel, 120),
    vorher: str(a?.vorher, 400),
    jetzt: str(a?.jetzt, 400),
    wo: str(a?.wo, 200),
    bild: str(a?.bild, 80),
  })).filter((a) => a.titel && a.jetzt).slice(0, 12);
}

export function saubereTeile(raw) {
  const list = (Array.isArray(raw) ? raw : []).map((t) => ({
    titel: str(t?.titel, 120),
    auftrag: String(t?.auftrag || '').trim().slice(0, 2000),
  })).filter((t) => t.titel && t.auftrag).slice(0, 6);
  return list.length >= 2 ? list : [];
}

/** Build progress between 20 and 64 percent from the ticked steps. */
export function bauFortschritt(steps) {
  if (!steps.length) return 25;
  const done = steps.reduce((n, s) => n + (s.status === 'fertig' ? 1 : s.status === 'laeuft' ? 0.4 : 0), 0);
  return Math.round(20 + 44 * Math.min(1, done / steps.length));
}

/**
 * When the subscription limit stops a run: the time it opens again (Date), or
 * null when [result] is not a limit. [info] is the last rate_limit_event.
 */
export function abolimit(result, info, now = new Date()) {
  const text = String(result?.result || result?.error || '');
  const rejected = info?.status === 'rejected';
  if (!result?.is_error || !(rejected || /(hit|reached)[^.]{0,30}limit|usage limit|rate.?limit/i.test(text))) return null;
  const at = Number(info?.resetsAt || 0);
  const open = at ? new Date(at * (at < 1e12 ? 1000 : 1)) : null;
  const min = new Date(now.getTime() + 10 * 60_000);
  const max = new Date(now.getTime() + 8 * 24 * 3600_000);
  if (open && open > now && open < max) return new Date(Math.max(open.getTime() + 2 * 60_000, min.getTime()));
  return new Date(now.getTime() + 60 * 60_000);
}

/** True when Claude itself is away (server, network, sign-in), not the work wrong. */
export function nichtErreichbar(result) {
  return !!result?.is_error && /API Error|overloaded|internal server error|unable to connect|connection (error|refused)|fetch failed|ENOTFOUND|ECONN|socket hang up|timed? ?out|authenticat|invalid.{0,20}(token|credential)|oauth|not logged in|credit balance|\b(401|403|5\d\d)\b/i
    .test(String(result.result || result.error || ''));
}

/** One plain line when the subscription is nearly used up, else ''. */
export function abowarnung(info) {
  const p = Math.floor(Number(info?.utilization || 0) * 100);
  const at = Number(info?.resetsAt || 0);
  if (info?.status === 'rejected' || p < 90 || !at) return '';
  const art = info.rateLimitType === 'seven_day' ? 'Wochenlimit' : 'Limit';
  return `Dein Claude-Abo ist fast aufgebraucht: ${p} % vom ${art}. Neu wird es ${uhrzeit(at * 1000)}. Reicht es nicht, macht eine kostenlose KI weiter.`;
}

const TYPEN = ['bug', 'neuerung', 'erweiterung', 'verbesserung', 'performance', 'ux'];
const KATEGORIEN = ['ui_ux', 'feature', 'module', 'bugfix', 'performance', 'other'];
const WELTEN = ['materie', 'energie', 'vorhang', 'ursprung'];

/** Ideas for the app, only complete ones. */
export function saubereIdeen(liste) {
  const stufe = (v) => Math.max(1, Math.min(5, Math.round(Number(v)) || 3));
  const gesehen = new Set();
  return (Array.isArray(liste) ? liste : []).map((s) => ({
    world: WELTEN.includes(s?.world) ? s.world : '',
    type: TYPEN.includes(s?.type) ? s.type : 'verbesserung',
    category: KATEGORIEN.includes(s?.category) ? s.category : 'other',
    title: ohneMarkup(s?.title, 120), description: ohneMarkup(s?.description, 600), reason: ohneMarkup(s?.reason, 300),
    impact: stufe(s?.impact), effort: stufe(s?.effort),
  })).filter((s) => s.title && s.description && !gesehen.has(s.title.toLowerCase()) && gesehen.add(s.title.toLowerCase())).slice(0, 30);
}

export function uhrzeit(date) {
  const d = new Date(date);
  const f = (o) => new Intl.DateTimeFormat('de-DE', { timeZone: 'Europe/Berlin', ...o }).format(d);
  const time = f({ hour: '2-digit', minute: '2-digit' });
  const day = { day: '2-digit', month: '2-digit' };
  const today = new Intl.DateTimeFormat('de-DE', { timeZone: 'Europe/Berlin', ...day }).format(new Date());
  return f(day) === today ? `${time} Uhr` : `${f(day)} um ${time} Uhr`;
}
