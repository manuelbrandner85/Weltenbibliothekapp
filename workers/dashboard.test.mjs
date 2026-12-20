// Admin area: warnings, notices, reports, log, articles, livestreams.
// Run: node --test workers/dashboard.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { appConfigProblem, compareVersions } from './src/lib/app-config.js';
import { articleImage, imageFromPage } from './src/lib/article-images.js';
import { endLive, listLives, mayManageLive, worldOfRoom } from './src/lib/live-admin.js';
import { noticeType, storeNotice } from './src/lib/notices.js';
import { containsFilter } from './src/lib/admin-helpers.js';
import { chatReportToInbox, clearReports } from './src/lib/reports.js';
import { insertAll, readAll } from './src/lib/rest-pages.js';
import { warnPerson } from './src/lib/warnings.js';
import { quizProblem } from './src/lib/workshop.js';
import { publishDueArticles } from './src/cron/articles.js';
import { publishFields } from './src/routes/admin/content.js';
import { announcementFields, announcementState, chatPageQuery } from './src/routes/admin/dashboard.js';

const ID = '11111111-2222-4333-8444-555555555555';
const json = (v, init) => new Response(JSON.stringify(v), init);

/** Runs `run` with a fetch that answers through `reply` and records calls. */
async function withFetch(reply, run) {
  const real = globalThis.fetch;
  const calls = [];
  globalThis.fetch = async (u, init = {}) => {
    const call = { url: String(u), method: init.method || 'GET', body: init.body ? JSON.parse(init.body) : null };
    calls.push(call);
    return reply(call) ?? json([]);
  };
  try {
    return { result: await run(), calls };
  } finally {
    globalThis.fetch = real;
  }
}

const root = { userId: 'x', username: 'Chef', role: 'root_admin', isRootAdmin: true };
const mod = { userId: 'y', username: 'Mod', role: 'moderator', isRootAdmin: false };

function people({ role = 'user', banned = false, warnings = 1, fail } = {}) {
  return (c) => {
    if (fail?.(c)) return new Response('no', { status: 500 });
    if (c.url.includes('/profiles?') && c.method === 'GET') return json([{ id: ID, role, username: 'Mia', is_banned: banned }]);
    if (c.url.includes('/admin_warnings?')) return json([], { headers: { 'content-range': `0-0/${warnings}` } });
    return json([], { status: 201 });
  };
}

test('a warning is stored with both names and the person is told', async () => {
  const told = [];
  const { result, calls } = await withFetch(people(), () =>
    warnPerson({}, mod, ID, 'Beleidigung', async (...a) => { told.push(a); return { inApp: true }; }));
  assert.equal(result.warning_count, 1);
  const row = calls.find((c) => c.url.endsWith('/admin_warnings')).body;
  assert.equal(row.username, 'Mia');
  assert.equal(row.warned_by, 'Mod');
  assert.equal(told.length, 1);
  assert.match(told[0][3], /1\/3.*Beleidigung/);
});

test('the second warning closes the chat for a day, the third the account for a week', async () => {
  const push = async () => ({ inApp: true });
  const now = Date.parse('2026-12-20T12:00:00Z');
  const two = await withFetch(people({ warnings: 2 }), () => warnPerson({}, mod, ID, 'Spam', push, now));
  assert.equal(two.calls.find((c) => c.method === 'POST' && c.url.includes('/user_restrictions')).body.expires_at, '2026-12-21T12:00:00.000Z');
  const three = await withFetch(people({ warnings: 3 }), () => warnPerson({}, mod, ID, 'Spam', push, now));
  assert.equal(three.result.auto_banned, true);
  assert.equal(three.calls.find((c) => c.url.includes('/admin_bans')).body.expires_at, '2026-12-27T12:00:00.000Z');
});

