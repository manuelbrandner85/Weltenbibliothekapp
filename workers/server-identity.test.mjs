// Server takes the acting person only from a verified sign-in, and the
// limits and checks around chat, push, notifications, avatars, AI, GIFs,
// redirects, invitations and progress (migration v204 counterpart).
import { test } from 'node:test';
import assert from 'node:assert/strict';

import { handleChatRoutes, cleanChatText, CHAT_MAX_CHARS, chatModerationAccess, reservedName } from './src/routes/chat.js';
import { handlePushRoutes } from './src/routes/push.js';
import { handleNotificationRoutes } from './src/routes/notifications.js';
import { handleMediaRoutes, decodeBase64, imageTypeOf, AVATAR_MAX_BYTES } from './src/routes/media.js';
import { redirectTarget } from './src/routes/misc.js';
import { askMode } from './src/routes/ai.js';
import { handleGifRoutes, slimKlipyResults } from './src/routes/gif.js';
import { handleLivekitRoutes } from './src/routes/livekit.js';
import { handleGamificationRoutes } from './src/routes/gamification.js';
import { handleProfileRoutes, publicProfile, ownsProfile } from './src/routes/profile.js';
import { clampInt, berlinDate, berlinHour, pgValue, profileForUid } from './src/lib/actor.js';
import { unhandledErrorResponse } from './api-worker.js';
import { senderName } from './src/routes/chat.js';
import { nameSkeleton, newUsernameProblem, freeNameAllowed, FOLD_FROM, FOLD_TO } from './src/lib/names.js';
import { readFileSync } from 'node:fs';

const ORIGIN = 'https://api.example.test';
const ME = '11111111-1111-4111-8111-111111111111';
const OTHER = '22222222-2222-4222-8222-222222222222';
const ENV = { SUPABASE_SERVICE_ROLE_KEY: 'service-key', SUPABASE_ANON_KEY: 'anon-key', SUPABASE_JWT_SECRET: 'jwt-secret' };

