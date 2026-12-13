// Whole runs of bau.mjs against a fake Claude, a fake database and a fake
// GitHub, with a real git repository. No network, no subscription.
import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import { execFileSync, spawn } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const HIER = path.dirname(fileURLToPath(import.meta.url));

// The fake reads one task per line and behaves according to FALL.
const FAKE = `
import fs from 'node:fs'; import readline from 'node:readline'; import { execSync } from 'node:child_process';
const raus = (o) => process.stdout.write(JSON.stringify(o) + '\\n');
const sag = (t) => raus({ type: 'assistant', message: { content: [{ type: 'text', text: t }] } });
const tat = (name, input) => raus({ type: 'assistant', message: { content: [{ type: 'tool_use', name, input }] } });
const fertig = (extra = {}) => raus({ type: 'result', subtype: 'success', is_error: false, result: 'Antwort: **Weil** es so ruhiger wirkt.', ...extra });
const w = (f, v) => fs.writeFileSync('.werkstatt/' + f, JSON.stringify(v));
const commit = (d) => { fs.mkdirSync('lib', { recursive: true }); fs.writeFileSync('lib/' + d, d); execSync('git add lib && git commit -q --allow-empty -m x'); };
const schlaf = (ms) => new Promise((r) => setTimeout(r, ms));
fs.appendFileSync('.werkstatt/geheim.txt', String(!!(process.env.GEMINI_API_KEY || process.env.SUPABASE_SERVICE_ROLE_KEY || process.env.GH_PAT || process.env.GIT_TOKEN)));
const fall = process.env.FALL; let n = 0;
const reihe = []; let frei = true;
readline.createInterface({ input: process.stdin }).on('line', async (l) => {
  const t = JSON.parse(l).message.content[0].text;
  if (t.startsWith('NACHRICHT VOM ADMIN (')) { fs.appendFileSync('.werkstatt/nachrichten.txt', t); sag('Mache ich, der Knopf wird größer.'); if (!frei) return; }
  frei = false;
  raus({ type: 'system', subtype: 'init' });
  if (t.includes('Du planst einen Auftrag')) {
    sag('Ich sehe mir die Termine an.');
    w('plan.json', { zusammenfassung: 'Du siehst einen Countdown.', wuensche: ['Countdown'], schritte: ['Termine lesen', 'Countdown zeigen'], fragen: [{ frage: 'Farbe?', optionen: ['Gold', 'Weiß'], vorschlag: 'Gold' }], technik: ['lib/a.dart: neu'] });
  } else if (t.includes('suchst die besten nächsten Verbesserungen')) {
    if (fall === 'limit') return fertig({ is_error: true, result: "You've hit your limit" });
    fs.writeFileSync('.werkstatt/ideen-auftrag.txt', t);
    w('ideen.json', { suggestions: [{ world: 'energie', type: 'quatsch', category: 'ui_ux', title: '**Ruhiger Start**', description: 'Du siehst zuerst deine Übung.', reason: 'Kürzer.', impact: 9, effort: 0 }, { title: 'ohne Text' }] });
  } else if (t.includes('Du baust einen Auftrag')) {
    if (['limit', 'limit2', 'limit3'].includes(fall) && !process.env.ANTHROPIC_BASE_URL) { commit('a.dart'); raus({ type: 'rate_limit_event', rate_limit_info: { status: 'rejected', resetsAt: Math.floor(Date.now() / 1000) + 3600 } }); return fertig({ is_error: true, result: "You've hit your limit" }); }
    if (fall === 'weg' && !process.env.ANTHROPIC_BASE_URL) return fertig({ is_error: true, result: 'API Error: 529 Overloaded' });
    if (fall === 'limit3') return fertig({ is_error: true, result: 'API Error: 400 Keine Ersatz-KI verfuegbar' });
    if (process.env.ANTHROPIC_BASE_URL) fs.writeFileSync('.werkstatt/ersatz.txt', t + ' TOKEN:' + !!process.env.CLAUDE_CODE_OAUTH_TOKEN + ' KEY:' + !!process.env.GEMINI_API_KEY);
    if (fall === 'leer') { sag('Das gibt es schon.'); return fertig(); }
    w('schritte.json', [{ text: 'Termine lesen', status: 'laeuft' }, { text: 'Countdown zeigen', status: 'offen' }]);
    sag('Ich baue jetzt den Countdown ein.'); tat('Edit', { file_path: process.cwd() + '/lib/widgets/live/a.dart' });
    await schlaf(900);
    commit('a.dart'); w('schritte.json', [{ text: 'Termine lesen', status: 'fertig' }, { text: 'Countdown zeigen', status: 'fertig' }]);
    if (fall === 'frage') w('fragen.json', [{ frage: 'Mit Sekunden?', optionen: ['Ja', 'Nein'], vorschlag: 'Nein' }]);
  } else if (t.includes('Antworten auf deine Fragen')) { fs.writeFileSync('.werkstatt/antwort.txt', t); commit('b.dart');
  } else if (t.includes('zweite, unabhängige Prüfung') || t.includes('Der Stand hat sich')) {
    w('bericht.json', { aenderungen: [{ titel: 'Countdown', vorher: '', jetzt: 'Du siehst die Zeit bis zum Start.', wo: 'Chat oben' }], wuensche: [{ wunsch: 'Countdown', status: 'erledigt' }] });
  } else if (t.includes('automatische Prüfung')) { commit('fix' + (++n) + '.dart'); }
  await schlaf(50); fertig(); frei = true;
}).on('close', () => process.exit(0));
`;

