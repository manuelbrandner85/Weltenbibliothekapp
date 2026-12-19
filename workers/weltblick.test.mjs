// Run: node --test workers/weltblick.test.mjs
// Personal library (7.0 part B): Wikipedia day view, reading companion and
// the library kind of "Beobachten".
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { afterEach, test } from 'node:test';
import worker from './api-worker.js';
import { klarText, leseFeed, pruefeStelle } from './src/routes/weltblick.js';
import { MAX_PER_DAY, libraryNewest, runResearchWatches, topicWords, watchMessage } from './src/cron/watch.js';

const realFetch = globalThis.fetch;
afterEach(() => { globalThis.fetch = realFetch; });

const json = (data, status = 200) => new Response(JSON.stringify(data), {
  status, headers: { 'Content-Type': 'application/json' },
});
const limiter = (ok = true) => ({ limit: async () => ({ success: ok }) });
const call = async (path, init = {}, env = {}) => {
  const res = await worker.fetch(new Request(`https://w.test${path}`, init), env, {});
  return [res.status, await res.json()];
};

test('klarText removes tags, entities and soft hyphens', () => {
  assert.equal(
    klarText('Die <a href="./X">Gewöhn&shy;liche Wespen­biene</a> &amp; mehr&#33;'),
    'Die Gewöhnliche Wespenbiene & mehr!');
  assert.equal(klarText(null), '');
});

test('leseFeed keeps news and days with years, newest year first', () => {
  const feed = leseFeed({
    news: [
      { story: '<b>Beide Kammern</b> beschließen ein Gesetz.', links: [{ content_urls: { mobile: { page: 'https://de.m.wikipedia.org/wiki/K' } } }] },
      { story: 'kurz' },
    ],
    onthisday: [
      { year: 1903, text: 'Erster Motorflug.', pages: [{ content_urls: { desktop: { page: 'https://de.wikipedia.org/wiki/F' } } }] },
      { year: 1989, text: 'Eine Mauer fällt.' },
      { year: 'x', text: 'ohne Jahr' },
      { year: 1500, text: 'javascript:', pages: [{ content_urls: { desktop: { page: 'javascript:alert(1)' } } }] },
    ],
  });
  assert.deepEqual(feed.nachrichten, [{ text: 'Beide Kammern beschließen ein Gesetz.', url: 'https://de.m.wikipedia.org/wiki/K' }]);
  assert.deepEqual(feed.tag.map((t) => t.jahr), [1989, 1903, 1500]);
  assert.equal(feed.tag[1].url, 'https://de.wikipedia.org/wiki/F');
  assert.equal(feed.tag[2].url, '', 'only https links');
});

test('pruefeStelle keeps only words that are in the passage', () => {
  const text = 'Der Alchemist suchte den Stein der Weisen in der Retorte.';
  const r = pruefeStelle({
    einfach: 'Ein Forscher von früher wollte einen besonderen Stoff finden.',
    worte: [
      { wort: 'Retorte', bedeutung: 'Ein Glasgefäß.' },
      { wort: 'retorte', bedeutung: 'doppelt' },
      { wort: 'Quantenfeld', bedeutung: 'steht nicht im Text' },
      { wort: 'Alchemist', bedeutung: '' },
    ],
  }, text);
  assert.deepEqual(r.worte, [{ wort: 'Retorte', bedeutung: 'Ein Glasgefäß.' }]);
  assert.equal(pruefeStelle({ einfach: 'zu kurz' }, text), null);
});

