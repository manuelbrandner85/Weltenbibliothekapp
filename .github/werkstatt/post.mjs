// Posts a plan (node post.mjs plan) or open questions (node post.mjs fragen)
// to the issue and the app, then the run stops and waits for the admin.
import fs from 'node:fs';
import { cleanQuestions, comment, setRow } from './lib.mjs';

const kind = process.argv[2] === 'plan' ? 'plan' : 'fragen';
const file = kind === 'plan' ? '.werkstatt/plan.json' : '.werkstatt/fragen.json';

let data = null;
try { data = JSON.parse(fs.readFileSync(file, 'utf8')); } catch (_) { data = null; }

const list = (v, n) => (Array.isArray(v) ? v : []).map((x) => String(x).trim()).filter(Boolean).slice(0, n);

if (kind === 'plan') {
  if (!data || typeof data !== 'object' || !String(data.zusammenfassung || '').trim()) {
    await setRow({ status: 'failed', progress: 0, step: null, error: 'Kein Plan entstanden. Bitte Auftrag genauer beschreiben und nochmal versuchen.' });
    console.log('::error::plan.json fehlt oder ist leer');
    process.exit(1);
  }
  const questions = cleanQuestions(data.fragen);
  const md = [
    `**Worum es geht:** ${String(data.zusammenfassung).trim().slice(0, 1200)}`,
    '',
    '**Schritte**',
    ...list(data.schritte, 15).map((s, i) => `${i + 1}. ${s}`),
    '',
    list(data.dateien, 25).length ? '**Betroffene Dateien**' : '',
    ...list(data.dateien, 25).map((s) => `- \`${s.replace(/`/g, '')}\``),
    '',
    list(data.risiken, 8).length ? '**Darauf achte ich**' : '',
    ...list(data.risiken, 8).map((s) => `- ${s}`),
    '',
    `**Umfang:** ${String(data.aufwand || 'mittel').slice(0, 20)}`,
    data.neue_app_version_noetig ? '**Neue App-Version nötig:** ja (native Änderung)' : '**Neue App-Version nötig:** nein, kommt als Update',
  ].filter((l, i, a) => !(l === '' && a[i - 1] === '')).join('\n');
  await comment(['<!-- werkstatt-plan -->', '## Plan', '', md,
    questions.length ? '\n## Fragen vor dem Bau\n' + questions.map((q, i) => `${i + 1}. ${q.frage}${q.vorschlag ? ` (Vorschlag: ${q.vorschlag})` : ''}`).join('\n') : ''].join('\n'));
  await setRow({ plan: md, questions, status: 'awaiting_answers', progress: 15, step: 'Plan wartet auf deine Freigabe' });
  console.log(`Plan gepostet, ${questions.length} Fragen.`);
} else {
  const questions = cleanQuestions(Array.isArray(data) ? data : data && data.fragen);
  if (!questions.length) process.exit(0);
  await comment(['<!-- werkstatt-questions -->', '## Rückfrage beim Bau', '',
    ...questions.map((q, i) => `${i + 1}. ${q.frage}${q.vorschlag ? ` (Vorschlag: ${q.vorschlag})` : ''}`)].join('\n'));
  await setRow({ questions, status: 'awaiting_answers', step: 'Rückfrage wartet auf dich' });
  console.log(`${questions.length} Rückfragen gepostet.`);
}
