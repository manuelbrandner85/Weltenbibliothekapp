// Run: node --test workers/lektionen.test.mjs
import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  WORKSHOP_BRANCHES, contentErrors, ergaenzeModul, linkIsDead, normTestQuestions, releaseErrors, sourceErrors,
} from './src/lib/workshop.js';
import { handleAdminModuleWorkshop } from './src/routes/admin/module-workshop.js';

const question = (n) => ({ question: `Frage ${n}?`, options: ['a', 'b', 'c'], correct_index: 2, explanation: 'Darum.' });
const lesson = {
  title: 'Echte Lektion', branch: 'Schattenarbeit',
  theory_content: 'Satz. '.repeat(250), case_study: 'Fall. '.repeat(60), exercise_description: 'Übe. '.repeat(50),
  test_questions: [question(1), question(2), question(3)],
  sources: [{ title: 'Quelle', url: 'https://example.org/a' }],
};
const answer = (status) => async () => new Response(null, { status });

test('questions are stored with correct_index, whatever the input calls it', () => {
  const opts = ['a', 'b', 'c', 'd'];
  const out = normTestQuestions([
    { question: 'Alt?', options: opts, answer_index: 3 },
    { question: 'Neu?', options: opts, correct_index: 1, answer_index: 0, explanation: 'Weil b.' },
    { q: 'Abschluss?', options: opts, correct: 2 },
    { question: 'Text?', options: opts, correct_index: '1' },
  ]);
  assert.deepEqual(out.map((q) => q.correct_index), [3, 1, 2, 1]);
  assert.equal(out[1].explanation, 'Weil b.');
  assert.equal('answer_index' in out[0], false);
});

test('a question without a valid solution is dropped, never set to answer 0', () => {
  assert.deepEqual(normTestQuestions([
    { question: 'Ohne?', options: ['a', 'b'] },
    { question: 'Daneben?', options: ['a', 'b'], correct_index: 2 },
    { question: 'Leer?', options: ['a', ''], correct_index: 0 },
  ]), []);
});

test('short text, unknown branch, placeholder and missing questions block the release', () => {
  assert.deepEqual(contentErrors('vorhang', lesson), []);
  const errors = contentErrors('vorhang', {
    ...lesson, branch: 'Netzwerktechnik', theory_content: 'TODO', test_questions: [question(1)],
  }).join('\n');
  for (const part of ['Netzwerktechnik', 'Theorie: 4 Zeichen', 'Platzhalter', 'Testfragen']) {
    assert.match(errors, new RegExp(part));
  }
  assert.ok(WORKSHOP_BRANCHES.ursprung.includes('kosmologie_und_astrophysik'));
});

test('dead links are found, sites that refuse robots are not called dead', async () => {
  assert.equal(await linkIsDead('https://example.org', answer(200)), false);
  assert.equal(await linkIsDead('https://example.org', answer(403)), false);
  assert.equal(await linkIsDead('https://example.org', answer(404)), true);
  assert.equal(await linkIsDead('https://example.org', async () => { throw new Error('dns'); }), true);
  assert.equal(await linkIsDead('https://example.org', async (_, o) => new Response(null, { status: o.method === 'HEAD' ? 404 : 200 })), false);
  let called = false;
  for (const bad of ['http://example.org', 'https://127.0.0.1/x', 'https://localhost', 'https://[::1]/', 'kein link']) {
    assert.equal(await linkIsDead(bad, async () => { called = true; }), true, bad);
  }
  assert.equal(called, false);
  assert.equal((await sourceErrors([], answer(200))).length, 1);
  assert.match((await releaseErrors('vorhang', lesson, answer(404)))[0], /nicht erreichbar/);
  assert.deepEqual(await releaseErrors('vorhang', lesson, answer(200)), []);
});

