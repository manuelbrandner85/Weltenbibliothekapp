// The Werkstatt run: node bau.mjs with MODE = plan | build | frage | ideen.
// Drives Claude like the Claude app does: live diary, ticked steps, pictures
// while building, messages in between, questions without losing the thread,
// up to three repair rounds. Claude always works first; when the subscription
// is used up or Claude is away, a free model takes over (ersatz.mjs), and only
// when that is not there either the order pauses.
// Only this script holds the keys. Claude itself cannot push or reach the
// database (see claude.mjs).
import fs from 'node:fs';
import path from 'node:path';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { Sitzung, umgebung } from './claude.mjs';
import { starteErsatz } from './ersatz.mjs';
import { baueHuelle } from './huelle.mjs';
import * as k from './klartext.mjs';
import * as db from './lib.mjs';
import * as p from './prompts.mjs';

const { ISSUE, REPO, melde, setRow } = db;
const MODE = process.env.MODE || 'build';
const BRANCH = `claude/werkstatt-${ISSUE}`;
const HIER = path.dirname(new URL(import.meta.url).pathname.replace(/^\/([A-Za-z]:)/, '$1'));
const CWD = process.cwd();
const BEFEHL = process.env.WERKSTATT_CLAUDE ? JSON.parse(process.env.WERKSTATT_CLAUDE) : undefined;
const START = Date.now();
const FRIST = START + Number(process.env.FRIST_MIN || 200) * 60_000;
const WARTEN_MS = Number(process.env.WARTEN_MS || 15 * 60_000);
const TAKT = Number(process.env.TAKT_MS || 3000);
const HUELLE = baueHuelle(CWD, HIER);
const exec = promisify(execFile);
const schlaf = (ms) => new Promise((r) => setTimeout(r, ms));

/** Ends the run in an orderly way; the text is for the admin. */
class Halt extends Error {
  constructor(art, text = '', bis = null) { super(art); this.art = art; this.text = text; this.bis = bis; }
}

const lies = (datei) => { try { return fs.readFileSync(`.werkstatt/${datei}`, 'utf8'); } catch (_) { return ''; } };
const json = (datei) => { try { return JSON.parse(lies(datei)); } catch (_) { return null; } };
const weg = (datei) => fs.rmSync(`.werkstatt/${datei}`, { force: true });

async function git(...args) {
  const { stdout } = await exec('git', args, { cwd: CWD, maxBuffer: 64 * 1024 * 1024 });
  return stdout.trim();
}
const gitOk = (...args) => git(...args).then(() => true, () => false);

/** Runs code of the order: in the closed room and without any key. */
function fremd(befehl, args, o = {}) {
  const { CLAUDE_CODE_OAUTH_TOKEN: _abo, ...env } = umgebung(process.env);
  const [prog, ...vorn] = [...(HUELLE || []), befehl];
  return exec(prog, [...vorn, ...args], { cwd: CWD, maxBuffer: 64 * 1024 * 1024, env, ...o });
}

// ── Live: diary, steps, pictures, messages ──────────────────────────────

let aktiv = null; // running session
let letzteZeile = '';
let letzteTat = '';
let letzteTatZeit = 0;
let schritteRoh = '';
let schritte = [];
let puls = 0;
const gesehen = new Map(); // file -> last uploaded state
const bilder = new Map(); // key -> {name, path, vorher, groesse}

function text(roh) {
  const t = k.klartext(roh);
  if (!t || t === letzteZeile) return;
  letzteZeile = t;
  melde('claude', t);
}

function tat(name, input) {
  const a = k.taetigkeit(name, input, CWD.replace(/\\/g, '/'));
  if (!a || (a.text === letzteTat && Date.now() - letzteTatZeit < 120_000)) return;
  letzteTat = a.text;
  letzteTatZeit = Date.now();
  melde('aktiv', a.text, a.detail);
}

