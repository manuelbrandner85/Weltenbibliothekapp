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
    expect(verdictSide('Richtig'), 1);
  });
}