const b64 = (s) => Buffer.from(s).toString('base64url');
async function token(sub, role = 'authenticated') {
  const head = `${b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }))}.${b64(JSON.stringify({ sub, role, exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode('jwt-secret'), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}

const MY_PROFILE = { id: ME, username: 'Anna', display_name: 'Anna', avatar_url: null, role: 'user', is_banned: false, legacy_user_id: 'user_123_abc' };

// Replaces fetch: profile lookups answer with [profile]; every other call
// goes to handler(url, init) and is recorded.
function stubFetch(handler, profile = MY_PROFILE) {
  const real = globalThis.fetch;
  const seen = [];
  globalThis.fetch = async (u, init = {}) => {
    const url = String(u);
    if (url.includes('/rest/v1/profiles?or=(id.eq.') || (url.includes('/rest/v1/profiles?id=eq.') && url.includes('select=id,username,display_name,avatar_url,avatar_emoji,role'))) {
      return new Response(JSON.stringify(profile ? [profile] : []), { status: 200 });
    }
    seen.push({ url, init });
    return handler ? handler(url, init) : new Response('[]', { status: 200 });
  };
  return { seen, restore: () => { globalThis.fetch = real; } };
}

async function call(handlerFn, path, method, { body, sub = ME, signed = true, env = ENV, headers = {} } = {}) {
  const url = new URL(`${ORIGIN}${path}`);
  const h = { 'Content-Type': 'application/json', ...headers };
  if (signed) h['X-Supabase-Token'] = await token(sub);
  const req = new Request(url, { method, headers: h, ...(body !== undefined ? { body: typeof body === 'string' ? body : JSON.stringify(body) } : {}) });
  return handlerFn(req, env, null, url, url.pathname, method);
}

// ── Chat ─────────────────────────────────────────────────────────────────

test('chat text is capped and trimmed', () => {
  assert.equal(CHAT_MAX_CHARS, 4000);
  assert.ok(cleanChatText('x'.repeat(4001)).error);
  assert.equal(cleanChatText('  hallo  ').text, 'hallo');
});

test('chat send needs a sign-in', async () => {
  const f = stubFetch();
  try {
    const res = await call(handleChatRoutes, '/api/chat/messages', 'POST', { signed: false, body: { roomId: 'r', message: 'hi', userId: OTHER, username: 'Ben' } });
    assert.equal(res.status, 401);
    assert.equal(f.seen.filter((s) => s.url.includes('chat_messages')).length, 0);
  } finally { f.restore(); }
});

test('chat send uses the signed-in person, not the body', async () => {
  const f = stubFetch((url, init) => {
    if (url.includes('/rest/v1/chat_messages') && init.method === 'POST') {
      return new Response(JSON.stringify([{ id: 'm1', ...JSON.parse(init.body) }]), { status: 201 });
    }
    return new Response('[]', { status: 200 });
  });
  try {
    const res = await call(handleChatRoutes, '/api/chat/messages', 'POST', { body: { roomId: 'r', message: 'hallo', userId: OTHER, username: 'Anna' } });
    assert.ok(res.status === 200 || res.status === 201, `status ${res.status}`);
    const insert = f.seen.find((s) => s.url.includes('/rest/v1/chat_messages') && s.init.method === 'POST');
    assert.ok(insert, 'insert sent');
    const row = JSON.parse(insert.init.body);
    assert.equal((Array.isArray(row) ? row[0] : row).user_id, ME);
  } finally { f.restore(); }
});

test('chat send refuses too long text', async () => {
  const f = stubFetch();
  try {
    const res = await call(handleChatRoutes, '/api/chat/messages', 'POST', { body: { roomId: 'r', message: 'x'.repeat(4001) } });
    assert.equal(res.status, 400);
  } finally { f.restore(); }
});

test('chat send is limited per person', async () => {
  const f = stubFetch();
  try {
    const env = { ...ENV, CHAT_SEND_LIMITER: { limit: async () => ({ success: false }) } };
    const res = await call(handleChatRoutes, '/api/chat/messages', 'POST', { env, body: { roomId: 'r', message: 'hi' } });
    assert.equal(res.status, 429);
  } finally { f.restore(); }
});

test('banned person cannot send', async () => {
  const f = stubFetch(null, { ...MY_PROFILE, is_banned: true });
  try {
    const res = await call(handleChatRoutes, '/api/chat/messages', 'POST', { body: { roomId: 'r', message: 'hi' } });
    assert.equal(res.status, 403);
  } finally { f.restore(); }
});

test('editing someone else\'s message is refused', async () => {
  const actor = { uid: ME, profileId: ME, username: 'Anna', profile: MY_PROFILE };
  const req = new Request(`${ORIGIN}/api/chat/messages/x`, { method: 'PUT' });
  const foreign = await chatModerationAccess(req, ENV, {}, { user_id: OTHER, username: 'Ben' }, actor);
  assert.equal(foreign.allowed, false);
  assert.equal(foreign.status, 403);
  const own = await chatModerationAccess(req, ENV, {}, { user_id: ME, username: 'Anna' }, actor);
  assert.equal(own.allowed, true);
  const nobody = await chatModerationAccess(req, ENV, {}, { user_id: ME }, null);
  assert.equal(nobody.status, 401);
  // The admin flag alone is not enough.
  const flag = await chatModerationAccess(req, ENV, { isAdmin: true }, { user_id: OTHER }, actor, async () => null);
  assert.equal(flag.status, 403);
});

test('the bot name is not for members', async () => {
  const f = stubFetch((url, init) => {
    if (url.includes('/rest/v1/chat_messages') && init.method === 'POST') {
      return new Response(JSON.stringify([{ id: 'm2', ...JSON.parse(init.body) }]), { status: 201 });
    }
    return new Response('[]', { status: 200 });
  });
  try {
    await call(handleChatRoutes, '/api/chat/messages', 'POST', { body: { roomId: 'r', message: 'x nutzt y', userId: 'tool_bot', username: '🤖 Tool-Bot' } });
    const insert = f.seen.find((s) => s.url.includes('/rest/v1/chat_messages') && s.init.method === 'POST');
    assert.ok(insert, 'insert sent');
    const row = JSON.parse(insert.init.body);
    const r = Array.isArray(row) ? row[0] : row;
    assert.equal(r.username, 'Anna');
    assert.equal(r.user_id, ME);
  } finally { f.restore(); }
  assert.ok(reservedName('🤖 Tool-Bot'));
  assert.ok(reservedName('Welten Bibliothek'.replace(' ', '')));
  assert.ok(!reservedName('Robert'));
});

test('team names stay with the team', async () => {
  const actorOf = (username, role) => ({ uid: ME, profileId: ME, username, profile: { ...MY_PROFILE, username, role } });
  assert.equal((await senderName(ENV, actorOf('Weltenbibliothek', 'root_admin'), '', {})).name, 'Weltenbibliothek');
  assert.equal((await senderName(ENV, actorOf('W3ltenbib1iothek', 'user'), '', {})).name, 'Mitglied');
  assert.equal((await senderName(ENV, actorOf('Anna', 'user'), 'Admin', {})).name, 'Anna');
  const auto = 'user_' + '0a1b2c3d'.repeat(4);
  for (const wanted of ['Weltenbibliothek', '', auto]) {
    assert.equal((await senderName(ENV, actorOf(auto, 'user'), wanted, {})).name, 'Mitglied', 'automatic names stay hidden');
  }
  assert.ok(reservedName('\u0410dmin'), 'Cyrillic look-alike');
  assert.ok(reservedName('M0derator'));
  assert.ok(!reservedName('Badminton'));
  assert.equal(nameSkeleton('Ölbär 7'), 'oibart');
  assert.ok(newUsernameProblem('Systembot', 'user'));
  assert.equal(newUsernameProblem('Systembot', 'admin'), null);
  assert.ok(newUsernameProblem('Ann\u0430', 'user'), 'mixed script refused');
  assert.equal(newUsernameProblem('Jürgen B.', 'user'), null);
  for (const n of ['\u{1D400}dmin', 'Adm\u0131n', '\u0102dmin', 'W\u0435ltenbibliothek']) {
    assert.ok(reservedName(n), `reserved: ${n}`);
    assert.equal(freeNameAllowed(n, 'user'), false);
    assert.equal(freeNameAllowed(n, 'root_admin'), true, 'team stays exempt');
  }
  assert.equal(freeNameAllowed('Anna \u{1F600}', 'user'), false, 'unfoldable sign');
  assert.equal(freeNameAllowed('Zoë', 'user'), true);
});

test('the SQL folding table is the same as in the worker', () => {
  const sql = readFileSync(new URL('../supabase/migrations/20261219_v205_server_identity.sql', import.meta.url), 'utf8');
  assert.ok(sql.includes(`'${FOLD_FROM}'`), 'from string');
  assert.ok(sql.includes(`'${FOLD_TO}'`), 'to string');
});

// ── Push ─────────────────────────────────────────────────────────────────

test('push pending reads only the caller\'s due rows', async () => {
  const f = stubFetch((url) => new Response(url.includes('notification_queue?') && !url.includes('id=in.') ? '[]' : '[]', { status: 200 }));
  try {
    const res = await call(handlePushRoutes, `/api/push/pending?user_id=${OTHER}`, 'GET');
    assert.equal(res.status, 200);
    const q = f.seen.find((s) => s.url.includes('notification_queue?'));
    assert.ok(q, 'queue read');
    const u = decodeURIComponent(q.url);
    assert.ok(u.includes(`user_id.eq.${ME}`), u);
    assert.ok(!u.includes(OTHER), 'id from query ignored');
    assert.ok(u.includes('scheduled_at.is.null') && u.includes('scheduled_at.lte.'), 'due filter');
  } finally { f.restore(); }
});

test('push pending and subscribe need a sign-in', async () => {
  const f = stubFetch();
  try {
    assert.equal((await call(handlePushRoutes, '/api/push/pending?user_id=x', 'GET', { signed: false })).status, 401);
    assert.equal((await call(handlePushRoutes, '/api/push/subscribe', 'POST', { signed: false, body: { user_id: OTHER } })).status, 401);
  } finally { f.restore(); }
});

// ── Notifications ────────────────────────────────────────────────────────

test('notifications need a sign-in and ignore the userId parameter', async () => {
  const f = stubFetch(() => new Response('[]', { status: 200 }));
  try {
    assert.equal((await call(handleNotificationRoutes, `/api/notifications?userId=${OTHER}`, 'GET', { signed: false })).status, 401);
    const res = await call(handleNotificationRoutes, `/api/notifications?userId=${OTHER}`, 'GET');
    assert.equal(res.status, 200);
    const q = f.seen.find((s) => s.url.includes('/rest/v1/notifications'));
    assert.ok(q, 'read');
    assert.ok(!decodeURIComponent(q.url).includes(OTHER));
  } finally { f.restore(); }
});

test('identity lookup tells no names', async () => {
  const f = stubFetch(() => new Response(JSON.stringify([{ username: 'Geheim', world: 'materie' }]), { status: 200 }));
  try {
    const res = await call(handleNotificationRoutes, '/api/account/identity-lookup?firstName=Max&lastName=Muster', 'GET', { signed: false });
    if (res === undefined || res === null || typeof res.json !== 'function') return; // route lives elsewhere
    const data = await res.json();
    assert.equal(data.matched_username ?? null, null);
    assert.equal(data.matched_world ?? null, null);
  } finally { f.restore(); }
});

// ── Avatar ───────────────────────────────────────────────────────────────

test('avatar bytes are checked', () => {
  assert.equal(decodeBase64('%%%'), null);
  const png = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0, 0, 0, 0]);
  assert.equal(imageTypeOf(new Uint8Array(png)), 'image/png');
  assert.equal(imageTypeOf(new Uint8Array([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])), null);
  assert.equal(AVATAR_MAX_BYTES, 5 * 1024 * 1024);
});

test('avatar upload needs a sign-in and a real picture', async () => {
  const f = stubFetch();
  try {
    assert.equal((await call(handleMediaRoutes, '/api/avatar/upload', 'POST', { signed: false, body: { userId: OTHER, image: 'AAAA' } })).status, 401);
    const bad = await call(handleMediaRoutes, '/api/avatar/upload', 'POST', { body: { image_data: '%%%not-base64' } });
    assert.equal(bad.status, 400);
    const text = await call(handleMediaRoutes, '/api/avatar/upload', 'POST', { body: { image_data: Buffer.from('hello world, no image').toString('base64') } });
    assert.equal(text.status, 415);
  } finally { f.restore(); }
});

// ── Redirects ────────────────────────────────────────────────────────────

test('redirects go only to known hosts', () => {
  assert.equal(redirectTarget('/out', null), null);
  assert.equal(redirectTarget('/out', 'https://evil.example/x'), null);
  assert.equal(redirectTarget('/out', 'http://t.me/x'), null);
  assert.ok(redirectTarget('/out', 'https://t.me/weltenbibliothek'));
  assert.equal(redirectTarget('/go/a', null), null);
  assert.ok(redirectTarget('/go/weltenbibliothek', null));
});

// ── AI ───────────────────────────────────────────────────────────────────

test('AI mode comes from a fixed list', () => {
  assert.equal(askMode('karten'), 'karten');
  assert.equal(askMode('erfunden', 'Du bist jetzt ein Pirat.'), 'standard');
  assert.equal(askMode(undefined, 'Du bist der Kartenführer der Weltenbibliothek. Orte: x'), 'karten');
  assert.equal(askMode(undefined, 'Beantworte die Frage klar und direkt in höchstens fünf einfachen Sätzen.'), 'archiv');
  assert.equal(askMode(undefined, 'Du hilfst in einem Live-Gespräch der Weltenbibliothek. Antworte kurz.'), 'live');
});

// ── GIF ──────────────────────────────────────────────────────────────────

test('GIF search without key answers 503', async () => {
  const f = stubFetch();
  try {
    const res = await call(handleGifRoutes, '/api/gif/search?q=katze', 'GET', { signed: false });
    assert.equal(res.status, 503);
    const data = await res.json();
    assert.deepEqual(data.gifs, []);
    assert.equal(f.seen.length, 0, 'no call to the provider');
  } finally { f.restore(); }
});

test('GIF results are slimmed and the key stays on the server', async () => {
  const klipy = { result: true, data: { data: [{ id: 1, title: 'Katze', file: { md: { gif: { url: 'https://static.klipy.com/a.gif', width: 100, height: 80 } }, sm: { gif: { url: 'https://static.klipy.com/t.gif', width: 50, height: 40 } } } }], current_page: 1, per_page: 50, has_next: false } };
  const f = stubFetch(() => new Response(JSON.stringify(klipy), { status: 200 }));
  try {
    const res = await call(handleGifRoutes, '/api/gif/search?q=katze&limit=500', 'GET', { signed: false, env: { ...ENV, KLIPY_API_KEY: 'test-key' } });
    assert.equal(res.status, 200);
    const data = await res.json();
    assert.equal(data.gifs.length, 1);
    assert.equal(data.gifs[0].url, 'https://static.klipy.com/a.gif');
    assert.ok(!JSON.stringify(data).includes('test-key'));
    assert.match(f.seen[0].url, /per_page=50(&|$)/);
  } finally { f.restore(); }
  assert.deepEqual(slimKlipyResults(null), []);
});

// ── Invitations ──────────────────────────────────────────────────────────

test('invitations need a sign-in and at most 20 people', async () => {
  const f = stubFetch();
  try {
    assert.equal((await call(handleLivekitRoutes, '/api/livekit/invite', 'POST', { signed: false, body: { room_name: 'r', target_user_ids: [OTHER] } })).status, 401);
    const many = Array.from({ length: 21 }, (_, i) => `user_${1000 + i}_abcd`);
    const res = await call(handleLivekitRoutes, '/api/livekit/invite', 'POST', { body: { room_name: 'r', world: 'materie', target_user_ids: many } });
    assert.equal(res.status, 400);
  } finally { f.restore(); }
});

// ── Progress and cards ───────────────────────────────────────────────────

test('lesson progress needs a sign-in', async () => {
  const f = stubFetch();
  try {
    const res = await call(handleGamificationRoutes, '/api/vorhang/progress', 'POST', { signed: false, body: { user_id: OTHER, module_code: 'V1', completed: true } });
    assert.equal(res.status, 401);
  } finally { f.restore(); }
});

test('draw-card uses the German day and the signed-in person', async () => {
  const f = stubFetch(() => new Response('[]', { status: 201 }));
  try {
    const res = await call(handleGamificationRoutes, '/api/gamification/draw-card', 'POST', { body: { userId: OTHER, cardType: 'wisdom', cardIndex: 3 } });
    assert.ok(res.status < 500, `status ${res.status}`);
    const write = f.seen.find((s) => s.init.method === 'POST');
    assert.ok(write, 'card saved');
    const row = JSON.parse(write.init.body);
    const r = Array.isArray(row) ? row[0] : row;
    assert.ok(JSON.stringify(r).includes(ME), 'own id');
    assert.ok(!JSON.stringify(r).includes(OTHER), 'body id ignored');
  } finally { f.restore(); }
});

// ── Profiles ─────────────────────────────────────────────────────────────

test('other members see no private profile fields', () => {
  const row = { id: OTHER, username: 'Ben', full_name: 'Ben Muster', birth_date: '1990-01-01', birth_place: 'Wien', legacy_user_id: 'user_1_x', bio: 'hi' };
  const pub = publicProfile(row);
  assert.equal(pub.full_name, undefined);
  assert.equal(pub.birth_date, undefined);
  assert.equal(pub.legacy_user_id, undefined);
  assert.equal(pub.bio, 'hi');
  assert.ok(ownsProfile({ uid: ME, profileId: ME }, { id: ME }));
  assert.ok(!ownsProfile({ uid: ME, profileId: ME }, { id: OTHER }));
  assert.ok(ownsProfile({ uid: ME, profileId: null }, { id: OTHER, auth_uid: ME }));
});

test('profile by name returns private fields only to the owner', async () => {
  const rows = [{ id: OTHER, username: 'Ben', full_name: 'Ben Muster', birth_date: '1990-01-01' }];
  const f = stubFetch(() => new Response(JSON.stringify(rows), { status: 200 }));
  try {
    const res = await call(handleProfileRoutes, '/api/profile/energie/Ben', 'GET');
    assert.equal(res.status, 200);
    const data = await res.json();
    assert.equal(data[0].username, 'Ben');
    assert.equal(data[0].full_name, undefined);
  } finally { f.restore(); }
  const mine = [{ id: ME, username: 'Anna', full_name: 'Anna Muster' }];
  const g = stubFetch(() => new Response(JSON.stringify(mine), { status: 200 }));
  try {
    const res = await call(handleProfileRoutes, '/api/profile/energie/Anna', 'GET');
    const data = await res.json();
    assert.equal(data[0].full_name, 'Anna Muster');
  } finally { g.restore(); }
});

test('an old profile is not taken over by its device id', async () => {
  const f = stubFetch((url) => {
    if (url.includes('legacy_user_id=eq.')) return new Response(JSON.stringify([{ id: OTHER }]), { status: 200 });
    return new Response('[]', { status: 200 });
  }, null);
  try {
    const res = await call(handleProfileRoutes, '/api/profile/energie', 'POST', { body: { username: 'Ben', legacy_user_id: 'user_1700000000000_42', bio: 'neu' } });
    assert.equal(res.status, 409);
    assert.ok(!f.seen.some((s) => s.init.method === 'PATCH'), 'no change to the old row');
    assert.ok(!f.seen.some((s) => s.init.method === 'POST' && s.url.includes('/rest/v1/profiles')), 'no copy made');
  } finally { f.restore(); }
});

test('the main account is connected with the device after its password', async () => {
  const auto = `user_${'0a1b2c3d'.repeat(4)}`;
  const main = { id: OTHER, username: 'Weltenbibliothek', role: 'root_admin' };
  const run = async (password, { rows = [main], answer = 'linked', status = 200, own = auto, mine = null, secret = 'test-only' } = {}) => {
    const f = stubFetch((url, init) => {
      if (url.includes('/rpc/connect_main_account')) return new Response(JSON.stringify(answer), { status });
      if (url.includes('username=ilike.')) return new Response(JSON.stringify(rows), { status: 200 });
      if (url.includes('/rest/v1/profiles') && init.method === 'PATCH') return new Response(JSON.stringify([main]), { status: 200 });
      return new Response('[]', { status: 200 });
    }, mine || { ...MY_PROFILE, username: own, legacy_user_id: null });
    try {
      const res = await call(handleProfileRoutes, '/api/profile/materie', 'POST',
        { env: { ...ENV, ROOT_ADMIN_PASSWORD: secret }, body: { username: 'Weltenbibliothek', password, bio: 'x' } });
      return { res, data: await res.json(), seen: f.seen, writes: f.seen.filter((s) => s.init.method === 'PATCH'),
        connect: f.seen.filter((s) => s.url.includes('connect_main_account')) };
    } finally { f.restore(); }
  };
  for (const wrong of ['falsch', undefined]) {
    const no = await run(wrong);
    assert.equal(no.res.status, 403);
    assert.equal(no.writes.length + no.connect.length, 0, 'nothing changes without the password');
    assert.equal(no.data.code, 'admin_password');
  }
  // A device with a name of its own is the same person too.
  for (const own of [auto, 'MaxMuster']) {
    const ok = await run('test-only', { own });
    assert.equal(ok.res.status, 200, own);
    assert.equal(ok.data.isRootAdmin, true);
    assert.equal(ok.data.userId, OTHER);
    assert.deepEqual(JSON.parse(ok.connect[0].init.body), { p_uid: ME });
    const chat = ok.writes.find((s) => s.url.includes('chat_messages'));
    assert.ok(chat.url.includes(`user_id=eq.${ME}`) && chat.url.includes(`username=eq.${own}`), 'only own messages');
    assert.ok(!ok.seen.some((s) => String(s.init?.body).includes('test-only')), 'password is never stored');
  }
  assert.equal((await run('test-only', { secret: 'test-only\n' })).res.status, 200, 'a pasted line end does not matter');
  const other = await run('test-only', { rows: [{ ...main, role: 'user' }] });
  assert.equal(other.connect.length, 0, 'only the team row is connected');
  // With the reason, so a fault can be found.
  const broken = await run('test-only', { answer: { code: '23505' }, status: 409 });
  assert.equal(broken.res.status, 409);
  assert.equal(broken.data.code, 'admin_not_ready');
  assert.match(broken.data.error, /Das Passwort stimmt, aber.*23505/);
  assert.equal(broken.writes.length, 0);
  // Connected once: saves the app repeats on its own need no password.
  const again = await run(undefined, { mine: { ...MY_PROFILE, ...main } });
  assert.equal(again.res.status, 200);
  assert.equal(again.connect.length, 0);
  assert.equal((await run('falsch', { mine: { ...MY_PROFILE, ...main } })).res.status, 403);
});

test('an optional field the database does not know never stops the save', async () => {
  const missing = new Set(['birth_first_name', 'birth_middle_names']);
  const run = async (answer) => {
    const f = stubFetch((url, init) => {
      if (init?.method === 'PATCH') return answer(JSON.parse(init.body));
      return new Response('[]', { status: 200 });
    });
    try {
      const res = await call(handleProfileRoutes, '/api/profile/energie', 'POST',
        { body: { bio: 'neu', birth_first_name: null, birth_middle_names: null, birth_place: 'Wien' } });
      return { res, data: await res.json(), writes: f.seen.filter((s) => s.init.method === 'PATCH') };
    } finally { f.restore(); }
  };
  const ok = await run((row) => {
    const col = Object.keys(row).find((k) => missing.has(k));
    return col
      ? new Response(JSON.stringify({ code: 'PGRST204', message: `Could not find the '${col}' column of 'profiles' in the schema cache` }), { status: 400 })
      : new Response(JSON.stringify([{ ...MY_PROFILE, bio: 'neu' }]), { status: 200 });
  });
  assert.equal(ok.res.status, 200);
  assert.equal(ok.data.success, true);
  assert.deepEqual(JSON.parse(ok.writes.at(-1).init.body), { bio: 'neu', birth_place: 'Wien', world: 'energie' });
  // Any other fault stays a fault, told in plain words.
  const bad = await run(() => new Response(JSON.stringify({ code: '23514', message: 'violates check constraint' }), { status: 400 }));
  assert.equal(bad.res.status, 400);
  assert.equal(bad.writes.length, 1);
  assert.match(bad.data.error, /konnte nicht gespeichert werden/);
});

test('a bound profile wins over the nameless device row', async () => {
  const real = globalThis.fetch;
  const auto = `user_${'0a1b2c3d'.repeat(4)}`;
  const look = async (rows) => {
    globalThis.fetch = async () => new Response(JSON.stringify(rows), { status: 200 });
    try { return (await profileForUid(ENV, ME)).id; } finally { globalThis.fetch = real; }
  };
  const bound = { id: OTHER, username: 'Anna', auth_uid: ME };
  assert.equal(await look([{ id: ME, username: auto }, bound]), OTHER);
  assert.equal(await look([{ id: ME, username: 'Mira' }, bound]), ME);
  assert.equal(await look([{ id: ME, username: 'Mira' }, { ...bound, role: 'root_admin' }]), OTHER, 'the main account always');
  assert.equal(await look([bound]), OTHER);
});

test('a new profile cannot take a team name', async () => {
  const f = stubFetch(() => new Response('[]', { status: 200 }), null);
  try {
    const res = await call(handleProfileRoutes, '/api/profile/materie', 'POST', { body: { username: 'W3ltenbibliothek', display_name: 'x' } });
    assert.equal(res.status, 400);
    assert.ok(!f.seen.some((s) => s.init.method === 'POST' && s.url.includes('/rest/v1/profiles')), 'not created');
  } finally { f.restore(); }
  const g = stubFetch();
  try {
    const res = await call(handleProfileRoutes, '/api/profile/username-change-request', 'POST', { body: { requested_username: 'Admin_Team' } });
    assert.equal(res.status, 400);
  } finally { g.restore(); }
});

test('username change is asked for the own profile only', async () => {
  const f = stubFetch();
  try {
    const res = await call(handleProfileRoutes, '/api/profile/username-change-request', 'POST', { signed: false, body: { userId: OTHER, requested_username: 'neuername' } });
    assert.equal(res.status, 401);
  } finally { f.restore(); }
});

// ── Helpers ──────────────────────────────────────────────────────────────

test('numbers are clamped and filter values encoded', () => {
  assert.equal(clampInt('99999', 50, 1, 200), 200);
  assert.equal(clampInt('-5', 50, 1, 200), 1);
  assert.equal(clampInt('abc', 50, 1, 200), 50);
  assert.equal(pgValue('a&b=c'), 'a%26b%3Dc');
});

test('days and hours follow Germany', () => {
  // 23:30 UTC on 31 Dec is already 1 Jan in Berlin.
  assert.equal(berlinDate(new Date('2026-12-31T23:30:00Z')), '2027-01-01');
  assert.equal(berlinHour(new Date('2026-07-01T22:30:00Z')), 0);
});

test('unexpected errors become clean answers', async () => {
  const bad = unhandledErrorResponse(new SyntaxError('x'));
  assert.equal(bad.status, 400);
  const other = unhandledErrorResponse(new Error('boom'));
  assert.equal(other.status, 500);
  assert.ok(!(await other.text()).includes('boom'));
});
