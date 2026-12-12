// After the checks: upload preview pictures, open or update the pull request
// and tell the app whether the order is ready for "Live bringen".
import fs from 'node:fs';
import path from 'node:path';
import { ISSUE, REPO, comment, getRow, gh, setRow, upload } from './lib.mjs';

const BRANCH = `claude/werkstatt-${ISSUE}`;
let checks = {};
try { checks = JSON.parse(fs.readFileSync('.werkstatt/checks.json', 'utf8')); } catch (_) { checks = {}; }
const green = Object.keys(checks).length > 0 &&
  Object.values(checks).every((v) => v === 'ok' || v === 'übersprungen');

// Preview pictures: at most 12, newest build only.
const shots = [];
const dir = 'build/shots/werkstatt';
if (fs.existsSync(dir)) {
  const files = fs.readdirSync(dir).filter((f) => f.endsWith('.png')).sort().slice(0, 12);
  const stamp = String(process.env.GITHUB_RUN_ID || Date.now());
  for (const f of files) {
    const p = `${ISSUE}/shots/${stamp}/${f}`;
    if (await upload(p, fs.readFileSync(path.join(dir, f)), 'image/png')) {
      shots.push({ name: f.replace(/\.png$/, '').replace(/_/g, ' '), path: p });
    }
  }
}

const row = await getRow();
const title = (row && row.title) || `Auftrag ${ISSUE}`;
const label = { records: 'Record-Guard', icons: 'Icons', analyze: 'Analyse', tests: 'Tests', web: 'Web-Bau', shots: 'Vorschaubilder', android: 'Android-Bau', worker: 'Worker' };
const table = Object.entries(checks).map(([k, v]) => `| ${label[k] || k} | ${v} |`).join('\n');
const body = [
  `Closes #${ISSUE}`,
  '',
  `Gebaut von der Werkstatt. Geht erst live, wenn in der App "Live bringen" gedrückt wird.`,
  '',
  '| Prüfung | Ergebnis |', '|---|---|', table || '| - | keine |',
  '',
  `Vorschaubilder: ${shots.length}`,
].join('\n');

let pr = null;
try {
  const owner = REPO.split('/')[0];
  const open = await gh('GET', `/repos/${REPO}/pulls?state=open&head=${owner}:${encodeURIComponent(BRANCH)}`);
  pr = Array.isArray(open) && open.length ? open[0] : null;
  if (pr) {
    await gh('PATCH', `/repos/${REPO}/pulls/${pr.number}`, { body });
  } else {
    pr = await gh('POST', `/repos/${REPO}/pulls`, {
      title: `[Werkstatt] ${String(title).slice(0, 120)}`, head: BRANCH, base: 'main', body,
    });
  }
} catch (e) {
  console.log(`PR: ${e.message}`);
}

if (green && pr) {
  await setRow({ status: 'ready', progress: 100, step: 'Bereit: Vorschau ansehen und live bringen', checks, shots, pr_number: pr.number, pr_url: pr.html_url, error: null, questions: [] });
  await comment(`Werkstatt: alle Prüfungen grün, ${shots.length} Vorschaubilder. Wartet auf "Live bringen" in der App.`);
} else {
  const red = Object.entries(checks).filter(([, v]) => v === 'rot').map(([k]) => label[k] || k);
  await setRow({
    status: 'failed', progress: 100, step: null, checks, shots,
    pr_number: pr ? pr.number : null, pr_url: pr ? pr.html_url : null,
    error: red.length ? `Rot: ${red.join(', ')}. Mit "Nachbessern" kann Claude es nochmal versuchen.` : 'Pull Request konnte nicht angelegt werden.',
  });
  await comment(`Werkstatt: Prüfung nicht grün (${red.join(', ') || 'kein PR'}). Geht nicht live.`);
}
