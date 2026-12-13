// "Lebendiger Planet": species, sky, APOD, natural events, quakes, volcanoes,
// indigenous languages. Keyless public sources only; contract in the app's
// planet screens. Errors are answered with HTTP 200 and a German `error`.
import { NO_MATCH } from '../lib/dispatch.js';
import { jsonResponse } from '../lib/http.js';
import { fetchSource, stripHtml, USER_AGENT } from '../lib/research.js';

const INAT_API = 'https://api.inaturalist.org/v1';
const CC_LICENSES = 'cc0,cc-by,cc-by-nc,cc-by-sa,cc-by-nd,cc-by-nc-sa,cc-by-nc-nd';

// ── Small helpers ───────────────────────────────────────────────────────────

const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : null);
const round = (v, digits) => (num(v) === null ? null : Number(v.toFixed(digits)));
const day = (v) => {
  if (!v) return '';
  const s = String(v);
  if (/^\d{4}-\d{2}-\d{2}/.test(s)) return s.slice(0, 10);
  const d = new Date(s);
  return Number.isNaN(d.getTime()) ? '' : d.toISOString().slice(0, 10);
};

// Decode the XML/HTML entities used by the feeds.
export function decodeEntities(s) {
  return String(s ?? '')
    .replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, '$1')
    .replace(/&#x([0-9a-f]+);/gi, (_, h) => String.fromCodePoint(parseInt(h, 16)))
    .replace(/&#(\d+);/g, (_, d) => String.fromCodePoint(Number(d)))
    .replace(/&quot;/g, '"').replace(/&apos;/g, "'").replace(/&nbsp;/g, ' ')
    .replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&');
}

// HTML -> plain text; inline tags vanish without leaving a gap before punctuation.
export function htmlToText(html) {
  const s = String(html ?? '')
    .replace(/<\s*(br|\/p|\/div|\/li|\/h\d)\b[^>]*>/gi, ' ')
    .replace(/<[^>]*>/g, '');
  return decodeEntities(s).replace(/\s+/g, ' ').trim();
}

// Cut text at a sentence end before `max` characters.
export function shorten(text, max) {
  const s = String(text ?? '').replace(/\s+/g, ' ').trim();
  if (s.length <= max) return s;
  const cut = s.slice(0, max);
  const end = Math.max(cut.lastIndexOf('. '), cut.lastIndexOf('! '), cut.lastIndexOf('? '));
  if (end > max * 0.4) return cut.slice(0, end + 1);
  const space = cut.lastIndexOf(' ');
  return `${cut.slice(0, space > 0 ? space : max).trim()} …`;
}

// ── Input validation ────────────────────────────────────────────────────────

const NUMBER = /^-?\d{1,3}(\.\d{1,12})?$/;

// Parse a coordinate; '' means "not given". Returns { value } or { error }.
export function parseCoord(raw, min, max) {
  if (raw === null || raw === undefined || raw === '') return { value: null };
  const s = String(raw).trim();
  if (!NUMBER.test(s)) return { error: true };
  const v = Number(s);
  if (v < min || v > max) return { error: true };
  return { value: v };
}

// Validate the query of /api/planet/species.
export function validateSpeciesQuery(params) {
  const q = (params.get('q') || '').trim();
  if (q.length > 80) return { error: 'Suchbegriff ist zu lang (höchstens 80 Zeichen).' };
  if (/[<>{}\\]/.test(q)) return { error: 'Suchbegriff enthält ungültige Zeichen.' };
  const lat = parseCoord(params.get('lat'), -90, 90);
  const lon = parseCoord(params.get('lon'), -180, 180);
  if (lat.error) return { error: 'Breitengrad muss zwischen -90 und 90 liegen.' };
  if (lon.error) return { error: 'Längengrad muss zwischen -180 und 180 liegen.' };
  if ((lat.value === null) !== (lon.value === null)) return { error: 'Bitte Breiten- und Längengrad zusammen angeben.' };
  const radiusRaw = params.get('radius');
  let radius = 50;
  if (radiusRaw !== null && radiusRaw !== '') {
    if (!/^\d{1,3}(\.\d+)?$/.test(radiusRaw)) return { error: 'Umkreis muss eine Zahl zwischen 1 und 200 km sein.' };
    radius = Number(radiusRaw);
    if (radius < 1 || radius > 200) return { error: 'Umkreis muss eine Zahl zwischen 1 und 200 km sein.' };
  }
  const pageRaw = params.get('page');
  let page = 1;
  if (pageRaw !== null && pageRaw !== '') {
    if (!/^\d{1,3}$/.test(pageRaw) || Number(pageRaw) < 1 || Number(pageRaw) > 100) {
      return { error: 'Seite muss zwischen 1 und 100 liegen.' };
    }
    page = Number(pageRaw);
  }
  return { q, lat: lat.value, lon: lon.value, radius, page };
}

// Validate a numeric id (digits only, at most 10).
export function validateId(raw) {
  const s = String(raw ?? '').trim();
  return /^\d{1,10}$/.test(s) && Number(s) > 0 ? s : null;
}

export function validateGlottocode(raw) {
  const s = String(raw ?? '').trim();
  return /^[a-z]{4}\d{4}$/.test(s) ? s : null;
}

// A German Wikipedia title: letters, digits, spaces and a few marks.
export function validateWikiTitle(raw) {
  const s = String(raw ?? '').trim();
  if (!s) return '';
  if (s.length > 120) return null;
  return /^[\p{L}\p{M}\p{N} _.,'()\-–]+$/u.test(s) ? s : null;
}

// ── iNaturalist ─────────────────────────────────────────────────────────────

const ICONIC_GROUPS = {
  Plantae: 'Pflanzen', Aves: 'Vögel', Mammalia: 'Säugetiere', Insecta: 'Insekten', Fungi: 'Pilze',
  Reptilia: 'Reptilien', Amphibia: 'Amphibien', Actinopterygii: 'Fische', Mollusca: 'Weichtiere',
  Arachnida: 'Spinnentiere',
};
export const speciesGroup = (iconic) => ICONIC_GROUPS[iconic] || 'Andere';

// iNat photo URLs end in square.jpg; swap the size segment.
export function photoSize(u, size) {
  if (!u || typeof u !== 'string') return '';
  return u.replace(/\/(square|thumb|small|medium|large|original)\.(jpe?g|png|gif)/i, `/${size}.$2`);
}

const LICENSE_LABEL = (code) => {
  if (!code) return '';
  if (code.toLowerCase() === 'cc0') return 'CC0';
  return code.toUpperCase().replace(/^CC-/, 'CC ');
};

// "(c) Jono R, some rights reserved (CC BY-NC)" -> "© Jono R, CC BY-NC"
export function photoCredit(photo) {
  if (!photo) return '';
  const license = LICENSE_LABEL(photo.license_code);
  let name = photo.attribution_name || '';
  if (!name) {
    const m = /^\(c\)\s*(.+?)(?:,\s*(?:some|all|no) rights reserved.*)?$/i.exec(photo.attribution || '');
    name = m ? m[1].trim() : '';
  }
  if (!name && !license) return stripHtml(photo.attribution || '');
  if (license === 'CC0') return name ? `${name}, CC0` : 'CC0';
  return [name ? `© ${name}` : '©', license].filter(Boolean).join(', ');
}

// One observation -> app item; null when it has no licensed photo.
export function mapObservation(o) {
  if (!o || !o.taxon) return null;
  const photo = (o.photos || []).find((p) => p && p.license_code && p.url);
  if (!photo) return null;
  const coords = o.geojson && Array.isArray(o.geojson.coordinates) ? o.geojson.coordinates : null;
  let lat = coords ? num(coords[1]) : null;
  let lon = coords ? num(coords[0]) : null;
  if ((lat === null || lon === null) && typeof o.location === 'string') {
    const [a, b] = o.location.split(',').map(Number);
    if (Number.isFinite(a) && Number.isFinite(b)) { lat = a; lon = b; }
  }
  return {
    id: o.id,
    taxonId: o.taxon.id,
    name: o.taxon.preferred_common_name || '',
    sciName: o.taxon.name || '',
    group: speciesGroup(o.taxon.iconic_taxon_name),
    photo: photoSize(photo.url, 'medium'),
    photoBig: photoSize(photo.url, 'large'),
    photoCredit: photoCredit(photo),
    place: o.place_guess || '',
    date: day(o.observed_on || o.time_observed_at),
    lat: round(lat, 5),
    lon: round(lon, 5),
    url: o.uri || `https://www.inaturalist.org/observations/${o.id}`,
  };
}

export function speciesUrl({ q, lat, lon, radius, page }) {
  const p = new URLSearchParams({
    locale: 'de', photos: 'true', order_by: 'observed_on', order: 'desc', per_page: '30',
    page: String(page), photo_license: CC_LICENSES,
  });
  // Worldwide: research grade only; nearby or by species: no casual records.
  p.set('quality_grade', lat === null && !q ? 'research' : 'research,needs_id');
  if (q) p.set('taxon_name', q);
  if (lat !== null) { p.set('lat', String(lat)); p.set('lng', String(lon)); p.set('radius', String(radius)); }
  return `${INAT_API}/observations?${p}`;
}

const RANKS_DE = {
  kingdom: 'Reich', phylum: 'Stamm', class: 'Klasse', order: 'Ordnung', family: 'Familie', genus: 'Gattung', species: 'Art',
};

const IUCN_BY_CODE = { 5: 'DD', 10: 'LC', 20: 'NT', 30: 'VU', 40: 'EN', 50: 'CR', 60: 'EW', 70: 'EX' };
const IUCN_BY_TEXT = {
  lc: 'LC', 'least concern': 'LC', nt: 'NT', 'near threatened': 'NT', vu: 'VU', vulnerable: 'VU',
  en: 'EN', endangered: 'EN', cr: 'CR', 'critically endangered': 'CR', ew: 'EW', 'extinct in the wild': 'EW',
  ex: 'EX', extinct: 'EX', dd: 'DD', 'data deficient': 'DD',
};
const IUCN_LABEL = {
  LC: 'nicht gefährdet', NT: 'potenziell gefährdet', VU: 'gefährdet', EN: 'stark gefährdet',
  CR: 'vom Aussterben bedroht', EW: 'in der Natur ausgestorben', EX: 'ausgestorben', DD: 'unzureichende Datenlage',
};

// Global (not regional) conservation status -> contract shape, or null.
export function mapConservation(taxon) {
  const candidates = [taxon?.conservation_status, ...(taxon?.conservation_statuses || [])]
    .filter((c) => c && !c.place);
  const c = candidates.find((x) => /iucn/i.test(x.authority || '')) || candidates[0];
  if (!c) return null;
  const status = IUCN_BY_CODE[c.iucn] || IUCN_BY_TEXT[String(c.status || '').toLowerCase()] || '';
  if (!status) return null;
  return { status, label: IUCN_LABEL[status], authority: c.authority || '' };
}

// /v1/taxa/{id} result -> contract shape (summary filled in by the route).
export function mapTaxon(t) {
  if (!t) return null;
  const photos = (t.taxon_photos || [])
    .map((tp) => tp.photo)
    .filter((p) => p && p.license_code && (p.url || p.medium_url))
    .slice(0, 6)
    .map((p) => ({
      url: p.medium_url || photoSize(p.url, 'medium'),
      big: p.large_url || photoSize(p.url, 'large'),
      credit: photoCredit(p),
    }));
  if (!photos.length && t.default_photo && t.default_photo.license_code) {
    const p = t.default_photo;
    photos.push({ url: p.medium_url || photoSize(p.url, 'medium'), big: photoSize(p.url, 'large'), credit: photoCredit(p) });
  }
  const ancestors = [...(t.ancestors || []), t]
    .filter((a) => a && RANKS_DE[a.rank])
    .map((a) => ({ rank: RANKS_DE[a.rank], name: a.preferred_common_name || '', sciName: a.name || '' }));
  return {
    taxonId: t.id,
    name: t.preferred_common_name || '',
    sciName: t.name || '',
    rank: RANKS_DE[t.rank] || t.rank || '',
    group: speciesGroup(t.iconic_taxon_name),
    photos,
    ancestors,
    conservation: mapConservation(t),
    observations: num(t.observations_count) ?? 0,
    summary: '',
    wikiUrl: '',
  };
}

// Title on de.wikipedia from iNat's wikipedia_url, if it points there.
export function deWikiTitle(wikipediaUrl) {
  const m = /^https?:\/\/de\.wikipedia\.org\/wiki\/([^?#]+)/.exec(wikipediaUrl || '');
  if (!m) return '';
  try { return decodeURIComponent(m[1]).replace(/_/g, ' '); } catch (_) { return ''; }
}

// Wikipedia REST summary -> { summary, wikiUrl }; empty for disambiguation pages.
export function mapWikiSummary(d, max = 900) {
  if (!d || d.type === 'disambiguation' || !d.extract) return { summary: '', wikiUrl: '' };
  return {
    summary: shorten(htmlToText(d.extract), max),
    wikiUrl: d.content_urls?.desktop?.page || `https://de.wikipedia.org/wiki/${encodeURIComponent(d.title || '')}`,
  };
}

async function wikiSummary(title, ttl) {
  if (!title) return { summary: '', wikiUrl: '' };
  try {
    const d = await fetchSource(
      `https://de.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(title.replace(/ /g, '_'))}`,
      { ttl, timeout: 8000 },
    );
    return mapWikiSummary(d);
  } catch (_) {
    return { summary: '', wikiUrl: '' };
  }
}

// ── Sky ─────────────────────────────────────────────────────────────────────

const PLANETS_DE = {
  Mercury: 'Merkur', Venus: 'Venus', Mars: 'Mars', Jupiter: 'Jupiter', Saturn: 'Saturn',
  Uranus: 'Uranus', Neptune: 'Neptun', Moon: 'Mond',
};
const CONSTELLATIONS_DE = {
  Aries: 'Widder', Taurus: 'Stier', Gemini: 'Zwillinge', Cancer: 'Krebs', Leo: 'Löwe', Virgo: 'Jungfrau',
  Libra: 'Waage', Scorpius: 'Skorpion', Scorpio: 'Skorpion', Sagittarius: 'Schütze', Capricornus: 'Steinbock',
  Capricorn: 'Steinbock', Aquarius: 'Wassermann', Pisces: 'Fische', Ophiuchus: 'Schlangenträger', Cetus: 'Walfisch',
  Orion: 'Orion', Sextans: 'Sextant', Auriga: 'Fuhrmann', Pegasus: 'Pegasus', Crater: 'Becher', Corvus: 'Rabe',
  Hydra: 'Wasserschlange', Scutum: 'Schild', Serpens: 'Schlange', Eridanus: 'Eridanus', Monoceros: 'Einhorn',
  'Canis Minor': 'Kleiner Hund', 'Canis Major': 'Großer Hund', Aquila: 'Adler', 'Piscis Austrinus': 'Südlicher Fisch',
  Sculptor: 'Bildhauer', Perseus: 'Perseus', Andromeda: 'Andromeda', Triangulum: 'Dreieck', Lynx: 'Luchs',
  'Leo Minor': 'Kleiner Löwe', 'Ursa Major': 'Großer Bär', Bootes: 'Bärenhüter', Hercules: 'Herkules',
  Lupus: 'Wolf', Centaurus: 'Zentaur', 'Corona Australis': 'Südliche Krone', Microscopium: 'Mikroskop',
  Pyxis: 'Schiffskompass', Puppis: 'Achterdeck des Schiffs', Antlia: 'Luftpumpe', Columba: 'Taube', Lepus: 'Hase',
};

export function mapPlanets(d) {
  return (d?.data || [])
    .filter((p) => PLANETS_DE[p.name])
    .map((p) => ({
      name: PLANETS_DE[p.name],
      constellation: CONSTELLATIONS_DE[p.constellation] || p.constellation || '',
      altitude: round(p.altitude, 1),
      azimuth: round(p.azimuth, 1),
      magnitude: round(p.magnitude, 2),
      nakedEye: p.nakedEyeObject === true,
    }));
}

export function mapIss(d) {
  if (!d || num(d.latitude) === null || num(d.longitude) === null) return null;
  return {
    lat: round(d.latitude, 4),
    lon: round(d.longitude, 4),
    altitudeKm: round(d.altitude, 1),
    velocityKmh: round(d.velocity, 0),
    visibility: d.visibility === 'eclipsed' ? 'eclipsed' : 'daylight',
    timestamp: num(d.timestamp),
  };
}

// ── Translation (same Workers-AI model as /api/translate) ───────────────────

// Split text into sentence groups of at most `max` characters.
export function splitForTranslation(text, max = 900) {
  const sentences = String(text).match(/[^.!?]+[.!?]+["')\]]*\s*|[^.!?]+$/g) || [String(text)];
  const parts = [];
  let cur = '';
  for (const s of sentences) {
    if ((cur + s).length > max && cur) { parts.push(cur.trim()); cur = ''; }
    cur += s;
    while (cur.length > max) { parts.push(cur.slice(0, max)); cur = cur.slice(max); }
  }
  if (cur.trim()) parts.push(cur.trim());
  return parts;
}

// English -> German. Never throws; { text, translated:false } on any failure.
export async function translateEnDe(text, env) {
  const src = String(text ?? '').trim();
  if (!src) return { text: '', translated: false };
  if (!env?.AI) return { text: src, translated: false };
  try {
    const out = [];
    for (const part of splitForTranslation(src)) {
      const r = await env.AI.run('@cf/meta/m2m100-1.2b', { text: part, source_lang: 'en', target_lang: 'de' });
      const t = (r?.translated_text || '').trim();
      if (!t) return { text: src, translated: false };
      out.push(t);
    }
    return { text: out.join(' '), translated: true };
  } catch (_) {
    return { text: src, translated: false };
  }
}

// Drops pronunciation hints and the notes that follow the explanation.
export function cleanApod(text) {
  return String(text || '')
    .replace(/\s*[([]\s*(?:pronounced|pronunciation|say)\b[^)\]]*[)\]]/gi, '')
    .replace(/\s*\(["'“]?[A-Za-z]{1,7}(?:-[A-Za-z]{1,7}){2,}["'”]?\)/g, '')
    .replace(/\s*\b(?:Tomorrow's picture|Your Sky Surprise|Jigsaw (?:Challenge|Galaxy|Universe|Planet|Moon|Puzzle)|APOD (?:Review|on social)|Explore the Universe|Free APOD Lecture)\s*:[\s\S]*$/i, '')
    .replace(/\s{2,}/g, ' ')
    .trim();
}

// German text that keeps names of stars, telescopes and people. Falls back to
// the plain translator.
export async function apodDeutsch(text, env) {
  const src = String(text || '').trim();
  if (!src || !env?.AI) return translateEnDe(src, env);
  try {
    const r = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
      messages: [
        { role: 'system', content: 'Du übersetzt Texte der NASA ins Deutsche. Schreibe einfach und flüssig. Eigennamen von Personen, Sternwarten, Teleskopen, Sonden, Katalognummern und englische Spitznamen von Himmelsobjekten bleiben im Original. Nur übliche deutsche Namen darfst du benutzen, zum Beispiel Milchstraße, Orionnebel, Großer Wagen. Gib nur die Übersetzung aus, ohne Anführungszeichen und ohne Anmerkung.' },
        { role: 'user', content: src },
      ],
      max_tokens: 1400,
      temperature: 0.1,
    });
    const t = typeof r?.response === 'string' ? r.response.trim() : '';
    const words = (t.match(/\b(?:der|die|das|und|ist|ein|eine|im|von|den)\b/gi) || []).length;
    const long = src.length > 120;
    if (t && t.length < src.length * 2 + 60 && (!long || (t.length > src.length * 0.6 && words > 4))) {
      return { text: t, translated: true };
    }
  } catch (_) { /* the plain translator follows */ }
  return translateEnDe(src, env);
}

// ── APOD ────────────────────────────────────────────────────────────────────

export function mapApod(d) {
  if (!d || !d.title || !d.url) return null;
  const isVideo = d.media_type === 'video';
  return {
    date: day(d.date),
    title: String(d.title).trim(),
    explanation: String(d.explanation || '').trim(),
    mediaType: isVideo ? 'video' : 'image',
    url: d.url,
    hdUrl: d.hdurl || (isVideo ? '' : d.url),
    thumbnailUrl: d.thumbnail_url || (isVideo ? '' : d.url),
    copyright: String(d.copyright || '').replace(/\s+/g, ' ').trim(),
  };
}

const MONTHS_EN = ['january', 'february', 'march', 'april', 'may', 'june', 'july', 'august', 'september', 'october', 'november', 'december'];

// Fallback: first item of the APOD RSS feed on science.nasa.gov.
export function parseApodRss(xml) {
  const item = /<item>([\s\S]*?)<\/item>/.exec(String(xml || ''));
  if (!item) return null;
  const tag = (name) => {
    const m = new RegExp(`<${name}>([\\s\\S]*?)</${name}>`).exec(item[1]);
    return m ? decodeEntities(m[1]).trim() : '';
  };
  const link = tag('link');
  const slug = /apod-(\d{4})-([a-z]+)-(\d{1,2})/.exec(link);
  let date = '';
  if (slug && MONTHS_EN.includes(slug[2])) {
    date = `${slug[1]}-${String(MONTHS_EN.indexOf(slug[2]) + 1).padStart(2, '0')}-${slug[3].padStart(2, '0')}`;
  } else {
    date = day(tag('pubDate'));
  }
  const explanationHtml = tag('apod:explanation').split(/<br\s*\/?>\s*<br\s*\/?>/i)[0];
  const explanation = htmlToText(explanationHtml).replace(/^Explanation:\s*/i, '');
  const hd = tag('apod:hdurl');
  const isImage = /\.(jpe?g|png|gif|webp)$/i.test(hd);
  if (!tag('title') || !hd) return null;
  return {
    date,
    title: tag('title'),
    explanation,
    mediaType: isImage ? 'image' : 'video',
    url: isImage ? hd : link,
    hdUrl: isImage ? hd : '',
    thumbnailUrl: isImage ? hd : '',
    copyright: htmlToText(tag('apod:copyright')).replace(/\(\s+/g, '(').replace(/\s+\)/g, ')').trim(),
  };
}

// ── EONET ───────────────────────────────────────────────────────────────────

export const EONET_CATEGORIES = {
  severeStorms: 'Schwere Stürme', seaLakeIce: 'Meer- und Seeeis', volcanoes: 'Vulkane', drought: 'Dürre',
  floods: 'Überschwemmungen', earthquakes: 'Erdbeben', landslides: 'Erdrutsche', snow: 'Schnee',
  dustHaze: 'Staub und Dunst', tempExtremes: 'Temperaturextreme', waterColor: 'Wasserverfärbung', manmade: 'Menschengemacht',
};

const COUNTRIES_DE = {
  Indonesia: 'Indonesien', Philippines: 'Philippinen', Japan: 'Japan', Mexico: 'Mexiko', Chile: 'Chile',
  Ecuador: 'Ecuador', Peru: 'Peru', Colombia: 'Kolumbien', Russia: 'Russland', 'United States': 'USA',
  USA: 'USA', Italy: 'Italien', Iceland: 'Island', Guatemala: 'Guatemala', Vanuatu: 'Vanuatu',
  'Papua New Guinea': 'Papua-Neuguinea', Tonga: 'Tonga', Ethiopia: 'Äthiopien', 'New Zealand': 'Neuseeland',
  Greece: 'Griechenland', Turkey: 'Türkei', Türkiye: 'Türkei', China: 'China', Taiwan: 'Taiwan', India: 'Indien',
  Pakistan: 'Pakistan', Afghanistan: 'Afghanistan', Iran: 'Iran', Nicaragua: 'Nicaragua', 'Costa Rica': 'Costa Rica',
  'El Salvador': 'El Salvador', Argentina: 'Argentinien', Bolivia: 'Bolivien', Brazil: 'Brasilien',
  Canada: 'Kanada', Alaska: 'Alaska', Hawaii: 'Hawaii', 'Puerto Rico': 'Puerto Rico', France: 'Frankreich',
  Spain: 'Spanien', Portugal: 'Portugal', Germany: 'Deutschland', Australia: 'Australien', Fiji: 'Fidschi',
  'Solomon Islands': 'Salomonen', Samoa: 'Samoa', Myanmar: 'Myanmar', Nepal: 'Nepal', Bangladesh: 'Bangladesch',
  'Democratic Republic of the Congo': 'DR Kongo', 'DR Congo': 'DR Kongo', Congo: 'Kongo', Tanzania: 'Tansania',
  Kenya: 'Kenia', Eritrea: 'Eritrea', Djibouti: 'Dschibuti', Cameroon: 'Kamerun', 'Cape Verde': 'Kap Verde',
  Antarctica: 'Antarktis', Greenland: 'Grönland', Norway: 'Norwegen', Mozambique: 'Mosambik',
  Madagascar: 'Madagaskar', Vietnam: 'Vietnam', Thailand: 'Thailand', Malaysia: 'Malaysia',
  'South Africa': 'Südafrika', Nigeria: 'Nigeria', Sudan: 'Sudan', Somalia: 'Somalia', Yemen: 'Jemen',
  'Saudi Arabia': 'Saudi-Arabien', Tajikistan: 'Tadschikistan', Kyrgyzstan: 'Kirgisistan', Kazakhstan: 'Kasachstan',
  Mongolia: 'Mongolei', 'South Korea': 'Südkorea', 'North Korea': 'Nordkorea', Honduras: 'Honduras',
  'Dominican Republic': 'Dominikanische Republik', Haiti: 'Haiti', Cuba: 'Kuba', Jamaica: 'Jamaika',
  Venezuela: 'Venezuela', 'Wallis and Futuna': 'Wallis und Futuna', 'Northern Mariana Islands': 'Nördliche Marianen',
  'Kermadec Islands': 'Kermadecinseln', 'South Sandwich Islands': 'Südliche Sandwichinseln',
};
export const countryDe = (c) => COUNTRIES_DE[String(c || '').trim()] || String(c || '').trim();

const TITLE_RULES = [
  [/^Tropical Cyclone /i, 'Tropischer Wirbelsturm '],
  [/^Tropical Storm /i, 'Tropensturm '],
  [/^Tropical Depression /i, 'Tropisches Tiefdruckgebiet '],
  [/^Super Typhoon /i, 'Supertaifun '],
  [/^Typhoon /i, 'Taifun '],
  [/^Hurricane /i, 'Hurrikan '],
  [/^Cyclone /i, 'Zyklon '],
  [/^Extratropical Cyclone /i, 'Außertropischer Zyklon '],
  [/^Iceberg /i, 'Eisberg '],
  [/^Flood(?:s|ing)? in /i, 'Überschwemmung in '],
  [/^Drought in /i, 'Dürre in '],
  [/^Landslide in /i, 'Erdrutsch in '],
  [/^Dust (?:Storm|Haze) (?:in|over) /i, 'Staubsturm über '],
  [/^Heat ?wave in /i, 'Hitzewelle in '],
];

// Rule-based German title; returns the English title when no rule fits.
export function eventTitleDe(title) {
  const t = String(title || '').trim();
  const volcano = /^(.+?) Volcano,\s*(.+)$/i.exec(t);
  if (volcano) return `Vulkan ${volcano[1]}, ${countryDe(volcano[2])}`;
  for (const [re, de] of TITLE_RULES) {
    if (re.test(t)) {
      return t.replace(re, de).replace(/ in ([A-Z][A-Za-z .'-]+?)(\s+\d+)?$/, (m, c, n) => ` in ${countryDe(c)}${n || ''}`);
    }
  }
  return t;
}

// Mean of the outer ring (closing duplicate ignored) -> [lon, lat].
export function polygonCenter(coordinates) {
  const ring = Array.isArray(coordinates) && Array.isArray(coordinates[0]) && Array.isArray(coordinates[0][0])
    ? coordinates[0] : coordinates;
  if (!Array.isArray(ring) || !ring.length) return null;
  let pts = ring.filter((p) => Array.isArray(p) && num(p[0]) !== null && num(p[1]) !== null);
  if (pts.length > 1) {
    const a = pts[0]; const b = pts[pts.length - 1];
    if (a[0] === b[0] && a[1] === b[1]) pts = pts.slice(0, -1);
  }
  if (!pts.length) return null;
  const lon = pts.reduce((s, p) => s + p[0], 0) / pts.length;
  const lat = pts.reduce((s, p) => s + p[1], 0) / pts.length;
  return [lon, lat];
}

// Keep at most `max` points, evenly spread; first and last point stay.
export function thinTrack(points, max = 60) {
  if (!Array.isArray(points) || points.length <= max) return points || [];
  const out = [];
  for (let i = 0; i < max; i++) out.push(points[Math.round((i * (points.length - 1)) / (max - 1))]);
  return out;
}

const SOURCE_NAMES = {
  JTWC: 'Joint Typhoon Warning Center', NATICE: 'U.S. National Ice Center', SIVolcano: 'Smithsonian GVP',
  GDACS: 'GDACS', NOAA_NHC: 'NOAA National Hurricane Center', NOAA_CPC: 'NOAA Climate Prediction Center',
  USGS_EHP: 'USGS Erdbeben', InciWeb: 'InciWeb', ReliefWeb: 'ReliefWeb', EO: 'NASA Earth Observatory',
  BYU_ICE: 'BYU Antarctic Iceberg Tracking', IDC: 'Internal Displacement Monitoring Centre', MRR: 'MODIS Rapid Response',
  PDC: 'Pacific Disaster Center', AVO: 'Alaska Volcano Observatory', CALFIRE: 'CAL FIRE',
};

// One EONET event -> contract item; null for wildfires or events without geometry.
export function mapEonetEvent(e) {
  if (!e || !Array.isArray(e.categories) || !e.categories.length) return null;
  if (e.categories.some((c) => c.id === 'wildfires')) return null;
  const cat = e.categories[0].id;
  const points = (e.geometry || []).map((g) => {
    let lon = null; let lat = null;
    if (g.type === 'Point' && Array.isArray(g.coordinates)) { [lon, lat] = g.coordinates; }
    else if (g.type === 'Polygon') { const c = polygonCenter(g.coordinates); if (c) [lon, lat] = c; }
    if (num(lat) === null || num(lon) === null) return null;
    return {
      date: day(g.date),
      lat: round(lat, 4),
      lon: round(lon, 4),
      magnitude: num(g.magnitudeValue),
      unit: g.magnitudeUnit || null,
    };
  }).filter(Boolean);
  if (!points.length) return null;
  const last = points[points.length - 1];
  return {
    id: e.id,
    title: e.title || '',
    titleDe: eventTitleDe(e.title),
    category: cat,
    categoryDe: EONET_CATEGORIES[cat] || e.categories[0].title || '',
    start: points[0].date,
    last: last.date,
    lat: last.lat,
    lon: last.lon,
    track: thinTrack(points, 60),
    magnitude: last.magnitude,
    unit: last.unit,
    links: (e.sources || []).filter((s) => s && /^https?:\/\//.test(s.url || ''))
      .map((s) => ({ name: SOURCE_NAMES[s.id] || s.id || 'Quelle', url: s.url })),
  };
}

// ── USGS ────────────────────────────────────────────────────────────────────

const DIRECTIONS_DE = {
  N: 'N', NNE: 'NNO', NE: 'NO', ENE: 'ONO', E: 'O', ESE: 'OSO', SE: 'SO', SSE: 'SSO',
  S: 'S', SSW: 'SSW', SW: 'SW', WSW: 'WSW', W: 'W', WNW: 'WNW', NW: 'NW', NNW: 'NNW',
};

// "41 km WSW of Panguna, Papua New Guinea" -> "41 km WSW von Panguna, Papua-Neuguinea"
export function placeDe(place) {
  const p = String(place || '').trim();
  const m = /^(\d+(?:\.\d+)?) km ([NESW]{1,3}) of (.+)$/.exec(p);
  let out = p;
  if (m && DIRECTIONS_DE[m[2]]) out = `${m[1]} km ${DIRECTIONS_DE[m[2]]} von ${m[3]}`;
  const comma = out.lastIndexOf(', ');
  if (comma > 0) out = `${out.slice(0, comma)}, ${countryDe(out.slice(comma + 2))}`;
  else if (!m) out = countryDe(out);
  return out;
}

export function mapQuake(f) {
  const p = f?.properties;
  const c = f?.geometry?.coordinates;
  if (!p || !Array.isArray(c) || num(c[0]) === null || num(c[1]) === null) return null;
  const alert = ['green', 'yellow', 'orange', 'red'].includes(p.alert) ? p.alert : null;
  return {
    id: f.id,
    mag: round(p.mag, 1),
    place: p.place || '',
    placeDe: placeDe(p.place),
    time: num(p.time) !== null ? new Date(p.time).toISOString() : '',
    depthKm: round(c[2], 1),
    lat: round(c[1], 4),
    lon: round(c[0], 4),
    tsunami: p.tsunami === 1,
    felt: Number.isInteger(p.felt) ? p.felt : null,
    alert,
    url: p.url || '',
  };
}

export function validateQuakeQuery(params) {
  const min = params.get('min') || '2.5';
  const period = params.get('period') || 'day';
  if (!['2.5', '4.5'].includes(min)) return { error: 'Mindeststärke muss 2.5 oder 4.5 sein.' };
  if (!['day', 'week'].includes(period)) return { error: 'Zeitraum muss day oder week sein.' };
  return { min, period };
}

// ── Volcanoes (Smithsonian GVP weekly RSS) ──────────────────────────────────

const ACTIVITY_DE = {
  'new eruptive activity': 'Neue Ausbruchsaktivität',
  'continuing eruptive activity': 'Anhaltende Ausbruchsaktivität',
  'new activity/unrest': 'Neue Unruhe',
  'new unrest': 'Neue Unruhe',
  'continuing unrest': 'Anhaltende Unruhe',
};

export function parseVolcanoRss(xml) {
  const items = [];
  for (const m of String(xml || '').matchAll(/<item>([\s\S]*?)<\/item>/g)) {
    const raw = m[1];
    const tag = (name) => {
      const t = new RegExp(`<${name}[^>]*>([\\s\\S]*?)</${name}>`).exec(raw);
      return t ? decodeEntities(t[1]).trim() : '';
    };
    const title = tag('title');
    const head = /^(.+?)\s*\(([^)]+)\)\s+-\s+Report for\s+(.+?)\s+-\s+(.+)$/.exec(title);
    const name = head ? head[1].trim() : title.split(' - ')[0].trim();
    if (!name) continue;
    const point = /<georss:point>\s*(-?\d+(?:\.\d+)?)\s+(-?\d+(?:\.\d+)?)\s*<\/georss:point>/.exec(raw);
    const lat = point ? Number(point[1]) : null;
    const lon = point ? Number(point[2]) : null;
    // The feed writes a lost apostrophe as '?' ("Caldera?s").
    const text = htmlToText(tag('description')).replace(/\s*Sources?:\s.*$/i, '').replace(/(\w)\?(s|t)\b/g, "$1'$2");
    const vn = /vn_(\d+)/.exec(tag('guid'));
    const activity = head ? head[4].trim() : '';
    items.push({
      name,
      country: countryDe(head ? head[2] : ''),
      lat: lat !== null && lat >= -90 && lat <= 90 ? lat : null,
      lon: lon !== null && lon >= -180 && lon <= 180 ? lon : null,
      summary: shorten(text, 320),
      date: day(tag('pubDate')),
      period: head ? head[3].trim() : '',
      activity: ACTIVITY_DE[activity.toLowerCase()] || activity,
      url: vn ? `https://volcano.si.edu/volcano.cfm?vn=${vn[1]}` : 'https://volcano.si.edu/reports_weekly.cfm',
    });
  }
  return items;
}

// The feed is ISO-8859-1; fetchSource would decode it as UTF-8.
async function fetchLatin1(target, ttl) {
  const cache = typeof caches !== 'undefined' ? caches.default : null;
  const hit = cache ? await cache.match(target).catch(() => null) : null;
  if (hit) return hit.text();
  const r = await fetch(target, { headers: { 'User-Agent': USER_AGENT, Accept: '*/*' }, signal: AbortSignal.timeout(12000) });
  if (!r.ok) throw new Error(`HTTP ${r.status}`);
  const text = new TextDecoder('iso-8859-1').decode(await r.arrayBuffer());
  if (cache) {
    await cache.put(target, new Response(text, {
      headers: { 'Cache-Control': `max-age=${ttl}`, 'Content-Type': 'text/plain; charset=utf-8' },
    })).catch(() => {});
  }
  return text;
}

// ── Glottolog ───────────────────────────────────────────────────────────────

const AES_DE = {
  'not endangered': 'nicht bedroht', threatened: 'bedroht', shifting: 'stark bedroht',
  'nearly extinct': 'fast erloschen', moribund: 'moribund', extinct: 'ausgestorben',
};
export const endangermentDe = (aes) => AES_DE[String(aes || '').trim().toLowerCase()] || '';

const MACROAREAS_DE = {
  Africa: 'Afrika', Australia: 'Australien', Eurasia: 'Eurasien', 'North America': 'Nordamerika',
  Papunesia: 'Papunesien', 'South America': 'Südamerika',
};

// First value heading of a Glottolog valueset page ("<h4><img/> not endangered</h4>").
export function parseValuesetValue(html) {
  const m = /<h4>\s*(?:<img[^>]*>\s*)?([^<]+?)\s*<\/h4>/.exec(String(html || ''));
  return m ? decodeEntities(m[1]).trim() : '';
}

export const macroareaDe = (m) => MACROAREAS_DE[String(m || '').trim()] || '';

export function mapLanguoid(d, { aes = '', macroarea = '' } = {}) {
  if (!d || !d.id) return null;
  const classification = (d.classification || []).map((c) => c.name).filter(Boolean);
  return {
    glottocode: d.id,
    name: d.name || '',
    family: classification[0] || d.name || '',
    classification,
    lat: num(d.latitude),
    lon: num(d.longitude),
    endangerment: endangermentDe(aes),
    macroarea: macroareaDe(macroarea),
    glottologUrl: `https://glottolog.org/resource/languoid/id/${d.id}`,
    summary: '',
    wikiUrl: '',
  };
}

// ── Routes ──────────────────────────────────────────────────────────────────

const ok = (data, cacheSeconds = 0) => jsonResponse(data, 200, cacheSeconds);

export async function handlePlanetRoutes(request, env, ctx, url, path, method) {
  if (!path.startsWith('/api/planet/') || method !== 'GET') return NO_MATCH;
  const params = url.searchParams;

  // GET /api/planet/species?q=&lat=&lon=&radius=&page=
  if (path === '/api/planet/species') {
    const base = { items: [], count: 0, source: 'iNaturalist', sourceUrl: 'https://www.inaturalist.org' };
    const query = validateSpeciesQuery(params);
    if (query.error) return ok({ ...base, error: query.error });
    try {
      const d = await fetchSource(speciesUrl(query), { ttl: 900, retries: 1 });
      const items = (d.results || []).map(mapObservation).filter(Boolean);
      const total = num(d.total_results) ?? items.length;
      return ok({ ...base, items, count: items.length, total, page: query.page, hasMore: query.page * 30 < total }, 300);
    } catch (_) {
      return ok({ ...base, error: 'iNaturalist ist gerade nicht erreichbar.' });
    }
  }

  // GET /api/planet/species/taxon?id=
  if (path === '/api/planet/species/taxon') {
    const id = validateId(params.get('id'));
    if (!id) return ok({ error: 'Ungültige Art-ID.' });
    let t;
    try {
      const d = await fetchSource(`${INAT_API}/taxa/${id}?locale=de`, { ttl: 86400, retries: 1 });
      t = d.results && d.results[0];
    } catch (e) {
      return ok({ error: /404/.test(e.message) ? 'Art nicht gefunden.' : 'iNaturalist ist gerade nicht erreichbar.' });
    }
    const taxon = mapTaxon(t);
    if (!taxon) return ok({ error: 'Art nicht gefunden.' });
    const titles = [...new Set([deWikiTitle(t.wikipedia_url), taxon.name, taxon.sciName].filter(Boolean))];
    let wiki = { summary: '', wikiUrl: '' };
    for (const title of titles) {
      wiki = await wikiSummary(title, 86400);
      if (wiki.summary) break;
    }
    if (!wiki.summary && t.wikipedia_summary && /de\.wikipedia/.test(t.wikipedia_url || '')) {
      wiki = { summary: shorten(htmlToText(t.wikipedia_summary), 900), wikiUrl: t.wikipedia_url };
    }
    return ok({
      ...taxon, ...wiki,
      source: 'iNaturalist · Wikipedia',
      sourceUrl: `https://www.inaturalist.org/taxa/${taxon.taxonId}`,
    }, 3600);
  }

  // GET /api/planet/sky?lat=&lon=
  if (path === '/api/planet/sky') {
    const lat = parseCoord(params.get('lat'), -90, 90);
    const lon = parseCoord(params.get('lon'), -180, 180);
    if (lat.error || lon.error) return ok({ planets: [], iss: null, error: 'Ungültige Koordinaten.' });
    const la = lat.value ?? 51.16;
    const lo = lon.value ?? 10.45;
    const [planets, iss] = await Promise.allSettled([
      fetchSource(`https://api.visibleplanets.dev/v3?latitude=${la}&longitude=${lo}`, { ttl: 300, timeout: 10000 }),
      fetchSource('https://api.wheretheiss.at/v1/satellites/25544', { ttl: 20, timeout: 12000 }),
    ]);
    const body = {
      planets: planets.status === 'fulfilled' ? mapPlanets(planets.value) : [],
      iss: iss.status === 'fulfilled' ? mapIss(iss.value) : null,
      source: 'visibleplanets.dev · wheretheiss.at',
      sourceUrl: 'https://visibleplanets.dev',
    };
    if (planets.status === 'rejected' && iss.status === 'rejected') body.error = 'Himmelsdaten sind gerade nicht erreichbar.';
    else if (planets.status === 'rejected') body.error = 'Planetendaten sind gerade nicht erreichbar.';
    return ok(body);
  }

  // GET /api/planet/apod
  if (path === '/api/planet/apod') {
    const cache = typeof caches !== 'undefined' ? caches.default : null;
    const cacheKey = 'https://planet.cache.weltenbibliothek/apod-de-2';
    const hit = cache ? await cache.match(cacheKey).catch(() => null) : null;
    if (hit) return ok(await hit.json(), 3600);
    let apod = null;
    try {
      const key = env.NASA_API_KEY || 'DEMO_KEY';
      apod = mapApod(await fetchSource(
        `https://api.nasa.gov/planetary/apod?api_key=${encodeURIComponent(key)}&thumbs=true`,
        { ttl: 21600, timeout: 10000 },
      ));
    } catch (_) { /* fall back to the RSS feed */ }
    if (!apod) {
      try {
        apod = parseApodRss(await fetchSource('https://science.nasa.gov/feed/apod-basic/', { as: 'text', ttl: 21600 }));
      } catch (_) { /* reported below */ }
    }
    if (!apod) return ok({ error: 'Das Astronomiebild des Tages ist gerade nicht erreichbar.' });
    const original = cleanApod(apod.explanation);
    const [title, explanation] = await Promise.all([apodDeutsch(apod.title, env), apodDeutsch(original, env)]);
    const body = {
      date: apod.date,
      title: apod.title,
      titleDe: title.text,
      explanationDe: explanation.text,
      explanation: original,
      translated: explanation.translated,
      mediaType: apod.mediaType,
      url: apod.url,
      hdUrl: apod.hdUrl,
      thumbnailUrl: apod.thumbnailUrl,
      copyright: apod.copyright,
      source: 'NASA APOD',
      sourceUrl: 'https://apod.nasa.gov',
    };
    // Only translated answers are kept, so a failed translation is retried.
    if (cache && body.translated) {
      const put = cache.put(cacheKey, new Response(JSON.stringify(body), { headers: { 'Cache-Control': 'max-age=21600' } }))
        .catch(() => {});
      if (ctx && typeof ctx.waitUntil === 'function') ctx.waitUntil(put); else await put;
    }
    return ok(body, body.translated ? 3600 : 0);
  }

  // GET /api/planet/events?category=
  if (path === '/api/planet/events') {
    const base = { items: [], count: 0, source: 'NASA EONET', sourceUrl: 'https://eonet.gsfc.nasa.gov' };
    const category = (params.get('category') || '').trim();
    if (category && !EONET_CATEGORIES[category]) return ok({ ...base, error: 'Unbekannte Kategorie.' });
    const cats = category || Object.keys(EONET_CATEGORIES).join(',');
    try {
      const d = await fetchSource(
        `https://eonet.gsfc.nasa.gov/api/v3/events?status=open&limit=200&category=${cats}`,
        { ttl: 1800, timeout: 15000 },
      );
      const items = (d.events || []).map(mapEonetEvent).filter(Boolean)
        .sort((a, b) => b.last.localeCompare(a.last));
      return ok({ ...base, items, count: items.length }, 600);
    } catch (_) {
      return ok({ ...base, error: 'NASA EONET ist gerade nicht erreichbar.' });
    }
  }

  // GET /api/planet/quakes?min=2.5|4.5&period=day|week
  if (path === '/api/planet/quakes') {
    const base = { items: [], count: 0, source: 'USGS', sourceUrl: 'https://earthquake.usgs.gov' };
    const q = validateQuakeQuery(params);
    if (q.error) return ok({ ...base, error: q.error });
    try {
      const d = await fetchSource(
        `https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/${q.min}_${q.period}.geojson`,
        { ttl: 600 },
      );
      const items = (d.features || []).map(mapQuake).filter(Boolean)
        .sort((a, b) => b.time.localeCompare(a.time));
      return ok({ ...base, items, count: items.length }, 300);
    } catch (_) {
      return ok({ ...base, error: 'USGS-Erdbebendaten sind gerade nicht erreichbar.' });
    }
  }

  // GET /api/planet/volcanoes
  if (path === '/api/planet/volcanoes') {
    const base = {
      items: [], count: 0,
      source: 'Smithsonian Global Volcanism Program',
      sourceUrl: 'https://volcano.si.edu/reports_weekly.cfm',
    };
    try {
      const items = parseVolcanoRss(await fetchLatin1('https://volcano.si.edu/news/WeeklyVolcanoRSS.xml', 21600));
      return ok({ ...base, items, count: items.length }, 3600);
    } catch (_) {
      return ok({ ...base, error: 'Der Vulkan-Wochenbericht ist gerade nicht erreichbar.' });
    }
  }

  // GET /api/planet/language?glottocode=&wiki=
  if (path === '/api/planet/language') {
    const code = validateGlottocode(params.get('glottocode'));
    if (!code) return ok({ error: 'Ungültiger Glottocode (Beispiel: stan1293).' });
    const wikiTitle = validateWikiTitle(params.get('wiki'));
    if (wikiTitle === null) return ok({ error: 'Ungültiger Wikipedia-Titel.' });
    const week = 604800;
    const [languoid, aes, macro, wiki] = await Promise.allSettled([
      fetchSource(`https://glottolog.org/resource/languoid/id/${code}.json`, { ttl: week }),
      fetchSource(`https://glottolog.org/valuesets/aes-${code}`, { as: 'text', ttl: week }),
      fetchSource(`https://glottolog.org/valuesets/macroarea-${code}`, { as: 'text', ttl: week }),
      wikiSummary(wikiTitle, week),
    ]);
    if (languoid.status === 'rejected') {
      return ok({
        error: /404/.test(languoid.reason?.message || '') ? 'Sprache nicht gefunden.' : 'Glottolog ist gerade nicht erreichbar.',
      });
    }
    const lang = mapLanguoid(languoid.value, {
      aes: aes.status === 'fulfilled' ? parseValuesetValue(aes.value) : '',
      macroarea: macro.status === 'fulfilled' ? parseValuesetValue(macro.value) : '',
    });
    if (!lang) return ok({ error: 'Sprache nicht gefunden.' });
    const w = wiki.status === 'fulfilled' ? wiki.value : { summary: '', wikiUrl: '' };
    return ok({
      ...lang, summary: w.summary, wikiUrl: w.wikiUrl,
      source: 'Glottolog · Wikipedia', sourceUrl: 'https://glottolog.org',
    }, 3600);
  }

  return NO_MATCH;
}
