// Run: node --test workers/reparatur.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';

import { NO_MATCH } from './src/lib/dispatch.js';
import { readImageMeta } from './src/lib/image-meta.js';
import { loadBtc, loadEth, parseEsplora } from './src/lib/wallets.js';
import { DEVICES_PATH, handleDeviceRoutes } from './src/routes/devices.js';

const ME = '11111111-1111-4111-8111-111111111111';
const env = { SUPABASE_SERVICE_ROLE_KEY: 'test' };
const json = (v, status = 200) => new Response(JSON.stringify(v), { status });

async function withFetch(answer, run) {
  const real = globalThis.fetch;
  const calls = [];
  globalThis.fetch = async (url, init = {}) => {
    calls.push({ url: String(url), init });
    return answer(String(url), init);
  };
  try {
    return { out: await run(), calls };
  } finally {
    globalThis.fetch = real;
  }
}

const register = (body, actor, answer = () => new Response(null, { status: 201 })) => withFetch(answer, () => {
  const url = new URL(`https://w.example${DEVICES_PATH}`);
  return handleDeviceRoutes(new Request(url, { method: 'POST', body: JSON.stringify(body) }), env, {}, url, DEVICES_PATH, 'POST', { whoIs: async () => actor });
});

test('a phone is registered for the signed-in person only', async () => {
  const body = { fcm_token: 't', platform: 'android', profile_id: 'someone', legacy_user_id: 'user_x' };
  const { out, calls } = await register(body, { profileId: ME, profile: {} });
  assert.equal(out.status, 200);
  const sent = JSON.parse(calls[0].init.body);
  assert.equal(sent.profile_id, ME);
  assert.equal(sent.legacy_user_id, null);
  assert.equal((await register(body, null)).out.status, 401);
});

test('device registration: missing data, no profile, database error', async () => {
  const me = { profileId: ME, profile: { legacy_user_id: 'user_1' } };
  assert.equal((await register({ platform: 'android' }, me)).out.status, 400);
  assert.equal((await register({ fcm_token: 't', platform: 'tv' }, me)).out.status, 400);
  const none = await register({ fcm_token: 't', platform: 'web' }, { profileId: null });
  assert.equal((await none.out.json()).success, false);
  assert.equal(none.calls.length, 0);
  assert.equal((await register({ fcm_token: 't', platform: 'web' }, me, () => json({}, 500))).out.status, 502);
  assert.equal(await handleDeviceRoutes(null, env, {}, null, '/x', 'POST'), NO_MATCH);
});

test('the real worker reaches the device route', async () => {
  const worker = (await import('./api-worker.js')).default;
  const { out } = await withFetch(() => json([]), () => worker.fetch(
    new Request(`https://w.example${DEVICES_PATH}`, { method: 'POST', body: '{}' }), env, { waitUntil() {} }));
  assert.equal(out.status, 401);
});

test('bitcoin: balance and signs, second source when the first refuses', async () => {
  const info = { chain_stats: { funded_txo_sum: 300000000, spent_txo_sum: 100000000, tx_count: 2 }, mempool_stats: {} };
  const list = [{ txid: 'abc', vin: [{ prevout: { scriptpubkey_address: 'A', value: 100000000 } }], vout: [], status: { block_time: 1700000000 } }];
  const r = parseEsplora('A', info, list);
  assert.equal(r.balance, '2.00000000 BTC');
  assert.equal(r.transactions[0].amount, '-1.00000000 BTC');
  const { out } = await withFetch(
    (u) => (u.includes('mempool.space') ? json({}, 403) : json(u.endsWith('/txs') ? list : info)), () => loadBtc('A'));
  assert.equal(out.txCount, 2);
});

test('ethereum: the node answers when Ethplorer refuses, otherwise an error', async () => {
  const node = [{ id: 0, result: '0xde0b6b3a7640000' }, { id: 1, result: '0x5' }];
  const { out } = await withFetch((u) => (u.includes('ethplorer') ? json({}, 429) : json(node)), () => loadEth('0x1'));
  assert.equal(out.balance, '1.000000 ETH');
  assert.equal(out.txCount, 5);
  await assert.rejects(withFetch(() => json({}, 500), () => loadEth('0x1')), /ETH-API/);
});

test('image: size and place of a photo from its first bytes', () => {
  // TIFF block: IFD0 with make and GPS pointer, GPS with 48 30 0 N, 11 0 0 W.
  const t = new DataView(new ArrayBuffer(160));
  const put = (at, s) => [...s].forEach((c, i) => t.setUint8(at + i, c.charCodeAt(0)));
  const entry = (at, tag, type, n, v) => { t.setUint16(at, tag, true); t.setUint16(at + 2, type, true); t.setUint32(at + 4, n, true); t.setUint32(at + 8, v, true); };
  put(0, 'II'); t.setUint16(2, 42, true); t.setUint32(4, 8, true);
  t.setUint16(8, 2, true); entry(10, 0x010f, 2, 4, 0); put(18, 'Abc'); entry(22, 0x8825, 4, 1, 40);
  t.setUint16(40, 4, true);
  entry(42, 1, 2, 2, 0x4e); entry(54, 2, 5, 3, 100); entry(66, 3, 2, 2, 0x57); entry(78, 4, 5, 3, 124);
  [48, 30, 0, 11, 0, 0].forEach((v, i) => { t.setUint32(100 + i * 8, v, true); t.setUint32(104 + i * 8, 1, true); });
  const tiff = new Uint8Array(t.buffer);
  const size = 2 + 6 + tiff.length;
  const file = new Uint8Array([0xff, 0xd8, 0xff, 0xe1, size >> 8, size & 255, 0x45, 0x78, 0x69, 0x66, 0, 0, ...tiff,
    0xff, 0xc0, 0, 11, 8, 0, 20, 0, 30, 1, 0, 0, 0]);
  const m = readImageMeta(file);
  assert.deepEqual([m.width, m.height], [30, 20]);
  assert.deepEqual(m.exif, { Make: 'Abc', GPSLatitude: 48.5, GPSLongitude: -11 });
  for (let n = 0; n < file.length; n++) readImageMeta(file.subarray(0, n)); // cut files never throw
  assert.equal(readImageMeta(new Uint8Array(64)).width, null);
});
