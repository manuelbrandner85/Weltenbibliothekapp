import test from 'node:test';
import assert from 'node:assert/strict';
import { cleanAnswers, cleanImagePaths, handleWerkstatt, isSafeStoragePath } from './src/routes/admin/werkstatt.js';
import { handleAdminTools } from './src/routes/admin/tools.js';
import { entscheide, ersetzte, liveUrteil } from './src/cron/werkstatt-wache.js';

test('only Werkstatt storage paths are served', () => {
  assert.equal(isSafeStoragePath('uploads/0f8fad5b-d9cb-469f-a165-70867728950e.jpg'), true);
  assert.equal(isSafeStoragePath('412/shots/9876543210/wissen_start.png'), true);
  assert.equal(isSafeStoragePath('../avatars/x.png'), false);
  assert.equal(isSafeStoragePath('uploads/../../secret.jpg'), false);
  assert.equal(isSafeStoragePath('412/shots/1/x.jpg'), false);
  assert.equal(isSafeStoragePath('uploads/abc.jpg'), false);
  assert.equal(isSafeStoragePath(''), false);
});

test('images keep only own uploads, at most six', () => {
  const ok = 'uploads/0f8fad5b-d9cb-469f-a165-70867728950e.png';
  const list = cleanImagePaths([ok, { path: ok }, '412/shots/1/a.png', 'http://evil/x.png', 7, null,
    ok, ok, ok, ok, ok]);
  assert.equal(list.length, 6);
  assert.deepEqual(list[0], { path: ok });
  assert.equal(cleanImagePaths('nope').length, 0);
});

test('answers are trimmed, limited and need both parts', () => {
  const a = cleanAnswers([
    { frage: '  Farbe? ', antwort: ' Gold ' },
    { frage: 'Leer', antwort: '' },
    { frage: 'x'.repeat(500), antwort: 'y'.repeat(2000) },
    'kaputt',
  ]);
  assert.equal(a.length, 2);
  assert.deepEqual(a[0], { frage: 'Farbe?', antwort: 'Gold' });
  assert.equal(a[1].frage.length, 300);
  assert.equal(a[1].antwort.length, 1000);
});

test('watch restarts stuck orders, leaves living ones alone', () => {
  const now = Date.parse('2026-12-13T18:00:00Z');
  const vor = (min) => new Date(now - min * 60_000).toISOString();
  const bau = { status: 'building', heartbeat_at: vor(30), attempts: 0 };
  assert.equal(entscheide(bau, null, now), 'neu');
  assert.equal(entscheide({ ...bau, heartbeat_at: vor(3) }, null, now), null);
  assert.equal(entscheide(bau, { status: 'in_progress' }, now), null);
  assert.equal(entscheide(bau, { status: 'completed' }, now), 'neu');
  assert.equal(entscheide({ ...bau, attempts: 2 }, null, now), 'fehler');
  // Never started: last days' orders start by themselves, old ones do not.
  assert.equal(entscheide({ status: 'planning', created_at: vor(900) }, null, now), 'neu');
  assert.equal(entscheide({ status: 'planning', created_at: vor(60 * 24 * 9) }, null, now), 'fehler');
  assert.equal(entscheide({ status: 'paused', resume_at: vor(1) }, null, now), 'weiter');
  assert.equal(entscheide({ status: 'paused', resume_at: vor(-60) }, null, now), null);
  assert.equal(entscheide({ status: 'paused', resume_at: null }, null, now), null);
  assert.equal(entscheide({ status: 'ready', heartbeat_at: vor(900) }, null, now), null);
});

test('an update counts as delivered only when every run is done and fine', () => {
  const now = Date.parse('2026-12-13T18:00:00Z');
  const vor = (min) => new Date(now - min * 60_000).toISOString();
  const lauf = (status, conclusion) => ({ event: 'push', status, conclusion });
  assert.equal(liveUrteil([lauf('completed', 'success'), lauf('completed', 'skipped')], vor(20), now), 'ok');
  assert.equal(liveUrteil([lauf('completed', 'success'), lauf('in_progress', null)], vor(20), now), null);
  assert.equal(liveUrteil([lauf('completed', 'failure'), lauf('in_progress', null)], vor(20), now), 'fehler');
  assert.equal(liveUrteil([], vor(5), now), null);
  assert.equal(liveUrteil([], vor(100), now), 'fehler');
  assert.equal(liveUrteil([lauf('completed', 'success')], vor(1), now), null);
});

// ── Commands of the live view, with a fake database and a fake GitHub ──

const ID = '0f8fad5b-d9cb-469f-a165-70867728950e';

