// Run: node --test workers/meldungen.test.mjs
// Chat reports are stored, one admin queue for all reports, and the
// Insights numbers come from tables that are kept.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  buildChatReportRow, chatFlagId, countReports, fileChatReport, inboxStatus, legacyStatus,
  loadReportInbox, parseReportId, updateReportStatus, clearReports,
} from './src/lib/reports.js';
import {
  chatMessageTotals, fetchNamedProfiles, interactionCount, isNamedProfile, joinedWithinDays, statWorld, worldActivity,
} from './src/lib/admin-stats.js';
import { handleMiscRoutes } from './src/routes/misc.js';

const U1 = '11111111-2222-3333-4444-555555555555';
const U2 = '22222222-3333-4444-5555-666666666666';
const U3 = '33333333-4444-5555-6666-777777777777';

// Fake Supabase: answers by table name, records every call.
function fakeSupabase(tables) {
  const calls = [];
  const fn = async (u, init = {}) => {
    const url = new URL(String(u));
    const table = url.pathname.split('/').pop();
    const method = init.method || 'GET';
    calls.push({ table, method, url: url.toString(), body: init.body ? JSON.parse(init.body) : null });
    const handler = tables[table];
    if (!handler) return new Response('[]', { status: 404 });
    return handler({ url, method, body: init.body ? JSON.parse(init.body) : null });
  };
  return { fn, calls };
}

async function withFetch(fake, run) {
  const real = globalThis.fetch;
  globalThis.fetch = fake.fn;
  try { return await run(); } finally { globalThis.fetch = real; }
}

test('report ids say which table they belong to', () => {
  assert.deepEqual(parseReportId(U1), { source: 'user', table: 'user_reports', id: U1 });
  assert.deepEqual(parseReportId(`post_${U1}`), { source: 'post', table: 'reported_posts', id: U1 });
  assert.deepEqual(parseReportId(`chat_${U1}`), { source: 'chat', table: 'reported_messages', id: U1 });
  assert.equal(parseReportId('chat_1&status=eq.open'), null);
  assert.equal(parseReportId('x'), null);
  assert.equal(chatFlagId(U1), `chat_${U1}`);
  assert.equal(chatFlagId(`chat_${U1}`), `chat_${U1}`);
});

test('old status words map both ways', () => {
  assert.equal(inboxStatus('reviewed'), 'reviewing');
  assert.equal(inboxStatus('actioned'), 'resolved');
  assert.equal(legacyStatus('resolved'), 'actioned');
  assert.equal(legacyStatus('dismissed'), 'dismissed');
  assert.equal(legacyStatus('bogus'), null);
});

test('a chat report needs a message, a reporter and some text', () => {
  assert.equal(buildChatReportRow({}, { id: 'u' }, null).status, 400);
  assert.equal(buildChatReportRow({ content_id: U1 }, null, null).status, 401);
  assert.equal(buildChatReportRow({ content_id: U1 }, { id: 'u' }, null).status, 404);
  const { row } = buildChatReportRow(
    { content_id: U1, world: 'materie', reason: 'Beleidigung', content_text: 'faked' },
    { id: 'rep', name: 'Anna' },
    { id: U1, room_id: 'materie-politik', user_id: U2, username: 'bert', content: 'echter Text', created_at: '2026-12-19T10:00:00Z' });
  // The copy is the stored message, not what the client sent.
  assert.equal(row.content_snapshot, 'echter Text');
  assert.equal(row.target_user, 'bert');
  assert.equal(row.notes, 'Beleidigung');
  assert.equal(row.reason, 'other');
  assert.equal(row.world, 'materie');
});

test('reporting a chat message stores a copy, once per person', async () => {
  const stored = [];
  const fake = fakeSupabase({
    chat_messages: () => new Response(JSON.stringify([{ id: U1, room_id: 'energie-chakra', user_id: U2, username: 'bert', content: 'boese Worte', created_at: '2026-12-19T10:00:00Z' }])),
    reported_messages: ({ method, body }) => {
      if (method === 'POST') { stored.push(body); return new Response(JSON.stringify([{ id: U3, ...body }]), { status: 201 }); }
      return new Response(JSON.stringify(stored.length ? [{ id: U3 }] : []));
    },
  });
  await withFetch(fake, async () => {
    const first = await fileChatReport({}, { content_id: U1, world: 'energie', reason: 'Hass' }, { id: 'rep1', name: 'Anna' });
    assert.equal(first.ok, true);
    assert.equal(first.flag_id, `chat_${U3}`);
    assert.equal(stored.length, 1);
    assert.equal(stored[0].content_snapshot, 'boese Worte');
    assert.equal(stored[0].room_id, 'energie-chakra');
    const again = await fileChatReport({}, { content_id: U1, world: 'energie' }, { id: 'rep1' });
    assert.equal(again.already, true);
    assert.equal(stored.length, 1);
  });
});

