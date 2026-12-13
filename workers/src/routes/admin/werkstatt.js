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
//   GET    request/:id/verlauf?nach=<id> {request, events} live diary
//   POST   request/:id/nachricht      {text} read by Claude while it builds
//   POST   request/:id/frage          {text} answered afterwards, changes nothing
//   POST   request/:id/teilen         {answers, note} builds the parts one by one
//   POST   request/:id/regel          {ja} keeps or drops the suggested rule
//   POST   request/:id/followup       {text, images?:[path]}
//   POST   request/:id/live
//   POST   request/:id/cancel
//   POST   request/:id/revert
import { SUPABASE_URL, errorResponse, jsonResponse } from '../../lib/http.js';

export const WERKSTATT_LABELS = ['werkstatt-plan', 'werkstatt-build', 'werkstatt-frage', 'werkstatt-ideen'];
const LAEUFT = ['planning', 'building', 'checking'];
const jetzt = () => new Date().toISOString();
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

/** Removes the Werkstatt labels and sets the one for [mode] ('plan'|'build'|'frage'|'ideen'). */
export async function triggerRun(pat, repo, issueNumber, mode) {
  for (const l of WERKSTATT_LABELS) {
    await ghApi(pat, 'DELETE', `/repos/${repo}/issues/${issueNumber}/labels/${l}`).catch(() => {});
  }
  const label = `werkstatt-${['plan', 'frage', 'ideen'].includes(mode) ? mode : 'build'}`;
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
    console.warn(`[werkstatt] issue ${issue.status}`);
    throw new Error('GitHub nimmt den Auftrag gerade nicht an. Bitte gleich nochmal tippen.');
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
    status: o.nach ? 'paused' : (skipPlan ? 'building' : 'planning'),
    progress: o.nach ? 0 : 2,
    step: o.nach ? `Teil ${o.teil}: startet, wenn Teil ${o.teil - 1} live ist` : (skipPlan ? 'Bau startet' : 'Claude liest sich ein'),
    heartbeat_at: jetzt(),
    after_id: o.nach || null,
    part_no: o.teil || null,
    plan: o.plan || null,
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
  if (o.nach) return { issueNumber, issueUrl, row };
  const started = await triggerRun(pat, repo, issueNumber, skipPlan ? 'build' : 'plan');
  if (!started) {
    await patchRow(svcHeaders, row.id, { status: 'failed', error: 'Der Bau konnte nicht gestartet werden. Bitte "Nochmal" tippen.' });
  }
  return { issueNumber, issueUrl, row };
}

/** One line in the diary of an order. */
export async function ereignis(svcHeaders, requestId, kind, text) {
  const r = await fetch(`${SUPABASE_URL}/rest/v1/werkstatt_events`, {
    method: 'POST',
    headers: { ...svcHeaders, Prefer: 'return=minimal' },
    body: JSON.stringify({ request_id: requestId, kind, text }),
  }).catch(() => null);
  return !!(r && r.ok);
}

/** Starts the part that waits for [row], if there is one. */
export async function starteNaechstenTeil(env, svcHeaders, row) {
  const { repo, pat } = ghConfig(env);
  const r = await fetch(`${SUPABASE_URL}/rest/v1/godmode_requests?after_id=eq.${row.id}&status=eq.paused&select=*&limit=1`, { headers: svcHeaders }).catch(() => null);
  const next = r && r.ok ? (await r.json().catch(() => []))[0] : null;
  if (!next) return null;
  await patchRow(svcHeaders, next.id, { status: 'building', progress: 2, step: 'Bau startet', heartbeat_at: jetzt() });
  await triggerRun(pat, repo, next.issue_number, 'build');
  return next;
}

