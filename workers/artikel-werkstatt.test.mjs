// Run: node --test workers/artikel-werkstatt.test.mjs
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import {
  MAX_THEMEN, WELT_THEMEN, gleichesThema, schlageThemenVor, themenAuftrag, titelListe, waehleThemen,
} from './src/lib/artikel-themen.js';
import { handleAdminContent } from './src/routes/admin/content.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

test('the same topic in other words is recognised', () => {
  assert.equal(gleichesThema('MK-Ultra: Geschichte, Methoden und Folgen', 'Die Methoden von MK-Ultra'), true);
  assert.equal(gleichesThema('Operation Paperclip', 'Operation Gladio'), false);
  assert.equal(gleichesThema('', 'Operation Gladio'), false);
});

test('only new topics, each one once, at most eight', () => {
  const t = waehleThemen({ themen: [
    { titel: '1. **Operation Gladio**', warum: 'Geheime Truppen.', gefragt: true },
    { titel: 'Gladio: die Operation' }, { titel: 'MK-Ultra' }, { titel: '' }, 7, 'Die Geschichte des Geldes',
  ] }, ['MK-Ultra: Geschichte und Folgen']);
  assert.deepEqual(t.map((x) => x.titel), ['Operation Gladio', 'Die Geschichte des Geldes']);
  assert.equal(t[0].gefragt, true);
  const viele = waehleThemen(Array.from({ length: 20 }, (_, i) => `Thema${i} Wort${i}`));
  assert.equal(viele.length, MAX_THEMEN);
  assert.deepEqual(waehleThemen(null), []);
});

test('the order names the world, what exists and what people asked', async () => {
  const a = themenAuftrag({ world: 'ursprung', vorhanden: ['Göbekli Tepe'], fragen: ['Wer baute Stonehenge?'] });
  assert.ok(a.system.includes(WELT_THEMEN.ursprung));
  assert.match(a.user, /Göbekli Tepe/);
  assert.match(a.user, /Stonehenge/);
  const t = await schlageThemenVor({}, { world: 'ursprung', vorhanden: [], fragen: [] },
    async () => ({ themen: [{ titel: 'Höhle von Lascaux' }, { titel: 'Stonehenge', gefragt: true }] }));
  assert.deepEqual(t.map((x) => x.titel), ['Stonehenge', 'Höhle von Lascaux']);
  assert.equal(titelListe([1, ' a ', '']).length, 1);
});

const ID = '00000000-0000-4000-8000-000000000001';
async function ruf(method, path, body, antwort, role = 'root_admin') {
  const calls = [];
  globalThis.fetch = async (url, init = {}) => {
    const call = { url: String(url), method: init.method || 'GET', body: init.body ? JSON.parse(init.body) : null };
    calls.push(call);
    return new Response(JSON.stringify(call.url.includes('/articles') ? antwort(call) : []), { status: 200 });
  };
  const url = new URL(`https://w.invalid${path}`);
  const req = new Request(url, { method, ...(body ? { body: JSON.stringify(body) } : {}) });
  const r = await handleAdminContent(req, {}, { waitUntil() {} }, url, url.pathname, method,
    { username: 'Root', role, isRootAdmin: role === 'root_admin' }, 'k', {}, async () => {});
  return { status: r.status, data: await r.json(), calls: calls.filter((c) => c.url.includes('/articles')) };
}

test('a new article is published at once, with short text', async () => {
  const r = await ruf('POST', '/api/admin/article-workshop/save',
    { title: 'Göbekli Tepe', content: 'Text', excerpt: 'Kurz', world: 'ursprung' },
    (c) => [{ id: ID, is_published: c.body.is_published }]);
  assert.equal(r.data.is_published, true);
  assert.equal(r.data.world, 'ursprung');
  const row = r.calls[0].body;
  assert.equal(row.world, 'ursprung');
  assert.equal(row.excerpt, 'Kurz');
  assert.ok(row.published_at);
  assert.equal(row.category, 'Wissen');
  assert.match(row.slug, /^goebekli-tepe-/);
});

test('a draft becomes public when it is saved with publish', async () => {
  const r = await ruf('POST', '/api/admin/article-workshop/save',
    { title: 'T', content: 'Text', world: 'materie', edit_id: ID, is_published: true },
    (c) => [{ id: ID, is_published: c.body.is_published }]);
  assert.equal(r.data.is_published, true);
  assert.equal(r.calls[0].body.is_published, true);
  assert.ok(r.calls[0].body.published_at);
  // Corrections of a public article keep its date.
  const k = await ruf('POST', '/api/admin/article-workshop/save',
    { title: 'T', content: 'Text', world: 'materie', edit_id: ID, is_published: true, was_published: true },
    () => [{ id: ID, is_published: true }]);
  assert.equal('published_at' in k.calls[0].body, false);
});

test('an article that is gone is not reported as saved', async () => {
  const r = await ruf('POST', '/api/admin/article-workshop/save',
    { title: 'T', content: 'Text', world: 'materie', edit_id: ID }, () => []);
  assert.equal(r.status, 404);
  const p = await ruf('PATCH', `/api/admin/articles/${ID}`, { is_published: true }, () => []);
  assert.equal(p.status, 404);
});

test('the publish switch sets the date', async () => {
  const p = await ruf('PATCH', `/api/admin/articles/${ID}`, { is_published: true }, () => [{ id: ID }]);
  assert.equal(p.data.success, true);
  assert.ok(p.calls[0].body.published_at);
});

test('the list asks only for columns that exist', async () => {
  const r = await ruf('GET', '/api/admin/articles', null, () => [{ id: ID, title: 'T' }]);
  assert.equal(r.data.articles.length, 1);
  assert.doesNotMatch(r.calls[0].url, /author_id|profiles/);
});

test('a moderator cannot write articles', async () => {
  const r = await ruf('POST', '/api/admin/article-workshop/save', { title: 'T', content: 'x' }, () => [], 'moderator');
  assert.equal(r.status, 403);
});