test('flag-content route stores the report; admin views need admin auth', async () => {
  const inserted = [];
  const fake = fakeSupabase({
    chat_messages: () => new Response('[]'),
    reported_messages: ({ method, body }) => {
      if (method === 'POST') { inserted.push(body); return new Response(JSON.stringify([{ id: U3 }]), { status: 201 }); }
      return new Response('[]');
    },
  });
  const env = { SUPABASE_SERVICE_ROLE_KEY: 'svc', SUPABASE_URL: 'https://example.supabase.co' };
  await withFetch(fake, async () => {
    const path = '/api/moderation/flag-content';
    const req = new Request(`https://w.example${path}`, {
      method: 'POST',
      body: JSON.stringify({ content_id: U1, world: 'materie', reason: 'Spam', content_text: 'Kauf jetzt', reporter_id: 'user_1_ab', reporter_name: 'Anna' }),
    });
    const res = await handleMiscRoutes(req, env, {}, new URL(req.url), path, 'POST');
    const data = await res.json();
    assert.equal(res.status, 200);
    assert.equal(data.success, true);
    assert.equal(data.flag_id, `chat_${U3}`);
    // Message already gone from the chat: the app's copy is kept.
    assert.equal(inserted[0].content_snapshot, 'Kauf jetzt');
    assert.equal(inserted[0].reporter_id, 'user_1_ab');

    for (const [p, m] of [['/api/moderation/flagged-content/materie', 'GET'], ['/api/moderation/resolve-flag', 'POST'], ['/api/moderation/dismiss-flag', 'POST'], ['/api/moderation/mute-user', 'POST'], ['/api/moderation/unmute-user', 'POST']]) {
      const r = new Request(`https://w.example${p}`, { method: m, body: m === 'POST' ? '{}' : undefined });
      const out = await handleMiscRoutes(r, env, {}, new URL(r.url), p, m);
      assert.equal(out.status, 403, p);
    }
  });
});

test('the admin queue holds user, post and chat reports and counts them all', async () => {
  const fake = fakeSupabase({
    user_reports: ({ url }) => new Response(JSON.stringify(url.searchParams.get('select') === 'status,type'
      ? [{ status: 'open', type: 'bug' }, { status: 'resolved', type: 'feedback' }]
      : [{ id: U1, type: 'bug', title: 'Absturz', status: 'open', created_at: '2026-12-19T08:00:00Z' }])),
    reported_posts: () => new Response(JSON.stringify([
      { id: U2, post_id: U3, reporter_id: 'r', reporter_name: 'Anna', author_username: 'bert', reason: 'spam', status: 'open', created_at: '2026-12-19T09:00:00Z' },
    ])),
    reported_messages: () => new Response(JSON.stringify([
      { id: U3, message_id: U1, reporter_id: 'r2', target_user: 'carl', content_snapshot: 'Text', notes: 'Hass', status: 'open', world: 'energie', created_at: '2026-12-19T10:00:00Z' },
      { id: U1, message_id: U2, reporter_id: 'r3', content_snapshot: 'alt', status: 'dismissed', created_at: '2026-12-18T10:00:00Z' },
    ])),
    community_posts: () => new Response(JSON.stringify([{ id: U3, content: 'Werbung', world: 'materie' }])),
  });
  await withFetch(fake, async () => {
    const inbox = await loadReportInbox({}, { status: 'open', limit: 50 });
    assert.deepEqual(inbox.reports.map((r) => r.id), [`chat_${U3}`, `post_${U2}`, U1]);
    assert.match(inbox.reports[1].body, /Werbung/);
    assert.match(inbox.reports[0].body, /Text/);
    // Badge number = what the open list shows.
    assert.equal(inbox.counts.open, inbox.reports.length);
    assert.equal(inbox.counts.dismissed, 1);
    assert.equal(inbox.by_type.content, 3);
    // Filtering on bugs leaves post and chat reports out.
    const bugs = await loadReportInbox({}, { status: 'open', type: 'bug' });
    assert.deepEqual(bugs.reports.map((r) => r.id), [U1]);
  });
  const c = countReports([{ status: 'open', type: 'bug' }], [{ status: 'reviewed' }], [{ status: 'actioned' }]);
  assert.deepEqual(c.counts, { open: 1, reviewing: 1, resolved: 1, dismissed: 0 });
});