export async function patchRow(svcHeaders, id, patch) {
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
  const m = sub.match(/^request\/([0-9a-f-]{36})\/(answers|followup|live|cancel|revert|verlauf|nachricht|frage|teilen|regel)$/);
  if (!m || method !== (m[2] === 'verlauf' ? 'GET' : 'POST')) return null;
  const [, id, action] = m;
  if (!pat) return errorResponse('Kein GitHub-Zugang im Worker hinterlegt.', 500, 'godmode_pat_missing');
  const row = await loadRow(svcHeaders, id);
  if (!row) return errorResponse('Auftrag nicht gefunden', 404, 'not_found');
  if (action === 'verlauf') {
    const nach = Math.max(0, Math.floor(Number(url.searchParams.get('nach')) || 0));
    // First call: the newest 200 lines. Later: only what is new.
    const q = nach ? `&id=gt.${nach}&order=id.asc&limit=200` : '&order=id.desc&limit=200';
    const r = await fetch(`${SUPABASE_URL}/rest/v1/werkstatt_events?request_id=eq.${id}&select=id,created_at,kind,text,detail,gelesen_at${q}`, { headers: svcHeaders }).catch(() => null);
    const events = r && r.ok ? await r.json().catch(() => []) : [];
    if (!nach) events.reverse();
    return jsonResponse({ success: true, request: row, events });
  }
  const issue = row.issue_number;
  if (!issue) return errorResponse('Auftrag hat kein GitHub-Issue.', 409, 'no_issue');
  const comment = (text) => ghApi(pat, 'POST', `/repos/${repo}/issues/${issue}/comments`, { body: text });

  if (action === 'nachricht' || action === 'frage') {
    const text = String((await body()).text || '').trim().slice(0, 2000);
    if (text.length < 2) return errorResponse('Bitte schreib erst etwas.', 400, 'text_short');
    if (LAEUFT.includes(row.status)) {
      return await ereignis(svcHeaders, id, 'nachricht', text)
        ? jsonResponse({ success: true, message: 'Claude liest es beim nächsten Schritt.' })
        : errorResponse('Nachricht konnte nicht gespeichert werden.', 502, 'event_failed');
    }
    if (action === 'nachricht') return errorResponse('Claude arbeitet gerade nicht an diesem Auftrag.', 409, 'not_running');
    if (!await ereignis(svcHeaders, id, 'frage', text)) return errorResponse('Frage konnte nicht gespeichert werden.', 502, 'event_failed');
    return await triggerRun(pat, repo, issue, 'frage')
      ? jsonResponse({ success: true, message: 'Claude sieht nach. Die Antwort kommt in ein bis drei Minuten.' })
      : errorResponse('Die Frage konnte nicht übergeben werden.', 502, 'trigger_failed');
  }

  if (action === 'regel') {
    const ja = (await body()).ja === true;
    const rule = String(row.rule_suggestion || '').trim().slice(0, 600);
    if (ja && rule.length >= 3) {
      const r = await fetch(`${SUPABASE_URL}/rest/v1/werkstatt_rules`, {
        method: 'POST',
        headers: { ...svcHeaders, Prefer: 'return=minimal' },
        body: JSON.stringify({ rule, created_by: caller.username || 'root-admin' }),
      }).catch(() => null);
      if (!r || !r.ok) return errorResponse('Regel konnte nicht gespeichert werden.', 502, 'rule_failed');
    }
    await patchRow(svcHeaders, id, { rule_suggestion: null });
    return jsonResponse({ success: true, message: ja ? 'Gemerkt. Das gilt ab jetzt für jeden Auftrag.' : 'In Ordnung, nur für diesen Auftrag.' });
  }

  if (action === 'answers' || action === 'teilen') {
    if (row.status !== 'awaiting_answers') return errorResponse('Der Auftrag wartet gerade nicht auf Antworten.', 409, 'wrong_status');
    const b = await body();
    const answers = cleanAnswers(b.answers);
    const note = String(b.note || '').trim().slice(0, 2000);
    const teile = action === 'teilen' && Array.isArray(row.parts) ? row.parts.slice(0, 6) : [];
    if (action === 'teilen' && teile.length < 2) return errorResponse('Für diesen Auftrag gibt es keine Aufteilung.', 409, 'no_parts');
    const lines = ['<!-- werkstatt-answers -->', '## Freigabe und Antworten des Admins', ''];
    if (answers.length) lines.push(...answers.map((a, i) => `${i + 1}. ${a.frage}\n   Antwort: ${a.antwort}`));
    else lines.push('Freigegeben, keine weiteren Vorgaben.');
    if (note) lines.push('', `Hinweis: ${note}`);
    if (teile.length) {
      lines.push('', `## Baue jetzt NUR Teil 1 von ${teile.length}: ${teile[0].titel}`, teile[0].auftrag,
        '', 'Die anderen Teile sind eigene Aufträge, baue sie hier nicht mit.');
    }
    const c = await comment(lines.join('\n'));
    if (!c.ok) return errorResponse('Antwort konnte nicht übergeben werden.', 502, 'comment_failed');

    // Claude is still there and waits: it goes on in the same conversation.
    const wartet = !teile.length && row.warte_bis && Date.parse(row.warte_bis) > Date.now() + 5000;
    if (wartet && note) await ereignis(svcHeaders, id, 'nachricht', note);
    const alle = (Array.isArray(row.answers) ? row.answers : []).concat(answers);

    if (teile.length) {
      let vor = row.id;
      for (let i = 1; i < teile.length; i++) {
        const order = await createWerkstattOrder(env, svcHeaders, {
          title: teile[i].titel,
          description: teile[i].auftrag,
          body: [`**Teil ${i + 1} von ${teile.length}** des Auftrags #${issue}: ${row.title}`, '',
            '## Dieser Teil', teile[i].auftrag, '', '## Der ganze Wunsch des Admins (nur als Zusammenhang)', row.description || row.title,
            ...(answers.length ? ['', ...lines.slice(1, 3 + answers.length)] : []),
            ...(note ? ['', `Hinweis: ${note}`] : [])].join('\n'),
          category: row.category, source: row.source, wbType: row.wb_type,
          requestedBy: row.requested_by, kind: row.kind, skipPlan: true,
          images: row.images, nach: vor, teil: i + 1, plan: teile[i].auftrag,
        });
        vor = order.row.id;
      }
    }
    await patchRow(svcHeaders, id, {
      answers: alle, questions: [], status: 'building', step: wartet ? 'Claude macht weiter' : 'Bau startet',
      ...(wartet ? {} : { progress: 15 }), error: null, heartbeat_at: jetzt(),
      ...(teile.length ? { title: teile[0].titel, description: teile[0].auftrag, plan: teile[0].auftrag, part_no: 1, parts: [], steps: [], wishes: [] } : { parts: [] }),
    });
    if (wartet) return jsonResponse({ success: true });
    const ok = await triggerRun(pat, repo, issue, 'build');
    return ok ? jsonResponse({ success: true }) : errorResponse('Bau konnte nicht gestartet werden.', 502, 'trigger_failed');
  }

  if (action === 'followup') {
    if (LAEUFT.includes(row.status)) {
      return errorResponse('Claude arbeitet gerade. Schreib ihm einfach eine Nachricht.', 409, 'busy');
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
      status: 'building', progress: 15, step: 'Claude bessert nach', error: null, questions: [],
      attempts: 0, resume_at: null, heartbeat_at: jetzt(),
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
      if (!merged || ![405, 409].includes(merged.status)) return errorResponse('GitHub antwortet gerade nicht. Bitte gleich nochmal tippen.', 502, 'merge_failed');
      // Something else went live in between: Claude joins both states.
      await comment('<!-- werkstatt-followup -->\n## Anpassen\n\nSeit dem Bau ist etwas anderes live gegangen. Bring den Zweig auf den neuesten Stand, beide Änderungen müssen erhalten bleiben. Sonst nichts ändern.');
      await patchRow(svcHeaders, id, { status: 'building', progress: 15, step: 'Claude passt es an den neuesten Stand an', error: null, attempts: 0, heartbeat_at: jetzt() });
      await ereignis(svcHeaders, id, 'phase', 'Seit dem Bau ist etwas anderes live gegangen. Ich bringe beides zusammen, danach kannst du es live bringen.');
      await triggerRun(pat, repo, issue, 'build');
      return jsonResponse({ success: true, message: 'Inzwischen ist etwas anderes live gegangen. Claude bringt beides zusammen und meldet sich.' });
    }
    await patchRow(svcHeaders, id, { status: 'merged', step: 'Das Update wird gerade verteilt', error: null, merged_at: jetzt(), merge_sha: merged.data?.sha || null, live_check: 'laeuft' });
    await ereignis(svcHeaders, id, 'phase', 'Freigegeben. Das Update wird verteilt, ich prüfe, ob es ankommt.');
    await comment('Werkstatt: vom Admin live gebracht.');
    const naechster = await starteNaechstenTeil(env, svcHeaders, row);
    return jsonResponse({ success: true, message: naechster ? `Wird verteilt. Teil ${naechster.part_no} fängt jetzt an.` : 'Wird verteilt. Ich sage dir Bescheid, sobald es angekommen ist.' });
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
    await patchRow(svcHeaders, id, { status: 'cancelled', step: null, warte_bis: null, resume_at: null });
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
    await patchRow(svcHeaders, id, { status: 'reverted', live_check: null, revert_pr: num, step: 'Rückgängig gemacht – das Update erreicht die App in wenigen Minuten' });
    await comment(`Werkstatt: vom Admin rückgängig gemacht (#${num}).`);
    return jsonResponse({ success: true, revert_pr: num });
  }
  return null;
}
