// /api/wissen/* -- "Gedaechtnis der Bibliothek", shared by every area of the app.
//
// Interface (all JSON, German texts for the user):
//
//   GET  /api/wissen/suche?q=&welt=&n=8
//        Meaning search over all worlds.
//        -> { art: 'bedeutung'|'stichwort', treffer: [Treffer] }
//   POST /api/wissen/frage            { frage, welt? }
//        "Frag die Bibliothek": answer only from found passages + Wikipedia.
//        -> { nichts: bool, saetze: [{text, quellen:[n]}], fundstellen: [Treffer],
//             beleg: {stufe, grund} | null }
//        Questions without answer are counted anonymously (admin gap list).
//   GET  /api/wissen/begriff?name=
//        -> { begriff: {id,name,art,beschreibung,welten,anzahl} | null,
//             fundstellen: [Treffer], verbunden: [{name, art, gewicht}] }
//   GET  /api/wissen/begriffe?tabelle=&id=      terms found in one source
//        -> { begriffe: [{name, art}] }
//   GET  /api/wissen/bruecken?tabelle=&id=      same idea in other worlds
//   POST /api/wissen/bruecken         { text, welt }  (content not in the index)
//        -> { treffer: [Treffer] }
//   POST /api/wissen/erklaeren        { begriff, kontext?, welt? }
//        -> { erklaerung, herkunft, beleg, querverweise: [Treffer], begriff }
//   POST /api/wissen/zusammenfassung  { tabelle, id } or { titel, text }
//        With tabelle/id the server loads title and text itself and shares the
//        result; free client text is answered but never cached.
//        -> { kernaussagen: [{text, absaetze:[n]}], absaetze: [String] }
//   POST /api/wissen/lernfragen       { tabelle, id } or { titel, text }  (same rule)
//        -> { fragen: [{frage, antwort, absatz}] }
//   POST /api/wissen/beleg            { aussage, quelle? }
//        -> { beleg: {stufe, grund} }
//   GET  /api/wissen/stand            -> { abschnitte, eingebettet, begriffe }
//   GET  /api/wissen/luecken          admin: [{frage, welt, anzahl, letzte}]
//   POST /api/wissen/index            admin: one indexer step now
//
// Treffer = { id, welt, titel, ort: {art, id?, code?, url?}, auszug, quelle_url,
//             beleg: {stufe, grund} | null, aehnlichkeit }
// AI routes (frage, erklaeren, zusammenfassung, lernfragen, beleg, POST bruecken)
// are limited per IP address by WISSEN_LIMITER and fail closed without it.
// Bodies are read up to MAX_BODY bytes. GET suche and GET begriff use the
// more generous SUCHE_LIMITER; without it, or when it says no, they fall back
// to keyword search without Workers AI instead of failing.
//
// ort.art: vorhang_modul | ursprung_modul | buch | artikel | thema | zeitleiste
//          | symbol | web

import { aiJson, AI_BUSY_MSG } from '../lib/ai.js';
import { requireAdmin } from '../lib/auth.js';
import { rateLimitKey } from '../../media.mjs';
import { readBounded } from './vorhang_detector.js';
import { NO_MATCH } from '../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../lib/http.js';
import {
  FRAGE_SYSTEM, WISSEN_SCHWELLE, WISSEN_WELTEN, absaetze, fundstellenBlock,
  cacheSchluessel, pruefeAntwort, pruefeBeleg, quelleText, rpc, runWissenIndex, sb, schluessel,
  suchen, treffer,
} from '../lib/wissen.js';

const welt = (w) => (WISSEN_WELTEN.includes(String(w || '')) ? String(w) : null);
const zahl = (v, d, max) => Math.min(Math.max(parseInt(v || d, 10) || d, 1), max);

export const MAX_BODY = 32 * 1024;

const KI_ROUTEN = new Set([
  '/api/wissen/frage', '/api/wissen/erklaeren', '/api/wissen/zusammenfassung',
  '/api/wissen/lernfragen', '/api/wissen/beleg', '/api/wissen/bruecken',
]);

class ZuGross extends Error {}

/** Reads a JSON body of at most MAX_BODY bytes. */
async function body(request) {
  let raw;
  try {
    raw = await readBounded(request, MAX_BODY);
  } catch (_) {
    throw new ZuGross();
  }
  try { return JSON.parse(raw || '{}') || {}; } catch (_) { return {}; }
}

