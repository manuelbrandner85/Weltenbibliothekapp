// Run: node --test workers/youtube-search.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { parseSearch, searchYouTube } from './src/lib/youtube_search.js';

const vr = (id, title, extra = {}) => ({
  videoRenderer: {
    videoId: id,
    title: { runs: [{ text: title }] },
    ownerText: { runs: [{ text: 'Kanal' }] },
    lengthText: { simpleText: '12:34' },
    ...extra,
  },
});

const answer = {
  contents: { twoColumnSearchResultsRenderer: { primaryContents: { sectionListRenderer: { contents: [
    { itemSectionRenderer: { contents: [
      vr('aaaaaaaaaaa', 'Erstes Video'),
      { shelfRenderer: { content: { verticalListRenderer: { items: [vr('bbbbbbbbbbb', 'Im Regal')] } } } },
      vr('aaaaaaaaaaa', 'Doppelt'),
      vr('ccccccccccc', 'Live', { lengthText: undefined }),
      vr('bad id', 'Kaputt'),
      vr('ddddddddddd', 'Viertes'),
    ] } },
  ] } } } },
};

test('reads videos from every depth, skips doubles, lives and bad ids', () => {
  const v = parseSearch(answer, 10);
  assert.deepEqual(v.map((x) => x.video_id), ['aaaaaaaaaaa', 'bbbbbbbbbbb', 'ddddddddddd']);
  assert.equal(v[0].title, 'Erstes Video');
  assert.equal(v[0].channel_title, 'Kanal');
  assert.equal(v[0].duration, '12:34');
  assert.match(v[0].thumbnail_url, /aaaaaaaaaaa\/mqdefault\.jpg$/);
});

test('respects the limit', () => {
  assert.equal(parseSearch(answer, 2).length, 2);
});

test('sends the query and returns [] when YouTube fails', async () => {
  let sent;
  const ok = await searchYouTube('Bewusstsein', {
    max: 5,
    fetchImpl: async (url, init) => { sent = JSON.parse(init.body); return new Response(JSON.stringify(answer)); },
  });
  assert.equal(sent.query, 'Bewusstsein');
  assert.equal(sent.params, 'EgIQAQ==');
  assert.equal(ok.length, 3);
  assert.deepEqual(await searchYouTube('x', { fetchImpl: async () => new Response('nope', { status: 429 }) }), []);
  assert.deepEqual(await searchYouTube('x', { fetchImpl: async () => { throw new Error('net'); } }), []);
  assert.deepEqual(await searchYouTube('   '), []);
});