async function schritteZeigen() {
  const roh = lies('schritte.json');
  if (!roh || roh === schritteRoh) return;
  let neu;
  try { neu = k.saubereSchritte(JSON.parse(roh)); } catch (_) { return; } // half-written file
  if (!neu.length) return;
  schritteRoh = roh;
  schritte = neu;
  const jetzt = neu.find((s) => s.status === 'laeuft');
  await setRow({ steps: neu, ...(phase === 'bau' ? { progress: k.bauFortschritt(neu), step: jetzt ? jetzt.text : 'Claude baut' } : {}) });
}

async function bilderZeigen() {
  const dir = 'build/shots/werkstatt';
  if (!fs.existsSync(dir)) return;
  let neu = false;
  let vorher = null;
  for (const f of fs.readdirSync(dir).filter((x) => /^[a-z0-9_]{1,60}\.png$/.test(x)).sort().slice(0, 12)) {
    const datei = path.join(dir, f);
    const st = fs.statSync(datei);
    if (Date.now() - st.mtimeMs < 1500) continue; // still being written
    const marke = `${st.mtimeMs}:${st.size}`;
    const name = f.replace(/\.png$/, '');
    if (gesehen.get(f) === marke) continue;
    gesehen.set(f, marke);
    if (vorher === null) vorher = await nochAlt();
    const ziel = `${ISSUE}/shots/${Date.now()}/${f}`;
    if (!(await db.upload(ziel, fs.readFileSync(datei), 'image/png'))) continue;
    if (vorher) await melde('bild', `So sieht es heute aus: ${name.replace(/_/g, ' ')}`, ziel);
    else await melde('bild', name.replace(/_/g, ' '), ziel);
    bilder.set(`${vorher ? 'v' : 'n'}:${name}`, { name: name.replace(/_/g, ' '), path: ziel, vorher });
    neu = true;
  }
  if (neu) await setRow({ shots: [...bilder.values()] });
}
/** True while nothing under lib/ differs from what users have today. */
async function nochAlt() {
  return (await gitOk('diff', '--quiet', 'origin/main', '--', 'lib')) &&
    !(await git('status', '--porcelain', '--', 'lib').catch(() => 'x'));
}

async function nachrichtenHolen() {
  if (!aktiv?.arbeitet) return;
  const neu = await db.ungelesen('nachricht');
  for (const n of neu) {
    if (!aktiv?.nachreichen(p.nachricht(n.text))) return;
    await db.alsGelesen([n.id]);
  }
}

let laufend = false;
async function takt() {
  if (laufend) return;
  laufend = true;
  try {
    await schritteZeigen();
    await bilderZeigen();
    await nachrichtenHolen();
    if (Date.now() - puls > 45_000) {
      puls = Date.now();
      await setRow({ heartbeat_at: new Date().toISOString() });
    }
    if (Date.now() > FRIST && aktiv) aktiv.abbrechen();
  } catch (e) {
    console.log(`takt: ${e.message}`);
  } finally {
    laufend = false;
  }
}

let phase = '';
let geprueft = ''; // commit the last full check saw
async function abschnitt(name, patch, zeile) {
  phase = name;
  console.log(`Abschnitt: ${name}`);
  await setRow(patch);
  if (zeile) await melde('phase', zeile);
}

// ── Talking to Claude ───────────────────────────────────────────────────

let ersatz = null; // the running stand-in
let claudeAb = 0; // until then Claude is known to be away

function sitzung(art, still = false) {
  return new Sitzung({
    art, cwd: CWD, befehl: BEFEHL, huelle: HUELLE || [], ruhe: process.env.RUHE_MS ? Number(process.env.RUHE_MS) : undefined,
    ...(!still && { beiText: text, beiWerkzeug: tat }),
  }, ersatz && Date.now() < claudeAb ? ersatz.env : null);
}

async function holeErsatz() {
  if (ersatz) return true;
  // Free models are strangers: they only work inside the closed room.
  if (!HUELLE) { console.log('Ersatz: keine Huelle'); return false; }
  try {
    ersatz = await starteErsatz({
      modelle: process.env.WERKSTATT_ERSATZ ? JSON.parse(process.env.WERKSTATT_ERSATZ) : undefined,
      beiWechsel: (n) => { if (MODE !== 'frage') melde('phase', `Jetzt arbeitet die kostenlose KI ${n}. Sie ist langsamer als Claude.`); },
    });
  } catch (e) {
    console.log(`Ersatz: ${e.message}`);
  }
  return !!ersatz;
}

