// Watches the Werkstatt every five minutes: starts orders that got stuck,
// continues paused ones, and checks after "Live bringen" that the update was
// really delivered.
import { SUPABASE_URL } from '../lib/http.js';
import { notifyAdmins } from '../lib/admin-helpers.js';
import { ereignis, ghApi, ghConfig, patchRow, triggerRun } from '../routes/admin/werkstatt.js';

const MIN = 60_000;

/**
 * What to do with an order: null, 'weiter' (pause is over), 'neu' (stuck, start
 * again) or 'fehler' (give up). [lauf] is the GitHub run or null.
 */
export function entscheide(row, lauf, now = Date.now()) {
  if (row.status === 'paused') return row.resume_at && Date.parse(row.resume_at) <= now ? 'weiter' : null;
  if (!['planning', 'building', 'checking'].includes(row.status)) return null;
  const zeichen = Date.parse(row.heartbeat_at || row.created_at) || 0;
  if (now - zeichen < 12 * MIN) return null;
  if (lauf && lauf.status !== 'completed') return null;
  // An order nobody looked after for a week is not started on its own.
  const frisch = row.heartbeat_at || now - zeichen < 7 * 24 * 60 * MIN;
  return frisch && (row.attempts || 0) < 2 ? 'neu' : 'fehler';
}

/**
 * A newer push cancels the running app update and delivers both changes. So a
 * cancelled run counts as its newest successor; [spaetere] are later runs on main.
 */
export function ersetzte(runs, spaetere) {
  return (Array.isArray(runs) ? runs : []).map((r) => {
    if (r?.conclusion !== 'cancelled') return r;
    const neuer = (Array.isArray(spaetere) ? spaetere : [])
      .filter((s) => s.workflow_id === r.workflow_id && Date.parse(s.created_at) > Date.parse(r.created_at))
      .sort((a, b) => Date.parse(b.created_at) - Date.parse(a.created_at));
    return neuer.find((s) => s.conclusion !== 'cancelled') || r;
  });
}

/** 'ok', 'fehler' or null (still running) for the runs of one live commit. */
export function liveUrteil(runs, mergedAt, now = Date.now()) {
  const alter = now - (Date.parse(mergedAt) || now);
  const eigene = (Array.isArray(runs) ? runs : []).filter((r) => r && r.event === 'push');
  if (!eigene.length) return alter > 90 * MIN ? 'fehler' : null;
  if (eigene.some((r) => ['failure', 'timed_out', 'startup_failure', 'cancelled'].includes(r.conclusion))) return 'fehler';
  if (eigene.some((r) => r.status !== 'completed')) return alter > 180 * MIN ? 'fehler' : null;
  return alter > 3 * MIN ? 'ok' : null;
}

async function zeilen(svc, filter) {
  const r = await fetch(`${SUPABASE_URL}/rest/v1/godmode_requests?${filter}&select=*&limit=20`, { headers: svc });
  const a = r.ok ? await r.json() : [];
  return Array.isArray(a) ? a : [];
}

export async function runWerkstattWache(env, pushAuth) {
  const { repo, pat } = ghConfig(env);
  if (!pat) return { skipped: true };
  const svc = { ...pushAuth, 'Content-Type': 'application/json' };
  const zahl = { weiter: 0, neu: 0, fehler: 0, live: 0 };
  const push = (row, title, text) => notifyAdmins(svc, title, text, { type: 'werkstatt', request_id: row.id }, 'root_admin,root-admin');

  for (const row of await zeilen(svc, 'status=in.(planning,building,checking,paused)')) {
    if (!row.issue_number) continue;
    let lauf = null;
    if (row.run_id && row.status !== 'paused') {
      const r = await ghApi(pat, 'GET', `/repos/${repo}/actions/runs/${row.run_id}`);
      if (!r.ok && r.status !== 404) continue; // GitHub is away, look again later
      lauf = r.ok ? r.data : null;
    }
    const was = entscheide(row, lauf);
    if (!was) continue;
    zahl[was]++;
    if (was === 'fehler') {
      const error = row.heartbeat_at
        ? 'Der Auftrag ist mehrmals stehen geblieben. Was fertig war, ist gesichert. Tippe „Nochmal“.'
        : 'Dieser Auftrag ist nie gestartet. Tippe „Nochmal“, wenn du ihn noch willst.';
      await patchRow(svc, row.id, { status: 'failed', step: null, error });
      await ereignis(svc, row.id, 'fehler', error);
      await push(row, 'Werkstatt: braucht dich', String(row.title || '').slice(0, 140));
      continue;
    }
    const plan = row.status === 'planning' || (row.status === 'paused' && !row.plan && !row.skip_plan);
    await patchRow(svc, row.id, {
      status: plan ? 'planning' : 'building', step: 'Es geht weiter', resume_at: null, run_id: null,
      heartbeat_at: new Date().toISOString(),
      ...(was === 'neu' ? { attempts: (row.attempts || 0) + 1 } : {}),
    });
    await ereignis(svc, row.id, 'phase', was === 'neu'
      ? 'Der Auftrag ist hängen geblieben. Ich habe ihn neu gestartet.'
      : 'Die Pause ist vorbei, ich mache weiter.');
    await triggerRun(pat, repo, row.issue_number, plan ? 'plan' : 'build');
  }

  for (const row of await zeilen(svc, 'status=eq.merged&live_check=eq.laeuft')) {
    if (!row.merge_sha) { await patchRow(svc, row.id, { live_check: null }); continue; }
    const r = await ghApi(pat, 'GET', `/repos/${repo}/actions/runs?head_sha=${row.merge_sha}&per_page=50`);
    if (!r.ok) continue;
    let laeufe = r.data?.workflow_runs || [];
    if (laeufe.some((l) => l.conclusion === 'cancelled')) {
      const s = await ghApi(pat, 'GET', `/repos/${repo}/actions/runs?branch=main&event=push&per_page=100`);
      if (!s.ok) continue;
      laeufe = ersetzte(laeufe, s.data?.workflow_runs);
    }
    const urteil = liveUrteil(laeufe, row.merged_at);
    if (!urteil) continue;
    zahl.live++;
    const gut = urteil === 'ok';
    if (gut && row.kind === 'tool') {
      const name = String(row.title || '').replace(/^(Neues Tool|Tool-Erweiterung): /, '');
      await fetch(`${SUPABASE_URL}/rest/v1/app_tools?status=eq.im_bau&name=eq.${encodeURIComponent(name)}`, {
        method: 'PATCH', headers: { ...svc, Prefer: 'return=minimal' }, body: JSON.stringify({ status: 'live' }),
      }).catch(() => null);
    }
    const text = gut
      ? 'Das Update ist angekommen. Öffne die App neu, dann siehst du es.'
      : 'Beim Verteilen ist etwas schiefgegangen. Nicht alle Handys bekommen die Änderung. Mit „Rückgängig machen“ stellst du den alten Stand wieder her.';
    await patchRow(svc, row.id, { live_check: urteil, step: gut ? 'Live und geprüft' : 'Live, aber nicht überall angekommen' });
    await ereignis(svc, row.id, gut ? 'phase' : 'fehler', text);
    await push(row, gut ? 'Werkstatt: ist live' : 'Werkstatt: Update hängt', `${String(row.title || '').slice(0, 80)}. ${text}`.slice(0, 200));
  }
  return zahl;
}
