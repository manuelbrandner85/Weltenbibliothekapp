// Shared numbers for the admin Insights tab. Both /api/admin/insights and
// /api/admin/analytics count people and new people the same way, so the
// two cards on one screen can no longer disagree.

import { SUPABASE_URL } from './http.js';

const DAY = 86400000;
// Names the app gives on its own before a person picks one.
const AUTO_NAME = /^user_([0-9]+|[0-9a-f]{32})$/;
export const STAT_WORLDS = ['materie', 'energie', 'vorhang', 'ursprung'];

/** Calendar day in Berlin, e.g. "2026-12-19". */
export function berlinDay(ms) {
  return new Date(ms).toLocaleDateString('sv-SE', { timeZone: 'Europe/Berlin' });
}

/** A real person: not a system row and with a name they chose. */
export function isNamedProfile(p) {
  if (!p || !p.id || String(p.id).startsWith('00000000-')) return false;
  return [p.username, p.display_name].some((n) => n && !AUTO_NAME.test(String(n)));
}

/**
 * One entry per person. A device sign-in has a row of its own without a
 * chosen username; when a named profile is bound to that sign-in
 * (auth_uid), both are the same person and only the named one stays.
 */
export function withoutOwnDevices(rows) {
  const owner = new Map();
  for (const p of rows) if (p.auth_uid && p.auth_uid !== p.id) owner.set(String(p.auth_uid), p);
  return rows.filter((p) => {
    const main = owner.get(String(p.id));
    const named = p.username && !AUTO_NAME.test(String(p.username));
    if (!main || (named && main.role !== 'root_admin')) return true;
    if (Date.parse(p.last_seen_at || '') > (Date.parse(main.last_seen_at || '') || 0)) main.last_seen_at = p.last_seen_at;
    return false;
  });
}

/** World given to the endpoints: one of the worlds, or null for all. */
export function statWorld(raw) {
  const w = String(raw || '').toLowerCase();
  return STAT_WORLDS.includes(w) ? w : null;
}

/** Profiles that joined within the last `days` Berlin calendar days (today included). */
export function joinedWithinDays(people, days, now = Date.now()) {
  const first = berlinDay(now - (days - 1) * DAY);
  const last = berlinDay(now);
  return people.filter((p) => {
    if (!p.created_at) return false;
    const d = berlinDay(Date.parse(p.created_at));
    return d >= first && d <= last;
  }).length;
}

/**
 * All named profiles, page by page (PostgREST hands out at most 1000 rows
 * at a time). There is one profile for all worlds; its old `world` column
 * only says where it was last saved, so it never counts or filters people.
 */
export async function fetchNamedProfiles(svcHeaders, { maxPages = 20 } = {}) {
  const out = [];
  const size = 1000;
  for (let page = 0; page < maxPages; page++) {
    const q = `profiles?select=id,auth_uid,username,display_name,role,created_at,last_seen_at` +
      `&or=(username.not.is.null,display_name.not.is.null)&order=created_at.desc` +
      `&limit=${size}&offset=${page * size}`;
    const r = await fetch(`${SUPABASE_URL}/rest/v1/${q}`, { headers: svcHeaders });
    if (!r.ok) throw new Error(`Supabase ${r.status}`);
    const rows = await r.json();
    if (!Array.isArray(rows)) break;
    out.push(...rows);
    if (rows.length < size) break;
  }
  return withoutOwnDevices(out).filter(isNamedProfile);
}

/**
 * Chat messages from chat_message_counts (kept for good, see migration
 * v192). Returns { total, recent } where recent covers the last `days`
 * Berlin days. ok=false when the table is not there yet.
 */
export async function chatMessageTotals(svcHeaders, { world = null, days = 7, now = Date.now() } = {}) {
  let q = 'chat_message_counts?select=day,world,messages&limit=20000';
  if (world) q += `&world=eq.${world}`;
  const r = await fetch(`${SUPABASE_URL}/rest/v1/${q}`, { headers: svcHeaders });
  if (!r.ok) return { ok: false, total: 0, recent: 0 };
  const rows = await r.json().catch(() => []);
  const first = berlinDay(now - (days - 1) * DAY);
  let total = 0;
  let recent = 0;
  for (const row of Array.isArray(rows) ? rows : []) {
    const n = Number(row.messages) || 0;
    total += n;
    if (String(row.day) >= first) recent += n;
  }
  return { ok: true, total, recent };
}

/**
 * Who was active in which world, from point_events of the last `days` Berlin
 * days: { materie: { users, active_today }, ... } for every world, and the
 * worlds in which one of `online` (profile ids) was active today.
 */
export async function worldActivity(svcHeaders, { days = 7, online = [], now = Date.now(), maxPages = 5 } = {}) {
  const today = berlinDay(now);
  const first = berlinDay(now - (days - 1) * DAY);
  const week = Object.fromEntries(STAT_WORLDS.map((w) => [w, new Set()]));
  const day = Object.fromEntries(STAT_WORLDS.map((w) => [w, new Set()]));
  for (let page = 0; page < maxPages; page++) {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/point_events?select=profile_id,world,counted_on`
      + `&counted_on=gte.${first}&world=in.(${STAT_WORLDS.join(',')})`
      + `&order=counted_on.desc,profile_id,key&limit=1000&offset=${page * 1000}`, { headers: svcHeaders });
    if (!r.ok) throw new Error(`Supabase ${r.status}`);
    const rows = await r.json();
    for (const e of rows) {
      week[e.world]?.add(e.profile_id);
      if (e.counted_on === today) day[e.world]?.add(e.profile_id);
    }
    if (rows.length < 1000) break;
  }
  return {
    worlds: Object.fromEntries(STAT_WORLDS.map((w) => [w, { users: week[w].size, active_today: day[w].size }])),
    onlineWorlds: STAT_WORLDS.filter((w) => online.some((id) => day[w].has(id))),
  };
}

/**
 * Actions people got points for (point_events, kept for good) in the last
 * `days` Berlin days. With a world only events of that world count.
 */
export async function interactionCount(svcHeaders, { world = null, days = 7, now = Date.now() } = {}) {
  const first = berlinDay(now - (days - 1) * DAY);
  let q = `point_events?select=key&counted_on=gte.${first}&limit=1`;
  if (world) q += `&world=eq.${world}`;
  const r = await fetch(`${SUPABASE_URL}/rest/v1/${q}`, {
    headers: { ...svcHeaders, 'Prefer': 'count=exact' },
  });
  if (!r.ok) return { ok: false, count: 0 };
  const n = parseInt(r.headers.get('content-range')?.split('/')[1] || '0', 10);
  return { ok: true, count: Number.isFinite(n) ? n : 0 };
}