async function lauf(mode, fall, { row = {}, gate = [], antwortNach = null, nachrichtNach = null, fragen = [] } = {}) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'ws-'));
  const ws = path.join(dir, 'ws');
  const repo = path.join(dir, 'repo');
  fs.cpSync(HIER, ws, { recursive: true });
  fs.writeFileSync(path.join(dir, 'claude.mjs'), FAKE);
  // gate: one entry per call, true = green
  fs.writeFileSync(path.join(ws, 'gate.sh'), `n=$(cat .werkstatt/n 2>/dev/null || echo 0); echo $((n+1)) > .werkstatt/n
case " ${gate.map((g, i) => (g ? '' : i)).join(' ')} " in *" $n "*) echo '{"tests":"rot"}' > .werkstatt/checks.json; echo x > .werkstatt/fehler.log;; *) echo '{"tests":"ok","android":"übersprungen"}' > .werkstatt/checks.json;; esac`);
  const git = (...a) => execFileSync('git', a, { cwd: repo, stdio: ['ignore', 'pipe', 'ignore'] }).toString();
  execFileSync('git', ['init', '-q', '--bare', '-b', 'main', path.join(dir, 'origin')]);
  fs.mkdirSync(repo);
  git('init', '-q', '-b', 'main');
  git('config', 'user.name', 'T'); git('config', 'user.email', 't@t');
  fs.writeFileSync(path.join(repo, '.gitignore'), '.werkstatt/\nbuild/\n');
  git('add', '-A'); git('commit', '-q', '-m', 'start');
  git('remote', 'add', 'origin', path.join(dir, 'origin'));
  git('push', '-q', 'origin', 'main'); git('checkout', '-q', '-b', 'claude/werkstatt-7');
  fs.mkdirSync(path.join(repo, '.werkstatt'));

  const z = { row: { id: 'r1', title: 'Countdown', description: 'Countdown', status: 'building', answers: [], shots: [], attempts: 0, ...row }, events: fragen.map((t, i) => ({ id: i + 1, kind: 'frage', text: t })), handy: [], prs: 0, ideen: [], status: [] };
  const server = http.createServer((q, a) => {
    let d = '';
    q.on('data', (c) => { d += c; }).on('end', () => {
      const b = d ? JSON.parse(d) : null;
      const u = q.url;
      const gib = (o) => { a.setHeader('content-type', 'application/json'); a.end(JSON.stringify(o)); };
      if (u.includes('/godmode_requests')) {
        if (q.method === 'PATCH') { Object.assign(z.row, b); if (b.status) z.status.push(b.status); return gib([]); }
        return gib([z.row]);
      }
      if (u.includes('/werkstatt_events')) {
        if (q.method === 'POST') { z.events.push({ id: z.events.length + 1, ...b }); return gib([]); }
        if (q.method === 'PATCH') { const ids = u.match(/in\.\(([^)]*)\)/)[1].split(',').map(Number); z.events.filter((e) => ids.includes(e.id)).forEach((e) => { e.gelesen_at = 'x'; }); return gib([]); }
        const kind = u.match(/kind=eq\.(\w+)/)[1];
        return gib(z.events.filter((e) => e.kind === kind && !e.gelesen_at));
      }
      if (u.includes('/werkstatt_ideen')) { if (q.method === 'POST') { z.ideen.push(...b); } return gib(q.method === 'GET' ? [{ title: 'Alte Idee' }] : []); }
      if (u.includes('/profiles')) return gib([{ id: 'admin' }]);
      if (u.includes('/notification_queue')) { z.handy.push(b.title); return gib([]); }
      if (u.includes('/pulls') && q.method === 'POST') { z.prs++; return gib({ number: 9, html_url: 'https://x/9' }); }
      return gib([]);
    });
  });
  await new Promise((ok) => server.listen(0, '127.0.0.1', ok));
  const url = `http://127.0.0.1:${server.address().port}`;
  const env = { ...process.env, MODE: mode, FALL: fall, ISSUE_NUMBER: '7', SUPABASE_URL_FB: url, GITHUB_API_URL: url, SUPABASE_SERVICE_ROLE_KEY: 'k', GH_PAT: 'p', GIT_TOKEN: 't', WERKSTATT_CLAUDE: JSON.stringify([process.execPath, path.join(dir, 'claude.mjs')]), TAKT_MS: '150', GEMINI_API_KEY: 'g', CLAUDE_CODE_OAUTH_TOKEN: 'abo', WERKSTATT_ERSATZ: fall === 'limit' ? '[]' : JSON.stringify([{ name: 'x', url, modell: 'm', kontext: 1e6 }]), RUHE_MS: '150', WARTEN_MS: '2500' };
  const p = spawn(process.execPath, [path.join(ws, 'bau.mjs')], { cwd: repo, env });
  let aus = '';
  p.stdout.on('data', (d) => { aus += d; }); p.stderr.on('data', (d) => { aus += d; });
  const uhr = setInterval(() => {
    if (antwortNach && z.row.status === 'awaiting_answers') { z.row.answers = [...z.row.answers, { frage: 'Mit Sekunden?', antwort: 'Ja' }]; z.row.status = 'building'; antwortNach = null; }
    if (nachrichtNach && z.events.some((e) => e.kind === 'aktiv')) { z.events.push({ id: z.events.length + 1, kind: 'nachricht', text: nachrichtNach }); nachrichtNach = null; }
  }, 50);
  await new Promise((ok) => p.on('close', ok));
  clearInterval(uhr); server.close(); server.closeAllConnections();
  const datei = (f) => { try { return fs.readFileSync(path.join(repo, '.werkstatt', f), 'utf8'); } catch (_) { return ''; } };
  const remote = execFileSync('git', ['--git-dir', path.join(dir, 'origin'), 'for-each-ref', '--format=%(refname:short) %(objectname)']).toString();
  const erg = { ...z, aus, geheim: datei('geheim.txt'), ersatz: datei('ersatz.txt'), antwort: datei('antwort.txt'), ideenAuftrag: datei('ideen-auftrag.txt'), nachrichten: datei('nachrichten.txt'), remote, zeilen: z.events.map((e) => `${e.kind}: ${e.text}`) };
  fs.rmSync(dir, { recursive: true, force: true, maxRetries: 5 });
  return erg;
}

