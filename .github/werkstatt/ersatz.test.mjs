import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { alsStrom, anAnthropic, anOpenAi, bauModelle, name, starteErsatz } from './ersatz.mjs';

const TOOLS = [{ name: 'Read', description: 'liest', input_schema: { type: 'object' } }, { type: 'web_search_x', name: 'web' }];
const BILD = { type: 'image', source: { type: 'base64', media_type: 'image/png', data: 'QUJD' } };
const FRAGE = {
  model: 'claude-opus-5-5', max_tokens: 64_000, tools: TOOLS, system: [{ type: 'text', text: 'Regeln', cache_control: {} }],
  messages: [
    { role: 'user', content: 'Los' },
    { role: 'assistant', content: [{ type: 'thinking', thinking: 'hm' }, { type: 'text', text: 'Ich lese.' }, { type: 'tool_use', id: 'toolu_1', name: 'Read', input: { f: 1 } }] },
    { role: 'user', content: [{ type: 'tool_result', tool_use_id: 'toolu_1', is_error: true, content: [{ type: 'text', text: 'weg' }, BILD] }, { type: 'text', text: 'weiter' }] },
  ],
};

test('request: tools, errors and pictures arrive in the other language', () => {
  const q = anOpenAi(FRAGE, 'm', true, new Map([['toolu_1', { extra_content: { google: { thought_signature: 's' } } }]]));
  assert.deepEqual(q.messages.map((m) => m.role), ['system', 'user', 'assistant', 'tool', 'user']);
  assert.equal(q.messages[2].tool_calls[0].function.arguments, '{"f":1}');
  assert.equal(q.messages[2].tool_calls[0].extra_content.google.thought_signature, 's');
  assert.ok(!JSON.stringify(q).includes('hm'));
  assert.equal(q.messages[3].content, 'FEHLER: weg');
  assert.equal(q.messages[4].content[0].image_url.url, 'data:image/png;base64,QUJD');
  assert.equal(q.tools.length, 1);
  assert.equal(q.max_tokens, 16_000);
  const blind = anOpenAi(FRAGE, 'm', false);
  assert.match(blind.messages[4].content, /nicht ansehen/);
});

test('answer: tool calls back, nonsense is refused', () => {
  const merk = new Map();
  const ruf = (f, rest = {}) => ({ choices: [{ message: { content: '<think>x</think>Gut.', tool_calls: [{ id: 'call_123456', type: 'function', function: f, ...rest }] } }] });
  const m = anAnthropic(ruf({ name: 'Read', arguments: '{"f":2}' }, { extra_content: 'e' }), FRAGE, merk);
  assert.deepEqual(m.content, [{ type: 'text', text: 'Gut.' }, { type: 'tool_use', id: 'call_123456', name: 'Read', input: { f: 2 } }]);
  assert.equal(m.stop_reason, 'tool_use');
  assert.deepEqual(merk.get('call_123456'), { extra_content: 'e' });
  assert.throws(() => anAnthropic(ruf({ name: 'Gibtsnicht', arguments: '{}' }), FRAGE));
  assert.throws(() => anAnthropic(ruf({ name: 'Read', arguments: '{"f":' }), FRAGE));
  assert.throws(() => anAnthropic({ choices: [{ message: { content: '' } }] }, FRAGE));
  const s = alsStrom(m);
  assert.equal((s.match(/event: content_block_start/g) || []).length, 2);
  assert.ok(s.indexOf('message_start') < s.indexOf('content_block_start') && s.trimEnd().endsWith('{"type":"message_stop"}'));
});

test('server: skips a model that fails, stays with the working one, gives up in time', async () => {
  const gefragt = [];
  let kaputt = false;
  const oben = http.createServer((q, a) => {
    let d = ''; q.on('data', (c) => { d += c; }).on('end', () => {
      const m = JSON.parse(d).model; gefragt.push(m);
      if (m === 'voll' || kaputt) { a.writeHead(429, { 'retry-after': '600' }); return a.end(); }
      a.end(JSON.stringify({ choices: [{ message: { content: 'Hallo' }, finish_reason: 'stop' }] }));
    });
  });
  await new Promise((ok) => oben.listen(0, '127.0.0.1', ok));
  const url = `http://127.0.0.1:${oben.address().port}`;
  const wer = [];
  const e = await starteErsatz({ geduld: 200, beiWechsel: (n) => wer.push(n), modelle: [{ name: 'a', url, modell: 'klein', kontext: 5 }, { name: 'a', url, modell: 'voll', kontext: 1e6 }, { name: 'b', url, modell: 'nvidia/gut-7b:free', kontext: 1e6 }] });
  const ruf = (p, o = {}) => fetch(e.env.ANTHROPIC_BASE_URL + p, { method: 'POST', body: JSON.stringify({ ...FRAGE, ...o }) });
  assert.equal((await (await ruf('/v1/messages?beta=true')).json()).content[0].text, 'Hallo');
  assert.match(await (await ruf('/v1/messages', { stream: true })).text(), /"text":"Hallo"/);
  assert.deepEqual(gefragt, ['voll', 'nvidia/gut-7b:free', 'nvidia/gut-7b:free']);
  assert.deepEqual(wer, ['Gut']);
  assert.ok((await (await ruf('/v1/messages/count_tokens')).json()).input_tokens > 10);
  kaputt = true;
  assert.equal((await ruf('/v1/messages')).status, 400);
  e.schliessen(); oben.close(); oben.closeAllConnections();
  assert.equal(await starteErsatz({ modelle: [] }), null);
});

test('only strong models build, the best of every provider first', async () => {
  const alt = globalThis.fetch;
  globalThis.fetch = async () => new Response('', { status: 500 });
  try {
    const l = await bauModelle({ GEMINI_API_KEY: 'a', GROQ_API_KEY: 'b' });
    assert.equal(l[0].name, 'gemini');
    assert.equal(l[1].name, 'kilo');
    assert.ok(!l.some((k) => k.name === 'groq' || /lite|lightning/.test(k.modell)));
  } finally { globalThis.fetch = alt; }
  assert.equal(name({ modell: 'nvidia/nemotron-3-ultra-550b-a55b:free' }), 'Nemotron 3 Ultra');
});
