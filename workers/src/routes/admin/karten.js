// Map suggestions and video choice (admin side). Routes under /api/admin/karten:
//   GET    vorschlaege?status=offen|freigegeben|abgelehnt&world=   list
//   POST   vorschlaege/:id/freigeben            shows the place on the map
//   POST   vorschlaege/:id/ablehnen {grund}     hides it, with a reason
//   GET    videos?world=                        chosen videos of a world
//   PUT    videos {world, ort, videoId, titel, kanal}   sets the video of a place
//   DELETE videos?world=&ort=                   back to the built-in video
// Users write suggestions straight into Supabase (RLS: own rows only, status
// 'offen'); everybody reads approved places and chosen videos (RLS select).
// Only this route may change a status or a video, with the service role.
import { logAudit } from '../../lib/admin-helpers.js';
import { NO_MATCH } from '../../lib/dispatch.js';
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';

const ROLLEN = ['admin', 'root_admin', 'content_editor'];
const WELTEN = ['materie', 'energie', 'vorhang', 'ursprung'];
const STATUS = ['offen', 'freigegeben', 'abgelehnt'];
const ID = /^[0-9a-f-]{36}$/;
const VIDEO = /^[A-Za-z0-9_-]{11}$/;

/** Checks the fields of a video choice; returns the row or an error text. */
export function pruefeVideoWahl(body) {
  const b = body && typeof body === 'object' ? body : {};
  const welt = String(b.world || '');
  const ort = String(b.ort || '').trim();
  const video = String(b.videoId || '').trim();
  if (!WELTEN.includes(welt)) return { fehler: 'Unbekannte Welt.' };
  if (ort.length < 2 || ort.length > 160) return { fehler: 'Der Ort fehlt.' };
  if (!VIDEO.test(video)) return { fehler: 'Das ist keine YouTube-Kennung (11 Zeichen).' };
  const titel = String(b.titel || '').trim().slice(0, 200);
  const kanal = String(b.kanal || '').trim().slice(0, 120);
  return { zeile: { welt, ort, video_id: video, titel, kanal } };
}

/** Asks YouTube whether a video exists and may be embedded (oEmbed, no key). */
export async function videoGibtEs(videoId) {
  try {
    const r = await fetch(
      `https://www.youtube.com/oembed?format=json&url=${encodeURIComponent(`https://www.youtube.com/watch?v=${videoId}`)}`,
      { signal: AbortSignal.timeout(8000) },
    );
    if (!r.ok) return null;
    const j = await r.json();
    return { titel: String(j.title || ''), kanal: String(j.author_name || '') };
  } catch (_) {
    return null;
  }
}

