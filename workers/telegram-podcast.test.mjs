import test, { afterEach } from 'node:test';
import assert from 'node:assert/strict';

import { pruefeFolge, zeile } from './src/routes/telegram_podcast.js';
import { handleTelegramRoutes } from './src/routes/telegram.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });
const GUT = { telegram_id: 45, world: 'vorhang', topic: 'Wach auf, aber lach dabei', episode_no: 1,
  title: 'Nikola Teslas geheime Energiepläne', summary: '', audio_pfad: 'telegram/45.mp3',
  cover_pfad: 'telegram/cover_43.jpg', duration_sec: 135, size_bytes: 1600000 };
const ENV = { TG_INDEX_SECRET: 'geheim', SUPABASE_SERVICE_ROLE_KEY: 'svc' };

test('accepts a well-formed episode and builds a released row', () => {
  assert.equal(pruefeFolge(GUT), null);
  const z = zeile(GUT);
  assert.equal(z.status, 'freigegeben');
  assert.equal(z.minutes, 3);
  assert.match(z.audio_url, /\/storage\/v1\/object\/public\/podcast\/telegram\/45\.mp3$/);
  assert.match(z.cover_url, /cover_43\.jpg$/);
});

test('rejects unknown worlds, path tricks and missing fields', () => {
  assert.match(pruefeFolge({ ...GUT, world: 'mond' }), /Welt/);
  assert.match(pruefeFolge({ ...GUT, audio_pfad: '../stimmen/x.mp3' }), /Audio/);
  assert.match(pruefeFolge({ ...GUT, audio_pfad: 'telegram/45.jpg' }), /Audio/);
  assert.match(pruefeFolge({ ...GUT, cover_pfad: 'telegram/a.mp3' }), /Bild/);
  assert.match(pruefeFolge({ ...GUT, episode_no: 0 }), /Folgennummer/);
});

test('both routes refuse callers without the owner secret', async () => {
  for (const [p, m] of [['/api/telegram/podcast-folge', 'POST'], ['/api/telegram/podcast-datei', 'PUT']]) {
    const req = new Request(`https://x${p}?pfad=telegram/1.mp3`, { method: m, body: '{}', headers: { Authorization: 'Bearer falsch' } });
    const res = await handleTelegramRoutes(req, ENV, {}, new URL(req.url), p, m);
    assert.equal(res.status, 403);
  }
});

test('upserts the episode on telegram_id and world', async () => {
  const calls = [];
  globalThis.fetch = async (u, init) => { calls.push({ u: String(u), init }); return new Response(null, { status: 201 }); };
  const req = new Request('https://x/api/telegram/podcast-folge', { method: 'POST', body: JSON.stringify(GUT),
    headers: { Authorization: 'Bearer geheim' } });
  const res = await handleTelegramRoutes(req, ENV, {}, new URL(req.url), '/api/telegram/podcast-folge', 'POST');
  assert.equal(res.status, 200);
  assert.match(calls[0].u, /podcast_episodes\?on_conflict=telegram_id,world$/);
  assert.equal(JSON.parse(calls[0].init.body).telegram_id, 45);
});
