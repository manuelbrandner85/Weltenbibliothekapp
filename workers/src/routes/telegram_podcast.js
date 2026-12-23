// Takes over the episodes of the Telegram podcast channel into the app's
// podcast per world. Only the owner's PC calls this (Bearer TG_INDEX_SECRET).
// PUT  /api/telegram/podcast-datei?pfad=telegram/<name>.(mp3|jpg)  raw bytes
// POST /api/telegram/podcast-folge  JSON, upsert on (telegram_id, world)
import { SUPABASE_URL, jsonResponse } from '../lib/http.js';

const WELTEN = ['materie', 'energie', 'vorhang', 'ursprung'];
const PFAD = /^telegram\/[a-z0-9_-]{1,60}\.(mp3|jpg)$/;
const MAX = 25 * 1024 * 1024;

export function oeffentlich(pfad) {
  return `${SUPABASE_URL}/storage/v1/object/public/podcast/${pfad}`;
}

export function pruefeFolge(v) {
  if (!v || typeof v !== 'object') return 'Keine Daten.';
  if (!Number.isInteger(v.telegram_id) || v.telegram_id < 1) return 'telegram_id fehlt.';
  if (!WELTEN.includes(v.world)) return 'Unbekannte Welt.';
  if (typeof v.topic !== 'string' || v.topic.length < 2 || v.topic.length > 80) return 'Reihe 2–80 Zeichen.';
  if (!Number.isInteger(v.episode_no) || v.episode_no < 1) return 'Folgennummer fehlt.';
  if (typeof v.title !== 'string' || v.title.length > 160) return 'Titel zu lang.';
  if (typeof v.summary !== 'string' || v.summary.length > 2000) return 'Beschreibung zu lang.';
  if (!PFAD.test(v.audio_pfad || '') || !v.audio_pfad.endsWith('.mp3')) return 'Audio-Pfad ungültig.';
  if (v.cover_pfad != null && (!PFAD.test(v.cover_pfad) || !v.cover_pfad.endsWith('.jpg'))) return 'Bild-Pfad ungültig.';
  if (!Number.isInteger(v.duration_sec) || v.duration_sec < 1) return 'Dauer fehlt.';
  return null;
}

export function zeile(v) {
  return {
    telegram_id: v.telegram_id, world: v.world, topic: v.topic, episode_no: v.episode_no,
    title: v.title, summary: v.summary, format: 'gespraech',
    minutes: Math.min(30, Math.max(3, Math.round(v.duration_sec / 60))),
    duration_sec: v.duration_sec, size_bytes: v.size_bytes ?? null,
    audio_url: oeffentlich(v.audio_pfad), cover_url: v.cover_pfad ? oeffentlich(v.cover_pfad) : null,
    status: 'freigegeben', released_at: v.released_at || new Date().toISOString(),
    created_by: 'telegram', updated_at: new Date().toISOString(),
  };
}

export async function podcastDatei(request, env, url) {
  const pfad = url.searchParams.get('pfad') || '';
  if (!PFAD.test(pfad)) return jsonResponse({ error: 'Ungültiger Pfad.' }, 400);
  const typ = pfad.endsWith('.mp3') ? 'audio/mpeg' : 'image/jpeg';
  const bytes = await request.arrayBuffer();
  if (!bytes.byteLength || bytes.byteLength > MAX) return jsonResponse({ error: 'Datei leer oder zu groß.' }, 400);
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  const r = await fetch(`${SUPABASE_URL}/storage/v1/object/podcast/${pfad}`, {
    method: 'POST', body: bytes,
    headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': typ, 'x-upsert': 'true' },
  });
  if (!r.ok) return jsonResponse({ error: `Speichern fehlgeschlagen (${r.status}).` }, 502);
  return jsonResponse({ ok: true, url: oeffentlich(pfad) });
}

export async function podcastFolge(request, env) {
  const v = await request.json().catch(() => null);
  const fehler = pruefeFolge(v);
  if (fehler) return jsonResponse({ error: fehler }, 400);
  const key = env.SUPABASE_SERVICE_ROLE_KEY;
  const r = await fetch(`${SUPABASE_URL}/rest/v1/podcast_episodes?on_conflict=telegram_id,world`, {
    method: 'POST', body: JSON.stringify(zeile(v)),
    headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json',
      Prefer: 'resolution=merge-duplicates,return=minimal' },
  });
  if (!r.ok) return jsonResponse({ error: `Eintragen fehlgeschlagen (${r.status}): ${(await r.text()).slice(0, 200)}` }, 502);
  return jsonResponse({ ok: true });
}