test('the save route refuses a lesson with a dead link and stores a good one', async () => {
  const real = globalThis.fetch;
  const saved = [];
  let linkStatus = 404;
  globalThis.fetch = async (u, o = {}) => {
    const url = String(u);
    if (url.startsWith('https://example.org')) return new Response(null, { status: linkStatus });
    if (url.includes('vorhang_modules') && o.method === 'POST') saved.push(JSON.parse(o.body));
    return new Response(JSON.stringify([{ module_code: 'V-35', branch: 'Schattenarbeit', branch_order: 6 }]));
  };
  const save = () => {
    const url = new URL('https://w.test/api/admin/module-workshop/save');
    const request = new Request(url, { method: 'POST', body: JSON.stringify({ world: 'vorhang', module: lesson }) });
    return handleAdminModuleWorkshop(request, {}, {}, url, url.pathname, 'POST',
      { role: 'admin', username: 'test' }, 'key', {}, () => {});
  };
  try {
    const refused = await save();
    assert.equal(refused.status, 400);
    assert.match((await refused.json()).error, /nicht erreichbar/);
    assert.equal(saved.length, 0);
    linkStatus = 200;
    const ok = await save();
    assert.equal(ok.status, 200);
    assert.equal((await ok.json()).module_code, 'V-36');
    assert.equal(saved[0].branch_order, 7);
    assert.equal(saved[0].test_questions[0].correct_index, 2);
  } finally { globalThis.fetch = real; }
});

const ergaenzer = async (_env, system) => {
  if (system.includes('Wikipedia')) return ['Schatten'];
  if (system.includes('Quiz')) return [question(1), question(2), question(3)];
  if (system.includes('Ordne')) return { branch: 'schattenarbeit' };
  return { theory_content: 'Neu. '.repeat(400), case_study: 'Neu. '.repeat(100), exercise_description: 'Neu. '.repeat(80) };
};
const netz = async (u) => (String(u).includes('wikipedia')
  ? new Response(JSON.stringify(['Schatten', ['Schatten'], [''], ['https://de.wikipedia.org/wiki/Schatten']]))
  : new Response(null, { status: 404 }));

test('a thin lesson is completed, good parts stay as they are', async () => {
  const { mod, errors } = await ergaenzeModul({}, 'vorhang',
    { ...lesson, branch: 'Unbekannt', case_study: 'Kurz.', test_questions: [] }, { ai: ergaenzer, fetcher: netz });
  assert.deepEqual(errors, []);
  assert.equal(mod.branch, 'Schattenarbeit');
  assert.equal(mod.theory_content, lesson.theory_content);
  assert.ok(mod.case_study.startsWith('Neu.'));
  assert.equal(mod.test_questions.length, 3);
  assert.deepEqual(mod.sources, [{ title: 'Wikipedia: Schatten', url: 'https://de.wikipedia.org/wiki/Schatten' }]);
});

test('without AI the lesson is not released and the reasons are named', async () => {
  const { errors } = await ergaenzeModul({}, 'vorhang', { ...lesson, case_study: 'Kurz.' },
    { ai: async () => { throw new Error('weg'); }, fetcher: answer(404) });
  assert.equal(errors.length, 2);
  assert.match(errors.join(' '), /Fallstudie.*Quelle/);
});

test('accepting a suggestion stores the lesson and says so', async () => {
  const real = globalThis.fetch;
  const saved = [];
  const patched = [];
  let antwort = [{ module_code: 'V-36' }];
  globalThis.fetch = async (u, o = {}) => {
    const url = String(u);
    if (url.startsWith('https://example.org')) return new Response(null, { status: 200 });
    if (url.includes('module_suggestions')) {
      if (o.method === 'PATCH') { patched.push(JSON.parse(o.body)); return new Response(null, { status: 204 }); }
      return new Response(JSON.stringify([{ ...lesson, id: 's', kind: 'new', status: 'pending', world: 'vorhang' }]));
    }
    if (url.includes('vorhang_modules') && o.method === 'POST') { saved.push(JSON.parse(o.body)); return new Response(JSON.stringify(antwort), { status: 201 }); }
    return new Response(JSON.stringify([{ module_code: 'V-35', branch: 'Schattenarbeit', branch_order: 6 }]));
  };
  const accept = () => {
    const url = new URL('https://w.test/api/admin/module-workshop/suggestions/s/accept');
    return handleAdminModuleWorkshop(new Request(url, { method: 'POST', body: '{}' }), {}, {}, url, url.pathname, 'POST',
      { isRootAdmin: true, role: 'root_admin', username: 'test' }, 'key', {}, () => {});
  };
  try {
    const ok = await accept();
    const j = await ok.json();
    assert.equal(ok.status, 200, JSON.stringify(j));
    assert.match(j.message, /Echte Lektion.*in der App/);
    assert.equal(saved[0].module_code, 'V-36');
    assert.equal(patched[0].status, 'accepted');
    // Nothing stored: the suggestion stays open.
    antwort = [];
    patched.length = 0;
    assert.equal((await accept()).status, 502);
    assert.equal(patched.length, 0);
  } finally { globalThis.fetch = real; }
});
