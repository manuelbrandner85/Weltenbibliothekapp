// Podcast per world (admin side). Routes under /api/admin/podcast:
//   GET    ?world=                    all episodes of a world (any status)
//   POST   {world, topic, format, minutes, tone, speakers, sources, next}
//                                     creates the episode and writes the script
//   POST   :id/skript                 writes the script again
//   PUT    :id {title, summary, topic, script}  saves the admin's edits
//   POST   :id/vertonen {probe}       GitHub Actions speaks it (podcast.yml)
//   POST   :id/freigeben | :id/zurueckziehen | :id/abbrechen
//   DELETE :id                        removes the episode and its audio files
// Users read released episodes straight from Supabase (RLS: status
// 'freigegeben'). The audio lives as release asset in the public repo.
import { logAudit } from '../../lib/admin-helpers.js';
import { frageKis } from '../../lib/ki-kette.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';
import {
  FORMATE, PODCAST_WELTEN, SPRECHER, baueSkriptAnfrage, bereinigeQuellen, geschaetzteDauer,
  htmlZuText, leseSkript, mitMarke, pruefeSkript, waehleSprecher,
} from '../../lib/podcast.js';
import { ghApi, ghConfig } from './werkstatt.js';

const ROLLEN = ['admin', 'root_admin', 'content_editor'];
const ID = /^[0-9a-f-]{36}$/;
const jetzt = () => new Date().toISOString();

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
      if (r.ok && /text|html|json/.test(typ)) text = htmlZuText((await r.text()).slice(0, 600_000)).slice(0, 5000);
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
  // Writes the script with a free AI; returns the saved row or an error text.
  const schreibe = async (ep, naechstes) => {
    const sprecher = waehleSprecher(ep.speakers);
    const nachrichten = baueSkriptAnfrage({
      welt: ep.world, thema: ep.topic, folge: ep.episode_no, format: ep.format, minuten: ep.minutes,
      ton: ep.tone, sprecher, quellenText: await quellenText(ep.sources || []),
      vorher: ep.episode_no > 1 ? await vorherige(ep.world, ep.topic, ep.episode_no) : null, naechstes,
    });
    const ki = await frageKis(env, nachrichten, {
      maxTokens: Math.min(8000, 400 + ep.minutes * 260), temperature: 0.7, ms: 100_000, gesamt: 115_000,
      staffel: 30_000, offen: true, pruefe: (t) => leseSkript(t, sprecher),
    });
    if (!ki.wert) {
      await speichere(ep.id, { status: ep.script?.length ? ep.status : 'entwurf', error: 'Skript: ' + (ki.gruende || []).slice(0, 3).join('; ') });
      return { fehler: 'Die kostenlosen KIs haben gerade kein brauchbares Skript geliefert. Bitte gleich noch einmal versuchen.' };
    }
    const zeilen = mitMarke(ki.wert.zeilen, ep.world, sprecher);
    const zeile = await speichere(ep.id, {
      title: ki.wert.titel || `${ep.topic} – Folge ${ep.episode_no}`,
      summary: ki.wert.zusammenfassung, script: zeilen, status: 'skript', error: null,
    });
    return { zeile, modell: ki.modell };
  };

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
      format: FORMATE[b.format] ? b.format : 'gespraech',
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
      felder.script = mitMarke(zeilen, ep.world, sprecher);
      // Changed words need a new recording before the episode can go out again.
      if (JSON.stringify(felder.script) !== JSON.stringify(ep.script) && ['fertig', 'freigegeben', 'zurueckgezogen'].includes(ep.status)) {
        felder.status = 'skript';
      }
    }
    const neu = await speichere(id, felder);
    return neu ? jsonResponse({ episode: neu }) : errorResponse('Speichern fehlgeschlagen', 502);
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
    if (!ep.audio_url) return errorResponse('Erst vertonen, dann freigeben', 400);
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
    const r = await fetch(`${rest}?id=eq.${id}`, { method: 'DELETE', headers: svcHeaders });
    if (!r.ok) return errorResponse('Löschen fehlgeschlagen', 502);
    logAudit(svcHeaders, { admin_username: caller.username, action: 'podcast_delete', details: { id, title: ep.title } });
    return jsonResponse({ ok: true });
  }

  return errorResponse('Unbekannte Podcast-Aktion', 404);
}