/** One turn. Claude first; if that cannot work, the stand-in does the same task. */
async function zug(s, prompt) {
  let r = await s.sende(prompt);
  if (Date.now() > FRIST) return { r };
  let bis = k.abolimit(r, s.limit);
  let weg = s.ersatz ? !!r.is_error : !!bis || k.nichtErreichbar(r);
  if (weg && !s.ersatz) {
    claudeAb = bis ? bis.getTime() : Date.now() + 30 * 60_000;
    if (await holeErsatz()) {
      const ab = bis ? `Dein Claude-Kontingent ist aufgebraucht (neu: ${k.uhrzeit(bis)}).` : 'Claude ist gerade nicht erreichbar.';
      if (MODE !== 'frage') await melde('phase', `${ab} Eine kostenlose KI übernimmt, ab dem nächsten Abschnitt danach wieder Claude.`);
      s.wechsle(ersatz.env);
      r = await s.sende(p.uebernahme(s.auftrag, prompt));
      weg = !!r.is_error;
    }
  }
  if (weg) bis = new Date(Math.min(Math.max(claudeAb, Date.now() + 10 * 60_000), Date.now() + 60 * 60_000));
  return { r, weg, bis };
}

let gewarnt = false;
async function frage(s, prompt) {
  aktiv = s;
  const { r, weg, bis } = await zug(s, prompt);
  aktiv = null;
  if (Date.now() > FRIST) throw new Halt('zeit');
  if (weg) throw new Halt('limit', '', bis);
  const warnung = gewarnt ? '' : k.abowarnung(s.limit);
  if (warnung) { gewarnt = true; await melde('phase', warnung); }
  if (r.is_error && r.beendet) throw new Halt('fehler', 'Claude ist unterwegs stehen geblieben. Was schon fertig war, ist gesichert.');
  return r;
}

// ── Git: only this script pushes, and only to the work branch ───────────

async function sichern() {
  await git('add', '-A').catch(() => {});
  await git('reset', '-q', '--', '.claude', '.github').catch(() => {});
  if (!(await gitOk('diff', '--cached', '--quiet'))) await git('commit', '-q', '-m', 'chore(werkstatt): save progress');
  const auth = Buffer.from(`x-access-token:${process.env.GIT_TOKEN || ''}`).toString('base64');
  const ok = await gitOk('-c', `http.https://github.com/.extraheader=AUTHORIZATION: basic ${auth}`,
    'push', '-q', '--force-with-lease', 'origin', `HEAD:refs/heads/${BRANCH}`);
  if (!ok) throw new Halt('fehler', 'Der Zwischenstand konnte nicht gesichert werden. Bitte „Nochmal“ tippen.');
  const handover = lies('uebergabe.md').slice(0, 8000);
  await setRow({ branch: BRANCH, ...(handover ? { handover } : {}), ...(schritte.length ? { steps: schritte } : {}) });
}

async function vorschauBilder() {
  const tests = fs.existsSync('test_shots/werkstatt') &&
    fs.readdirSync('test_shots/werkstatt').some((f) => f.startsWith(`auftrag_${ISSUE}`) && f.endsWith('_test.dart'));
  if (!tests) return;
  await fremd('flutter', ['test', `test_shots/werkstatt/auftrag_${ISSUE}_test.dart`], { timeout: 10 * 60_000 }).catch(() => {});
}

/** Runs all checks. Returns {gruen, checks}. */
async function pruefung() {
  fs.rmSync('build/shots/werkstatt', { recursive: true, force: true });
  weg('fehler.log');
  await fremd('bash', [path.join(HIER, 'gate.sh')]).catch(() => {});
  const checks = json('checks.json') || {};
  const werte = Object.values(checks);
  return { checks, gruen: werte.length > 0 && werte.every((v) => v === 'ok' || v === 'übersprungen') };
}

