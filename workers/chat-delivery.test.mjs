// What other phones need from the chat route, and sending an answer to a
// message that no longer exists.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { handleChatRoutes } from './src/routes/chat.js';

const ENV = { SUPABASE_SERVICE_ROLE_KEY: 'k', SUPABASE_JWT_SECRET: 's' };
const ME = '11111111-1111-4111-8111-111111111111';
const b64 = (s) => Buffer.from(s).toString('base64url');
async function token() {
  const head = `${b64('{"alg":"HS256"}')}.${b64(JSON.stringify({ sub: ME, role: 'authenticated', exp: Date.now() / 1000 + 600 }))}`;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode('s'), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return `${head}.${Buffer.from(await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(head))).toString('base64url')}`;
}
async function run(path, init, answer) {
  const real = globalThis.fetch;
  globalThis.fetch = async (u, i = {}) => answer(String(u), i);
  try {
    const url = new URL(`https://x${path}`);
    return await handleChatRoutes(new Request(url, init), ENV, null, url, url.pathname, init.method || 'GET');
  } finally { globalThis.fetch = real; }
}
const json = (v, status = 200) => new Response(JSON.stringify(v), { status });

test('the message list carries voice messages, pictures and answers', async () => {
  let asked = '';
  const row = { id: 'm', room_id: 'r', username: 'Ben', message: 'x', message_type: 'voice', media_url: 'https://a/b.aac', reply_to_id: 'q', reply_to_content: 'c', reply_to_sender_name: 'Anna' };
  const res = await run('/api/chat/messages?room=r', {}, (u) => { asked = u; return json([row]); });
  const [m] = (await res.json()).messages;
  for (const k of ['media_url', 'reply_to_id', 'reply_to_content', 'reply_to_sender_name']) {
    assert.match(asked, new RegExp(k));
    assert.equal(m[k], row[k]);
  }
});

test('an answer to a removed message is still sent, with its quote', async () => {
  const rows = [];
  const body = JSON.stringify({ roomId: 'r', message: 'ja', replyToId: 'weg', replyToContent: 'Frage', replyToSenderName: 'Ben' });
  const res = await run('/api/chat/messages', { method: 'POST', body, headers: { 'X-Supabase-Token': await token() } }, (u, i) => {
    if (u.includes('/profiles?')) return json([{ id: ME, username: 'Anna', role: 'user' }]);
    if (!u.endsWith('/chat_messages')) return json([]);
    const row = JSON.parse(i.body);
    rows.push(row);
    return row.reply_to_id ? json({ code: '23503' }, 409) : json([{ id: 'n', ...row }], 201);
  });
  assert.equal(res.status, 200);
  assert.equal(rows.length, 2);
  assert.equal(rows[1].reply_to_id, undefined);
  assert.equal(rows[1].reply_to_content, 'Frage');
});
