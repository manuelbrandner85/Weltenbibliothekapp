// Run: node --test workers/friends.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { NO_MATCH } from './src/lib/dispatch.js';
import {
  cleanDmText, cleanEmoji, friendPage, gifUrl, handleFriendRoutes, mediaKey, previewOf, tidyDirectChats,
} from './src/routes/friends.js';

const ME = '11111111-2222-4333-8444-555555555555';
const PROFILE = '66666666-2222-4333-8444-555555555555';
const BEN = '77777777-2222-4333-8444-555555555555';
const CHAT = '33333333-3333-4333-8333-333333333333';
const MSG = '44444444-3333-4333-8333-333333333333';
const ORIGIN = 'https://weltenbibliothek-api.brandy13062.workers.dev';
const VOICE = `${ORIGIN}/api/media/file/voice/${ME}/0f8fad5b-d9cb-469f-a165-70867728950e.m4a`;

const b64 = (s) => Buffer.from(s).toString('base64url');
async function token(sub) {
  const head = `${b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }))}.${b64(JSON.stringify({ sub, role: 'authenticated', exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode('jwt-secret'), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}

// The sign-in ME belongs to the profile PROFILE. [answers]: rpc name -> answer.
async function ask(path, body, answers = {}, { env = {}, profile = true } = {}) {
  const url = new URL(`${ORIGIN}${path}`);
  const seen = {};
  const waits = [];
  const real = globalThis.fetch;
  globalThis.fetch = async (u, init) => {
    const rpcName = /\/rpc\/(\w+)/.exec(String(u))?.[1];
    if (rpcName) {
      seen[rpcName] = JSON.parse(init.body);
      const a = answers[rpcName];
      if (a === undefined) return new Response('{}', { status: 404 });
      return new Response(JSON.stringify(typeof a === 'function' ? a(seen[rpcName]) : a), { status: 200 });
    }
    if (String(u).includes('/profiles?')) {
      return new Response(JSON.stringify(profile ? [{ id: PROFILE, username: 'anna', auth_uid: ME }] : []), { status: 200 });
    }
    return new Response('[]', { status: 200 });
  };
  try {
    const req = new Request(url, {
      method: body ? 'POST' : 'GET',
      headers: { 'X-Supabase-Token': await token(ME), 'Content-Type': 'application/json' },
      ...(body ? { body: JSON.stringify(body) } : {}),
    });
    const r = await handleFriendRoutes(req,
      { SUPABASE_SERVICE_ROLE_KEY: 'service-key', SUPABASE_JWT_SECRET: 'jwt-secret', ...env },
      { waitUntil: (p) => waits.push(p) }, url, url.pathname, req.method);
    await Promise.all(waits);
    return { status: r.status, json: await r.json(), seen };
  } finally {
    globalThis.fetch = real;
  }
}

test('small helpers', () => {
  assert.equal(cleanDmText('Hallo\nWelt\u0007 '), 'Hallo\nWelt');
  assert.equal(gifUrl('https://static.klipy.com/a/b.gif'), 'https://static.klipy.com/a/b.gif');
  assert.equal(gifUrl('https://klipy.com.evil.example/a.gif'), null);
  assert.equal(gifUrl('http://static.klipy.com/a.gif'), null);
  for (const ok of ['❤️', '👍🏽', '😂', '👨‍👩‍👧', '🇩🇪']) assert.equal(cleanEmoji(ok), ok);
  for (const bad of ['a', '<b>', '', 'ja👍', '👍 👍']) assert.equal(cleanEmoji(bad), null);
  assert.equal(previewOf({ message_type: 'voice', seconds: 7 }), 'Sprachnachricht (7 Sekunden)');
  assert.equal(previewOf({ message_type: 'text', message: 'x'.repeat(300) }).length, 160);
  assert.equal(mediaKey(VOICE, ORIGIN), `voice/${ME}/0f8fad5b-d9cb-469f-a165-70867728950e.m4a`);
  assert.equal(mediaKey(`${ORIGIN}/api/media/file/podcast-covers/x.png`, ORIGIN), null);
  assert.equal(mediaKey('https://static.klipy.com/a.gif', ORIGIN), null);
});

test('the page of the QR code opens the app at the person', async () => {
  assert.match(friendPage(BEN), new RegExp(`weltenbibliothek://live\\?freund=${BEN}`));
  const get = (path) => handleFriendRoutes(new Request(ORIGIN + path), {}, null, new URL(ORIGIN + path), path, 'GET');
  assert.equal((await get(`/freund/${BEN}`)).status, 200);
  assert.equal(await get('/freund/x'), NO_MATCH);
  assert.equal(await get('/api/x'), NO_MATCH);
});

test('signed in with a profile only', async () => {
  const url = new URL(`${ORIGIN}/api/friends`);
  const r = await handleFriendRoutes(new Request(url), { SUPABASE_SERVICE_ROLE_KEY: 'k' }, null, url, '/api/friends', 'GET');
  assert.equal(r.status, 401);
  assert.equal((await ask('/api/friends', null, {}, { profile: false })).status, 401);
});

test('the list is asked for the profile behind the sign-in', async () => {
  const r = await ask('/api/friends', null, { friend_list: { friends: [], incoming: [], outgoing: [] } });
  assert.equal(r.status, 200);
  assert.equal(r.json.me, PROFILE);
  assert.equal(r.seen.friend_list.p_me, PROFILE);
});

