// Symbol lexicon, live part: looks up symbols beyond the curated list in the
// app. Wikidata + German Wikipedia + Wikimedia Commons, keyless.
// Errors are answered with HTTP 200 and a German `error`.
import { NO_MATCH } from '../lib/dispatch.js';
import { jsonResponse } from '../lib/http.js';
import { fetchSource, stripHtml } from '../lib/research.js';
import { decodeEntities, shorten } from './planet.js';

const WD = 'https://www.wikidata.org/w/api.php';
const COMMONS = 'https://commons.wikimedia.org/w/api.php';
const SPARQL = 'https://query.wikidata.org/sparql';
const HOUR = 3600;
const DAY = 24 * HOUR;
const PAGE_SIZE = 12;
const MAX_PAGE = 20;
const enc = encodeURIComponent;

// Wikidata classes whose members are symbols.
export const SYMBOL_CLASSES = [
  'Q80071', // symbol
  'Q60469796', // religious symbol
  'Q112210956', // Christian symbol
  'Q1721663', // political symbol
  'Q1128637', // national symbol
  'Q3174349', // astrological symbol
  'Q2451472', // alchemical symbol
  'Q97138972', // Adinkra symbol
  'Q40099685', // emblem
  'Q1079693', // national emblem
  'Q645466', // state coat of arms
  'Q14659', // coat of arms
  'Q14660', // flag
  'Q552345', // insignia
  'Q336533', // badge
  'Q162919', // seal
  'Q16553805', // heraldic cross
  'Q350945', // heraldic animal
  'Q18408740', // heraldic bird
  'Q19847385', // rune letter
  'Q193762', // hieroglyph
  'Q65618976', // Egyptian hieroglyph
  'Q52827', // pictogram
  'Q308229', // currency symbol
  'Q16639010', // hand sign
  'Q371174', // gesture
  'Q131557', // amulet
  'Q1532771', // good luck charm
  'Q1758446', // sigil
  'Q335261', // ornament
  'Q1795024', // zodiac sign
  'Q2239243', // legendary creature
  'Q1134657', // christogram
  'Q170285', // traffic sign
  'Q2019180', // warning sign
];
const CLASS_SET = new Set(SYMBOL_CLASSES);
const SYMBOL_WORDS = /\b(symbol|zeichen|emblem|sinnbild|wappen|rune|amulett|talisman|gl[üu]cksbringer|hieroglyph|siegel|ornament|kreuz|piktogramm|fabelwesen|geste|abzeichen|sign|glyph|charm|insigni)|symbol\b|zeichen\b/i;

// Things a name search finds that are never the symbol itself.
const NOT_A_SYMBOL = /\b(familienname|vorname|film|album|lied|roman|band|computerspiel|videospiel|fernsehserie|episode|folge von|gem[äa]lde|zeitschrift|unternehmen|schiff|gemeinde|ort in|asteroid|wikimedia|unicode|begriffskl[äa]rung|family name|given name|song|novel|painting|village|municipality|scientific article|wissenschaftlicher artikel|unicodeblock|marke|satellit\w*|familie|begriff aus der \w+technik|\w*zeitschrift|\w*satelliten?)\b/i;

// ── Signs of banned organisations: text yes, picture never (§ 86a StGB) ─────

const BANNED_IDS = new Set([
  'Q7318', 'Q7319', 'Q7320', // Nazi Germany, Nazi era, NSDAP
  'Q44687', 'Q150793', 'Q38791', 'Q312204', 'Q159522', 'Q699538', // SS, SA, Hitler Youth, SS-Totenkopf, SS ring
  'Q1073388', 'Q2079999', 'Q11284655', 'Q45513', 'Q1569933', // flag, Nazi symbols, swastika, armband
  'Q69264', 'Q320451', 'Q1753856', // Black Sun, Sig rune, Wolfsangel
  'Q138603443', 'Q607100', 'Q937662', // hate symbol, Blood and Honour, Combat 18
  'Q2429253', 'Q17622301', 'Q4118862', 'Q1980010', // Islamic State, its flag, black banner, Hezbollah flag
]);
const BANNED_WORDS = /hakenkreuz|swasti[kc]a|svastika|sauwastika|tetraskelion|schutzstaffel|waffen[- _]?ss|ss[- _]?(runen?|runes?|totenkopf|division|bolts)|siegrune|sigrune|nsdap|nazi|nationalsozial|national[ _]socialis|third[ _]reich|drittes[ _]reich|hitler|sturmabteilung|reichsadler|reichskriegsflagge|wolfsangel|odal[- _]?rune|othala|odalrune|wiking[- _]?jugend|white[ _]power|blood[ _](and|&)[ _]hono|combat[ _]18|ku[ _-]?klux|islamischer[ _]staat|islamic[ _]state|\bisis[ _](flag|flagge)|\bisil\b|hisbollah|hezbollah|hizb|hamas|\bpkk\b|(1933|1935)\s?[-–]\s?1945/i;

