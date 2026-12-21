import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/claim_check.dart';
import 'package:weltenbibliothek/services/month_review.dart';
import 'package:weltenbibliothek/services/spirit_diary.dart';

SpiritDiaryEntry _e(int month, int day, String tool, String text,
        [String note = '']) =>
    SpiritDiaryEntry(
      id: '$month$day$tool',
      when: DateTime(2026, month, day),
      tool: tool,
      text: text,
      note: note,
      delete: () async {},
    );

void main() {
  test('counts only the chosen month', () {
    final m = monthReview([
      _e(12, 1, 'Tarot', 'Der Narr, Die Kraft\nFrage: Und die Welt?'),
      _e(12, 1, 'Traum', 'Ein Haus am Wasser'),
      _e(12, 4, 'Tarot', 'Der Narr', 'Wasser beruhigt mich'),
      _e(11, 30, 'Tarot', 'Die Kraft'),
    ], DateTime(2026, 12));
    expect([m.entries, m.days, m.dreams], [3, 2, 1]);
    expect([m.card, m.cardCount], ['Der Narr', 2]);
    expect(m.words, ['Wasser']);
    expect(m.question, contains('Wasser'));
  });

  test('empty month', () {
    final m = monthReview([], DateTime(2026, 12));
    expect([m.entries, m.card, m.words], [0, null, isEmpty]);
  });

  test('side of a fact check', () {
    expect(verdictSide('Falsch'), -1);
    expect(verdictSide('Teilweise falsch'), 0);
    expect(verdictSide('Größtenteils falsch'), -1);
    expect(verdictSide('Richtig'), 1);
  });

  test('a verdict gets a neutral label and keeps its own words', () {
    expect(verdictLabel('Falsch'), 'Offiziell bestritten');
    expect(verdictLabel('Nicht belegt'), 'Offiziell bestritten');
    expect(verdictLabel('Unbewiesen'), 'Mehrere Versionen');
    expect(verdictLabel('Wahr'), 'Bestätigt');
    expect(verdictLabel('Gefälscht'), 'Nachgewiesene Fälschung');
    expect(verdictLabel('KI-Analyse'), 'KI-Analyse');
    expect(quellenlageZeile('Correctiv', 'Falsch', claim: 'Mondlandung'),
        'Offiziell bestritten. Correctiv schreibt: „Falsch“');
  });

  test('health dangers and hate keep the clear word', () {
    expect(verdictLabel('Falsch', claim: 'Bleichmittel heilt Krebs'), 'Falsch');
    expect(quellenlageZeile('dpa', 'Falsch', claim: 'Impfung macht krank'),
        'Geprüft von dpa: Falsch');
    expect(verdictLabel('Falsch', claim: 'Die Juden lenken alles'), 'Falsch');
  });
}
