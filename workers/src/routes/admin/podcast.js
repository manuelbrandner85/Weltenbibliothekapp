// Podcast per world (admin side). Routes under /api/admin/podcast:
//   GET    ?world=                    all episodes of a world (any status)
//   POST   {world, topic, format, minutes, tone, speakers, sources, next}
//                                     creates the episode and writes the script
//   POST   :id/skript                 writes the script again
//   PUT    :id {title, summary, topic, script}  saves the admin's edits
//   POST   :id/vertonen {probe}       GitHub Actions speaks it (podcast.yml)
//   POST   :id/freigeben | :id/zurueckziehen | :id/abbrechen
//   POST   upload {world, topic, title, summary, durationSec, data}
//                                     new finished episode from an MP3 made on
//                                     Wondercraft (base64), stored in Supabase
//   POST   :id/audio {durationSec, data}  replaces the MP3 of an episode
//   POST   :id/bild                   the AI suggests a new cover picture
//   POST   :id/bild-ok                confirms the suggested picture
//   DELETE :id                        removes the episode and its audio files
//   GET    stimmen                    voices to choose from, with sample state
//   GET    stimmen/:name              plays the sample of an own voice (private)
//   POST   stimmen                    GitHub makes the samples again
// Users read released episodes straight from Supabase (RLS: status
// 'freigegeben'). The audio lives in the public storage bucket "podcast"
// under unguessable names; the owner's voice recording and its samples only
// in the private bucket "stimmen".
import { publicMediaUrl } from '../../../media.mjs';
import { logAudit } from '../../lib/admin-helpers.js';
import { frageKis } from '../../lib/ki-kette.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import {
  EIGENE_STIMMEN, FORMATE, PODCAST_WELTEN, SPRECHER, baueSkriptAnfrage, bereinigeQuellen, geschaetzteDauer,
  htmlZuText, leseSkript, mitMarke, englischeBegriffe, ausspracheAnfrage, leseAussprache, mitAussprache, passendesFormat, pruefeSkript, waehleSprecher,
} from '../../lib/podcast.js';
import { ghApi, ghConfig } from './werkstatt.js';

const ROLLEN = ['admin', 'root_admin', 'content_editor'];
const ID = /^[0-9a-f-]{36}$/;
const jetzt = () => new Date().toISOString();
const MAX_MP3 = 25 * 1024 * 1024;
const SPEICHER = '/storage/v1/object/public/podcast/';

/** Decodes base64 and checks that the bytes look like an MP3 file. */
export function leseMp3(data) {
  if (typeof data !== 'string' || data.length < 2000) return { fehler: 'Keine MP3-Datei erhalten.' };
  let bytes;
  try {
    const bin = atob(data.replace(/^data:[^,]*,/, ''));
    bytes = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  } catch (_) { return { fehler: 'Die Datei konnte nicht gelesen werden.' }; }
  if (bytes.length > MAX_MP3) return { fehler: 'Die Datei ist zu groß (höchstens 25 MB).' };
  const id3 = bytes[0] === 0x49 && bytes[1] === 0x44 && bytes[2] === 0x33;
  const frame = bytes[0] === 0xff && (bytes[1] & 0xe0) === 0xe0;
  if (!id3 && !frame) return { fehler: 'Das ist keine MP3-Datei.' };
  return { bytes };
}

const BILDSTIL = {
  materie: 'documentary photograph, natural daylight, muted earthy tones, real place, archival mood',
  energie: 'calm spiritual photograph, warm golden and turquoise light, soft glow, serene',
  vorhang: 'dark cinematic photograph, mysterious, dramatic low light, fog, deep shadows',
  ursprung: 'ancient history photograph, archaeological site, golden hour, sense of deep time',
};

const OHNE_SCHRIFT = 'The picture contains no text at all: no letters, no words, no numbers, no signs, ' +
  'no book titles, no posters, no logos, no watermark, no captions.';