test('plan: steps, wishes and options in plain words, then waits', async () => {
  const r = await lauf('plan', '', { row: { status: 'planning' } });
  assert.equal(r.row.status, 'awaiting_answers', r.aus);
  assert.equal(r.row.steps.length, 2);
  assert.equal(r.row.wishes[0].wunsch, 'Countdown');
  assert.deepEqual(r.row.questions[0].optionen, ['Gold', 'Weiß']);
  assert.ok(!r.row.plan.includes('.dart'));
  assert.ok(r.zeilen.includes('claude: Ich sehe mir die Termine an.'));
  assert.deepEqual(r.handy, ['Werkstatt: Plan fertig']);
});

test('build: live lines, message in between, repair, pull request', async () => {
  const r = await lauf('build', '', { gate: [false, true], nachrichtNach: 'Mach den Knopf größer' });
  assert.equal(r.row.status, 'ready', r.aus + JSON.stringify(r.zeilen));
  assert.equal(r.prs, 1);
  assert.equal(r.row.changes[0].titel, 'Countdown');
  assert.equal(r.row.wishes[0].status, 'erledigt');
  assert.ok(r.row.steps.every((s) => s.status === 'fertig'));
  assert.ok(r.zeilen.includes('claude: Ich baue jetzt den Countdown ein.'));
  assert.ok(r.zeilen.includes('aktiv: Ändert: Livestream'));
  assert.ok(r.zeilen.some((z) => z.includes('Ich behebe es')));
  assert.match(r.nachrichten, /Knopf größer/);
  assert.ok(r.events.find((e) => e.kind === 'nachricht').gelesen_at);
  assert.match(r.remote, /claude\/werkstatt-7/);
  assert.ok(!r.geheim.includes('true'), 'Claude must not see keys');
  assert.ok(!r.aus.includes('Countdown'), 'nothing of the order in the public log');
});

