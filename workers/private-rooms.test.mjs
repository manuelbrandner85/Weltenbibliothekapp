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