/** True when this request may use Workers AI for the meaning search. */
async function sucheMitKi(request, env) {
  if (!env.SUCHE_LIMITER) return false;
  const key = rateLimitKey(request.headers.get('CF-Connecting-IP') || 'unknown');
  try { return (await env.SUCHE_LIMITER.limit({ key })).success === true; } catch (_) { return false; }
}

/** Title and text for summary and questions: from the index when the client
 *  names a source (shared cache), otherwise the client's text (no cache). */
async function textQuelle(env, b) {
  const tabelle = String(b.tabelle || '').slice(0, 60);
  const id = String(b.id || '').slice(0, 120);
  if (tabelle && id) {
    const q = await quelleText(env, tabelle, id).catch(() => null);
    if (q) return { ...q, teilen: true, tabelle, id };
  }
  return { titel: String(b.titel || ''), text: String(b.text || '').slice(0, 20000), teilen: false };
}

/** Caches a JSON answer of a POST under a synthetic GET key for [sek] seconds.
 *  The key must be a SHA-256 over every prompt input; null means no cache. */
async function mitCache(key, sek, fn) {
  if (!key) return fn();
  const cache = typeof caches !== 'undefined' ? caches.default : null;
  const req = new Request(`https://wissen.cache/${key}`);
  if (cache) {
    const hit = await cache.match(req).catch(() => null);
    if (hit) return hit.json();
  }
  const data = await fn();
  if (cache && data) {
    await cache.put(req, new Response(JSON.stringify(data), {
      headers: { 'Content-Type': 'application/json', 'Cache-Control': `max-age=${sek}` },
    })).catch(() => {});
  }
  return data;
}

/** First German Wikipedia article for a question, as an open source. */
export async function wikipediaFundstelle(frage) {
  try {
    const s = await fetch(
      `https://de.wikipedia.org/w/api.php?action=query&list=search&srlimit=1&format=json&srsearch=${encodeURIComponent(frage.slice(0, 200))}`,
      { headers: { 'User-Agent': 'Weltenbibliothek/1.0' }, signal: AbortSignal.timeout(5000) },
    );
    if (!s.ok) return null;
    const titel = (await s.json())?.query?.search?.[0]?.title;
    if (!titel) return null;
    const e = await fetch(
      `https://de.wikipedia.org/api/rest_v1/page/summary/${encodeURIComponent(titel)}`,
      { headers: { 'User-Agent': 'Weltenbibliothek/1.0' }, signal: AbortSignal.timeout(5000) },
    );
    if (!e.ok) return null;
    const d = await e.json();
    if (!d?.extract) return null;
    const url = d.content_urls?.desktop?.page || `https://de.wikipedia.org/wiki/${encodeURIComponent(titel)}`;
    return {
      id: null, welt: null, titel: `Wikipedia: ${d.title || titel}`, ort: { art: 'web', url },
      text: d.extract, auszug: d.extract.slice(0, 280), quelle_url: url, beleg: null, aehnlichkeit: null,
    };
  } catch (_) {
    return null;
  }
}

/** "Frag die Bibliothek". Exported for tests. */
export async function frageBeantworten(env, frage, w) {
  const q = String(frage || '').trim().slice(0, 400);
  const gefunden = await suchen(env, q, { anzahl: 6 });
  const eigen = gefunden.art === 'bedeutung' ? gefunden.treffer.slice(0, 5) : gefunden.treffer.slice(0, 3);
  const fundstellen = [...eigen];
  if (eigen.length) {
    // Full passage texts for the prompt (the hits carry only an excerpt).
    const ids = eigen.map((t) => t.id).filter(Boolean);
    const volltexte = ids.length
      ? await sb(env, `wissen_quellen?select=id,text&id=in.(${ids.join(',')})`).catch(() => [])
      : [];
    const text = new Map((volltexte || []).map((r) => [r.id, r.text]));
    eigen.forEach((t) => { t.text = text.get(t.id) || t.auszug; });
    const wiki = await wikipediaFundstelle(q);
    if (wiki) fundstellen.push(wiki);
  }
  let ergebnis = { saetze: [], beleg: null };
  if (fundstellen.length) {
    const json = await aiJson(env, FRAGE_SYSTEM,
      `Frage: ${q}\n\nFundstellen:\n${fundstellenBlock(fundstellen)}`, 900);
    ergebnis = pruefeAntwort(json, fundstellen.length);
  }
  const fs = fundstellen.map((t) => { const { text: _t, ...rest } = t; return rest; });
  if (!ergebnis.saetze.length) {
    const key = schluessel(q);
    if (key) {
      await rpc(env, 'wissen_luecke_zaehlen', { p_schluessel: key, p_frage: q, p_welt: welt(w) }).catch(() => {});
    }
    return { nichts: true, saetze: [], fundstellen: fs.filter((t) => t.id), beleg: null };
  }
  return { nichts: false, saetze: ergebnis.saetze, fundstellen: fs, beleg: ergebnis.beleg };
}