/** Chat messages that turn the episode into one concrete picture scene (English, wordless). */
export function szenenAnfrage(ep) {
  const worum = [ep.topic, ep.title, String(ep.summary || '').slice(0, 400)].filter(Boolean).join(' – ');
  return [
    { role: 'system', content: 'You describe one photograph for a podcast cover. Answer with one English paragraph of ' +
      '40 to 80 words and nothing else. Describe only what is visible: the main subject, the place, the light and the ' +
      'camera view. The subject must show the topic directly and recognisably. Never mention text, titles, letters, ' +
      'signs, books with titles, screens, posters or logos. No people unless the topic needs them.' },
    { role: 'user', content: `Podcast episode: ${worum}` },
  ];
}

/** Cleans the scene answer; null when unusable. Drops sentences that ask for writing. */
export function leseSzene(t) {
  const roh = String(t || '').replace(/^[\s"'„*]+|[\s"'“*]+$/g, '').replace(/\s+/g, ' ').trim();
  const saetze = roh.split(/(?<=[.!?])\s+/)
    .filter((x) => !/\b(text|title|letter|word|caption|sign|logo|poster|label|inscription|writing)s?\b/i.test(x));
  const szene = saetze.join(' ').slice(0, 700);
  return szene.split(' ').length >= 12 ? szene : null;
}

/** Prompt for a cover picture; scene from the text AI, else a plain fallback without the title. */
export function bildAnfrage(ep, szene) {
  const motiv = szene || `A photograph that shows ${ep.topic} directly and recognisably.`;
  return `${motiv} Style: ${BILDSTIL[ep.world] || BILDSTIL.vorhang}. Photorealistic square image, one clear subject, ` +
    'everything rests naturally on the ground or its support, correct anatomy if people appear, high detail. ' +
    OHNE_SCHRIFT;
}

/** Reads the picture check answer: {schrift, passt}; null when not understood. */
export function lesePruefung(t) {
  const s = String(t || '');
  const a = s.indexOf('{'), b = s.lastIndexOf('}');
  if (a >= 0 && b > a) {
    try {
      const j = JSON.parse(s.slice(a, b + 1));
      if (typeof j.text === 'boolean' && typeof j.fits === 'boolean') return { schrift: j.text, passt: j.fits };
    } catch (_) { /* fall through */ }
  }
  return null;
}

/** Storage path of an uploaded file, or null for GitHub assets. */
export function speicherPfad(url) {
  const i = String(url || '').indexOf(SPEICHER);
  if (i < 0) return null;
  const p = url.slice(i + SPEICHER.length).split('?')[0];
  return /^[0-9a-f-]{36}-p?\d+\.mp3$/.test(p) ? p : null;
}

async function quellenText(quellen) {
  const teile = [];
  for (const q of quellen) {
    if (q.art === 'text') { teile.push(`[${q.titel}]\n${q.wert.slice(0, 6000)}`); continue; }
    let text = '';
    try {
      const r = await fetch(q.wert, {
        headers: { 'User-Agent': 'Mozilla/5.0 (Weltenbibliothek Podcast)', Accept: 'text/html,text/plain' },
        redirect: 'follow', signal: AbortSignal.timeout(8000),
      });
      const typ = r.headers.get('content-type') || '';
      if (r.ok && /text|html|json/.test(typ)) text = htmlZuText((await r.text()).slice(0, 250_000)).slice(0, 5000);
    } catch (_) { /* source not reachable, the link alone is still listed */ }
    teile.push(`[${q.titel || q.wert}] ${q.wert}\n${text || '(Seite nicht lesbar, nur als Hinweis verwenden)'}`);
  }
  return teile.join('\n\n').slice(0, 16000);
}

export async function handleAdminPodcast(request, env, ctx, url, path, method, caller, svcKey, svcHeaders) {
  if (!path.startsWith('/api/admin/podcast')) return NO_MATCH;
  if (!ROLLEN.includes(caller.role)) return errorResponse('Keine Berechtigung für Podcasts', 403, 'forbidden');
  if (!svcKey) return errorResponse('Datenbank nicht konfiguriert', 503);

  const rest = `${SUPABASE_URL}/rest/v1/podcast_episodes`;
  const lade = async (id) => {
    const r = await fetch(`${rest}?id=eq.${id}&select=*`, { headers: svcHeaders });
    const a = r.ok ? await r.json() : [];
    return a[0] || null;
  };
  const speichere = async (id, felder) => {
    const r = await fetch(`${rest}?id=eq.${id}`, {
      method: 'PATCH', headers: { ...svcHeaders, Prefer: 'return=representation' },
      body: JSON.stringify({ ...felder, updated_at: jetzt() }),
    });
    const a = r.ok ? await r.json() : [];
    return a[0] || null;
  };
  const vorherige = async (welt, thema, nr) => {
    const r = await fetch(`${rest}?world=eq.${welt}&topic=eq.${encodeURIComponent(thema)}&episode_no=lt.${nr}` +
      '&select=title,summary&order=episode_no.desc&limit=1', { headers: svcHeaders });
    const a = r.ok ? await r.json() : [];
    return a[0] ? { titel: a[0].title, zusammenfassung: a[0].summary } : null;
  };
  // English terms («») get a German spelling of their English sound, so the
  // sentence stays German and only these words sound English. Known ones are reused.
  const sprechbar = async (zeilen, alteZeilen) => {
    const karte = {};
    for (const z of alteZeilen || []) Object.assign(karte, z && z.aussprache);
    const fehlt = englischeBegriffe(zeilen).filter((t) => !karte[t]).slice(0, 60);
    if (fehlt.length) {
      const ki = await frageKis(env, ausspracheAnfrage(fehlt), {
        maxTokens: 900, temperature: 0.2, ms: 20_000, gesamt: 25_000, staffel: 8_000, offen: true,
        pruefe: (t) => leseAussprache(t, fehlt),
      }).catch(() => ({}));
      Object.assign(karte, ki.wert || {});
    }
    return mitAussprache(zeilen, karte);
  };
  // Writes the script with a free AI; returns the saved row or an error text.
  const schreibe = async (ep, naechstes) => {
    const sprecher = waehleSprecher(ep.speakers);
    const nachrichten = baueSkriptAnfrage({
      welt: ep.world, thema: ep.topic, folge: ep.episode_no, format: ep.format, minuten: ep.minutes,
      ton: ep.tone, sprecher, quellenText: await quellenText(ep.sources || []),
      vorher: ep.episode_no > 1 ? await vorherige(ep.world, ep.topic, ep.episode_no) : null, naechstes,
    });
    const ki = await frageKis(env, nachrichten, {
      maxTokens: Math.min(8000, 400 + ep.minutes * 260), temperature: 0.7, ms: 85_000, gesamt: 95_000,
      staffel: 25_000, offen: true, pruefe: (t) => leseSkript(t, sprecher),
    });
    if (!ki.wert) {
      await speichere(ep.id, { status: ep.script?.length ? ep.status : 'entwurf', error: 'Skript: ' + (ki.gruende || []).slice(0, 3).join('; ') });
      return { fehler: 'Die kostenlosen KIs haben gerade kein brauchbares Skript geliefert. Bitte gleich noch einmal versuchen.' };
    }
    const zeilen = await sprechbar(mitMarke(ki.wert.zeilen, ep.world, sprecher), ep.script);
    const zeile = await speichere(ep.id, {
      title: ki.wert.titel || `${ep.topic} – Folge ${ep.episode_no}`,
      summary: ki.wert.zusammenfassung, script: zeilen, status: 'skript', error: null,
    });
    return { zeile, modell: ki.modell };
  };

  const svcStorage = { apikey: svcKey, Authorization: `Bearer ${svcKey}` };
  const legeAb = async (epId, bytes) => {
    const datei = `${epId}-${Date.now()}.mp3`;
    const r = await fetch(`${SUPABASE_URL}/storage/v1/object/podcast/${datei}`, {
      method: 'POST', headers: { ...svcStorage, 'Content-Type': 'audio/mpeg', 'x-upsert': 'true' }, body: bytes,
    }).catch(() => null);
    return r && r.ok ? `${SUPABASE_URL}${SPEICHER}${datei}` : null;
  };
  const entferne = async (audioUrl) => {
    const p = speicherPfad(audioUrl);
    if (p) await fetch(`${SUPABASE_URL}/storage/v1/object/podcast/${p}`, { method: 'DELETE', headers: svcStorage }).catch(() => {});
  };
  // Looks at a picture: any writing in it, and does it show the scene?
  const pruefeBild = async (b64, szene) => {
    const frage = 'Look at this picture. Answer only with JSON {"text": true|false, "fits": true|false}. ' +
      '"text" is true if any letters, words, numbers, signs, logos or writing are visible anywhere. ' +
      `"fits" is true if the picture clearly shows: ${szene.slice(0, 400)}`;
    if (env.GEMINI_API_KEY) {
      try {
        const r = await fetch('https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent' +
          `?key=${env.GEMINI_API_KEY}`, {
          method: 'POST', headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ contents: [{ parts: [{ text: frage }, { inline_data: { mime_type: 'image/png', data: b64 } }] }],
            generationConfig: { temperature: 0 } }),
          signal: AbortSignal.timeout(25_000),
        });
        if (r.ok) {
          const j = await r.json();
          const p = lesePruefung(j?.candidates?.[0]?.content?.parts?.map((x) => x.text || '').join(''));
          if (p) return p;
        }
      } catch (_) { /* next checker */ }
    }
    try {
      const bin = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
      const r = await env.AI.run('@cf/llava-hf/llava-1.5-7b-hf', { image: [...bin], prompt: frage, max_tokens: 60 });
      return lesePruefung(r?.description);
    } catch (_) { return null; }
  };
  // Draws up to three pictures and keeps the first one without writing that fits the topic.
  const malen = async (ep) => {
    if (!env.AI || !env.R2_BUCKET) return null;
    const ki = await frageKis(env, szenenAnfrage(ep), {
      maxTokens: 220, temperature: 0.8, ms: 20_000, gesamt: 25_000, staffel: 8_000, offen: true, pruefe: leseSzene,
    }).catch(() => ({}));
    const szene = ki.wert || null;
    let beste = null;
    for (let versuch = 0; versuch < 3; versuch++) {
      let b64;
      try {
        const r = await env.AI.run('@cf/black-forest-labs/flux-1-schnell', {
          prompt: bildAnfrage(ep, szene).slice(0, 2000), steps: 8, seed: Math.floor(Math.random() * 1e9),
        });
        b64 = r?.image;
      } catch (_) { b64 = null; }
      if (!b64) continue;
      const p = await pruefeBild(b64, szene || ep.topic);
      if (!p) { beste = beste || b64; break; }
      if (!p.schrift && p.passt) { beste = b64; break; }
      if (!p.schrift && !beste) beste = b64;
    }
    if (!beste) return null;
    try {
      const bin = Uint8Array.from(atob(beste), (c) => c.charCodeAt(0));
      const key = `podcast-covers/${ep.id}-${Date.now()}.png`;
      await env.R2_BUCKET.put(key, bin, { httpMetadata: { contentType: 'image/png' } });
      return publicMediaUrl(request, key);
    } catch (_) { return null; }
  };
  const bildWeg = async (u) => {
    const m = String(u || '').match(/podcast-covers\/[0-9a-f-]{36}-\d+\.png$/);
    if (m && env.R2_BUCKET) await env.R2_BUCKET.delete(m[0]).catch(() => {});
  };
  const dauer = (v) => { const n = parseInt(v, 10); return n > 0 && n < 6 * 3600 ? n : null; };

  const teile = path.replace(/^\/api\/admin\/podcast\/?/, '').split('/').filter(Boolean);
  const id = teile[0];
  const aktion = teile[1] || '';

  // ── list ──
  if (method === 'GET' && !id) {
    const welt = url.searchParams.get('world') || '';
    const filter = PODCAST_WELTEN.includes(welt) ? `world=eq.${welt}&` : '';
    const r = await fetch(`${rest}?${filter}select=*&order=world.asc,topic.asc,episode_no.asc&limit=500`, { headers: svcHeaders });
    if (!r.ok) return errorResponse('Podcasts konnten nicht geladen werden', 502);
    return jsonResponse({ episodes: await r.json(), speakers: SPRECHER, formats: Object.keys(FORMATE) });
  }

  // ── create ──
  if (method === 'POST' && !id) {
    const b = await request.json().catch(() => ({}));
    const welt = String(b.world || '');
    const thema = String(b.topic || '').trim().slice(0, 80);
    if (!PODCAST_WELTEN.includes(welt)) return errorResponse('Unbekannte Welt', 400);
    if (thema.length < 2) return errorResponse('Bitte ein Thema angeben', 400);
    const quellen = bereinigeQuellen(b.sources);
    const nrR = await fetch(`${rest}?world=eq.${welt}&topic=eq.${encodeURIComponent(thema)}&select=episode_no&order=episode_no.desc&limit=1`,
      { headers: svcHeaders });
    const nrA = nrR.ok ? await nrR.json() : [];
    const zeile = {
      world: welt, topic: thema, episode_no: (nrA[0]?.episode_no || 0) + 1,
      format: passendesFormat(b.format, waehleSprecher(b.speakers)),
      minutes: Math.max(3, Math.min(30, parseInt(b.minutes, 10) || 10)),
      tone: String(b.tone || 'ruhig').slice(0, 40),
      speakers: waehleSprecher(b.speakers), sources: quellen, status: 'entwurf', created_by: caller.username,
    };
    const r = await fetch(rest, { method: 'POST', headers: { ...svcHeaders, Prefer: 'return=representation' }, body: JSON.stringify(zeile) });
    if (!r.ok) return errorResponse('Folge konnte nicht angelegt werden', 502, null, (await r.text()).slice(0, 300));
    const ep = (await r.json())[0];
    logAudit(svcHeaders, { admin_username: caller.username, action: 'podcast_create', details: { id: ep.id, world: welt, topic: thema } });
    const s = await schreibe(ep, String(b.next || '').slice(0, 200));
    if (s.fehler) return jsonResponse({ episode: await lade(ep.id), warning: s.fehler });
    return jsonResponse({ episode: s.zeile, model: s.modell });
  }

  // ── upload from Wondercraft ──
  if (method === 'POST' && id === 'upload') {
    const b = await request.json().catch(() => ({}));
    const welt = String(b.world || '');
    const thema = String(b.topic || '').trim().slice(0, 80);
    if (!PODCAST_WELTEN.includes(welt)) return errorResponse('Unbekannte Welt', 400);
    if (thema.length < 2) return errorResponse('Bitte ein Thema angeben', 400);
    const mp3 = leseMp3(b.data);
    if (mp3.fehler) return errorResponse(mp3.fehler, 400, 'bad_audio');
    const nrR = await fetch(`${rest}?world=eq.${welt}&topic=eq.${encodeURIComponent(thema)}&select=episode_no&order=episode_no.desc&limit=1`,
      { headers: svcHeaders });
    const nrA = nrR.ok ? await nrR.json() : [];
    const nr = (nrA[0]?.episode_no || 0) + 1;
    const sek = dauer(b.durationSec);
    const zeile = {
      world: welt, topic: thema, episode_no: nr,
      title: String(b.title || '').trim().slice(0, 160) || `${thema} – Folge ${nr}`,
      summary: String(b.summary || '').trim().slice(0, 2000),
      format: 'gespraech', minutes: Math.max(3, Math.min(30, Math.ceil((sek || 120) / 60))), tone: 'ruhig',
      speakers: ['KI-Stimmen von Wondercraft'],
      sources: bereinigeQuellen(b.sources), status: 'entwurf', created_by: caller.username,
    };
    const r = await fetch(rest, { method: 'POST', headers: { ...svcHeaders, Prefer: 'return=representation' }, body: JSON.stringify(zeile) });
    if (!r.ok) return errorResponse('Folge konnte nicht angelegt werden', 502, null, (await r.text()).slice(0, 300));
    const ep = (await r.json())[0];
    const audio = await legeAb(ep.id, mp3.bytes);
    if (!audio) {
      await fetch(`${rest}?id=eq.${ep.id}`, { method: 'DELETE', headers: svcHeaders });
      return errorResponse('Die MP3 konnte nicht gespeichert werden. Bitte erneut versuchen.', 502, 'upload_failed');
    }
    const bild = await malen(ep);
    const neu = await speichere(ep.id, {
      audio_url: audio, duration_sec: sek, size_bytes: mp3.bytes.length, status: 'fertig', error: null,
      cover_candidate: bild,
    });
    logAudit(svcHeaders, { admin_username: caller.username, action: 'podcast_upload', details: { id: ep.id, world: welt, topic: thema } });
    return jsonResponse({ episode: neu });
  }

  // ── voices: own voice samples live in the private bucket "stimmen" ──
  if (id === 'stimmen') {
    const probePfad = (n) => `${SUPABASE_URL}/storage/v1/object/stimmen/probe-${n}.mp3`;
    if (method === 'GET' && !aktion) {
      const stimmen = [];
      for (const n of EIGENE_STIMMEN) {
        const r = await fetch(probePfad(n), { method: 'HEAD', headers: svcStorage }).catch(() => null);
        stimmen.push({ name: n, probe: !!(r && r.ok) });
      }
      // The Wondercraft sample is the newest uploaded Wondercraft episode.
      const w = await fetch(`${rest}?speakers=cs.${encodeURIComponent('{"KI-Stimmen von Wondercraft"}')}` +
        '&audio_url=not.is.null&select=audio_url&order=created_at.desc&limit=1', { headers: svcHeaders });
      const wa = w.ok ? await w.json() : [];
      return jsonResponse({ stimmen, wondercraft: wa[0]?.audio_url || null });
    }
    if (method === 'GET' && EIGENE_STIMMEN.includes(aktion)) {
      const r = await fetch(probePfad(aktion), { headers: svcStorage }).catch(() => null);
      if (!r || !r.ok) return errorResponse('Für diese Stimme gibt es noch keine Hörprobe', 404, 'no_sample');
      return new Response(r.body, { headers: { 'Content-Type': 'audio/mpeg', 'Cache-Control': 'private, no-store' } });
    }
    if (method === 'POST' && !aktion) {
      const { repo, pat } = ghConfig(env);
      if (!pat) return errorResponse('GitHub-Zugang fehlt im Worker', 503);
      const r = await ghApi(pat, 'POST', `/repos/${repo}/actions/workflows/podcast_stimmen.yml/dispatches`, { ref: 'main' });
      if (!r.ok) return errorResponse('Hörproben konnten nicht gestartet werden', 502, null, String(r.status));
      logAudit(svcHeaders, { admin_username: caller.username, action: 'podcast_voice_samples', details: {} });
      return jsonResponse({ ok: true });
    }
    return errorResponse('Unbekannte Stimmen-Aktion', 404);
  }

  if (!id || !ID.test(id)) return errorResponse('Unbekannte Folge', 404);
  const ep = await lade(id);
  if (!ep) return errorResponse('Folge nicht gefunden', 404);

  if (method === 'POST' && aktion === 'skript') {
    if (ep.status === 'vertonung') return errorResponse('Die Folge wird gerade vertont', 409);
    const b = await request.json().catch(() => ({}));
    const s = await schreibe(ep, String(b.next || '').slice(0, 200));
    if (s.fehler) return errorResponse(s.fehler, 503, 'ki_busy');
    return jsonResponse({ episode: s.zeile, model: s.modell });
  }

  if (method === 'PUT' && !aktion) {
    if (ep.status === 'vertonung') return errorResponse('Die Folge wird gerade vertont', 409);
    const b = await request.json().catch(() => ({}));
    const felder = {};
    if (b.title !== undefined) felder.title = String(b.title).trim().slice(0, 160);
    if (b.summary !== undefined) felder.summary = String(b.summary).trim().slice(0, 2000);
    if (b.script !== undefined) {
      const sprecher = waehleSprecher(ep.speakers);
      const zeilen = pruefeSkript(b.script, sprecher);
      if (!zeilen) return errorResponse('Skript ungültig: jede Zeile braucht einen bekannten Sprecher und Text', 400);
      felder.script = await sprechbar(mitMarke(zeilen, ep.world, sprecher), ep.script);
      // Changed words need a new recording before the episode can go out again.
      if (JSON.stringify(felder.script) !== JSON.stringify(ep.script) && ['fertig', 'freigegeben', 'zurueckgezogen'].includes(ep.status)) {
        felder.status = 'skript';
      }
    }
    const neu = await speichere(id, felder);
    return neu ? jsonResponse({ episode: neu }) : errorResponse('Speichern fehlgeschlagen', 502);
  }

  if (method === 'POST' && aktion === 'audio') {
    if (ep.status === 'vertonung') return errorResponse('Die Folge wird gerade vertont', 409);
    if (ep.status === 'freigegeben') return errorResponse('Erst zurückziehen, dann die MP3 ersetzen', 409);
    const b = await request.json().catch(() => ({}));
    const mp3 = leseMp3(b.data);
    if (mp3.fehler) return errorResponse(mp3.fehler, 400, 'bad_audio');
    const audio = await legeAb(id, mp3.bytes);
    if (!audio) return errorResponse('Die MP3 konnte nicht gespeichert werden. Bitte erneut versuchen.', 502, 'upload_failed');
    const alt = ep.audio_url;
    const neu = await speichere(id, {
      audio_url: audio, audio_asset_id: null, duration_sec: dauer(b.durationSec), size_bytes: mp3.bytes.length,
      status: 'fertig', error: null,
    });
    if (alt && alt !== audio) await entferne(alt);
    logAudit(svcHeaders, { admin_username: caller.username, action: 'podcast_audio', details: { id } });
    return jsonResponse({ episode: neu });
  }

  if (method === 'POST' && aktion === 'bild') {
    const bild = await malen(ep);
    if (!bild) return errorResponse('Die Bild-KI hat gerade kein Bild geliefert. Bitte gleich noch einmal versuchen.', 503, 'ai_busy');
    if (ep.cover_candidate) await bildWeg(ep.cover_candidate);
    const neu = await speichere(id, { cover_candidate: bild });
    return jsonResponse({ episode: neu });
  }

  if (method === 'POST' && aktion === 'bild-ok') {
    if (!ep.cover_candidate) return errorResponse('Kein neues Bild zum Bestätigen', 400);
    const alt = ep.cover_url;
    const neu = await speichere(id, { cover_url: ep.cover_candidate, cover_candidate: null });
    if (alt) await bildWeg(alt);
    logAudit(svcHeaders, { admin_username: caller.username, action: 'podcast_cover', details: { id } });
    return jsonResponse({ episode: neu });
  }

  if (method === 'POST' && aktion === 'vertonen') {
    if (!Array.isArray(ep.script) || ep.script.length < 2) return errorResponse('Erst ein Skript schreiben', 400);
    if (ep.status === 'vertonung') return errorResponse('Läuft bereits', 409);
    if (ep.status === 'freigegeben') return errorResponse('Erst zurückziehen, dann neu vertonen', 409);
    const b = await request.json().catch(() => ({}));
    const probe = b.probe === true;
    const { repo, pat } = ghConfig(env);
    if (!pat) return errorResponse('GitHub-Zugang fehlt im Worker', 503);
    const eingaben = { episode: id, probe: probe ? 'ja' : 'nein' };
    let r = await ghApi(pat, 'POST', `/repos/${repo}/actions/workflows/podcast.yml/dispatches`, { ref: 'main', inputs: eingaben });
    if (!r.ok) r = await ghApi(pat, 'POST', `/repos/${repo}/dispatches`, { event_type: 'podcast', client_payload: eingaben });
    if (!r.ok) return errorResponse('Vertonung konnte nicht gestartet werden', 502, null, String(r.status));
    const neu = await speichere(id, { status: 'vertonung', error: null});
    logAudit(svcHeaders, { admin_username: caller.username, action: probe ? 'podcast_probe' : 'podcast_voice', details: { id } });
    return jsonResponse({ episode: neu, seconds: geschaetzteDauer(ep.script) });
  }

  // A run that never reported back (runner gone, workflow cancelled).
  if (method === 'POST' && aktion === 'abbrechen') {
    if (ep.status !== 'vertonung') return jsonResponse({ episode: ep });
    const neu = await speichere(id, { status: ep.audio_url ? 'fertig' : 'skript', error: 'Vertonung abgebrochen' });
    return jsonResponse({ episode: neu });
  }

  if (method === 'POST' && aktion === 'freigeben') {
    if (!ep.audio_url) return errorResponse('Erst die MP3 hochladen, dann freigeben', 400);
    if (!ep.cover_url) return errorResponse('Bitte zuerst das Bild bestätigen', 400, 'no_cover');
    if (ep.status === 'vertonung') return errorResponse('Die Folge wird gerade vertont', 409);
    const neu = await speichere(id, { status: 'freigegeben', released_at: ep.released_at || jetzt() });
    logAudit(svcHeaders, { admin_username: caller.username, action: 'podcast_release', details: { id, world: ep.world, topic: ep.topic } });
    return jsonResponse({ episode: neu });
  }

  if (method === 'POST' && aktion === 'zurueckziehen') {
    const neu = await speichere(id, { status: ep.audio_url ? 'zurueckgezogen' : 'skript' });
    logAudit(svcHeaders, { admin_username: caller.username, action: 'podcast_withdraw', details: { id } });
    return jsonResponse({ episode: neu });
  }

  if (method === 'DELETE' && !aktion) {
    const { repo, pat } = ghConfig(env);
    for (const asset of [ep.audio_asset_id, ep.probe_asset_id]) {
      if (asset && pat) await ghApi(pat, 'DELETE', `/repos/${repo}/releases/assets/${asset}`).catch(() => {});
    }
    await entferne(ep.audio_url);
    await entferne(ep.probe_url);
    await bildWeg(ep.cover_url);
    await bildWeg(ep.cover_candidate);
    const r = await fetch(`${rest}?id=eq.${id}`, { method: 'DELETE', headers: svcHeaders });
    if (!r.ok) return errorResponse('Löschen fehlgeschlagen', 502);
    logAudit(svcHeaders, { admin_username: caller.username, action: 'podcast_delete', details: { id, title: ep.title } });
    return jsonResponse({ ok: true });
  }

  return errorResponse('Unbekannte Podcast-Aktion', 404);
}