test('a ban without an end date is taken back, a running one is not shortened', async () => {
  const push = async () => ({ inApp: true });
  const a = await withFetch(people({ warnings: 3, fail: (c) => c.url.includes('/admin_bans') }),
    () => warnPerson({}, mod, ID, 'Spam', push));
  const bans = a.calls.filter((c) => c.url.includes('/profiles?') && c.method === 'PATCH').map((c) => c.body.is_banned);
  assert.deepEqual(bans, [true, false]);
  assert.equal(a.result.auto_banned, false);
  const b = await withFetch(people({ warnings: 4, banned: true }), () => warnPerson({}, mod, ID, 'Spam', push));
  assert.ok(!b.calls.some((c) => c.url.includes('/admin_bans')));
});

test('nobody warns a person of the same or a higher rank; a failed save is no success', async () => {
  const high = await withFetch(people({ role: 'admin' }), () => warnPerson({}, mod, ID, 'Spam', async () => {}));
  assert.equal(high.result.status, 403);
  assert.ok(!high.calls.some((c) => c.method === 'POST'));
  const broken = await withFetch(people({ fail: (c) => c.url.endsWith('/admin_warnings') }),
    () => warnPerson({}, root, ID, 'Spam', async () => {}));
  assert.equal(broken.result.status, 502);
});

test('notices use a type the table accepts and report what was stored', async () => {
  assert.equal(noticeType('admin_message'), 'system');
  assert.equal(noticeType('mention'), 'mention');
  const { result, calls } = await withFetch(
    (c) => new Response(null, { status: c.url.endsWith('/notifications') ? 201 : 500 }),
    () => storeNotice({}, ID, 'xp_grant', 'T', 'B'));
  assert.deepEqual(result, { inApp: true, push: false });
  assert.equal(calls[0].body.type, 'system');
  assert.equal(calls[0].body.data.type, 'xp_grant');
});

test('clearing reports only touches what the filter shows', async () => {
  const bugs = await withFetch(() => json([{ id: 1 }]), () => clearReports({}, 'open', 'bug'));
  assert.equal(bugs.calls.length, 1);
  assert.match(bugs.calls[0].url, /user_reports\?status=eq\.open&type=eq\.bug/);
  const content = await withFetch(() => json([{ id: 1 }]), () => clearReports({}, 'open', 'content'));
  assert.equal(content.calls.length, 4);
  assert.equal(content.result.deleted, 4);
  const half = await withFetch((c) => (c.url.includes('reported_posts') ? new Response('', { status: 500 }) : json([{ id: 1 }])),
    () => clearReports({}, 'all', 'all'));
  assert.equal(half.result.status, 502);
  assert.equal((await withFetch(null, () => clearReports({}, 'open', 'x;y'))).result.status, 400);
});

test('lists longer than one page are read whole, half a list is an error', async () => {
  const full = Array.from({ length: 1000 }, (_, i) => ({ id: i }));
  const ok = await withFetch((c) => json(c.url.includes('offset=0') ? full : [{ id: 'x' }]), () => readAll('profiles?select=id', {}));
  assert.equal(ok.result.length, 1001);
  await assert.rejects(withFetch((c) => (c.url.includes('offset=0') ? json(full) : new Response('', { status: 500 })),
    () => readAll('profiles?select=id', {})));
  const part = await withFetch((c) => new Response(null, { status: c.body.length === 500 ? 201 : 500 }),
    () => insertAll('notifications', Array.from({ length: 700 }, () => ({})), {}));
  assert.equal(part.result, 500);
});

test('quiz questions are checked in plain words', () => {
  const good = { question: 'Was?', options: ['A', 'B'], correct_index: 1 };
  assert.equal(quizProblem([good]), null);
  assert.equal(quizProblem([]), null);
  assert.match(quizProblem('text'), /Form/);
  assert.match(quizProblem([good, { ...good, question: ' ' }]), /^Frage 2: Der Fragetext/);
  assert.match(quizProblem([{ ...good, options: ['A'] }]), /zwei Antworten/);
  assert.match(quizProblem([{ ...good, options: ['A', 'a'] }]), /gleich/);
  assert.match(quizProblem([{ ...good, options: ['A', ''] }]), /leer/);
  assert.match(quizProblem([{ ...good, correct_index: 5 }]), /richtige Antwort/);
});