async function befehl(action, { row = {}, body = {}, method = 'POST', query = '', merge = 200, events = [], next = null } = {}) {
  const z = { row: { id: ID, issue_number: 7, title: 'T', description: 'D', answers: [], requested_by: 'r', status: 'building', ...row }, patches: [], events: [], rules: [], labels: [], comments: [], created: [], urls: [] };
  const alt = globalThis.fetch;
  const gib = (o, status = 200) => new Response(JSON.stringify(o), { status });
  globalThis.fetch = async (u, o = {}) => {
    const url = String(u);
    const m = o.method || 'GET';
    const b = typeof o.body === 'string' ? JSON.parse(o.body) : null;
    z.urls.push(`${m} ${url}`);
    if (url.includes('/werkstatt_events')) {
      if (m === 'POST') { z.events.push(b); return gib([]); }
      return gib(events);
    }
    if (url.includes('/werkstatt_rules')) { z.rules.push(b); return gib([]); }
    if (url.includes('/godmode_requests')) {
      if (m === 'PATCH') { z.patches.push({ id: url.match(/id=eq\.([^&]+)/)[1], ...b }); return gib([]); }
      if (m === 'POST') { const r = { id: `neu-${z.created.length + 2}`, ...b }; z.created.push(r); return gib([r]); }
      return gib(url.includes('after_id=') ? (next ? [next] : []) : [z.row]);
    }
    if (/\/labels$/.test(url) && m === 'POST') { z.labels.push(`${url.match(/issues\/(\d+)/)[1]}:${b.labels[0]}`); return gib([]); }
    if (url.includes('/comments')) { z.comments.push(b.body); return gib({}); }
    if (url.endsWith('/merge')) return gib({ sha: 'abc' }, merge);
    if (url.endsWith('/issues') && m === 'POST') return gib({ number: 100 + z.created.length, html_url: 'https://x' }, 201);
    return gib({});
  };
  try {
    const url = new URL(`https://w/api/admin/godmode/request/${ID}/${action}${query}`);
    const req = new Request(url, { method, ...(method === 'GET' ? {} : { body: JSON.stringify(body) }) });
    const r = await handleWerkstatt(req, { GITHUB_TOKEN: 'x', GITHUB_REPO: 'a/b' }, url, url.pathname, method, { username: 'root', role: 'root_admin' }, 'k', {});
    z.status = r.status;
    z.json = await r.json();
    return z;
  } finally {
    globalThis.fetch = alt;
  }
}

test('live view: newest lines first time, only new ones after that', async () => {
  const erst = await befehl('verlauf', { method: 'GET', events: [{ id: 2 }, { id: 1 }] });
  assert.deepEqual(erst.json.events.map((e) => e.id), [1, 2]);
  assert.equal(erst.json.request.id, ID);
  const dann = await befehl('verlauf', { method: 'GET', query: '?nach=2', events: [{ id: 3 }] });
  assert.ok(dann.urls.some((u) => u.includes('id=gt.2')));
});

test('a message reaches the running build, a question never changes the order', async () => {
  const laeuft = await befehl('nachricht', { body: { text: 'Bitte größer' } });
  assert.deepEqual(laeuft.events.map((e) => [e.kind, e.text]), [['nachricht', 'Bitte größer']]);
  assert.deepEqual(laeuft.labels, []);
  assert.equal((await befehl('nachricht', { row: { status: 'ready' }, body: { text: 'Hallo' } })).status, 409);
  const frage = await befehl('frage', { row: { status: 'ready' }, body: { text: 'Warum so?' } });
  assert.equal(frage.events[0].kind, 'frage');
  assert.deepEqual(frage.labels, ['7:werkstatt-frage']);
  assert.deepEqual(frage.patches, []);
});

test('answer while Claude waits continues without a new run', async () => {
  const body = { answers: [{ frage: 'A?', antwort: 'Ja' }], note: 'kurz' };
  const live = await befehl('answers', { row: { status: 'awaiting_answers', warte_bis: new Date(Date.now() + 60_000).toISOString() }, body });
  assert.deepEqual(live.labels, []);
  assert.equal(live.patches[0].status, 'building');
  assert.equal(live.patches[0].answers[0].antwort, 'Ja');
  assert.equal(live.events[0].kind, 'nachricht');
  const spaet = await befehl('answers', { row: { status: 'awaiting_answers' }, body });
  assert.deepEqual(spaet.labels, ['7:werkstatt-build']);
});

test('parts: the first starts, the others wait for the one before', async () => {
  const parts = [1, 2, 3].map((n) => ({ titel: `Teil ${n}`, auftrag: `Baue ${n}` }));
  const r = await befehl('teilen', { row: { status: 'awaiting_answers', parts }, body: {} });
  assert.equal(r.status, 200, JSON.stringify(r.json));
  assert.deepEqual(r.labels, ['7:werkstatt-build']);
  assert.deepEqual(r.created.map((c) => [c.title, c.status, c.part_no]), [['Teil 2', 'paused', 2], ['Teil 3', 'paused', 3]]);
  assert.equal(r.created[0].after_id, ID);
  assert.equal(r.created[1].after_id, r.created[0].id);
  assert.equal((await befehl('teilen', { row: { status: 'awaiting_answers' } })).status, 409);
});

