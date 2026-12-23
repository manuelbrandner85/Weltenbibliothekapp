import test, { afterEach } from 'node:test';
import assert from 'node:assert/strict';

import { istFaellig, telegramChatMenue } from './src/cron/telegram-menue.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });
const AUTH = { apikey: 'svc', Authorization: 'Bearer svc' };
const ENV = { TELEGRAM_BOT_TOKEN: 'T' };
// 06:01 in Berlin (winter, UTC+1)
const ZWEI_UHR = Date.UTC(2026, 11, 24, 5, 1);
const VORLAGE = { chat: '@Weltenbibliothekchat', foto: 'FILEID', caption: 'Menü', entities: [],
  markup: { inline_keyboard: [[{ text: 'A', url: 'https://t.me/a' }]] }, angepinnt_id: 10 };

function fake(wert) {
  const calls = [];
  globalThis.fetch = async (url, init = {}) => {
    calls.push({ url: String(url), body: init.body ? JSON.parse(init.body) : null, method: init.method || 'GET' });
    if (String(url).includes('telegram_status') && (init.method || 'GET') === 'GET') return Response.json(wert ? [{ wert }] : []);
    if (String(url).includes('/sendPhoto')) return Response.json({ ok: true, result: { message_id: 77 } });
    return Response.json({ ok: true });
  };
  return calls;
}

test('due at 0, 6, 12 and 18 German time, also in summer', () => {
  assert.equal(istFaellig(ZWEI_UHR), true);
  assert.equal(istFaellig(Date.UTC(2026, 11, 24, 23, 2)), true); // 00:02 Berlin
  assert.equal(istFaellig(Date.UTC(2026, 11, 24, 6, 1)), false); // 07:01 Berlin
  assert.equal(istFaellig(Date.UTC(2026, 11, 24, 5, 6)), false);
  assert.equal(istFaellig(Date.UTC(2026, 6, 1, 10, 0)), true); // 12:00 summer time
});

test('posts the menu, removes only the previous copy, remembers the new one', async () => {
  const calls = fake({ ...VORLAGE, zuletzt_id: 55, zuletzt_zeit: ZWEI_UHR - 2 * 3600_000 });
  assert.equal(await telegramChatMenue(ENV, AUTH, ZWEI_UHR), 'gepostet 77');
  const send = calls.find((c) => c.url.endsWith('/sendPhoto'));
  assert.equal(send.body.chat_id, '@Weltenbibliothekchat');
  assert.equal(send.body.disable_notification, true);
  assert.deepEqual(calls.find((c) => c.url.endsWith('/deleteMessage')).body, { chat_id: '@Weltenbibliothekchat', message_id: 55 });
  const save = calls.find((c) => c.method === 'POST' && c.url.includes('telegram_status'));
  assert.equal(save.body.wert.zuletzt_id, 77);
});

test('never deletes the pinned original and never posts twice in a window', async () => {
  let calls = fake({ ...VORLAGE, zuletzt_id: 10, zuletzt_zeit: null });
  await telegramChatMenue(ENV, AUTH, ZWEI_UHR);
  assert.equal(calls.some((c) => c.url.endsWith('/deleteMessage')), false);
  calls = fake({ ...VORLAGE, zuletzt_id: 77, zuletzt_zeit: ZWEI_UHR - 60_000 });
  assert.equal(await telegramChatMenue(ENV, AUTH, ZWEI_UHR + 60_000), 'schon gepostet');
  assert.equal(calls.some((c) => c.url.endsWith('/sendPhoto')), false);
});

test('does nothing without a template or outside the time', async () => {
  fake(null);
  assert.equal(await telegramChatMenue(ENV, AUTH, ZWEI_UHR), 'keine Vorlage');
  assert.equal(await telegramChatMenue(ENV, AUTH, Date.UTC(2026, 11, 24, 7, 0)), 'nicht faellig');
});