const NAMEN = { records: 'Schreibweise', icons: 'Symbole', analyze: 'Code', tests: 'Tests', web: 'Testbau', shots: 'Vorschaubilder', android: 'Android-Bau', worker: 'Server' };

// ── Plan ────────────────────────────────────────────────────────────────

async function planen() {
  await abschnitt('plan', {}, 'Ich lese mich in deinen Auftrag ein.');
  const s = sitzung('planen');
  await frage(s, p.plan());
  let d = json('plan.json');
  if (!d) {
    await frage(s, 'Die Datei .werkstatt/plan.json fehlt oder ist kein gültiges JSON. Schreibe sie jetzt richtig.');
    d = json('plan.json');
  }
  s.schliessen();
  const summe = k.ohneMarkup(d?.zusammenfassung, 1200);
  if (!summe) throw new Halt('fehler', 'Es ist kein Plan entstanden. Beschreibe den Auftrag bitte etwas genauer und tippe „Nochmal“.');
  const liste = (v, n) => (Array.isArray(v) ? v : []).map((x) => k.ohneMarkup(x, 300)).filter(Boolean).slice(0, n);
  const steps = k.saubereSchritte(d.schritte);
  const wishes = k.saubereWuensche(d.wuensche).map((w) => ({ ...w, status: 'offen' }));
  const questions = k.saubereFragen(d.fragen);
  const parts = k.saubereTeile(d.teile);
  const achtung = liste(d.achtung, 6);
  const plan = [
    summe, '',
    ...(d.gibt_es_schon ? ['## Das gibt es schon', k.ohneMarkup(d.gibt_es_schon, 600), ''] : []),
    '## So gehe ich vor', ...steps.map((x) => `- ${x.text}`), '',
    ...(achtung.length ? ['## Darauf achte ich', ...achtung.map((x) => `- ${x}`), ''] : []),
    d.neue_app_version_noetig ? 'Dafür ist eine neue App-Version nötig.' : 'Kommt als Update von selbst auf die Handys.',
  ].join('\n');
  await db.comment(['<!-- werkstatt-plan -->', '## Plan', '', plan, '',
    '## Wünsche', ...wishes.map((w) => `- ${w.wunsch}`), '',
    '## Technik', ...liste(d.technik, 25).map((t) => `- ${t}`)].join('\n'));
  await setRow({
    plan, steps, wishes, questions, parts, status: 'awaiting_answers', progress: 15,
    step: questions.length ? 'Der Plan ist fertig. Ich habe noch Fragen.' : 'Der Plan ist fertig und wartet auf dein Ja.',
  });
  await melde('phase', 'Der Plan ist fertig. Schau ihn dir an und sag Ja.');
  await db.handy('Werkstatt: Plan fertig', questions.length ? 'Claude hat noch Fragen an dich.' : 'Schau ihn dir an und gib ihn frei.');
}

// ── Build ───────────────────────────────────────────────────────────────

/** Asks the admin and waits a while, so Claude keeps the thread. */
async function rueckfragen(s) {
  for (let runde = 0; runde < 5; runde++) {
    const questions = k.saubereFragen(json('fragen.json'));
    weg('fragen.json');
    if (!questions.length) return;
    await sichern();
    const vorher = (await db.getRow())?.answers?.length || 0;
    await setRow({ questions, status: 'awaiting_answers', step: 'Claude hat eine Frage an dich', warte_bis: new Date(Date.now() + WARTEN_MS).toISOString() });
    await melde('phase', questions.length > 1 ? 'Ich habe Fragen an dich.' : 'Ich habe eine Frage an dich.');
    await db.handy('Werkstatt: Frage an dich', questions[0].frage);
    const bis = Date.now() + WARTEN_MS;
    let row = null;
    const da = (r) => r && r.status === 'building' && (r.answers?.length || 0) >= vorher;
    while (Date.now() < bis && !da(row)) { await schlaf(TAKT); row = await db.getRow(); if (row?.status === 'cancelled') throw new Halt('stopp'); }
    await setRow({ warte_bis: null });
    if (!da(row)) { await schlaf(Math.min(TAKT, 2000)); row = await db.getRow(); }
    if (!da(row)) throw new Halt('wartet');
    const liste = (row.answers || []).slice(vorher);
    const hinweise = await db.ungelesen('nachricht');
    await db.alsGelesen(hinweise.map((h) => h.id));
    await abschnitt('bau', { status: 'building' }, 'Danke, ich mache weiter.');
    await frage(s, p.antworten(liste, hinweise.map((h) => h.text).join('\n')));
  }
}