test('update settings that lock people out are refused', () => {
  const now = { latest_version: '5.81.0', min_version: '5.79.0', apk_download_url: 'https://x/y.apk' };
  assert.ok(compareVersions('5.9.0', '5.81.0') < 0);
  assert.equal(appConfigProblem({ ...now, changelog: 'Neu' }, { changelog: 'Neu' }), null);
  assert.match(appConfigProblem({ ...now, min_version: '5.82.0' }, { min_version: '5.82.0' }), /niemand mehr/);
  assert.match(appConfigProblem({ ...now, latest_version: '5.81' }, { latest_version: '5.81' }), /drei Zahlen/);
  assert.match(appConfigProblem(now, { apk_download_url: 'http://x' }), /https/);
  assert.match(appConfigProblem(now, { latest_version: '' }), /Neueste Version/);
});

test('articles: plan in the future, picture only over https, published on time', async () => {
  const now = Date.parse('2026-12-20T12:00:00Z');
  assert.deepEqual(publishFields({ publish_at: null }, now).fields, { publish_at: null });
  assert.equal(publishFields({ publish_at: '2026-12-21T08:00:00Z' }, now).fields.is_published, false);
  assert.ok(publishFields({ publish_at: '2026-12-20T11:00:00Z' }, now).error);
  assert.ok(publishFields({ publish_at: 'morgen' }, now).error);
  assert.deepEqual(articleImage(''), { ok: true, value: null });
  assert.equal(articleImage('javascript:alert(1)').ok, false);
  assert.equal(articleImage('https://a.b/c.jpg').ok, true);
  const { result, calls } = await withFetch(() => json([{ id: 1 }, { id: 2 }]), () => publishDueArticles({}, now));
  assert.equal(result, 2);
  assert.match(calls[0].url, /publish_at=lte\.2026-12-20T12:00:00\.000Z&is_published=eq\.false/);
  assert.equal(calls[0].body.publish_at, null);
});

test('only free, large pictures with a credit are offered', () => {
  const page = (o = {}, meta = { LicenseShortName: { value: 'CC BY-SA 4.0' }, Artist: { value: '<a href="x">Ada</a>' } }) => ({
    title: 'File:Alter_Turm.jpg',
    imageinfo: [{ mime: 'image/jpeg', width: 1600, height: 900, thumburl: 'https://upload.wikimedia.org/t.jpg', extmetadata: meta, ...o }],
  });
  assert.deepEqual(imageFromPage(page()), {
    url: 'https://upload.wikimedia.org/t.jpg', title: 'Alter Turm',
    credit: 'Bild: Ada. Lizenz: CC BY-SA 4.0. Quelle: Wikimedia Commons', page: '',
  });
  assert.equal(imageFromPage(page({ width: 300 })), null);
  assert.equal(imageFromPage(page({ mime: 'application/pdf' })), null);
  assert.equal(imageFromPage(page({}, {})), null);
});

test('planned messages: sent, planned, missed, and clear refusals', () => {
  const now = Date.parse('2026-12-20T12:00:00Z');
  assert.equal(announcementState({ sent: true, run_at: '2026-12-01' }, now), 'sent');
  assert.equal(announcementState({ run_at: '2026-12-20T10:00:00Z' }, now), 'planned');
  assert.equal(announcementState({ run_at: '2026-12-18T10:00:00Z' }, now), 'missed');
  assert.match(announcementFields({ body: 'x' }, now).error, /Titel/);
  assert.match(announcementFields({ title: 'T', body: 'B', run_at: '2026-12-01T00:00:00Z' }, now).error, /Vergangenheit/);
  assert.match(announcementFields({ title: 'T', body: 'B', run_at: '2026-12-21T00:00:00Z', world: 'mond' }, now).error, /Welt/);
  assert.deepEqual(announcementFields({ title: ' Neu ' }, now, { partial: true }).fields, { title: 'Neu' });
  assert.equal(announcementFields({ title: 'T', body: 'B', run_at: '2026-12-21T00:00:00Z', world: 'all' }, now).fields.world, null);
});