test('done and dismiss change the right table with its own words', async () => {
  const fake = fakeSupabase({
    reported_posts: () => new Response(JSON.stringify([{ id: U2 }])),
    reported_messages: () => new Response('[]'),
    reported_comments: () => new Response('[]'),
    user_reports: () => new Response(JSON.stringify([{ id: U1 }])),
  });
  await withFetch(fake, async () => {
    assert.equal((await updateReportStatus({}, `post_${U2}`, 'resolved', 'admin', 'geloescht')).ok, true);
    const call = fake.calls.at(-1);
    assert.equal(call.table, 'reported_posts');
    assert.equal(call.method, 'PATCH');
    assert.equal(call.body.status, 'actioned');
    assert.equal(call.body.resolution_note, 'geloescht');
    assert.equal((await updateReportStatus({}, U1, 'dismissed', 'admin')).ok, true);
    assert.equal(fake.calls.at(-1).body.status, 'dismissed');
    assert.equal(fake.calls.at(-1).table, 'user_reports');
    // No such chat report -> 404, not a fake success.
    assert.equal((await updateReportStatus({}, `chat_${U3}`, 'dismissed', 'admin')).status, 404);
    assert.equal((await updateReportStatus({}, `chat_${U3}`, 'weg', 'admin')).status, 400);
    const cleared = await clearReports({}, 'resolved');
    assert.equal(cleared.ok, true);
    const dels = fake.calls.filter((x) => x.method === 'DELETE').map((x) => x.url);
    assert.ok(dels.some((u) => u.includes('reported_posts') && u.includes('status=eq.actioned')));
    assert.ok(dels.some((u) => u.includes('user_reports') && u.includes('status=eq.resolved')));
  });
});

test('one filter decides who counts as a person', () => {
  assert.equal(isNamedProfile({ id: U1, username: 'Anna' }), true);
  assert.equal(isNamedProfile({ id: U1, username: 'user_1734567890' }), false);
  assert.equal(isNamedProfile({ id: U1, username: 'user_1734567890', display_name: 'Anna' }), true);
  assert.equal(isNamedProfile({ id: '00000000-0000-0000-0000-000000000000', username: 'System' }), false);
  assert.equal(statWorld('Energie'), 'energie');
  assert.equal(statWorld('all'), null);
  const now = Date.parse('2026-12-19T12:00:00Z');
  const people = [
    { created_at: '2026-12-19T08:00:00Z' },
    { created_at: '2026-12-13T08:00:00Z' },
    { created_at: '2026-12-12T08:00:00Z' },
  ];
  assert.equal(joinedWithinDays(people, 7, now), 2);
});

test('profiles are read page by page and filtered once', async () => {
  const page = (n, start) => Array.from({ length: n }, (_, i) => ({ id: `id-${start + i}`, username: i % 2 ? 'user_123' : `Name${i}`, created_at: '2026-12-19T08:00:00Z' }));
  let calls = 0;
  const fake = fakeSupabase({
    profiles: ({ url }) => {
      calls++;
      assert.equal(url.searchParams.get('world'), null, 'one profile for all worlds');
      return new Response(JSON.stringify(url.searchParams.get('offset') === '0' ? page(1000, 0) : page(10, 1000)));
    },
  });
  await withFetch(fake, async () => {
    const named = await fetchNamedProfiles({});
    assert.equal(calls, 2);
    assert.equal(named.length, 505);
  });
});

test('worlds compare real activity, each person once per world', async () => {
  const e = (profile_id, world, counted_on) => ({ profile_id, world, counted_on });
  const fake = fakeSupabase({
    point_events: () => new Response(JSON.stringify([
      e('a', 'energie', '2026-12-19'), e('a', 'energie', '2026-12-19'), e('a', 'materie', '2026-12-18'),
      e('b', 'energie', '2026-12-17')])),
  });
  await withFetch(fake, async () => {
    const r = await worldActivity({}, { online: ['a'], now: Date.parse('2026-12-19T12:00:00Z') });
    assert.deepEqual(r.worlds.energie, { users: 2, active_today: 1 });
    assert.deepEqual(r.worlds.materie, { users: 1, active_today: 0 });
    assert.deepEqual(r.worlds.vorhang, { users: 0, active_today: 0 });
    assert.deepEqual(r.onlineWorlds, ['energie']);
  });
});

test('messages and interactions come from kept tables, by world', async () => {
  const now = Date.parse('2026-12-19T12:00:00Z');
  const fake = fakeSupabase({
    chat_message_counts: ({ url }) => {
      assert.equal(url.searchParams.get('world'), 'eq.energie');
      return new Response(JSON.stringify([
        { day: '2026-12-19', world: 'energie', messages: 4 },
        { day: '2026-12-13', world: 'energie', messages: 3 },
        { day: '2026-11-01', world: 'energie', messages: 10 },
      ]));
    },
    point_events: ({ url }) => {
      assert.equal(url.searchParams.get('counted_on'), 'gte.2026-12-13');
      assert.equal(url.searchParams.get('world'), 'eq.energie');
      return new Response('[]', { headers: { 'content-range': '0-0/42' } });
    },
  });
  await withFetch(fake, async () => {
    assert.deepEqual(await chatMessageTotals({}, { world: 'energie', days: 7, now }), { ok: true, total: 17, recent: 7 });
    assert.deepEqual(await interactionCount({}, { world: 'energie', days: 7, now }), { ok: true, count: 42 });
  });
});
