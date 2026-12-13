// Collects the order for one Werkstatt run into .werkstatt/.
// Only text written by the account behind GH_PAT (the Werkstatt itself) is
// used. Comments by anybody else on the public issue are ignored, so nobody
// can slip instructions into a build.
import fs from 'node:fs';
import { ISSUE, REPO, download, getRow, getRules, gh, setRow } from './lib.mjs';
import { saubereSchritte, saubereWuensche } from './klartext.mjs';

const MODE = process.env.MODE || 'build';
const HIER = new URL('.', import.meta.url);
fs.mkdirSync('.werkstatt/bilder', { recursive: true });

const me = await gh('GET', '/user');
const issue = await gh('GET', `/repos/${REPO}/issues/${ISSUE}`);
if (!issue || !issue.user || issue.user.login !== me.login) {
  console.log('::error::Dieser Auftrag kommt nicht aus der Werkstatt.');
  process.exit(1);
}

const comments = [];
for (let page = 1; page <= 5; page++) {
  const batch = await gh('GET', `/repos/${REPO}/issues/${ISSUE}/comments?per_page=100&page=${page}`);
  if (!Array.isArray(batch) || !batch.length) break;
  comments.push(...batch);
  if (batch.length < 100) break;
}
const trusted = comments.filter((c) =>
  c.user && c.user.login === me.login && /<!-- werkstatt-(answers|followup|plan|questions) -->/.test(c.body || ''));

const row = await getRow();
const parts = [`# Auftrag #${ISSUE}: ${issue.title}`, '', issue.body || ''];
for (const c of trusted) {
  parts.push('', '---', `(${c.created_at})`, String(c.body).replace(/<!--[^>]*-->/g, '').trim());
}

const images = Array.isArray(row?.images) ? row.images.slice(0, 6) : [];
const saved = [];
for (let i = 0; i < images.length; i++) {
  const p = String(images[i]?.path || images[i] || '');
  const buf = await download(p);
  if (!buf) continue;
  const ext = (p.split('.').pop() || 'jpg').toLowerCase().replace(/[^a-z]/g, '') || 'jpg';
  const file = `.werkstatt/bilder/bild_${i + 1}.${ext}`;
  fs.writeFileSync(file, buf);
  saved.push(file);
}
if (saved.length) {
  parts.push('', '## Angehängte Bilder (mit dem Read-Werkzeug ansehen)', ...saved.map((f) => `- ${f}`));
}
fs.writeFileSync('.werkstatt/auftrag.md', parts.join('\n'));

const base = fs.readFileSync(new URL('regeln.md', HIER), 'utf8');
const extra = await getRules();
fs.writeFileSync('.werkstatt/regeln.md', base +
  (extra.length ? '\n\n## Zusätzliche Regeln aus der Werkstatt\n' + extra.map((r) => `- ${r}`).join('\n') : ''));

const steps = saubereSchritte(row?.steps);
if (steps.length) fs.writeFileSync('.werkstatt/schritte.json', JSON.stringify(steps, null, 1));
const wishes = saubereWuensche(row?.wishes);
if (wishes.length) fs.writeFileSync('.werkstatt/wuensche.json', JSON.stringify(wishes.map((w) => w.wunsch), null, 1));
if (row?.handover) fs.writeFileSync('.werkstatt/uebergabe.md', String(row.handover));

if (MODE !== 'frage') {
  await setRow({
    run_id: Number(process.env.GITHUB_RUN_ID || 0) || null,
    status: MODE === 'plan' ? 'planning' : 'building',
    progress: MODE === 'plan' ? 5 : 15,
    step: MODE === 'plan' ? 'Claude liest sich ein' : 'Claude fängt an',
    error: null,
    questions: [],
    resume_at: null,
    heartbeat_at: new Date().toISOString(),
    branch: `claude/werkstatt-${ISSUE}`,
  });
}
console.log(`Auftrag gesammelt: ${trusted.length} Nachträge, ${saved.length} Bilder, ${extra.length} Zusatzregeln.`);