test('chat supervision: only world rooms, older pages, safe search', () => {
  const q = (s) => chatPageQuery(new URLSearchParams(s));
  assert.equal(q('room=private_abc'), null);
  assert.match(q('room=materie-allgemein&before=2026-12-20T10:00:00Z').query, /created_at=lt\.2026-12-20T10%3A00%3A00\.000Z/);
  const s = decodeURIComponent(q('room=materie-allgemein&q=a),id.eq.(1"').query);
  assert.match(s, /message\.ilike\."\*a id\.eq\. 1\*"/);
  assert.equal(q('room=materie-allgemein&limit=999').limit, 100);
});

const env = { LIVEKIT_URL: 'wss://live.test', LIVEKIT_API_KEY: 'k', LIVEKIT_API_SECRET: 's' };
const PRIVATE = 'private_11111111222243338444555555555555';

test('who may see and end a livestream', () => {
  assert.equal(worldOfRoom('energie-live'), 'energie');
  assert.equal(mayManageLive(mod, 'materie-live'), true);
  assert.equal(mayManageLive(mod, PRIVATE), false);
  assert.equal(mayManageLive(root, PRIVATE), true);
  assert.equal(mayManageLive(root, `call_${'a'.repeat(32)}`), false);
  assert.equal(mayManageLive({ role: 'content_editor' }, 'materie-live'), false);
});

function livekit(c) {
  if (c.url.endsWith('/ListRooms')) {
    return json({ rooms: [{ name: 'materie-live', creation_time: '1766232000' }, { name: PRIVATE }, { name: `call_${'a'.repeat(32)}` }, { name: 'energie-live' }] });
  }
  if (c.url.endsWith('/ListParticipants')) {
    return json({ participants: c.body.room === 'energie-live' ? [] : [{ identity: ID, name: 'Mia', joined_at: '1' }] });
  }
  if (c.url.includes('/private_rooms?')) return json([{ id: ID, name: 'Kreis', world: 'vorhang' }]);
  return json({});
}

test('running livestreams: empty rooms and calls stay out, private ones only for the main admin', async () => {
  const a = await withFetch(livekit, () => listLives(env, {}, root));
  assert.deepEqual(a.result.lives.map((l) => l.room).sort(), ['materie-live', PRIVATE]);
  const p = a.result.lives.find((l) => l.private);
  assert.equal(p.title, 'Kreis');
  assert.equal(p.world, 'vorhang');
  const b = await withFetch(livekit, () => listLives(env, {}, mod));
  assert.deepEqual(b.result.lives.map((l) => l.room), ['materie-live']);
  assert.equal((await listLives({}, {}, root)).status, 503);
});

test('ending a livestream', async () => {
  const ok = await withFetch(livekit, () => endLive(env, mod, 'materie-live'));
  assert.equal(ok.result.count, 1);
  assert.ok(ok.calls.some((c) => c.url.endsWith('/DeleteRoom') && c.body.room === 'materie-live'));
  const no = await withFetch(livekit, () => endLive(env, mod, PRIVATE));
  assert.equal(no.result.status, 403);
  assert.equal(no.calls.length, 0);
  assert.equal((await withFetch(livekit, () => endLive(env, mod, 'energie-live'))).result.status, 404);
});

test('a search text cannot change the filter', () => {
  assert.equal(containsFilter('  ', ['title']), '');
  assert.equal(containsFilter('a,b)*', ['title', 'excerpt']), `or=(title.ilike.${encodeURIComponent('"*a b*"')},excerpt.ilike.${encodeURIComponent('"*a b*"')})`);
});

test('a reported chat message names its author', () => {
  const row = chatReportToInbox({ id: 1, reason: 'spam', message_id: 'm', author_id: ID, target_user: 'tom', room_id: 'energie-allgemein' });
  assert.equal(row.context.author_id, ID);
});
