// Werkstatt: one build flow for God Mode and the module workshop.
// The worker creates a GitHub issue and sets a label; .github/workflows/
// claude_werkstatt.yml plans (label werkstatt-plan) or builds (label
// werkstatt-build). Nothing goes live automatically: "Live bringen" here
// merges the pull request, "Rückgängig" reverts it.
//
// Routes (root admin only, mounted under /api/admin/godmode/):
//   POST   attachment                 {data (base64), mime} -> {path}
//   GET    attachment?path=           image bytes (uploads/ or <issue>/shots/)
//   GET    rules | POST rules {rule} | DELETE rules/:id
//   POST   request/:id/answers        {answers:[{frage, antwort}], note?}
//   POST   request/:id/followup       {text, images?:[path]}
//   POST   request/:id/live
//   POST   request/:id/cancel
//   POST   request/:id/revert
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';

export const WERKSTATT_LABELS = ['werkstatt-plan', 'werkstatt-build'];
const MAX_IMAGE_BYTES = 3_500_000;
const MIME_EXT = { 'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp' };

export function ghConfig(env) {
  return {
    repo: env.GODMODE_REPO || 'manuelbrandner85/weltenbibliothekapp',
    pat: env.GODMODE_GH_PAT || env.GITHUB_TOKEN || '',
  };
}