async function begriffSuchen(env, name) {
  const key = schluessel(name);
  if (!key) return null;
  let rows = await sb(env, `wissen_begriffe?select=*&schluessel=eq.${encodeURIComponent(key)}&limit=1`);
  if (!rows?.length) {
    rows = await sb(env,
      `wissen_begriffe?select=*&name=ilike.${encodeURIComponent(`*${String(name).trim().slice(0, 60)}*`)}&order=anzahl.desc&limit=1`);
  }
  return rows?.[0] || null;
}

async function begriffDetails(env, b) {
  const [fund, a, z] = await Promise.all([
    sb(env, `wissen_fundstellen?select=quelle:wissen_quellen(id,welt,titel,ort,text,quelle_url,beleg_stufe,beleg_grund)&begriff_id=eq.${b.id}&limit=30`),
    sb(env, `wissen_verbindungen?select=gewicht,b:wissen_begriffe!wissen_verbindungen_b_id_fkey(name,art)&a_id=eq.${b.id}&order=gewicht.desc&limit=12`),
    sb(env, `wissen_verbindungen?select=gewicht,a:wissen_begriffe!wissen_verbindungen_a_id_fkey(name,art)&b_id=eq.${b.id}&order=gewicht.desc&limit=12`),
  ]);
  const verbunden = [
    ...(a || []).map((r) => ({ ...r.b, gewicht: r.gewicht })),
    ...(z || []).map((r) => ({ ...r.a, gewicht: r.gewicht })),
  ].filter((v) => v.name).sort((x, y) => y.gewicht - x.gewicht).slice(0, 12);
  return {
    fundstellen: (fund || []).map((r) => r.quelle).filter(Boolean).map(treffer),
    verbunden,
  };
}

const ERKLAER_SYSTEM = `Du erklaerst einen Begriff fuer Leserinnen und Leser der Weltenbibliothek.
Antworte auf Deutsch, Alltagssprache, ruhig, ohne Werbung und ohne Angst zu machen.
"erklaerung": 2 bis 3 kurze Saetze, was der Begriff hier bedeutet. Nutze den Zusammenhang und die Fundstellen.
"herkunft": 1 Satz zur Herkunft des Wortes oder der Idee (Sprache, Zeit, Person). Wenn unbekannt: "Herkunft nicht sicher bekannt."
"beleg": wie gut die Sache selbst belegt ist: "belegt", "berichtet", "umstritten" oder "offen", mit kurzer Begruendung.
Format: {"erklaerung":"...","herkunft":"...","beleg":{"stufe":"belegt","grund":"..."}}`;

const KERN_SYSTEM = `Fasse ein Kapitel in Kernaussagen zusammen.
Die Absaetze sind nummeriert. Nenne 3 bis 6 Kernaussagen, je ein kurzer klarer Satz auf Deutsch.
Jede Kernaussage nennt in "absaetze" die Nummern der Absaetze, aus denen sie stammt. Nichts hinzuerfinden.
Format: {"kernaussagen":[{"text":"...","absaetze":[1,2]}]}`;

const LERN_SYSTEM = `Erstelle 3 bis 5 kurze Lernfragen zu einem Text, zum spaeteren Wiederholen.
Jede Frage ist mit einem Satz aus dem Text zu beantworten. Deutsch, Alltagssprache.
"absatz": Nummer des Absatzes, in dem die Antwort steht.
Format: {"fragen":[{"frage":"...","antwort":"...","absatz":1}]}`;

const BELEG_SYSTEM = `Schaetze ein, wie gut eine Aussage belegt ist.
"belegt": durch Akten, Messungen oder gesicherte Forschung bestaetigt.
"berichtet": von Zeugen oder einzelnen Quellen erzaehlt, nicht bewiesen.
"umstritten": Fachleute widersprechen sich.
"offen": ungeklaert.
"grund": zwei kurze sachliche Saetze auf Deutsch: wer es sagt und was dazu bekannt ist.
In "grund" keines dieser Woerter: belegt, unbelegt, berichtet, umstritten, widerlegt, Geruecht, Mythos. Kein Urteil, der Leser entscheidet selbst.
Format: {"stufe":"berichtet","grund":"..."}`;

