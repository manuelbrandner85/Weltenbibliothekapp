// Two accounts of the same person become one (migration v378). The database
// does the work in one transaction; here its answer turns into words.
import { UUID_RE } from './actor.js';
import { SUPABASE_URL } from './http.js';

const REFUSED = {
  same: { status: 400, text: 'Das ist zweimal dasselbe Konto.' },
  not_found: { status: 404, text: 'Eines der beiden Konten gibt es nicht mehr. Bitte neu laden.' },
  team_account: { status: 403, text: 'Das alte Konto gehört zum Team. Stufe es zuerst zum Mitglied zurück.' },
  blocked: { status: 409, text: 'Eines der beiden Konten ist gesperrt oder stumm. Bitte zuerst die Sperre klären.' },
  no_sign_in: { status: 409, text: 'Mit dem Konto, das bleiben soll, war noch niemand angemeldet. Tausche die beiden Konten.' },
};
const FAULT = { status: 502, text: 'Zusammenführen hat nicht geklappt. Es wurde nichts verändert.' };

// First match wins; what fits nowhere counts as "Weitere Einträge".
const GROUPS = [
  [/^dm_messages$/, 'Direktnachrichten'],
  [/^(chat_messages|private_room_messages|tresor_chat|chat_scheduled)$/, 'Chat-Nachrichten'],
  [/^(friendships|followers|call_favourites)$/, 'Freunde und Kontakte'],
  [/_progress$|^(module_xp_awards|user_skill_tree|vorhang_lesson_notes|user_stats)$/, 'Lektionen und Fortschritt'],
  [/^(point_events|achievement_progress|user_achievements|user_titles|user_artifacts|leaderboard_weekly)$/, 'Erfolge und Punkte-Einträge'],
  [/^(articles|comments|likes|message_reactions|shared_answers)$|^community_/, 'Beiträge, Kommentare und Likes'],
  [/^(bookmarks|bookmark_collections|user_saved_entries|saved_threads|user_annotations|user_graph_bookmarks)$/, 'Gemerktes'],
  [/^(dream_|moon_|spirit_readings|natal_charts|human_design|soul_contracts|shamanic_|daily_destiny|destiny_|manifestation_|mentor_|ancestor|biometric_|body_scan|rv_|ursprung_)/, 'Tagebuch und persönliche Auswertungen'],
  [/^(research_|investigation_|user_research|tresor_|knowledge_graph)/, 'Recherche und Tresor'],
];

/** { table: count } -> [{ label, count }], largest first, the rest last. */
export function groupMoved(moved) {
  const sums = new Map();
  let rest = 0;
  for (const [table, raw] of Object.entries(moved || {})) {
    const count = Number(raw) || 0;
    if (count <= 0) continue;
    const label = GROUPS.find(([re]) => re.test(table))?.[1];
    if (label) sums.set(label, (sums.get(label) || 0) + count);
    else rest += count;
  }
  const out = [...sums].map(([label, count]) => ({ label, count })).sort((a, b) => b.count - a.count);
  if (rest > 0) out.push({ label: 'Weitere Einträge', count: rest });
  return out;
}

/** Returns { ok, data } or { ok: false, result, status, text }. */
export async function mergeProfiles(svcHeaders, { oldId, newId, by, reason, commit }) {
  if (!UUID_RE.test(String(oldId || '')) || !UUID_RE.test(String(newId || ''))) {
    return { ok: false, result: 'invalid', status: 400, text: 'Ungültige ID.' };
  }
  const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/merge_profiles`, {
    method: 'POST',
    headers: { ...svcHeaders, 'Content-Type': 'application/json' },
    body: JSON.stringify({ p_old: oldId, p_new: newId, p_by: by || '', p_reason: reason || '', p_commit: commit === true }),
  }).catch(() => null);
  if (!r) {
    // The answer got lost: only a preview is certain to have changed nothing.
    return { ok: false, result: 'error', status: 502,
      text: commit ? 'Der Server hat nicht geantwortet. Bitte die Liste neu laden und nachsehen.' : FAULT.text };
  }
  const data = await r.json().catch(() => null);
  if (!r.ok) {
    console.error('merge_profiles', r.status, data?.code, data?.message);
    return { ok: false, result: 'error', ...FAULT, text: `${FAULT.text}${data?.code ? ` (Nummer ${data.code})` : ''}` };
  }
  if (REFUSED[data?.result]) return { ok: false, result: data.result, ...REFUSED[data.result] };
  if (data?.result !== (commit ? 'merged' : 'preview')) return { ok: false, result: 'error', ...FAULT };
  const groups = groupMoved(data.moved);
  return { ok: true, data: {
    result: data.result, old: data.old, new: data.new, points_total: data.points_total,
    doubles: data.doubles || 0, groups, entries: groups.reduce((n, g) => n + g.count, 0),
  } };
}