test('GET /api/weltblick/wikipedia reads the German feed and names failures', async () => {
  let asked = '';
  globalThis.fetch = async (u) => {
    asked = String(u);
    return json({ news: [{ story: 'Ein Ereignis heute in der Welt.' }], onthisday: [{ year: 1969, text: 'Mondlandung.' }] });
  };
  const [s, body] = await call('/api/weltblick/wikipedia');
  assert.equal(s, 200);
  assert.match(asked, /^https:\/\/api\.wikimedia\.org\/feed\/v1\/wikipedia\/de\/featured\/\d{4}\/\d{2}\/\d{2}$/);
  assert.equal(body.nachrichten[0].text, 'Ein Ereignis heute in der Welt.');
  assert.equal(body.tag[0].jahr, 1969);

  globalThis.fetch = async () => new Response('down', { status: 503 });
  const [s2, b2] = await call('/api/weltblick/wikipedia');
  assert.equal(s2, 200);
  assert.deepEqual(b2.nachrichten, []);
  assert.match(b2.error, /nicht erreichbar/);
});

const stelle = (body, env, ip = '203.0.113.7') => call('/api/lesen/stelle', {
  method: 'POST', body: JSON.stringify(body), headers: { 'CF-Connecting-IP': ip },
}, env);

const LANG = 'Der Alchemist suchte in seiner Werkstatt den Stein der Weisen und arbeitete mit Retorte und Feuer.';

test('POST /api/lesen/stelle fails closed without limiter and says when over', async () => {
  assert.equal((await stelle({ text: LANG }, {}))[0], 503);
  assert.equal((await stelle({ text: LANG }, { WISSEN_LIMITER: limiter(false) }))[0], 429);
  assert.equal((await stelle({ text: 'kurz' }, { WISSEN_LIMITER: limiter() }))[0], 400);
});

test('POST /api/lesen/stelle explains a passage with the AI', async () => {
  const env = {
    WISSEN_LIMITER: limiter(),
    AI: {
      run: async () => ({ response: JSON.stringify({
        einfach: 'Ein Forscher von früher wollte aus einfachen Stoffen etwas Wertvolles machen.',
        worte: [{ wort: 'Retorte', bedeutung: 'Ein Glasgefäß zum Erhitzen.' }],
      }) }),
    },
  };
  globalThis.fetch = async () => new Response('no', { status: 500 });
  const [s, body] = await stelle({ titel: 'Alchemie', text: LANG }, env);
  assert.equal(s, 200);
  assert.match(body.einfach, /Forscher/);
  assert.deepEqual(body.worte, [{ wort: 'Retorte', bedeutung: 'Ein Glasgefäß zum Erhitzen.' }]);
});

test('topicWords: long words with and without umlauts', () => {
  assert.deepEqual(topicWords('Große Pyramide von Gizeh'), ['große', 'grosse', 'pyramide', 'gizeh']);
  assert.deepEqual(topicWords('ab'), []);
});

test('libraryNewest asks the library memory, newest first', async () => {
  let url = '';
  const r = await libraryNewest('Templer', {
    http: async (u) => { url = u; return { ok: true, json: async () => [{ id: 9, welt: 'vorhang', titel: 'Die Templer' }, { id: null, titel: 'x' }] }; },
  });
  assert.match(url, /wissen_quellen\?select=id,welt,titel&or=/);
  assert.match(url, /order=id\.desc/);
  assert.deepEqual(r.items, [{ key: 'w9', kind: 'bibliothek', title: 'Die Templer (Vorhang)', url: '' }]);
  assert.deepEqual((await libraryNewest('ab')).items, []);
});

test('library watches push calmly and respect the daily cap', async () => {
  assert.equal(watchMessage('Templer', [{ kind: 'bibliothek', title: 'Die Templer (Vorhang)' }]).body,
    '1 neue Stelle in der Bibliothek neu. Die Templer (Vorhang)');
  const rows = [
    { id: 1, user_id: 'u1', topic: 'Templer', kind: 'bibliothek', seen: ['w1'], last_checked_at: '2026-01-01T00:00:00Z' },
    { id: 2, user_id: 'u2', topic: 'Templer', kind: 'bibliothek', seen: ['w1'], last_checked_at: '2026-01-01T00:00:00Z' },
  ];
  const pushes = [];
  let research = 0;
  let library = 0;
  const res = await runResearchWatches({}, { apikey: 'k' }, {
    now: Date.parse('2026-12-19T10:00:00Z'),
    load: async () => { research++; return { items: [] }; },
    loadLibrary: async () => { library++; return { items: [{ key: 'w1', kind: 'bibliothek', title: 'Alt' }, { key: 'w2', kind: 'bibliothek', title: 'Neu' }] }; },
    countToday: async (u) => (u === 'u1' ? 0 : MAX_PER_DAY),
    push: async (...a) => { pushes.push(a); },
    http: async () => ({ ok: true, json: async () => rows }),
  });
  assert.equal(research, 0, 'library watches never ask the research sources');
  assert.equal(library, 1, 'same topic loaded once');
  assert.deepEqual(res, { checked: 2, sent: 1 });
  assert.equal(pushes[0][1], 'u1');
  assert.equal(pushes[0][5].kind, 'bibliothek');
});