async function bauen() {
  const row = await db.getRow();
  for (const b of Array.isArray(row?.shots) ? row.shots : []) if (b?.vorher) bilder.set(`v:${String(b.name).replace(/ /g, '_')}`, b);
  if (!fs.existsSync('.werkstatt/wuensche.json') && row?.description) {
    fs.writeFileSync('.werkstatt/wuensche.json', JSON.stringify([k.ohneMarkup(row.description, 240)]));
  }
  await abschnitt('bau', { status: 'building' }, row?.handover ? 'Ich mache dort weiter, wo ich aufgehört habe.' : 'Los geht es, ich fange an zu bauen.');
  const s = sitzung('bauen');
  let auftrag = p.bauen(ISSUE);
  const wartend = await db.ungelesen('nachricht');
  if (wartend.length) {
    auftrag += `\n\n${wartend.map((n) => p.nachricht(n.text)).join('\n')}`;
    await db.alsGelesen(wartend.map((n) => n.id));
  }
  await frage(s, auftrag);
  await rueckfragen(s);
  await sichern();
  if (await gitOk('diff', '--quiet', 'origin/main...HEAD')) {
    const grund = k.klartext(s.letzterText) || 'Beschreibe bitte genauer, was anders werden soll.';
    throw new Halt('fehler', `Claude hat nichts geändert. ${grund}`);
  }

  await abschnitt('pruefen', { progress: 66, step: 'Eine zweite Prüfung schaut sich alles an' }, 'Fertig gebaut. Jetzt sieht eine zweite, unabhängige Prüfung alles durch.');
  await vorschauBilder();
  const zwei = sitzung('bauen');
  await frage(zwei, p.pruefen(ISSUE));
  await sichern();
  let bericht = json('bericht.json');
  const luecken = k.saubereWuensche(bericht?.wuensche).filter((w) => w.status !== 'erledigt');
  if (luecken.length) {
    await abschnitt('bau2', { progress: 72, step: 'Claude ergänzt, was noch fehlt' }, 'Die Prüfung hat noch etwas gefunden. Das ergänze ich jetzt.');
    await frage(s, p.offen(luecken));
    await rueckfragen(s);
    await sichern();
  }

  let g;
  let versuch = 0;
  for (;;) {
    await abschnitt('test', { status: 'checking', progress: 78 + versuch * 4, step: 'Alle Tests laufen, das dauert etwa 10 Minuten' }, versuch ? 'Ich teste alles noch einmal.' : 'Jetzt laufen alle Tests.');
    geprueft = await git('rev-parse', 'HEAD');
    g = await pruefung();
    await setRow({ checks: g.checks });
    if (g.gruen) {
      const spaet = await db.ungelesen('nachricht');
      if (!spaet.length || versuch >= 3) break;
      await abschnitt('bau2', { status: 'building', step: 'Claude liest deine Nachricht' });
      await db.alsGelesen(spaet.map((n) => n.id));
      await frage(s, spaet.map((n) => p.nachricht(n.text)).join('\n'));
      await rueckfragen(s);
      const stand = await git('rev-parse', 'HEAD');
      const sauber = !(await git('status', '--porcelain'));
      await sichern();
      if (sauber && stand === geprueft) break;
      versuch++;
      continue;
    }
    if (versuch >= 3) break;
    versuch++;
    const rot = Object.entries(g.checks).filter(([, v]) => v === 'rot').map(([n]) => NAMEN[n] || n);
    await abschnitt('bau2', { status: 'building', step: `Claude behebt Fehler (Versuch ${versuch} von 3)` }, `Da stimmt noch etwas nicht: ${rot.join(', ') || 'Prüfung'}. Ich behebe es.`);
    await frage(s, p.reparieren(versuch));
    await sichern();
  }
  s.schliessen();

  if (g.gruen) {
    await abschnitt('bericht', { progress: 95, step: 'Claude schreibt auf, was sich geändert hat' });
    if (luecken.length || versuch || !bericht) {
      await frage(zwei, p.berichtNeu()).catch((e) => { if (e.art === 'zeit') throw e; });
      bericht = json('bericht.json') || bericht;
      await git('checkout', '-q', '--', '.').catch(() => {});
    }
  }
  zwei.schliessen();
  await abschliessen(g, bericht);
}