test('question: an answer in time continues the same conversation', async () => {
  const r = await lauf('build', 'frage', { antwortNach: true });
  assert.equal(r.row.status, 'ready', r.aus);
  assert.match(r.antwort, /Antwort: Ja/);
  assert.ok(r.handy.includes('Werkstatt: Frage an dich'));
});

test('question: without an answer the work is saved and the run ends', async () => {
  const r = await lauf('build', 'frage');
  assert.equal(r.row.status, 'awaiting_answers', r.aus);
  assert.equal(r.row.warte_bis, null);
  assert.equal(r.prs, 0);
  assert.match(r.remote, /claude\/werkstatt-7/);
});

test('subscription limit pauses with a restart time, work is saved', async () => {
  const r = await lauf('build', 'limit');
  assert.equal(r.row.status, 'paused', r.aus);
  assert.ok(Date.parse(r.row.resume_at) > Date.now() + 30 * 60_000);
  assert.match(r.remote, /claude\/werkstatt-7/);
});

test('limit: a free model takes over, knows the task and finishes', async () => {
  const r = await lauf('build', 'limit2');
  assert.equal(r.row.status, 'ready', r.aus + r.zeilen.join('|'));
  assert.equal(r.prs, 1);
  assert.ok(r.zeilen.some((z) => /^phase: Dein Claude-Kontingent ist aufgebraucht .*kostenlose KI übernimmt/.test(z)), r.zeilen.join('|'));
  assert.match(r.ersatz, /^Du übernimmst mitten in der Arbeit/);
  assert.match(r.ersatz, /TOKEN:false KEY:false$/);
  assert.ok(!r.status.includes('paused'));
});

test('Claude away: the same, without a word about the quota', async () => {
  const r = await lauf('build', 'weg');
  assert.equal(r.row.status, 'ready', r.aus + r.zeilen.join('|'));
  assert.ok(r.zeilen.some((z) => z.startsWith('phase: Claude ist gerade nicht erreichbar.')));
});

test('no AI at all: pause with everything saved, next try within the hour', async () => {
  const r = await lauf('build', 'limit3');
  assert.equal(r.row.status, 'paused', r.aus);
  const bis = Date.parse(r.row.resume_at) - Date.now();
  assert.ok(bis > 5 * 60_000 && bis < 65 * 60_000, String(bis));
  assert.match(r.remote, /claude\/werkstatt-7/);
});

test('three failed repairs end honestly, nothing built is said so', async () => {
  const rot = await lauf('build', '', { gate: [false, false, false, false, false] });
  assert.equal(rot.row.status, 'failed', rot.aus);
  assert.equal(rot.prs, 0);
  assert.match(rot.row.error, /drei Versuchen/);
  const leer = await lauf('build', 'leer');
  assert.equal(leer.row.status, 'failed');
  assert.match(leer.row.error, /nichts geändert\. Das gibt es schon\./);
});

test('question afterwards gets a plain answer and leaves the order alone', async () => {
  const r = await lauf('frage', '', { row: { status: 'ready' }, fragen: ['Warum so?'] });
  assert.equal(r.row.status, 'ready', r.aus);
  assert.ok(r.zeilen.includes('antwort: Antwort: Weil es so ruhiger wirkt.'), r.zeilen.join('|'));
  assert.ok(r.events[0].gelesen_at);
});

test('ideas: a stock written by Claude, without touching any order', async () => {
  const r = await lauf('ideen', '');
  assert.deepEqual(r.ideen, [{ world: 'energie', type: 'verbesserung', category: 'ui_ux', title: 'Ruhiger Start', description: 'Du siehst zuerst deine Übung.', reason: 'Kürzer.', impact: 5, effort: 3 }], r.aus);
  assert.match(r.ideenAuftrag, /- Alte Idee/);
  assert.deepEqual(r.status, []);
  assert.deepEqual(r.events, []);
  assert.ok(!r.aus.includes('Ruhiger'));
  const leer = await lauf('ideen', 'limit');
  assert.deepEqual(leer.ideen, [], leer.aus);
  assert.deepEqual(leer.status, []);
});