test('pushesToday counts queued watch pushes and stays quiet when unsure', async () => {
  const { pushesToday } = await import('./src/cron/watch.js');
  let url = '';
  const n = await pushesToday('u1', Date.parse('2026-12-19T10:00:00Z'), {
    http: async (u) => { url = u; return { ok: true, json: async () => [{ id: 1 }] }; },
  });
  assert.equal(n, 1);
  assert.match(url, /notification_queue\?user_id=eq\.u1&data->>type=eq\.research_watch&created_at=gte\.2026-12-18T10:00:00\.000Z/);
  assert.equal(await pushesToday('u1', 0, { http: async () => ({ ok: false }) }), MAX_PER_DAY);
});

test('research rooms: consent, invitation limits and bans are in the migration', () => {
  const read = (p) => readFileSync(new URL(p, import.meta.url), 'utf8');
  const sql = read('../supabase/migrations/20261219_v200_persoenliches_wissen.sql');
  const policy = sql.match(/CREATE POLICY research_rooms_read[\s\S]*?;/)[0];
  assert.match(policy, /research_room_state\(id\) = 'accepted'/);
  assert.doesNotMatch(policy, /IS NOT NULL/);
  for (const t of ['research_rooms', 'research_room_members', 'research_room_items',
    'research_room_invite_log', 'research_room_settings', 'research_room_blocks']) {
    assert.match(sql, new RegExp(`ALTER TABLE public\\.${t} ENABLE ROW LEVEL SECURITY`), t);
  }
  assert.match(sql, /REVOKE ALL ON public\.research_room_invite_log FROM anon, authenticated/);
  const invite = sql.match(/FUNCTION public\.research_room_invite[\s\S]*?END \$\$;/)[0];
  assert.match(invite, /research_room_blocked\(v_me\)/);
  assert.match(invite, /research_room_blocked\(v_target\)/);
  assert.match(invite, /invites_allowed/);
  assert.match(invite, /interval '30 days'/);
  assert.match(invite, />= 20 THEN/);
  assert.match(invite, />= 5 THEN/);
  const inviterLock = invite.indexOf("hashtext('research_room_invite')");
  const targetLock = invite.indexOf("hashtext('research_room_invite_target')");
  assert.ok(inviterLock > 0 && targetLock > inviterLock, 'inviter lock first, then target');
  assert.ok(targetLock < invite.indexOf('>= 5 THEN'), 'target locked before the limits');
  assert.match(invite, /NOT l\.accepted/);
  assert.match(invite, /research_room_blocks b/);
  assert.match(sql, /BEFORE INSERT OR UPDATE ON public\.research_rooms/);
  assert.match(sql, /FUNCTION public\.research_room_block_inviter/);
  assert.match(sql, /SET withdrawn = true/);
  for (const fn of ['research_room_before_insert', 'research_room_item_limit']) {
    const body = sql.match(new RegExp(`FUNCTION public\\.${fn}\\(\\)[\\s\\S]*?END \\$\\$;`))[0];
    assert.match(body, /research_room_blocked\(auth\.uid\(\)\)/, fn);
  }
  assert.ok(read('../.github/workflows/test_signup_sql.yml').includes(' rooms;'));
});
