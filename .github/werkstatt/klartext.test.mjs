import test from 'node:test';
import assert from 'node:assert/strict';
import * as k from './klartext.mjs';

test('areas have everyday names', () => {
  assert.equal(k.bereich('/r/lib/widgets/live/live_card.dart', '/r'), 'Livestream');
  assert.equal(k.bereich('lib/screens/energie/mond_screen.dart'), 'Welt Energie');
  assert.equal(k.bereich('workers/src/routes/chat.js'), 'Server');
  assert.equal(k.bereich('test_shots/werkstatt/auftrag_1_test.dart'), 'Vorschaubilder');
  assert.equal(k.bereich(''), 'App');
});

test('tool calls become short lines, internal files stay silent', () => {
  assert.equal(k.taetigkeit('Edit', { file_path: '/r/lib/widgets/live/a.dart' }, '/r').text, 'Ändert: Livestream');
  assert.equal(k.taetigkeit('Write', { file_path: '/r/.werkstatt/plan.json' }, '/r'), null);
  assert.equal(k.taetigkeit('Bash', { command: 'cd x && flutter test test_shots/werkstatt' }).text, 'Macht Vorschaubilder');
  assert.equal(k.taetigkeit('Bash', { command: 'ls' }), null);
  assert.equal(k.taetigkeit('Task', {}), null);
});

test('plain text keeps everyday sentences and drops technical ones', () => {
  assert.equal(k.klartext('Ich baue jetzt den Countdown ein.'), 'Ich baue jetzt den Countdown ein.');
  assert.equal(k.klartext('Ich ändere `live_card.dart`. Danach siehst du die Uhrzeit.'), 'Danach siehst du die Uhrzeit.');
  assert.equal(k.klartext('Jetzt lib/widgets/live anpassen'), '');
  assert.equal(k.klartext('LiveCard bekommt einen Timer.'), '');
  assert.equal(k.klartext('```dart\nfoo();\n```'), '');
  assert.equal(k.klartext('**Fertig:** Die Termine stehen um 18:30 Uhr bereit.'), 'Fertig. Die Termine stehen um 18:30 Uhr bereit.');
  assert.equal(k.klartext('Eins ist da. Zwei ist da. Drei ist da. Vier ist da.').split('. ').length, 3);
});

test('questions get options that contain the suggestion', () => {
  const q = k.saubereFragen([{ frage: 'Farbe?', vorschlag: 'Gold', optionen: ['Weiß', 'Grau'] }, { frage: '' }, 'x']);
  assert.deepEqual(q, [{ frage: 'Farbe?', vorschlag: 'Gold', optionen: ['Gold', 'Weiß', 'Grau'] }]);
  assert.deepEqual(k.saubereFragen([{ frage: 'A?', optionen: ['Ja', 'Nein'] }])[0].vorschlag, 'Ja');
  assert.deepEqual(k.saubereFragen('nein'), []);
});

test('steps, wishes, parts are cleaned', () => {
  const s = k.saubereSchritte(['Eins', { text: 'Zwei', status: 'done' }, { text: 'Drei', status: 'läuft' }, {}]);
  assert.deepEqual(s.map((x) => x.status), ['offen', 'fertig', 'laeuft']);
  assert.equal(k.bauFortschritt(s), 41);
  assert.equal(k.bauFortschritt([]), 25);
  assert.equal(k.saubereWuensche([{ wunsch: 'a', status: 'super' }])[0].status, 'offen');
  assert.deepEqual(k.saubereTeile([{ titel: 'nur einer', auftrag: 'x' }]), []);
  assert.deepEqual(k.saubereAenderungen([{ titel: 'x' }]), []);
});

test('a sentence without its beginning is not shown', () => {
  assert.equal(k.klartext('Alles erledigt. `.werkstatt/a.txt`: angelegt mit Birne.'), 'Alles erledigt.');
});

test('a nearly used subscription is announced, a fresh one is not', () => {
  const info = { status: 'allowed_warning', utilization: 0.96, resetsAt: 1797620400, rateLimitType: 'seven_day' };
  assert.match(k.abowarnung(info), /96 % vom Wochenlimit.*18\.12\. um 20:00 Uhr/);
  assert.equal(k.abolimit({ is_error: false, result: 'ok' }, info), null);
  assert.equal(k.abowarnung({ ...info, utilization: 0.5 }), '');
  assert.equal(k.abowarnung(null), '');
});

test('subscription limit gives a restart time, other errors do not', () => {
  const now = new Date('2026-12-13T12:00:00Z');
  const at = now.getTime() / 1000 + 7200;
  assert.equal(k.abolimit({ is_error: true, result: "You've hit your limit" }, { status: 'rejected', resetsAt: at }, now).toISOString(), '2026-12-13T14:02:00.000Z');
  assert.equal(k.abolimit({ is_error: true, result: 'Claude usage limit reached' }, null, now).toISOString(), '2026-12-13T13:00:00.000Z');
  assert.equal(k.abolimit({ is_error: true, result: 'boom' }, { status: 'allowed' }, now), null);
  assert.equal(k.abolimit({ is_error: false, result: 'limit reached' }, null, now), null);
});