function nummerierteAbsaetze(text) {
  const liste = absaetze(text);
  return { liste, block: liste.map((a, i) => `(${i + 1}) ${a.slice(0, 600)}`).join('\n') };
}

export async function handleWissenRoutes(request, env, ctx, url, path, method) {
  if (!path.startsWith('/api/wissen/')) return NO_MATCH;
  const p = url.searchParams;

  if (method === 'POST' && KI_ROUTEN.has(path)) {
    // Fails closed: without the limiter the free AI quota would be open.
    if (!env.WISSEN_LIMITER) return errorResponse(AI_BUSY_MSG, 503, 'AI_BUSY');
    const key = rateLimitKey(request.headers.get('CF-Connecting-IP') || 'unknown');
    let ok = false;
    try { ok = (await env.WISSEN_LIMITER.limit({ key })).success; } catch (_) { ok = false; }
    if (!ok) {
      return errorResponse('Zu viele Anfragen in kurzer Zeit. Bitte warte eine Minute.', 429, 'RATE_LIMITED');
    }
  }

  try {
    if (path === '/api/wissen/suche' && method === 'GET') {
      const q = (p.get('q') || '').trim();
      if (q.length < 2) return errorResponse('Bitte mindestens zwei Zeichen eingeben.', 400, 'MISSING_PARAM');
      const ohneKi = !(await sucheMitKi(request, env));
      const r = await suchen(env, q, { anzahl: zahl(p.get('n'), 8, 20), nurWelt: welt(p.get('welt')), ohneKi });
      // Keyword fallbacks are not cached, so the meaning search returns soon.
      return jsonResponse(r, 200, ohneKi ? 0 : 600);
    }

    if (path === '/api/wissen/frage' && method === 'POST') {
      const b = await body(request);
      const frage = String(b.frage || '').trim();
      if (frage.length < 3) return errorResponse('Bitte eine Frage eingeben.', 400, 'MISSING_PARAM');
      return jsonResponse(await frageBeantworten(env, frage, b.welt));
    }

    if (path === '/api/wissen/begriff' && method === 'GET') {
      const name = (p.get('name') || '').trim();
      if (!name) return errorResponse('Welcher Begriff?', 400, 'MISSING_PARAM');
      const b = await begriffSuchen(env, name);
      if (!b) {
        const ohneKi = !(await sucheMitKi(request, env));
        const s = await suchen(env, name, { anzahl: 6, ohneKi }).catch(() => ({ treffer: [] }));
        return jsonResponse({ begriff: null, fundstellen: s.treffer, verbunden: [] }, 200, ohneKi ? 0 : 600);
      }
      return jsonResponse({ begriff: b, ...(await begriffDetails(env, b)) }, 200, 600);
    }

    if (path === '/api/wissen/begriffe' && method === 'GET') {
      const tabelle = p.get('tabelle') || '';
      const id = p.get('id') || '';
      if (!tabelle || !id) return errorResponse('tabelle und id fehlen', 400, 'MISSING_PARAM');
      const rows = await sb(env,
        `wissen_fundstellen?select=begriff:wissen_begriffe(name,art,anzahl),quelle:wissen_quellen!inner(quelle_tabelle,quelle_id)&quelle.quelle_tabelle=eq.${encodeURIComponent(tabelle)}&quelle.quelle_id=eq.${encodeURIComponent(id)}&limit=60`);
      const seen = new Set();
      const begriffe = [];
      for (const r of rows || []) {
        if (!r.begriff || seen.has(r.begriff.name)) continue;
        seen.add(r.begriff.name);
        begriffe.push(r.begriff);
      }
      begriffe.sort((a, b2) => (b2.anzahl || 0) - (a.anzahl || 0));
      return jsonResponse({ begriffe: begriffe.slice(0, 16) }, 200, 1800);
    }

    if (path === '/api/wissen/bruecken' && method === 'GET') {
      const tabelle = p.get('tabelle') || '';
      const id = p.get('id') || '';
      if (!tabelle || !id) return errorResponse('tabelle und id fehlen', 400, 'MISSING_PARAM');
      const rows = await rpc(env, 'wissen_bruecken', { tabelle, eintrag: id, anzahl: 4 });
      return jsonResponse({
        treffer: (rows || []).filter((r) => r.aehnlichkeit >= WISSEN_SCHWELLE).map(treffer),
      }, 200, 3600);
    }

    if (path === '/api/wissen/bruecken' && method === 'POST') {
      const b = await body(request);
      const text = String(b.text || '').trim().slice(0, 1500);
      if (text.length < 20) return jsonResponse({ treffer: [] });
      const eigeneWelt = welt(b.welt);
      const data = await mitCache(`bruecken-${await cacheSchluessel(['bruecken', eigeneWelt, text])}`, 86400, async () => {
        const r = await suchen(env, text, { anzahl: 12 });
        const seen = new Set();
        const out = [];
        for (const t of r.treffer) {
          if (t.welt === eigeneWelt || seen.has(t.titel)) continue;
          seen.add(t.titel);
          out.push(t);
        }
        return { treffer: out.slice(0, 4) };
      });
      return jsonResponse(data);
    }

    if (path === '/api/wissen/erklaeren' && method === 'POST') {
      const b = await body(request);
      const begriff = String(b.begriff || '').trim().slice(0, 80);
      if (begriff.length < 2) return errorResponse('Bitte einen Begriff antippen oder eingeben.', 400, 'MISSING_PARAM');
      const kontext = String(b.kontext || '').slice(0, 800);
      const data = await mitCache(`erklaeren-${await cacheSchluessel(['erklaeren', begriff, kontext])}`, 7 * 86400, async () => {
        const [g, s] = await Promise.all([
          begriffSuchen(env, begriff).catch(() => null),
          suchen(env, begriff, { anzahl: 5 }).catch(() => ({ treffer: [] })),
        ]);
        const details = g ? await begriffDetails(env, g).catch(() => ({ fundstellen: [], verbunden: [] })) : { fundstellen: [], verbunden: [] };
        const seen = new Set();
        const querverweise = [...details.fundstellen, ...s.treffer].filter((t) => {
          const k = `${t.ort?.art}:${t.ort?.id || t.ort?.code}`;
          if (seen.has(k)) return false;
          seen.add(k);
          return true;
        }).slice(0, 6);
        const json = await aiJson(env, ERKLAER_SYSTEM,
          `Begriff: ${begriff}\nZusammenhang: ${kontext || '(keiner)'}\n${g?.beschreibung ? `Bekannt aus der Bibliothek: ${g.beschreibung}\n` : ''}\nFundstellen:\n${fundstellenBlock(querverweise.slice(0, 4), 400)}`,
          500);
        return {
          begriff: g ? { name: g.name, art: g.art, welten: g.welten } : { name: begriff },
          erklaerung: String(json?.erklaerung || '').trim(),
          herkunft: String(json?.herkunft || '').trim(),
          beleg: pruefeBeleg(json?.beleg),
          querverweise,
          verbunden: details.verbunden.slice(0, 6),
        };
      });
      if (!data.erklaerung) return errorResponse(AI_BUSY_MSG, 503, 'AI_BUSY');
      return jsonResponse(data);
    }

    if (path === '/api/wissen/zusammenfassung' && method === 'POST') {
      const q = await textQuelle(env, await body(request));
      const { liste, block } = nummerierteAbsaetze(q.text);
      if (liste.length < 2) return errorResponse('Dieser Text ist zu kurz für eine Zusammenfassung.', 400, 'MISSING_PARAM');
      const titel = q.titel.slice(0, 120);
      const data = await mitCache(q.teilen ? `kern-${await cacheSchluessel(['kern', q.tabelle, q.id, titel, block])}` : null, 30 * 86400, async () => {
        const json = await aiJson(env, KERN_SYSTEM, `Titel: ${titel}\n\n${block}`, 900);
        const kern = (Array.isArray(json?.kernaussagen) ? json.kernaussagen : []).map((k) => ({
          text: String(k?.text || '').trim(),
          absaetze: [...new Set((k?.absaetze || []).map((n) => parseInt(n, 10)).filter((n) => n >= 1 && n <= liste.length))],
        })).filter((k) => k.text && k.absaetze.length).slice(0, 6);
        return kern.length ? { kernaussagen: kern, absaetze: liste.map((a) => a.slice(0, 400)) } : null;
      });
      if (!data) return errorResponse(AI_BUSY_MSG, 503, 'AI_BUSY');
      return jsonResponse(data);
    }

    if (path === '/api/wissen/lernfragen' && method === 'POST') {
      const q = await textQuelle(env, await body(request));
      const { liste, block } = nummerierteAbsaetze(q.text);
      if (liste.length < 1) return errorResponse('Dieser Text ist zu kurz für Lernfragen.', 400, 'MISSING_PARAM');
      const titel = q.titel.slice(0, 120);
      const data = await mitCache(q.teilen ? `lern-${await cacheSchluessel(['lern', q.tabelle, q.id, titel, block])}` : null, 30 * 86400, async () => {
        const json = await aiJson(env, LERN_SYSTEM, `Titel: ${titel}\n\n${block}`, 900);
        const fragen = (Array.isArray(json?.fragen) ? json.fragen : []).map((f) => ({
          frage: String(f?.frage || '').trim().slice(0, 200),
          antwort: String(f?.antwort || '').trim().slice(0, 300),
          absatz: Math.min(Math.max(parseInt(f?.absatz, 10) || 1, 1), liste.length),
        })).filter((f) => f.frage && f.antwort).slice(0, 5);
        return fragen.length ? { fragen } : null;
      });
      if (!data) return errorResponse(AI_BUSY_MSG, 503, 'AI_BUSY');
      return jsonResponse(data);
    }

    if (path === '/api/wissen/beleg' && method === 'POST') {
      const b = await body(request);
      const aussage = String(b.aussage || '').trim().slice(0, 1200);
      if (aussage.length < 10) return errorResponse('Zu wenig Text zum Einschätzen.', 400, 'MISSING_PARAM');
      const quelle = String(b.quelle || '').slice(0, 200);
      const data = await mitCache(`beleg-${await cacheSchluessel(['beleg', aussage, quelle])}`, 30 * 86400, async () => {
        const json = await aiJson(env, BELEG_SYSTEM, `Aussage: ${aussage}\nQuelle: ${quelle || '(keine Angabe)'}`, 300);
        const beleg = pruefeBeleg(json);
        return beleg ? { beleg } : null;
      });
      if (!data) return errorResponse(AI_BUSY_MSG, 503, 'AI_BUSY');
      return jsonResponse(data);
    }

    if (path === '/api/wissen/stand' && method === 'GET') {
      const zaehle = async (q) => {
        const res = await fetch(`${SUPABASE_URL}/rest/v1/${q}&limit=1`, {
          headers: { apikey: env.SUPABASE_ANON_KEY || '', Authorization: `Bearer ${env.SUPABASE_ANON_KEY || ''}`, Prefer: 'count=exact' },
        });
        return parseInt((res.headers.get('Content-Range') || '0/0').split('/')[1], 10) || 0;
      };
      const [abschnitte, eingebettet, begriffe] = await Promise.all([
        zaehle('wissen_quellen?select=id'),
        zaehle('wissen_quellen?select=id&embedding=not.is.null'),
        zaehle('wissen_begriffe?select=id'),
      ]);
      // When the indexer last wrote, null when it never did.
      let zuletzt = null;
      try {
        zuletzt = (await sb(env, 'wissen_index_stand?select=zuletzt&order=zuletzt.desc&limit=1'))?.[0]?.zuletzt ?? null;
      } catch (e) {
        console.error('wissen stand:', e.message);
      }
      return jsonResponse({ abschnitte, eingebettet, begriffe, zuletzt }, 200, 300);
    }

    if (path === '/api/wissen/luecken' && method === 'GET') {
      const check = await requireAdmin(request, env);
      if (check.response) return check.response;
      const rows = await sb(env, 'wissen_luecken?select=frage,welt,anzahl,erste,letzte&order=anzahl.desc,letzte.desc&limit=200');
      return jsonResponse({ luecken: rows || [] });
    }

    if (path === '/api/wissen/index' && method === 'POST') {
      const check = await requireAdmin(request, env, { needHighPrivilege: true });
      if (check.response) return check.response;
      return jsonResponse(await runWissenIndex(env));
    }
  } catch (e) {
    if (e instanceof ZuGross) return errorResponse('Der Text ist zu lang.', 413, 'TOO_LARGE');
    const busy = e?.message === AI_BUSY_MSG;
    return errorResponse(
      busy ? AI_BUSY_MSG : 'Die Bibliothek ist gerade nicht erreichbar. Bitte gleich noch einmal versuchen.',
      busy ? 503 : 502,
      busy ? 'AI_BUSY' : 'EXTERNAL_API_FAILED',
    );
  }

  return errorResponse(`Endpoint '${path}' nicht gefunden`, 404);
}