export async function handleAdminKarten(request, env, ctx, url, path, method, caller, svcKey, svcHeaders) {
  if (!path.startsWith('/api/admin/karten')) return NO_MATCH;
  if (!ROLLEN.includes(caller.role)) return errorResponse('Keine Berechtigung für Karten', 403, 'forbidden');
  if (!svcKey) return errorResponse('Datenbank nicht konfiguriert', 503);

  const vorschlaege = `${SUPABASE_URL}/rest/v1/karten_vorschlaege`;
  const videos = `${SUPABASE_URL}/rest/v1/karten_video_wahl`;
  const teile = path.replace(/^\/api\/admin\/karten\/?/, '').split('/').filter(Boolean);

  if (teile[0] === 'vorschlaege' && teile.length === 1 && method === 'GET') {
    const status = url.searchParams.get('status') || 'offen';
    const welt = url.searchParams.get('world') || '';
    if (!STATUS.includes(status)) return errorResponse('Unbekannter Status', 400);
    if (welt && !WELTEN.includes(welt)) return errorResponse('Unbekannte Welt', 400);
    const r = await fetch(`${vorschlaege}?status=eq.${status}${welt ? `&welt=eq.${welt}` : ''}` +
      '&select=id,welt,name,beschreibung,quelle,kategorie,lat,lng,status,grund,created_at&order=created_at.desc&limit=200',
    { headers: svcHeaders });
    if (!r.ok) return errorResponse('Vorschläge konnten nicht geladen werden', 502);
    return jsonResponse({ vorschlaege: await r.json() });
  }

  if (teile[0] === 'vorschlaege' && teile.length === 3 && method === 'POST') {
    const [, id, aktion] = teile;
    if (!ID.test(id)) return errorResponse('Ungültige Kennung', 400);
    if (aktion !== 'freigeben' && aktion !== 'ablehnen') return errorResponse('Unbekannte Aktion', 400);
    let grund = null;
    if (aktion === 'ablehnen') {
      const body = await request.json().catch(() => ({}));
      grund = String(body.grund || '').trim().slice(0, 500) || null;
    }
    const felder = {
      status: aktion === 'freigeben' ? 'freigegeben' : 'abgelehnt',
      grund,
      geprueft_von_name: String(caller.username || '').slice(0, 80),
      geprueft_am: new Date().toISOString(),
    };
    const r = await fetch(`${vorschlaege}?id=eq.${id}`, {
      method: 'PATCH', headers: { ...svcHeaders, Prefer: 'return=representation' }, body: JSON.stringify(felder),
    });
    const a = r.ok ? await r.json() : [];
    if (!a[0]) return errorResponse('Vorschlag nicht gefunden', 404);
    logAudit(svcHeaders, { admin_username: caller.username, action: `karten_${aktion}`, details: { id, welt: a[0].welt, name: a[0].name } });
    return jsonResponse({ vorschlag: a[0] });
  }

  if (teile[0] === 'videos' && teile.length === 1) {
    if (method === 'GET') {
      const welt = url.searchParams.get('world') || '';
      if (!WELTEN.includes(welt)) return errorResponse('Unbekannte Welt', 400);
      const r = await fetch(`${videos}?welt=eq.${welt}&select=welt,ort,video_id,titel,kanal,updated_at`, { headers: svcHeaders });
      if (!r.ok) return errorResponse('Videos konnten nicht geladen werden', 502);
      return jsonResponse({ videos: await r.json() });
    }
    if (method === 'PUT') {
      const p = pruefeVideoWahl(await request.json().catch(() => ({})));
      if (p.fehler) return errorResponse(p.fehler, 400);
      const echt = await videoGibtEs(p.zeile.video_id);
      if (!echt) return errorResponse('Dieses Video gibt es nicht oder es darf nicht eingebettet werden.', 422);
      const zeile = {
        ...p.zeile,
        titel: p.zeile.titel || echt.titel,
        kanal: p.zeile.kanal || echt.kanal,
        gesetzt_von_name: String(caller.username || '').slice(0, 80),
        updated_at: new Date().toISOString(),
      };
      const r = await fetch(`${videos}?on_conflict=welt,ort`, {
        method: 'POST',
        headers: { ...svcHeaders, Prefer: 'resolution=merge-duplicates,return=representation' },
        body: JSON.stringify(zeile),
      });
      const a = r.ok ? await r.json() : [];
      if (!a[0]) return errorResponse('Video konnte nicht gespeichert werden', 502);
      logAudit(svcHeaders, { admin_username: caller.username, action: 'karten_video', details: { welt: zeile.welt, ort: zeile.ort, video: zeile.video_id } });
      return jsonResponse({ video: a[0] });
    }
    if (method === 'DELETE') {
      const welt = url.searchParams.get('world') || '';
      const ort = url.searchParams.get('ort') || '';
      if (!WELTEN.includes(welt) || !ort) return errorResponse('Welt und Ort fehlen', 400);
      const r = await fetch(`${videos}?welt=eq.${welt}&ort=eq.${encodeURIComponent(ort)}`, { method: 'DELETE', headers: svcHeaders });
      if (!r.ok) return errorResponse('Video konnte nicht entfernt werden', 502);
      logAudit(svcHeaders, { admin_username: caller.username, action: 'karten_video_weg', details: { welt, ort } });
      return jsonResponse({ ok: true });
    }
  }

  return errorResponse('Unbekannte Karten-Aktion', 404);
}