async function abschliessen(g, bericht) {
  await bilderZeigen();
  const changes = k.saubereAenderungen(bericht?.aenderungen);
  const wishes = k.saubereWuensche(bericht?.wuensche);
  const regel = k.ohneMarkup(json('regel.json')?.regel, 300).replace(/\n/g, ' ');
  const row = await db.getRow();
  const extra = {
    checks: g.checks, shots: [...bilder.values()], questions: [], attempts: 0,
    ...(changes.length ? { changes } : {}), ...(wishes.length ? { wishes } : {}),
    ...(regel ? { rule_suggestion: regel } : {}),
  };
  if (!g.gruen) {
    const rot = Object.entries(g.checks).filter(([, v]) => v === 'rot').map(([n]) => NAMEN[n] || n);
    await setRow(extra);
    throw new Halt('fehler', `Auch nach drei Versuchen stimmt noch etwas nicht: ${rot.join(', ') || 'Prüfung'}. Es geht nicht live. Mit „Nachbessern“ oder „Nochmal“ geht es weiter.`);
  }
  const body = [`Closes #${ISSUE}`, '', 'Gebaut von der Werkstatt. Geht erst live, wenn in der App "Live bringen" gedrückt wird.', '',
    ...changes.map((c) => `- **${c.titel}**: ${c.jetzt}`), '', '| Prüfung | Ergebnis |', '|---|---|',
    ...Object.entries(g.checks).map(([n, v]) => `| ${NAMEN[n] || n} | ${v} |`)].join('\n');
  const offenePrs = await db.gh('GET', `/repos/${REPO}/pulls?state=open&head=${REPO.split('/')[0]}:${encodeURIComponent(BRANCH)}`);
  let pr = Array.isArray(offenePrs) && offenePrs.length ? offenePrs[0] : null;
  if (pr) await db.gh('PATCH', `/repos/${REPO}/pulls/${pr.number}`, { body });
  else pr = await db.gh('POST', `/repos/${REPO}/pulls`, { title: `[Werkstatt] ${String(row?.title || `Auftrag ${ISSUE}`).slice(0, 120)}`, head: BRANCH, base: 'main', body });
  await setRow({ ...extra, status: 'ready', progress: 100, step: 'Fertig. Schau es dir an und bring es live.', pr_number: pr.number, pr_url: pr.html_url, error: null });
  const fehlt = wishes.filter((w) => w.status !== 'erledigt').length;
  await melde('phase', fehlt ? `Fertig. ${fehlt === 1 ? 'Ein Wunsch ist' : `${fehlt} Wünsche sind`} nicht ganz erfüllt, der Grund steht dabei.` : 'Fertig. Alle Wünsche sind erfüllt und geprüft.');
  await db.handy('Werkstatt: Vorschau bereit', String(row?.title || 'Dein Auftrag ist fertig gebaut.').slice(0, 140));
}

// ── Question afterwards ─────────────────────────────────────────────────

