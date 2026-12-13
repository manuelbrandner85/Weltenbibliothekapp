import assert from 'node:assert/strict';
import { test } from 'node:test';
import { extractAiText } from './src/lib/ai.js';
import { anbieter, holeVorschlaege, liesVorschlaege, ohneBekannte } from './src/lib/vorschlaege.js';
import { handleAdminGodmode } from './src/routes/admin/godmode.js';

const idee = (title, impact = 4, effort = 2) => ({ type: 'neuerung', category: 'feature', title, description: 'Was sich ändert.', reason: 'Hilft.', impact, effort });
const json = (...namen) => JSON.stringify({ suggestions: namen.map((n) => idee(n)), learnedTopics: ['Mond'] });
const ki = (name, f) => ({ name, frage: f });
const nein = (m) => async () => { throw new Error(m); };

test('an answer that Workers AI already parsed is read as text again', () => {
  assert.equal(extractAiText({ response: [{ from: 'a' }] }), '[{"from":"a"}]');
  assert.equal(extractAiText({ response: 'Hallo' }), 'Hallo');
  assert.equal(extractAiText({ response: null }), '');
  assert.equal(liesVorschlaege(extractAiText({ response: JSON.parse(json('A')) })).suggestions[0].title, 'A');
});

test('a cut-off answer keeps its complete suggestions', () => {
  const ganz = json('Mondkalender', 'Stille {Zeit}', 'Traumbuch');
  const gelesen = liesVorschlaege('```json\n' + ganz.slice(0, ganz.indexOf('Traumbuch') + 4));
  assert.deepEqual(gelesen.suggestions.map((s) => s.title), ['Mondkalender', 'Stille {Zeit}']);
  assert.deepEqual(liesVorschlaege(ganz).learnedTopics, ['Mond']);
  assert.equal(liesVorschlaege(JSON.stringify([idee('Liste')])).suggestions.length, 1);
  assert.equal(liesVorschlaege('Leider nein'), null);
  assert.equal(liesVorschlaege(''), null);
});

test('what exists or was ordered is not suggested again', () => {
  const l = [idee('Verhandlungs-Simulator'), idee('Neu')];
  assert.deepEqual(ohneBekannte(l, ['[Werkstatt] Neues Tool: Verhandlungs-Simulator']).map((s) => s.title), ['Neu']);
});

test('one slow or broken AI does not hold up the others', async () => {
  const r = await holeVorschlaege({}, 's', 'u', { kis: [ki('groq', nein('Gratis-Limit erreicht')), ki('gemini', async () => json('A'))] });
  assert.equal(r.source, 'gemini');
  const zweite = await holeVorschlaege({}, 's', 'u', { kis: [ki('groq', nein('x')), ki('gemini', async () => 'Unsinn'), ki('workers-ai', async () => json('B'))] });
  assert.equal(zweite.source, 'workers-ai');
});

test('if none delivers the reasons are named, without technical text', async () => {
  const zeit = async () => { throw Object.assign(new Error('The operation was aborted'), { name: 'TimeoutError' }); };
  const r = await holeVorschlaege({}, 's', 'u', { kis: [ki('groq', nein('Gratis-Limit erreicht')), ki('gemini', zeit), ki('workers-ai', nein('https://geheim'))] });
  assert.equal(r.suggestions, undefined);
  assert.deepEqual(r.gruende.sort(), ['gemini: zu langsam', 'groq: Gratis-Limit erreicht', 'workers-ai: antwortet nicht']);
});

test('voting combines both answers, best first, without doubles', async () => {
  const a = JSON.stringify({ suggestions: [idee('A', 2, 4), idee('B', 5, 1)] });
  const b = JSON.stringify({ suggestions: [idee('b', 5, 2), idee('C', 4, 2)] });
  const r = await holeVorschlaege({}, 's', 'u', { mehrere: true, kis: [ki('groq', async () => a), ki('gemini', async () => b)] });
  assert.deepEqual(r.suggestions.map((s) => s.title), ['B', 'C', 'A']);
  assert.equal(r.source, 'voting');
});

async function rufe(env, antworten) {
  const alt = globalThis.fetch;
  const gesendet = [];
  globalThis.fetch = async (u, o = {}) => {
    const adresse = String(u);
    gesendet.push({ adresse, body: o.body });
    for (const [teil, f] of Object.entries(antworten)) if (adresse.includes(teil)) return f(adresse);
    return new Response('[]');
  };
  try {
    const url = new URL('https://x/api/admin/godmode/suggest');
    const request = new Request(url, { method: 'POST', body: JSON.stringify({ world: 'energie' }) });
    const res = await handleAdminGodmode(request, env, {}, url, url.pathname, 'POST', { isRootAdmin: true, username: 'x' }, 'k', {});
    return { status: res.status, data: await res.json(), gesendet };
  } finally { globalThis.fetch = alt; }
}

test('route: real suggestions from the second AI, prompt fits the free quota', async () => {
  const viele = Array.from({ length: 50 }, (_, i) => ({ title: `Auftrag ${i} ${'lang '.repeat(30)}`, name: `Werkzeug ${i}`, world: 'energie' }));
  const { status, data, gesendet } = await rufe({ GROQ_API_KEY: 'a', AI: { run: async () => ({ response: JSON.parse(json('Abendritual')) }) } }, {
    'api.groq.com': () => new Response('{}', { status: 429 }),
    godmode_requests: () => Response.json(viele),
    app_tools: () => Response.json(viele),
  });
  assert.equal(status, 200);
  assert.equal(data.suggestions[0].title, 'Abendritual');
  assert.equal(data.source, 'workers-ai');
  const groq = JSON.parse(gesendet.find((g) => g.adresse.includes('groq')).body);
  const zeichen = groq.messages.reduce((n, m) => n + m.content.length, 0);
  // Groq's free plan: 8000 tokens a minute for question and answer together.
  assert.ok(zeichen / 2.7 + groq.max_tokens < 8000, `${zeichen} Zeichen, ${groq.max_tokens} Tokens`);
});

test('route: when every AI fails the app gets the reason, not made-up ideas', async () => {
  const { status, data } = await rufe({ GROQ_API_KEY: 'a', AI: { run: async () => { throw new Error('4006: you have used up your daily free allocation of 10,000 neurons'); } } }, {
    'api.groq.com': () => new Response('{}', { status: 429 }),
  });
  assert.equal(status, 503);
  assert.match(data.error, /groq: Gratis-Limit erreicht/);
  assert.match(data.error, /workers-ai: Gratis-Limit erreicht/);
  assert.deepEqual(anbieter({}), []);
});
