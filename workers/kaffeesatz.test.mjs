import assert from 'node:assert/strict';
import { test } from 'node:test';
import { handleAiRoutes, leseFormen } from './src/routes/ai.js';

const PFAD = '/api/crystal/identify';
const frage = (env, body) => {
  const url = new URL(`https://w.example${PFAD}`);
  const req = new Request(url, { method: 'POST', body: JSON.stringify(body) });
  return handleAiRoutes(req, env, {}, url, PFAD, 'POST');
};
const ki = (text, gefragt = []) => ({
  AI: { run: async (_m, o) => { gefragt.push(o.messages[0].content[0].text); return { response: text }; } },
});

test('coffee grounds answer with shapes and their place', async () => {
  const gefragt = [];
  const r = await frage(ki('Gern: {"formen":[{"name":" Vogel ","x":0.2,"y":0.7},{"name":"Herz","x":4,"y":0}]}', gefragt),
    { imageBase64: 'abc', art: 'kaffeesatz' });
  assert.equal(r.status, 200);
  assert.deepEqual((await r.json()).formen, [{ name: 'Vogel', x: 0.2, y: 0.7 }]);
  assert.match(gefragt[0], /coffee grounds/);
});

test('without art, or with an unknown one, it stays the stone recognition', async () => {
  for (const art of [undefined, 'toString', 'gesicht']) {
    const gefragt = [];
    const r = await frage(ki('{"name":"Amethyst","confidence":0.9,"properties":[]}', gefragt), { imageBase64: 'abc', art });
    assert.equal((await r.json()).name, 'Amethyst');
    assert.match(gefragt[0], /crystal/);
  }
});

test('too many pictures are told so, a missing picture too', async () => {
  const env = { ...ki('{}'), AI_ASK_LIMITER: { limit: async () => ({ success: false }) } };
  assert.equal((await frage(env, { imageBase64: 'abc', art: 'wachs' })).status, 429);
  assert.equal((await frage(ki('{}'), { art: 'wachs' })).status, 400);
});

test('a useless answer gives no shapes instead of an error', () => {
  for (const t of ['', 'keine Ahnung', '{"formen": "Vogel"}', '{kaputt}', '{"formen":[null,{"name":"","x":0,"y":0}]}']) {
    assert.deepEqual(leseFormen(t), []);
  }
  assert.equal(leseFormen(JSON.stringify({ formen: Array(9).fill({ name: 'Baum', x: 0, y: 1 }) })).length, 6);
});
