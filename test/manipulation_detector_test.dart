import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/lehre/lehre_katalog.dart';
import 'package:weltenbibliothek/services/manipulation_detector.dart';

Set<String> ids(String text) =>
    detectManipulation(text).findings.map((f) => f.technique.id).toSet();

void main() {
  test('a typical scam message shows several techniques', () {
    const text = 'Ihr Konto wurde GESPERRT!!! Bestätigen Sie sofort Ihre '
        'Daten, sonst droht eine Mahnung. Nur noch heute möglich.';
    final r = detectManipulation(text);
    final found = r.findings.map((f) => f.technique.id).toSet();
    expect(found, containsAll(['angst', 'zeitdruck']));
    expect(r.level, PressureLevel.some);
  });

  test('a shop advert with fake scarcity and anchor', () {
    expect(
      ids('Nur noch 2 Stück! 14 Personen sehen sich das gerade an. '
          'Statt 199 € jetzt nur 49 € – 75 % Rabatt. Experten empfehlen es.'),
      containsAll(['knappheit', 'anker', 'autoritaet']),
    );
  });

  test('a calm, factual text has no findings', () {
    final r = detectManipulation(
        'Die Bibliothek ist dienstags von 10 bis 18 Uhr geöffnet. '
        'Bücher können drei Wochen ausgeliehen werden.');
    expect(r.findings, isEmpty);
    expect(r.level, PressureLevel.none);
  });

  test('a single "immer" is normal, many absolutes are a sign', () {
    expect(ids('Ich gehe immer dienstags schwimmen.'),
        isNot(contains('schwarzweiss')));
    expect(
      ids('Die immer gleichen Leute lügen immer. Niemand sagt die Wahrheit, '
          'keiner traut sich, und das ist 100 % sicher.'),
      contains('schwarzweiss'),
    );
  });

  test('words that only start the same are not counted', () {
    // "immerhin" is not "immer", "niemandsland" not "niemand".
    expect(ids('Immerhin. Niemandsland. Keinerlei.'), isEmpty);
  });

  test('each place points at the words in the text', () {
    const text = 'Hallo! Nur noch heute gilt das Angebot.';
    final r = detectManipulation(text);
    final hit = r.findings.single.hits.single;
    expect(text.substring(hit.start, hit.end), 'Nur noch heute');
  });

  test('repeating a long word three times counts as hammering it in', () {
    expect(
      ids('Freiheit ist alles. Ohne Freiheit nichts. Kämpft für Freiheit.'),
      contains('wiederholung'),
    );
  });

  test('marks never overlap and stay sorted', () {
    final r = detectManipulation(
        'Sofort! Nur noch heute! Gratis Gutschein, garantiert ohne Risiko.');
    final m = r.marks;
    for (var i = 1; i < m.length; i++) {
      expect(m[i].hit.start, greaterThanOrEqualTo(m[i - 1].hit.end));
    }
  });

  test('every lesson link exists and fits its title', () {
    for (final t in techniques) {
      expect(t.lessons, isNotEmpty, reason: t.id);
      for (final l in t.lessons) {
        final lehre = alleLehren.where((x) => x.id == l.lehreId);
        expect(lehre, hasLength(1), reason: '${t.id} → ${l.lehreId}');
        final lessons = lehre.single.lessons;
        expect(l.index, lessThan(lessons.length), reason: t.id);
        expect(lessons[l.index].title.toLowerCase(),
            contains(l.titleHint.toLowerCase()),
            reason: '${t.id} → ${l.lehreId}[${l.index}]');
      }
    }
  });

  test('ids are unique and the worker knows the same ones', () {
    final own = techniques.map((t) => t.id).toList();
    expect(own.toSet(), hasLength(own.length));
    final js =
        File('workers/src/routes/vorhang_detector.js').readAsStringSync();
    for (final id in own) {
      expect(js, contains('  $id: '), reason: id);
    }
    expect(RegExp(r"^  [a-z]+: '", multiLine: true).allMatches(js).length,
        own.length);
  });

  test('AI findings need a known id and a quote from the text', () {
    const text = 'Wir normalen Leute gegen die da oben. Fakt ist: es reicht.';
    final ai = aiFindings(text, [
      {'id': 'wirgegendie', 'quote': 'die  da  oben', 'reason': 'Feindbild'},
      {'id': 'gibtsnicht', 'quote': 'die da oben'},
      {'id': 'angst', 'quote': 'nicht im Text'},
      'Unsinn',
    ]);
    expect(ai, hasLength(1));
    final h = ai.single.hits.single;
    expect(text.substring(h.start, h.end), 'die da oben');
    expect(ai.single.fromAi, isTrue);
    expect(ai.single.reason, 'Feindbild');
  });

  test('merging AI results keeps the word places', () {
    const text = 'Nur noch heute! Alle anderen haben schon gekauft.';
    final own = detectManipulation(text);
    final merged = own.withAi(aiFindings(text, [
      {'id': 'zeitdruck', 'quote': 'Nur noch heute', 'reason': 'Eile'},
      {'id': 'verdrehen', 'quote': 'schon gekauft', 'reason': 'x'},
    ]));
    final z = merged.findings.firstWhere((f) => f.technique.id == 'zeitdruck');
    expect(z.hits, hasLength(1));
    expect(z.fromAi, isFalse);
    expect(z.reason, 'Eile');
    expect(
        merged.findings.any((f) => f.technique.id == 'verdrehen' && f.fromAi),
        isTrue);
  });

  test('very long texts are cut, not refused', () {
    final r = detectManipulation('sofort ' * 2000);
    expect(r.text.length, maxDetectorText);
  });
}