test('a message goes to the chat and to the phones, a held one to no phone', async () => {
  const message = { id: MSG, username: 'anna', message: 'Hallo', message_type: 'text' };
  let r = await ask('/api/dm/send', { chat: CHAT, text: ' Hallo ' }, {
    dm_send: { message, group: null, push: [BEN] }, push_choice: { disabled_types: ['dm_message'] },
  });
  assert.equal(r.status, 200);
  assert.equal(r.seen.dm_send.p_content, 'Hallo');
  assert.equal(r.seen.push_choice.p_person, BEN);
  r = await ask('/api/dm/send', { chat: CHAT, text: 'Hallo' }, { dm_send: { message, push: [] } });
  assert.equal(r.seen.push_choice, undefined);
});

test('only own files and GIFs of the search may be sent', async () => {
  const answers = { dm_send: { message: { id: MSG, message_type: 'voice' }, push: [] } };
  const ok = await ask('/api/dm/send', { chat: CHAT, type: 'voice', media_url: VOICE, seconds: 9, wave: '0af' }, answers);
  assert.equal(ok.seen.dm_send.p_media, VOICE);
  assert.equal(ok.seen.dm_send.p_wave, '0af');
  for (const b of [{ type: 'voice', media_url: VOICE.replace(ME, BEN) }, { type: 'gif', media_url: VOICE },
    { type: 'image', media_url: 'https://evil.example/x.jpg' }, { text: '  ' }]) {
    assert.equal((await ask('/api/dm/send', { chat: CHAT, ...b }, answers)).status, 400);
  }
});

test('refusals of the database reach the app', async () => {
  const r = await ask('/api/dm/open', { id: BEN }, { dm_open: { error: 'Diese Person nimmt gerade keine Direktnachrichten an.' } });
  assert.equal(r.status, 409);
  assert.match(JSON.stringify(r.json), /keine Direktnachrichten/);
});

test('deleting removes the file, but only one of this storage', async () => {
  const gone = [];
  const env = { R2_BUCKET: { delete: async (k) => gone.push(...k) } };
  await ask('/api/dm/delete', { id: MSG }, { dm_delete: { ok: true, file: VOICE } }, { env });
  await ask('/api/dm/delete', { id: MSG }, { dm_delete: { ok: true, file: 'https://static.klipy.com/a.gif' } }, { env });
  assert.deepEqual(gone, [mediaKey(VOICE, ORIGIN)]);
});

test('vanished messages take their files along', async () => {
  const gone = [];
  const real = globalThis.fetch;
  globalThis.fetch = async () => new Response(JSON.stringify([VOICE, 'https://static.klipy.com/a.gif']), { status: 200 });
  try {
    await tidyDirectChats({ SUPABASE_SERVICE_ROLE_KEY: 'k', R2_BUCKET: { delete: async (k) => gone.push(...k) } });
  } finally {
    globalThis.fetch = real;
  }
  assert.deepEqual(gone, [mediaKey(VOICE, ORIGIN)]);
});

test('voice to text: kept text costs nothing, a fault gives the use back', async () => {
  const file = { size: 3, arrayBuffer: async () => new Uint8Array([1, 2, 3]).buffer };
  const env = { R2_BUCKET: { get: async () => file }, AI: { run: async (_, i) => ({ text: ` ${i.audio} ` }) } };
  let r = await ask('/api/dm/transcribe', { id: MSG }, { dm_transcript_take: { transcript: 'fertig' } });
  assert.equal(r.json.text, 'fertig');
  r = await ask('/api/dm/transcribe', { id: MSG }, { dm_transcript_take: { url: VOICE }, dm_transcript_save: {} }, { env });
  assert.equal(r.json.text, 'AQID');
  assert.equal(r.seen.dm_transcript_save.p_text, 'AQID');
  r = await ask('/api/dm/transcribe', { id: MSG }, { dm_transcript_take: { url: VOICE }, dm_transcript_save: {} },
    { env: { ...env, AI: { run: async () => { throw new Error('quota'); } } } });
  assert.equal(r.status, 503);
  assert.equal(r.seen.dm_transcript_save.p_text, null);
  // silence costs a use and is remembered
  r = await ask('/api/dm/transcribe', { id: MSG }, { dm_transcript_take: { url: VOICE }, dm_transcript_save: {} },
    { env: { ...env, AI: { run: async () => ({ text: '  ' }) } } });
  assert.equal(r.status, 422);
  assert.equal(r.seen.dm_transcript_save.p_text, '');
  r = await ask('/api/dm/transcribe', { id: MSG }, { dm_transcript_take: { transcript: '' } }, { env });
  assert.equal(r.status, 422);
});

test('a request tells the other person', async () => {
  const r = await ask('/api/friends/ask', { id: BEN }, {
    friend_ask: { person: { id: BEN, state: 'asked' }, tell: 'friend_ask', to: BEN },
    not_blocked_by: [], friend_person: { name: 'anna' },
  });
  assert.equal(r.json.person.state, 'asked');
  assert.deepEqual(r.seen.not_blocked_by.p_targets, [BEN]);
  assert.equal(r.seen.push_choice, undefined, 'blocked: no notice');
});
