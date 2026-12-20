// Run: node --test workers/verborgen.test.mjs
// "Nur Verborgenes": hits from archives that search engines hardly reach.
import assert from 'node:assert/strict';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const get = async (path) => {
  const r = await worker.fetch(new Request(`https://api.example${path}`), {}, { waitUntil() {} });
  return { status: r.status, body: await r.json() };
};
const json = (data, status = 200) => new Response(JSON.stringify(data), { status });

const archives = (target) => {
  if (target.includes('archive.org')) {
    return json({ response: { numFound: 1, docs: [{ identifier: 'cia-1', title: 'CIA Papier', date: '1974-12-17T00:00:00Z' }] } });
  }
  if (target.includes('documentcloud')) return json({ results: [], count: 0 });
  if (target.includes('fragdenstaat')) {
    return json({ meta: { total_count: 40 }, objects: [
      { title: 'Cyberbunker', url: '/anfrage/cyberbunker/', created_at: '2023-08-01T10:00:00', public: true, public_body: { name: 'Landesamt' } },
      { title: 'geheim', url: '/anfrage/x/', public: false },
    ] });
  }
  if (target.includes('nationalarchives')) {
    return json({ count: 1, records: [{ id: 'C1', title: 'Bletchley Park', coveringDates: '1940', reference: 'HW 64/77' }] });
  }
  if (target.includes('osti.gov')) return json([{ osti_id: '5', title: 'Rover', publication_date: '1962-01-01T00:00:00Z', description: '<p>Cyberbunker</p>' }, { osti_id: '6', title: 'Etwas anderes' }]);
  if (target.includes('ntrs.nasa.gov')) return json({ stats: { total: 1 }, results: [{ id: 7, title: 'NERVA', abstract: 'cyberbunker', publications: [{ publicationDate: '1962-12-01T00' }] }] });
  return json({}, 500);
};

test('hits of all archives in turns, a failed one is named', async () => {
  const calls = [];
  globalThis.fetch = async (target) => { calls.push(String(target)); return archives(String(target)); };
  const { status, body } = await get('/api/kaninchenbau/verborgen?topic=Cyberbunker');
  assert.equal(status, 200);
  assert.deepEqual(body.items.map((i) => i.url), [
    'https://archive.org/details/cia-1',
    'https://fragdenstaat.de/anfrage/cyberbunker/',
    'https://discovery.nationalarchives.gov.uk/details/r/C1',
    'https://www.osti.gov/biblio/5',
    'https://ntrs.nasa.gov/citations/7',
  ]);
  assert.equal(body.items[1].source, 'FragDenStaat');
  assert.equal(body.items[3].snippet, 'Cyberbunker');
  assert.deepEqual(body.failedSources, ['Menschenrechtsgerichtshof']);
  assert.equal(body.hasMore, true);
  assert.equal(body.sources.find((s) => s.name === 'Menschenrechtsgerichtshof').total, null);
  assert.ok(calls.some((c) => c.includes('fragdenstaat.de/api/v1/request/search/?q=%22Cyberbunker%22&limit=5&offset=0')));
});

test('nothing reachable is said openly', async () => {
  globalThis.fetch = async () => json({}, 500);
  const { status, body } = await get('/api/kaninchenbau/verborgen?topic=Test');
  assert.equal(status, 200);
  assert.equal(body.unavailable, true);
  assert.deepEqual(body.items, []);
});
