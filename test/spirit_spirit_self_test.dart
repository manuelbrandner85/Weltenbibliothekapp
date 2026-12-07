import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/services/meditation_stats.dart';
import 'package:weltenbibliothek/services/spirit_calculations/gematria_meaning.dart';
import 'package:weltenbibliothek/services/spirit_self.dart';

EnergieProfile _profile(DateTime birth, {String? time}) => EnergieProfile(
      username: 'tester',
      firstName: 'Anna',
      lastName: 'Schmidt',
      birthDate: birth,
      birthPlace: 'Wien',
      birthTime: time,
      birthTimeUnknown: time == null,
      birthLatitude: 48.2,
      birthLongitude: 16.37,
    );

String _scan(List<double> values) => jsonEncode({
      'ts': '2026-12-01T10:00:00.000',
      'scores': {for (var i = 0; i < values.length; i++) 'c$i': values[i]},
    });

void main() {
  test('Tage in Folge: heute darf noch fehlen, eine Lücke nicht', () {
    final now = DateTime(2026, 12, 7, 9);
    DateTime ago(int d) => DateTime(2026, 12, 7 - d, 20);
    expect(daysInARow([], now), 0);
    expect(daysInARow([ago(0), ago(0), ago(1)], now), 2);
    expect(daysInARow([ago(1), ago(2), ago(4)], now), 2);
    expect(daysInARow([ago(2), ago(3)], now), 0);
  });

  test('Chakra-Scan: schwächstes Chakra kommt aus den echten Werten', () {
    final scan = parseChakraScan(_scan([.5, .6, .2, .9, .7, .6, .5]))!;
    expect(scan.weakest, 3);
    expect(scan.strongest, 4);
    expect(scan.meaning, contains('20 von 100'));
    expect(parseChakraScan(_scan([.5, .6])), isNull);
    expect(parseChakraScan('kaputt'), isNull);
  });

  test('Jedes Chakra hat Hilfe, nur die Krone kein Mantra', () {
    for (var n = 1; n <= 7; n++) {
      final help = ChakraHelp(n);
      expect(help.mantra, n == 7 ? isNull : isNotNull, reason: '$n');
      expect(help.today, contains(help.affirmation));
    }
    expect(ChakraHelp(1).mantra, 'LAM');
  });

  test('Archetyp: kaputte Werte ergeben kein Ergebnis', () {
    expect(parseArchetypeResult(null), isNull);
    expect(parseArchetypeResult('{"tied":[]}'), isNull);
    expect(parseArchetypeResult('{"tied":[12]}'), isNull);
    final r = parseArchetypeResult('{"tied":[2,5],"at":null}')!;
    expect(r.name, contains(' und '));
    final all = [
      for (var i = 0; i < 12; i++) ArchetypeResult([i], null)
    ];
    expect(all.map((r) => r.number).toSet(), hasLength(12));
    expect(all.every((r) => r.affirmation.isNotEmpty), isTrue);
  });

  test('Sternzeichen: ohne Geburtszeit nur nennen, was sicher ist', () {
    // The moon changes its sign every two to three days.
    final days = [
      for (var d = 1; d <= 27; d++)
        birthSigns(_profile(DateTime(1990, 6, d)), 'moon').length,
    ];
    expect(days.where((n) => n == 2).length, inInclusiveRange(9, 14));
    expect(days.every((n) => n == 1 || n == 2), isTrue);
    expect(birthSigns(_profile(DateTime(1990, 6, 10), time: '12:00'), 'sun'),
        ['Zwillinge']);
  });

  test('Persönliches Jahr kennt Meisterzahlen', () {
    expect(personalYearText(11), personalYearText(2));
    expect(personalYearStep(22), personalYearStep(4));
  });

  test('Grundzahl ist die Quersumme bis 1 bis 9', () {
    expect(
        [0, 9, 10, 18, 29, 33, 512].map(gematriaDigit), [0, 9, 1, 9, 2, 6, 8]);
  });

  test('Wörter mit gleichem Wert sind echte Treffer', () {
    expect(sameValueWords(33), contains('Liebe'));
    expect(sameValueWords(1), isEmpty);
    expect(wordMatchText(33), startsWith('Denselben Wert 33'));
    expect(wordMatchText(400), contains('Dieselbe Grundzahl 4'));
  });

  test('Namensvergleich zählt, statt Prozente zu erfinden', () {
    final same = NamePair('Anna', 'Nana');
    expect(same.difference, 0);
    expect(same.letters, ['A', 'N']);
    expect(same.meaning, contains('den Wert 30'));
    final other = NamePair('Anna', 'Max');
    expect([other.valueA, other.valueB, other.difference], [30, 38, 8]);
    expect(other.letters, ['A']);
    expect(other.differenceText, contains('Kraft und Erfolg'));
    expect(NamePair('Anna', '123').valid, isFalse);
  });
}