export async function ghApi(pat, method, path, body) {
  const r = await fetch(`https://api.github.com${path}`, {
    method,
    headers: {
      Authorization: `Bearer ${pat}`,
      Accept: 'application/vnd.github+json',
      'Content-Type': 'application/json',
      'User-Agent': 'weltenbibliothek-werkstatt/1.0',
      'X-GitHub-Api-Version': '2022-11-28',
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await r.text();
  let data = null;
  try { data = text ? JSON.parse(text) : null; } catch (_) { data = text; }
  return { ok: r.ok, status: r.status, data };
}

/** Removes both Werkstatt labels and sets the one for [mode] ('plan'|'build'). */
export async function triggerRun(pat, repo, issueNumber, mode) {
  for (const l of WERKSTATT_LABELS) {
    await ghApi(pat, 'DELETE', `/repos/${repo}/issues/${issueNumber}/labels/${l}`).catch(() => {});
  }
  const label = mode === 'plan' ? 'werkstatt-plan' : 'werkstatt-build';
  const r = await ghApi(pat, 'POST', `/repos/${repo}/issues/${issueNumber}/labels`, { labels: [label] });
  return r.ok;
}

/** Only storage paths the Werkstatt itself writes. */
export function isSafeStoragePath(p) {
  const s = String(p || '');
  return /^(uploads\/[a-f0-9-]{36}\.(jpg|png|webp)|\d{1,7}\/shots\/\d{1,20}\/[A-Za-z0-9_.-]{1,80}\.png)$/.test(s);
}

export function cleanImagePaths(list) {
  return (Array.isArray(list) ? list : [])
    .map((x) => String((x && x.path) || x || ''))
    .filter((p) => p.startsWith('uploads/') && isSafeStoragePath(p))
    .slice(0, 6)
    .map((path) => ({ path }));
}

export function cleanAnswers(list) {
  return (Array.isArray(list) ? list : [])
    .map((a) => ({
      frage: String((a && a.frage) || '').trim().slice(0, 300),
      antwort: String((a && a.antwort) || '').trim().slice(0, 1000),
    }))
    .filter((a) => a.frage && a.antwort)
    .slice(0, 8);
}

/**
 * Creates a Werkstatt order: GitHub issue, database row, then the label that
 * starts the run. Returns {issueNumber, issueUrl, row} or throws an Error
 * with a German message.
 */
export async function createWerkstattOrder(env, svcHeaders, o) {
  const { repo, pat } = ghConfig(env);
  if (!pat) throw new Error('Kein GitHub-Zugang im Worker hinterlegt.');
  const issue = await ghApi(pat, 'POST', `/repos/${repo}/issues`, {
    title: `[Werkstatt] ${String(o.title).slice(0, 150)}`,
    body: o.body,
    labels: ['godmode'].concat(o.extraLabels || []),
  });
  if (!issue.ok) {
    throw new Error(`GitHub hat den Auftrag nicht angenommen (HTTP ${issue.status}).`);
  }
  const issueNumber = issue.data.number;
  const issueUrl = issue.data.html_url;
  const skipPlan = !!o.skipPlan;
  const record = {
    requested_by: o.requestedBy || 'root-admin',
    category: o.category || 'other',
    title: String(o.title).slice(0, 160),
    description: String(o.description || '').slice(0, 4000),
    source: o.source || 'manual',
    wb_type: o.wbType || null,
    status: skipPlan ? 'building' : 'planning',
    progress: 2,
    step: skipPlan ? 'Bau startet' : 'Plan wird erstellt',
    issue_number: issueNumber,
    issue_url: issueUrl,
    kind: o.kind === 'tool' ? 'tool' : 'code',
    skip_plan: skipPlan,
    images: cleanImagePaths(o.images),
  };
  let row = null;
  for (let attempt = 0; attempt < 2 && !row; attempt++) {
    const ins = await fetch(`${SUPABASE_URL}/rest/v1/godmode_requests`, {
      method: 'POST',
      headers: { ...svcHeaders, Prefer: 'return=representation' },
      body: JSON.stringify(record),
    }).catch(() => null);
    if (ins && ins.ok) {
      const arr = await ins.json().catch(() => []);
      row = Array.isArray(arr) ? arr[0] : arr;
    }
  }
  if (!row) {
    await ghApi(pat, 'PATCH', `/repos/${repo}/issues/${issueNumber}`, { state: 'closed' }).catch(() => {});
    throw new Error('Der Auftrag konnte nicht gespeichert werden. Bitte nochmal versuchen.');
  }
  const started = await triggerRun(pat, repo, issueNumber, skipPlan ? 'build' : 'plan');
  if (!started) {
    await patchRow(svcHeaders, row.id, { status: 'failed', error: 'Der Bau konnte nicht gestartet werden. Bitte "Nochmal" tippen.' });
  }
  return { issueNumber, issueUrl, row };
}

async function patchRow(svcHeaders, id, patch) {
  return fetch(`${SUPABASE_URL}/rest/v1/godmode_requests?id=eq.${encodeURIComponent(id)}`, {
    method: 'PATCH',
    headers: { ...svcHeaders, Prefer: 'return=minimal' },
    body: JSON.stringify(patch),
  }).catch(() => null);
}

async function loadRow(svcHeaders, id) {
  const r = await fetch(
    `${SUPABASE_URL}/rest/v1/godmode_requests?id=eq.${encodeURIComponent(id)}&select=*&limit=1`,
    { headers: svcHeaders }).catch(() => null);
  const arr = r && r.ok ? await r.json().catch(() => []) : [];
  return Array.isArray(arr) && arr.length ? arr[0] : null;
}

function base64ToBytes(b64) {
  const clean = String(b64 || '').replace(/^data:[^,]*,/, '');
  const bin = atob(clean);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

function startsWithMagic(bytes, mime) {
  if (mime === 'image/jpeg') return bytes[0] === 0xff && bytes[1] === 0xd8;
  if (mime === 'image/png') return bytes[0] === 0x89 && bytes[1] === 0x50 && bytes[2] === 0x4e && bytes[3] === 0x47;
  if (mime === 'image/webp') return bytes[8] === 0x57 && bytes[9] === 0x45 && bytes[10] === 0x42 && bytes[11] === 0x50;
  return false;
}

/** Handles the Werkstatt routes. Returns null when no route matched. */
export async function handleWerkstatt(request, env, url, path, method, caller, svcKey, svcHeaders) {
  const P = '/api/admin/godmode/';
  if (!path.startsWith(P)) return null;
  const sub = path.slice(P.length);
  const { repo, pat } = ghConfig(env);
  const body = async () => { try { return await request.clone().json(); } catch (_) { return {}; } };

  // ── Bilder ─────────────────────────────────────────────────────────
  if (method === 'POST' && sub === 'attachment') {
    const b = await body();
    const mime = String(b.mime || '');
    const ext = MIME_EXT[mime];
    if (!ext) return errorResponse('Nur JPG, PNG oder WebP.', 400, 'bad_mime');
    let bytes;
    try { bytes = base64ToBytes(b.data); } catch (_) { return errorResponse('Bild konnte nicht gelesen werden.', 400, 'bad_image'); }
    if (bytes.length < 100 || bytes.length > MAX_IMAGE_BYTES) return errorResponse('Bild ist zu groß (höchstens 3,5 MB).', 400, 'too_big');
    if (!startsWithMagic(bytes, mime)) return errorResponse('Datei ist kein gültiges Bild.', 400, 'bad_image');
    const p = `uploads/${crypto.randomUUID()}.${ext}`;
    const up = await fetch(`${SUPABASE_URL}/storage/v1/object/werkstatt/${p}`, {
      method: 'POST',
      headers: { apikey: svcKey, Authorization: `Bearer ${svcKey}`, 'Content-Type': mime },
      body: bytes,
    }).catch(() => null);
    if (!up || !up.ok) return errorResponse('Bild konnte nicht gespeichert werden.', 502, 'upload_failed');
    return jsonResponse({ success: true, path: p });
  }

  if (method === 'GET' && sub === 'attachment') {
    const p = url.searchParams.get('path') || '';
    if (!isSafeStoragePath(p)) return errorResponse('Ungültiger Pfad', 400, 'bad_path');
    const r = await fetch(`${SUPABASE_URL}/storage/v1/object/werkstatt/${p}`, {
      headers: { apikey: svcKey, Authorization: `Bearer ${svcKey}` },
    }).catch(() => null);
    if (!r || !r.ok) return errorResponse('Bild nicht gefunden', 404, 'not_found');
    const type = p.endsWith('.png') ? 'image/png' : (p.endsWith('.webp') ? 'image/webp' : 'image/jpeg');
    return new Response(r.body, {
      headers: { 'Content-Type': type, 'Cache-Control': 'private, max-age=3600', 'Access-Control-Allow-Origin': '*' },
    });
  }

  // ── Projektregeln ──────────────────────────────────────────────────
  if (sub === 'rules' && method === 'GET') {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/werkstatt_rules?select=id,rule,created_at,created_by&order=created_at.asc`, { headers: svcHeaders }).catch(() => null);
    const rows = r && r.ok ? await r.json().catch(() => []) : [];
    return jsonResponse({ success: true, rules: Array.isArray(rows) ? rows : [] });
  }
  if (sub === 'rules' && method === 'POST') {
    const b = await body();
    const rule = String(b.rule || '').trim().slice(0, 600);
    if (rule.length < 3) return errorResponse('Regel ist zu kurz.', 400, 'rule_short');
    const r = await fetch(`${SUPABASE_URL}/rest/v1/werkstatt_rules`, {
      method: 'POST',
      headers: { ...svcHeaders, Prefer: 'return=representation' },
      body: JSON.stringify({ rule, created_by: caller.username || 'root-admin' }),
    }).catch(() => null);
    if (!r || !r.ok) return errorResponse('Regel konnte nicht gespeichert werden.', 502, 'rule_failed');
    const arr = await r.json().catch(() => []);
    return jsonResponse({ success: true, rule: Array.isArray(arr) ? arr[0] : arr });
  }
  if (method === 'DELETE' && sub.startsWith('rules/')) {
    const id = sub.slice('rules/'.length);
    if (!/^[0-9a-f-]{36}$/.test(id)) return errorResponse('Ungültige ID', 400, 'invalid_id');
    await fetch(`${SUPABASE_URL}/rest/v1/werkstatt_rules?id=eq.${id}`, {
      method: 'DELETE', headers: { ...svcHeaders, Prefer: 'return=minimal' },
    }).catch(() => null);
    return jsonResponse({ success: true });
  }

  // ── Aktionen an einem Auftrag ───────────────────────────────────────
  const m = sub.match(/^request\/([0-9a-f-]{36})\/(answers|followup|live|cancel|revert)$/);
  if (!m || method !== 'POST') return null;
  const [, id, action] = m;
  if (!pat) return errorResponse('Kein GitHub-Zugang im Worker hinterlegt.', 500, 'godmode_pat_missing');
  const row = await loadRow(svcHeaders, id);
  if (!row) return errorResponse('Auftrag nicht gefunden', 404, 'not_found');
  const issue = row.issue_number;
  if (!issue) return errorResponse('Auftrag hat kein GitHub-Issue.', 409, 'no_issue');
  const comment = (text) => ghApi(pat, 'POST', `/repos/${repo}/issues/${issue}/comments`, { body: text });

  if (action === 'answers') {
    if (row.status !== 'awaiting_answers') return errorResponse('Der Auftrag wartet gerade nicht auf Antworten.', 409, 'wrong_status');
    const b = await body();
    const answers = cleanAnswers(b.answers);
    const note = String(b.note || '').trim().slice(0, 2000);
    const lines = ['<!-- werkstatt-answers -->', '## Freigabe und Antworten des Admins', ''];
    if (answers.length) lines.push(...answers.map((a, i) => `${i + 1}. ${a.frage}\n   Antwort: ${a.antwort}`));
    else lines.push('Plan freigegeben, keine weiteren Vorgaben.');
    if (note) lines.push('', `Hinweis: ${note}`);
    if (row.plan) lines.push('', '## Freigegebener Plan', row.plan);
    const c = await comment(lines.join('\n'));
    if (!c.ok) return errorResponse('Antwort konnte nicht übergeben werden.', 502, 'comment_failed');
    await patchRow(svcHeaders, id, {
      answers: (Array.isArray(row.answers) ? row.answers : []).concat(answers),
      questions: [], status: 'building', progress: 20, step: 'Bau startet', error: null,
    });
    const ok = await triggerRun(pat, repo, issue, 'build');
    return ok ? jsonResponse({ success: true }) : errorResponse('Bau konnte nicht gestartet werden.', 502, 'trigger_failed');
  }

  if (action === 'followup') {
    if (['building', 'checking', 'planning'].includes(row.status)) {
      return errorResponse('Gerade läuft schon ein Durchgang. Warte, bis er fertig ist, oder brich ihn ab.', 409, 'busy');
    }
    if (row.status === 'merged') return errorResponse('Schon live. Für Änderungen bitte einen neuen Auftrag anlegen.', 409, 'merged');
    const b = await body();
    const text = String(b.text || '').trim().slice(0, 3000);
    if (text.length < 3) return errorResponse('Bitte beschreibe, was anders werden soll.', 400, 'text_short');
    const images = cleanImagePaths(b.images);
    const c = await comment(['<!-- werkstatt-followup -->', '## Nachbessern', '', text,
      images.length ? `\n(${images.length} neue Bilder angehängt)` : ''].join('\n'));
    if (!c.ok) return errorResponse('Wunsch konnte nicht übergeben werden.', 502, 'comment_failed');
    await patchRow(svcHeaders, id, {
      images: (Array.isArray(row.images) ? row.images : []).concat(images).slice(-6),
      status: 'building', progress: 20, step: 'Claude bessert nach', error: null, questions: [],
    });
    if (row.status === 'cancelled' || row.status === 'failed') {
      await ghApi(pat, 'PATCH', `/repos/${repo}/issues/${issue}`, { state: 'open' }).catch(() => {});
    }
    const ok = await triggerRun(pat, repo, issue, 'build');
    return ok ? jsonResponse({ success: true }) : errorResponse('Bau konnte nicht gestartet werden.', 502, 'trigger_failed');
  }

  if (action === 'live') {
    if (row.status !== 'ready' || !row.pr_number) return errorResponse('Erst wenn alle Prüfungen grün sind, kann es live gehen.', 409, 'not_ready');
    await ghApi(pat, 'PUT', `/repos/${repo}/pulls/${row.pr_number}/update-branch`, {}).catch(() => {});
    let merged = null;
    for (let i = 0; i < 3 && !(merged && merged.ok); i++) {
      if (i) await new Promise((r) => setTimeout(r, 3000));
      merged = await ghApi(pat, 'PUT', `/repos/${repo}/pulls/${row.pr_number}/merge`, { merge_method: 'squash' });
    }
    if (!merged || !merged.ok) {
      return errorResponse('GitHub konnte nicht zusammenführen (vermutlich hat ein anderer Auftrag dieselbe Datei geändert). Tippe "Nachbessern" und schreibe "an main anpassen".', 409, 'merge_failed');
    }
    await patchRow(svcHeaders, id, { status: 'merged', step: 'Live – das Update erreicht die App in wenigen Minuten', error: null });
    await comment('Werkstatt: vom Admin live gebracht.');
    return jsonResponse({ success: true });
  }

  if (action === 'cancel') {
    if (['merged', 'reverted', 'cancelled'].includes(row.status)) return errorResponse('Dieser Auftrag läuft nicht mehr.', 409, 'wrong_status');
    if (row.run_id) {
      await ghApi(pat, 'POST', `/repos/${repo}/actions/runs/${row.run_id}/cancel`).catch(() => {});
    }
    if (row.pr_number) {
      await ghApi(pat, 'PATCH', `/repos/${repo}/pulls/${row.pr_number}`, { state: 'closed' }).catch(() => {});
    }
    await ghApi(pat, 'PATCH', `/repos/${repo}/issues/${issue}`, { state: 'closed', state_reason: 'not_planned' }).catch(() => {});
    await patchRow(svcHeaders, id, { status: 'cancelled', step: null });
    await comment('Werkstatt: vom Admin abgebrochen. Mit "Nachbessern" geht es auf demselben Zweig weiter.');
    return jsonResponse({ success: true });
  }

  if (action === 'revert') {
    if (row.status !== 'merged' || !row.pr_number) return errorResponse('Rückgängig geht nur bei Aufträgen, die live sind.', 409, 'not_merged');
    let num = row.revert_pr || null;
    if (!num) {
      const pr = await ghApi(pat, 'GET', `/repos/${repo}/pulls/${row.pr_number}`);
      if (!pr.ok || !pr.data || !pr.data.node_id) return errorResponse('Pull Request nicht gefunden.', 404, 'pr_missing');
      const gq = await ghApi(pat, 'POST', '/graphql', {
        query: 'mutation($id:ID!,$t:String!){revertPullRequest(input:{pullRequestId:$id,title:$t}){revertPullRequest{number}}}',
        variables: { id: pr.data.node_id, t: `Werkstatt: rueckgaengig #${row.pr_number}` },
      });
      num = gq.ok && gq.data && gq.data.data && gq.data.data.revertPullRequest &&
        gq.data.data.revertPullRequest.revertPullRequest && gq.data.data.revertPullRequest.revertPullRequest.number;
    }
    if (!num) return errorResponse('GitHub konnte die Rücknahme nicht anlegen (vermutlich spätere Änderungen an denselben Stellen).', 409, 'revert_failed');
    let merged = null;
    for (let i = 0; i < 4 && !(merged && merged.ok); i++) {
      await new Promise((r) => setTimeout(r, 3000));
      merged = await ghApi(pat, 'PUT', `/repos/${repo}/pulls/${num}/merge`, { merge_method: 'squash' });
    }
    if (!merged || !merged.ok) {
      await patchRow(svcHeaders, id, { revert_pr: num });
      return errorResponse(`Rücknahme #${num} ist angelegt, aber noch nicht zusammengeführt. Bitte gleich nochmal tippen.`, 409, 'revert_merge_failed');
    }
    await patchRow(svcHeaders, id, { status: 'reverted', revert_pr: num, step: 'Rückgängig gemacht – das Update erreicht die App in wenigen Minuten' });
    await comment(`Werkstatt: vom Admin rückgängig gemacht (#${num}).`);
    return jsonResponse({ success: true, revert_pr: num });
  }
  return null;
}