test('a suggested rule is kept only after a yes', async () => {
  const ja = await befehl('regel', { row: { rule_suggestion: 'Immer gold' }, body: { ja: true } });
  assert.equal(ja.rules[0].rule, 'Immer gold');
  assert.equal(ja.patches[0].rule_suggestion, null);
  const nein = await befehl('regel', { row: { rule_suggestion: 'Immer gold' }, body: { ja: false } });
  assert.deepEqual(nein.rules, []);
});

test('going live starts the next part, a conflict goes back to Claude', async () => {
  const row = { status: 'ready', pr_number: 9 };
  const gut = await befehl('live', { row, next: { id: 'n2', issue_number: 8, part_no: 2 } });
  assert.equal(gut.patches[0].status, 'merged');
  assert.equal(gut.patches[0].merge_sha, 'abc');
  assert.equal(gut.patches[0].live_check, 'laeuft');
  assert.deepEqual(gut.labels, ['8:werkstatt-build']);
  const streit = await befehl('live', { row, merge: 409 });
  assert.equal(streit.patches[0].status, 'building');
  assert.deepEqual(streit.labels, ['7:werkstatt-build']);
});

test('an accepted tool becomes a real order, or stays open with a reason', async () => {
  const annehmen = async (ghStatus, status = 'pending') => {
    const alt = globalThis.fetch;
    const z = { patches: [], orders: [], labels: [] };
    const gib = (o, s = 200) => new Response(JSON.stringify(o), { status: s });
    globalThis.fetch = async (u, o = {}) => {
      const url = String(u);
      const m = o.method || 'GET';
      if (url.endsWith('/issues') && m === 'POST') return gib({ number: 5, html_url: 'https://x/5' }, ghStatus);
      if (/\/labels$/.test(url) && m === 'POST') { z.labels.push(JSON.parse(o.body).labels[0]); return gib([]); }
      if (url.includes('/tool_suggestions')) {
        if (m === 'PATCH') { z.patches.push(JSON.parse(o.body)); return gib([]); }
        return gib([{ id: 's', status, name: 'Mondrechner', world: 'energie', description: 'Rechnet.' }]);
      }
      if (url.includes('/godmode_requests') && m === 'POST') { z.orders.push(JSON.parse(o.body)); return gib([{ id: 'o', ...JSON.parse(o.body) }]); }
      return gib([]);
    };
    try {
      const url = new URL('https://w/api/admin/tools/suggestions/s/accept');
      const r = await handleAdminTools(new Request(url, { method: 'POST', body: '{}' }), { GITHUB_TOKEN: 'x' }, {}, url,
        url.pathname, 'POST', { isRootAdmin: true, role: 'root_admin', username: 'root' }, 'k', {}, () => {});
      return { ...z, status: r.status, json: await r.json() };
    } finally { globalThis.fetch = alt; }
  };
  const gut = await annehmen(201);
  assert.equal(gut.status, 200, JSON.stringify(gut.json));
  assert.equal(gut.orders[0].title, 'Neues Tool: Mondrechner');
  assert.deepEqual(gut.labels, ['werkstatt-plan']);
  assert.equal(gut.patches[0].status, 'accepted');
  const schlecht = await annehmen(500);
  assert.equal(schlecht.status, 502);
  assert.match(schlecht.json.error, /GitHub/);
  assert.deepEqual(schlecht.patches, []);
  assert.equal((await annehmen(201, 'accepted')).status, 409);
});

test('an update replaced by a newer one counts as that newer one', () => {
  const now = Date.parse('2026-12-13T19:30:00Z');
  const lauf = (id, min, status, conclusion) => ({ id, event: 'push', workflow_id: 5, status, conclusion, created_at: `2026-12-13T18:${min}:00Z` });
  const alt = lauf(1, 10, 'completed', 'cancelled');
  const urteil = (spaeter) => liveUrteil(ersetzte([alt], spaeter), '2026-12-13T18:10:00Z', now);
  assert.equal(urteil([lauf(2, 20, 'in_progress', null), alt]), null);
  assert.equal(urteil([lauf(3, 30, 'completed', 'success'), lauf(2, 20, 'completed', 'cancelled')]), 'ok');
  assert.equal(urteil([lauf(2, 20, 'completed', 'failure')]), 'fehler');
  assert.equal(urteil([]), 'fehler');
});