// Names that also mean harmless things: enough to drop a file, not to label an entry.
const BANNED_FILE = /black[ _]?sun|schwarze[ _]sonne|totenkopf|runic[ _]?ss|celtic[ _]cross[ _](flag|white)/i;

// True when a picture of this entry must not be shown.
export function isBanned(entity, ...texts) {
  if (texts.some((t) => t && BANNED_WORDS.test(String(t)))) return true;
  if (!entity) return false;
  if (BANNED_IDS.has(entity.id)) return true;
  for (const list of Object.values(entity.claims || {})) {
    for (const c of list) {
      const v = c.mainsnak?.datavalue?.value;
      if (v && typeof v === 'object' && BANNED_IDS.has(v.id)) return true;
    }
  }
  return false;
}

export const BAN_NOTE = 'Dieses Zeichen steht im Zusammenhang mit einer verbotenen Organisation oder kann so verwendet werden. '
  + 'Nach § 86a StGB kann es in Deutschland strafbar sein, solche Kennzeichen öffentlich zu zeigen. Ausgenommen sind unter anderem Aufklärung, Kunst und Wissenschaft. '
  + 'Wir zeigen es deshalb nicht als Bild.';

// ── Input ───────────────────────────────────────────────────────────────────

export function validateSearch(params) {
  const q = (params.get('q') || '').replace(/\s+/g, ' ').trim();
  if (q.length < 2) return { error: 'Bitte mindestens zwei Zeichen eingeben.' };
  if (q.length > 80) return { error: 'Der Suchbegriff ist zu lang (höchstens 80 Zeichen).' };
  if (!/^[\p{L}\p{M}\p{N}\p{S} .,'’&()/\-–!+]+$/u.test(q) || /[<>|=~^`]/.test(q)) {
    return { error: 'Der Suchbegriff enthält ungültige Zeichen.' };
  }
  const raw = params.get('seite');
  let seite = 1;
  if (raw !== null && raw !== '') {
    if (!/^\d{1,2}$/.test(raw) || Number(raw) < 1 || Number(raw) > MAX_PAGE) {
      return { error: `Die Seite muss zwischen 1 und ${MAX_PAGE} liegen.` };
    }
    seite = Number(raw);
  }
  return { q, seite };
}

export function validateQid(raw) {
  const s = String(raw ?? '').trim();
  return /^Q[1-9]\d{0,11}$/.test(s) ? s : null;
}

// ── Wikidata ────────────────────────────────────────────────────────────────

const german = (m) => m?.de?.value || '';
const text = (m) => m?.de?.value || m?.en?.value || m?.mul?.value || '';
const claimValues = (entity, p) => (entity?.claims?.[p] || [])
  .filter((c) => c.rank !== 'deprecated').map((c) => c.mainsnak?.datavalue?.value).filter(Boolean);
export const classesOf = (entity) => claimValues(entity, 'P31').map((v) => v.id).filter(Boolean);

// The file that shows the symbol. Logos (P154) are left out on purpose.
export function pictureFile(entity) {
  for (const p of ['P18', 'P94', 'P41', 'P158', 'P2910', 'P8972']) {
    const v = claimValues(entity, p)[0];
    if (typeof v === 'string' && /\.(svg|png|jpe?g|gif|tiff?|webp)$/i.test(v)) return v;
  }
  return '';
}

async function loadEntities(ids, props) {
  const out = new Map();
  for (let i = 0; i < ids.length; i += 50) {
    const d = await fetchSource(
      `${WD}?action=wbgetentities&format=json&languages=de|en|mul&props=${enc(props)}&ids=${ids.slice(i, i + 50).join('|')}`,
      { timeout: 9000, ttl: DAY },
    );
    for (const [id, e] of Object.entries(d?.entities || {})) if (e && !('missing' in e)) out.set(id, e);
  }
  return out;
}

// Which of these classes lie below "symbol"? SPARQL is often slow or down, so
// it gets little time and its absence only narrows the result.
async function symbolSubclasses(classIds) {
  const open = classIds.filter((id) => /^Q\d+$/.test(id) && !CLASS_SET.has(id)).slice(0, 60);
  if (!open.length) return new Set();
  const query = `SELECT DISTINCT ?c WHERE { VALUES ?c { ${open.map((i) => `wd:${i}`).join(' ')} } `
    + '?c wdt:P279* ?s . VALUES ?s { wd:Q80071 wd:Q40099685 wd:Q131557 wd:Q16639010 } }';
  try {
    const d = await fetchSource(`${SPARQL}?format=json&query=${enc(query)}`, { timeout: 3500, ttl: 7 * DAY });
    return new Set((d?.results?.bindings || []).map((b) => String(b.c?.value || '').split('/').pop()));
  } catch {
    return new Set();
  }
}

export function looksLikeSymbol(entity, extraClasses = new Set()) {
  const desc = text(entity?.descriptions);
  if (NOT_A_SYMBOL.test(desc)) return false;
  const classes = classesOf(entity);
  if (classes.some((c) => CLASS_SET.has(c) || extraClasses.has(c))) return true;
  return SYMBOL_WORDS.test(desc) || SYMBOL_WORDS.test(text(entity?.labels));
}

// Almost anything can be a symbol (anchor, spiral, apple). A hit whose name is
// exactly the search term is therefore kept, unless it is a person, a place, a
// work or something else that is clearly not meant.
export function isExactThing(entity, q) {
  const name = text(entity?.labels).toLocaleLowerCase('de');
  if (name !== q.toLocaleLowerCase('de')) return false;
  if (!entity.sitelinks?.dewiki || NOT_A_SYMBOL.test(text(entity.descriptions))) return false;
  return !entity.claims?.P625 && !classesOf(entity).some((c) => ['Q5', 'Q4167410', 'Q101352', 'Q202444'].includes(c));
}

// ── Commons ─────────────────────────────────────────────────────────────────

const FREE = /^(public domain|pdm|pd\b|cc0|cc[ -]by([ -]sa)?([ -]\d|$)|no restrictions|attribution|gfdl|fal|free art|ogl|kogl|godl|dl-de|copyrighted free use)/i;
export const isFreeLicense = (s) => FREE.test(String(s || '').trim()) && !/\b(nc|nd)\b/i.test(String(s));

export function mapPicture(page) {
  const ii = page?.imageinfo?.[0];
  if (!ii) return null;
  const meta = ii.extmetadata || {};
  const lizenz = stripHtml(meta.LicenseShortName?.value || '').trim();
  if (!isFreeLicense(lizenz)) return null;
  const name = decodeEntities(stripHtml(meta.Artist?.value || '')).replace(/\s+/g, ' ').trim();
  const urheber = /^unknown author|^unbekannt/i.test(name) || !name ? 'Unbekannt' : shorten(name, 90);
  return {
    url: String(ii.thumburl || ii.url || '').split('?')[0], seite: ii.descriptionurl || '', urheber, lizenz,
    lizenz_url: /^https?:/.test(meta.LicenseUrl?.value || '') ? meta.LicenseUrl.value : '',
  };
}

const fileKey = (f) => String(f).replace(/^File:/, '').replace(/_/g, ' ').trim();

async function loadPictures(files, width) {
  const out = new Map();
  const list = [...new Set(files.filter(Boolean))].slice(0, 50);
  if (!list.length) return out;
  const d = await fetchSource(
    `${COMMONS}?action=query&format=json&formatversion=2&redirects=1&prop=imageinfo&iiprop=url|extmetadata&iiurlwidth=${width}`
      + `&iiextmetadatafilter=${enc('Artist|LicenseShortName|LicenseUrl')}&titles=${enc(list.map((f) => `File:${f}`).join('|'))}`,
    { timeout: 8000, ttl: DAY },
  );
  const back = new Map();
  for (const r of [...(d?.query?.normalized || []), ...(d?.query?.redirects || [])]) back.set(r.to, r.from);
  for (const p of d?.query?.pages || []) {
    const pic = BANNED_WORDS.test(p.title) || BANNED_FILE.test(p.title) ? null : mapPicture(p);
    if (!pic) continue;
    for (let t = p.title, i = 0; t && i < 4; t = back.get(t), i++) out.set(fileKey(t), pic);
  }
  return out;
}

// ── Search ──────────────────────────────────────────────────────────────────

const capital = (s) => (s ? s[0].toUpperCase() + s.slice(1) : s);

export function mapHit(entity, pictures = new Map()) {
  const name = capital(text(entity.labels));
  if (!name) return null;
  const kurz = capital(german(entity.descriptions));
  const file = pictureFile(entity);
  const verboten = isBanned(entity, name, text(entity.descriptions), file);
  return {
    id: entity.id, name, kurz, verboten,
    bild: verboten || !file ? null : pictures.get(fileKey(file)) || null,
    url: `https://www.wikidata.org/wiki/${entity.id}`,
  };
}

async function search(q, seite) {
  const words = q.replace(/["\\:*?()/!+]/g, ' ').replace(/\s+/g, ' ').trim() || q;
  const filter = `haswbstatement:${SYMBOL_CLASSES.map((c) => `P31=${c}`).join('|')}`;
  const offset = (seite - 1) * PAGE_SIZE;
  const [byClass, byName] = await Promise.allSettled([
    fetchSource(
      `${WD}?action=query&format=json&list=search&srprop=&srlimit=${PAGE_SIZE}&sroffset=${offset}&srsearch=${enc(`${words} ${filter}`)}`,
      { timeout: 8000, ttl: DAY },
    ),
    seite > 1 ? Promise.resolve(null) : fetchSource(
      `${WD}?action=wbsearchentities&format=json&language=de&uselang=de&type=item&limit=15&search=${enc(q)}`,
      { timeout: 8000, ttl: DAY },
    ),
  ]);
  const classOk = byClass.status === 'fulfilled' && !byClass.value?.error;
  const nameOk = byName.status === 'fulfilled' && !byName.value?.error;
  if (!classOk && !(nameOk && seite === 1)) throw new Error('wikidata');
  const named = nameOk ? (byName.value?.search || []).map((x) => x.id) : [];
  const classed = classOk ? (byClass.value?.query?.search || []).map((x) => x.title) : [];
  const weiter = classOk && byClass.value?.continue != null && seite < MAX_PAGE;
  const ids = [...new Set([...named, ...classed])].filter(validateQid);
  if (!ids.length) return { q, seite, weiter: false, treffer: [] };

  const entities = await loadEntities(ids, 'labels|descriptions|claims|sitelinks');
  const unknown = named.filter((id) => !classed.includes(id)).map((id) => entities.get(id)).filter(Boolean);
  const extra = await symbolSubclasses([...new Set(unknown.flatMap(classesOf))]);
  const keep = ids.map((id) => entities.get(id)).filter((e) => e
    && (classed.includes(e.id) ? !NOT_A_SYMBOL.test(text(e.descriptions)) : looksLikeSymbol(e, extra) || isExactThing(e, q)));
  const pictures = await loadPictures(keep.map(pictureFile), 250).catch(() => new Map());
  return { q, seite, weiter, treffer: keep.map((e) => mapHit(e, pictures)).filter(Boolean) };
}

// ── Detail ──────────────────────────────────────────────────────────────────

const unique = (list) => [...new Set(list.filter(Boolean))];

async function wikiText(entity) {
  for (const [site, lang] of [['dewiki', 'de'], ['enwiki', 'en']]) {
    const title = entity.sitelinks?.[site]?.title;
    if (!title) continue;
    const url = `https://${lang}.wikipedia.org/wiki/${enc(title.replace(/ /g, '_'))}`;
    // English text is not shown in a German app, only linked.
    if (lang === 'en') return { text: '', titel: title, sprache: 'en', url };
    const d = await fetchSource(
      `https://de.wikipedia.org/w/api.php?action=query&format=json&formatversion=2&redirects=1&prop=extracts&exintro=1&explaintext=1&titles=${enc(title)}`,
      { timeout: 8000, ttl: DAY },
    ).catch(() => null);
    const extract = d?.query?.pages?.[0]?.extract || '';
    return { text: shorten(extract, 1400), titel: title, sprache: 'de', url };
  }
  return null;
}

async function detail(id) {
  const entity = (await loadEntities([id], 'labels|descriptions|aliases|claims|sitelinks')).get(id);
  if (!entity) return { error: 'Dieser Eintrag wurde nicht gefunden.' };
  const refs = {
    art: claimValues(entity, 'P31').map((v) => v.id),
    kultur: [...claimValues(entity, 'P2596'), ...claimValues(entity, 'P495'), ...claimValues(entity, 'P140'), ...claimValues(entity, 'P17')]
      .map((v) => v.id),
    bedeutet: [...claimValues(entity, 'P4878'), ...claimValues(entity, 'P1268')].map((v) => v.id),
    teil: [...claimValues(entity, 'P361'), ...claimValues(entity, 'P180')].map((v) => v.id),
  };
  const refIds = unique(Object.values(refs).flat()).filter(validateQid).slice(0, 40);
  const file = pictureFile(entity);
  const [names, wiki, pictures] = await Promise.all([
    refIds.length ? loadEntities(refIds, 'labels').catch(() => new Map()) : new Map(),
    wikiText(entity),
    loadPictures([file], 960).catch(() => new Map()),
  ]);
  // Only names that exist in German, English ones would look out of place.
  const label = (list) => unique(list.map((i) => capital(names.get(i)?.labels?.de?.value || ''))).slice(0, 6);
  const name = capital(text(entity.labels));
  const kurz = capital(german(entity.descriptions));
  const verboten = isBanned(entity, name, text(entity.descriptions), file);
  const zeichen = claimValues(entity, 'P487').find((v) => typeof v === 'string' && v.length <= 8) || '';
  const quellen = [{ name: 'Wikidata', url: `https://www.wikidata.org/wiki/${id}` }];
  if (wiki) quellen.unshift({ name: wiki.sprache === 'de' ? 'Wikipedia' : 'Wikipedia (englisch)', url: wiki.url });
  const bild = verboten || !file ? null : pictures.get(fileKey(file)) || null;
  if (bild?.seite) quellen.push({ name: 'Wikimedia Commons', url: bild.seite });
  return {
    id, name, kurz, verboten, hinweis: verboten ? BAN_NOTE : '',
    weitere: (entity.aliases?.de || []).map((a) => a.value).slice(0, 8),
    zeichen: verboten ? '' : zeichen,
    text: wiki?.text || '',
    art: label(refs.art), kultur: label(refs.kultur), bedeutet: label(refs.bedeutet), teil: label(refs.teil),
    bild, quellen,
  };
}

// ── Routes ──────────────────────────────────────────────────────────────────

export async function handleSymboleRoutes(request, env, ctx, url, path, method) {
  if (method !== 'GET' || !path.startsWith('/api/symbole/')) return NO_MATCH;
  const ok = (data, cache = 0) => jsonResponse(data, 200, data.error ? 0 : cache);

  if (path === '/api/symbole/suche') {
    const input = validateSearch(url.searchParams);
    if (input.error) return ok({ error: input.error });
    try {
      return ok(await search(input.q, input.seite), DAY);
    } catch {
      return ok({ error: 'Die Suche bei Wikidata antwortet gerade nicht. Bitte später erneut versuchen.' });
    }
  }

  if (path === '/api/symbole/detail') {
    const id = validateQid(url.searchParams.get('id'));
    if (!id) return ok({ error: 'Die Kennung muss die Form Q123 haben.' });
    try {
      return ok(await detail(id), DAY);
    } catch {
      return ok({ error: 'Wikidata antwortet gerade nicht. Bitte später erneut versuchen.' });
    }
  }
  return NO_MATCH;
}