async function nachfrage() {
  const offeneFragen = await db.ungelesen('frage');
  if (!offeneFragen.length) return;
  const diff = await git('diff', '--stat', '--patch', 'origin/main...HEAD', '--', 'lib', 'workers', 'supabase').catch(() => '');
  fs.writeFileSync('.werkstatt/aenderungen.diff', diff.slice(0, 400_000));
  phase = 'frage';
  const s = sitzung('lesen', true);
  const { r, weg, bis } = await zug(s, p.frage(offeneFragen.map((f) => f.text)));
  s.schliessen();
  await db.alsGelesen(offeneFragen.map((f) => f.id));
  if (weg) return melde('antwort', `Claude und die kostenlosen KIs sind gerade nicht erreichbar. Frag mich nach ${k.uhrzeit(bis)} noch einmal.`);
  await melde('antwort', r.is_error ? 'Das konnte ich gerade nicht beantworten. Bitte frag noch einmal.' : k.ohneMarkup(r.result || s.letzterText));
}

// ── Ideas: a stock written by Claude, shown by "Generieren" in the app ──

async function ideen() {
  const s = sitzung('planen', true);
  const r = await s.sende(p.ideen(await db.bekannteTitel()));
  s.schliessen();
  // Without Claude there is nothing to do: the worker asks the free AIs itself.
  const liste = r.is_error ? [] : k.saubereIdeen(json('ideen.json')?.suggestions);
  console.log(`Ideen: ${liste.length}`);
  if (liste.length) await db.neueIdeen(liste);
}

// ── Run ─────────────────────────────────────────────────────────────────

async function halten(h) {
  aktiv?.abbrechen();
  aktiv = null;
  if (h.art === 'stopp') return;
  if (MODE === 'build' && h.art !== 'wartet') await sichern().catch(() => {});
  if (h.art === 'wartet') return; // the question stays open in the app
  const row = await db.getRow();
  if (row?.status === 'cancelled') return;
  const mal = Number(row?.attempts || 0) + 1;
  if (h.art === 'limit') {
    await setRow({ status: 'paused', resume_at: h.bis.toISOString(), step: `Gerade ist keine KI frei. Es geht von selbst weiter: ${k.uhrzeit(h.bis)}.` });
    await melde('phase', `Claude und die kostenlosen KIs sind gerade nicht verfügbar. Alles ist gesichert. Es geht von selbst weiter: ${k.uhrzeit(h.bis)}.`);
    await db.handy('Werkstatt: Pause', `Gerade ist keine KI frei. Weiter geht es von selbst: ${k.uhrzeit(h.bis)}.`);
    return;
  }
  if (h.art === 'zeit' && mal <= 3) {
    await setRow({ status: 'paused', attempts: mal, resume_at: new Date().toISOString(), step: 'Der Auftrag ist groß. Gleich geht es weiter.' });
    await melde('phase', 'Das ist ein großer Auftrag. Ich habe alles gesichert und mache gleich weiter.');
    return;
  }
  const error = h.text || 'Der Auftrag dauert zu lange. Teile ihn bitte in kleinere Aufträge auf.';
  await setRow({ status: 'failed', step: null, error });
  await melde('fehler', error);
  await db.handy('Werkstatt: braucht dich', error.slice(0, 160));
}

const uhr = MODE === 'ideen' ? null : setInterval(takt, TAKT);
try {
  if (MODE === 'plan') await planen();
  else if (MODE === 'frage') await nachfrage();
  else if (MODE === 'ideen') await ideen();
  else await bauen();
  if (MODE !== 'ideen') await takt();
} catch (e) {
  if (!(e instanceof Halt)) console.log(`::error::${e.message}`);
  if (MODE === 'frage') await melde('antwort', 'Das konnte ich gerade nicht beantworten. Bitte frag noch einmal.');
  else if (MODE !== 'ideen') await halten(e instanceof Halt ? e : new Halt('fehler', 'Unterwegs ist etwas schiefgegangen. Was schon fertig war, ist gesichert. Tippe „Nochmal“, dann geht es dort weiter.'));
} finally {
  clearInterval(uhr);
  ersatz?.schliessen();
  await melde('', '');
}
process.exit(0);
