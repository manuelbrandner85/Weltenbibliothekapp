// Run: node --test workers/private-rooms.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  cleanMessageText,
  cleanRoomName,
  handlePrivateRoomRoutes,
  ownMediaUrl,
} from './src/routes/private_rooms.js';
import { NO_MATCH } from './src/lib/dispatch.js';

const ME = '11111111-2222-3333-4444-555555555555';
const ORIGIN = 'https://weltenbibliothek-api.brandy13062.workers.dev';

test('room names are trimmed and limited', () => {
  assert.equal(cleanRoomName('  Lesekreis   Montag '), 'Lesekreis Montag');
  assert.equal(cleanRoomName('a\u0000b'), 'a b');
  assert.equal(cleanRoomName('   '), null);
  assert.equal(cleanRoomName('x'.repeat(80)).length, 60);
});

test('message text keeps new lines and drops control characters', () => {
  assert.equal(cleanMessageText('Hallo\nWelt\u0007'), 'Hallo\nWelt');
  assert.equal(cleanMessageText('y'.repeat(2500)).length, 2000);
});

test('only own files from the upload route may be sent', () => {
  const pic = `${ORIGIN}/api/media/file/media/${ME}/0f8fad5b-d9cb-469f-a165-70867728950e.jpg`;
  assert.equal(ownMediaUrl(pic, ORIGIN, ME, 'image'), pic);
  // someone else's folder
  assert.equal(ownMediaUrl(pic.replace(ME, '99999999-2222-3333-4444-555555555555'), ORIGIN, ME, 'image'), null);
  // other host
  assert.equal(ownMediaUrl(pic.replace(ORIGIN, 'https://evil.example'), ORIGIN, ME, 'image'), null);
  // voice must be in the voice folder
  assert.equal(ownMediaUrl(pic, ORIGIN, ME, 'voice'), null);
  const voice = `${ORIGIN}/api/media/file/voice/${ME}/0f8fad5b-d9cb-469f-a165-70867728950e.m4a`;
  assert.equal(ownMediaUrl(voice, ORIGIN, ME, 'voice'), voice);
  assert.equal(ownMediaUrl(`${pic}?x=1`, ORIGIN, ME, 'image'), null);
  assert.equal(ownMediaUrl(`${ORIGIN}/api/media/file/media/${ME}/../x.jpg`, ORIGIN, ME, 'image'), null);
  assert.equal(ownMediaUrl('javascript:1', ORIGIN, ME, 'image'), null);
  // videos are not pictures
  assert.equal(ownMediaUrl(pic.replace('.jpg', '.mp4'), ORIGIN, ME, 'image'), null);
  assert.equal(ownMediaUrl(voice.replace('.m4a', '.mp4'), ORIGIN, ME, 'voice'), null);
});

test('other paths are not handled', async () => {
  const r = await handlePrivateRoomRoutes(new Request(`${ORIGIN}/api/x`), {}, null,
    new URL(`${ORIGIN}/api/x`), '/api/x', 'GET');
  assert.equal(r, NO_MATCH);
});

test('without a valid token nothing is read', async () => {
  const url = new URL(`${ORIGIN}/api/private/rooms`);
  const r = await handlePrivateRoomRoutes(new Request(url), { SUPABASE_SERVICE_ROLE_KEY: 'k' }, null,
    url, '/api/private/rooms', 'GET');
  assert.equal(r.status, 401);
});

test('wrong method is refused', async () => {
  const url = new URL(`${ORIGIN}/api/private/send`);
  const r = await handlePrivateRoomRoutes(new Request(url), { SUPABASE_SERVICE_ROLE_KEY: 'k' }, null,
    url, '/api/private/send', 'GET');
  assert.equal(r.status, 405);
});

const ROOM = '33333333-3333-4333-8333-333333333333';
const b64 = (s) => Buffer.from(s).toString('base64url');
async function token(sub) {
  const head = `${b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }))}.${b64(JSON.stringify({ sub, role: 'authenticated', exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode('jwt-secret'), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}
const ENV = { SUPABASE_SERVICE_ROLE_KEY: 'service-key', SUPABASE_JWT_SECRET: 'jwt-secret' };

async function call(path, method, body) {
  const url = new URL(`${ORIGIN}${path}`);
  const req = new Request(url, {
    method,
    headers: { 'X-Supabase-Token': await token(ME), 'Content-Type': 'application/json' },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  return handlePrivateRoomRoutes(req, ENV, null, url, url.pathname, method);
}

test('an invitation is only accepted with an explicit yes', async () => {
  const realFetch = globalThis.fetch;
  const seen = [];
  globalThis.fetch = async (u, init) => {
    seen.push({ u: String(u), body: JSON.parse(init.body) });
    return new Response(JSON.stringify({ ok: true }), { status: 200 });
  };
  try {
    await call('/api/private/respond', 'POST', { room_id: ROOM, accept: 'yes' });
    await call('/api/private/respond', 'POST', { room_id: ROOM, accept: true });
  } finally {
    globalThis.fetch = realFetch;
  }
  assert.match(seen[0].u, /rpc\/private_room_respond$/);
  assert.deepEqual(seen[0].body, { p_me: ME, p_room: ROOM, p_accept: false });
  assert.equal(seen[1].body.p_accept, true);
});

test('the database answer for a refused invite becomes an error', async () => {
  const realFetch = globalThis.fetch;
  globalThis.fetch = async () => new Response(JSON.stringify({ error: 'Nur wer den Raum angelegt hat, kann einladen.' }));
  try {
    const r = await call('/api/private/invite', 'POST', { room_id: ROOM, members: ['22222222-2222-4222-8222-222222222222'] });
    assert.equal(r.status, 409);
    assert.match((await r.json()).error, /angelegt/);
  } finally {
    globalThis.fetch = realFetch;
  }
});

test('the identity always comes from the token, never from the body', async () => {
  const realFetch = globalThis.fetch;
  let args;
  globalThis.fetch = async (u, init) => {
    args = JSON.parse(init.body);
    return new Response('[]', { status: 200 });
  };
  try {
    const url = new URL(`${ORIGIN}/api/private/invitations?p_me=x`);
    const req = new Request(url, { headers: { 'X-Supabase-Token': await token(ME) } });
    const r = await handlePrivateRoomRoutes(req, ENV, null, url, url.pathname, 'GET');
    assert.equal(r.status, 200);
    assert.deepEqual(args, { p_me: ME });
  } finally {
    globalThis.fetch = realFetch;
  }
});
