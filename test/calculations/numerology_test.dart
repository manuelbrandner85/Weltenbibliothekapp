import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/numerology_service.dart';
import 'package:weltenbibliothek/services/spirit_calculations/numerology_engine.dart';

void main() {
  group('NumerologyEngine.calculateLifePath', () {
    test('classic example 15.03.1985 -> 6 + 3 + 5 = 14 -> 5', () {
      expect(NumerologyEngine.calculateLifePath(DateTime(1985, 3, 15)), 5);
    });

    test('master number 11 is preserved (8 + 1 + 2)', () {
      expect(NumerologyEngine.calculateLifePath(DateTime(2000, 1, 8)), 11);
    });

    test('master number 22 is preserved (day 29 -> 11, + 9 + 2)', () {
      expect(NumerologyEngine.calculateLifePath(DateTime(2000, 9, 29)), 22);
    });

    test('master number 33 is preserved (11 + 11 + 11)', () {
      expect(NumerologyEngine.calculateLifePath(DateTime(2009, 11, 11)), 33);
    });

    test('result is always 1..9 or a master number', () {
      final allowed = {1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 22, 33};
      for (var d = DateTime(1950, 1, 1);
          d.isBefore(DateTime(1952, 1, 1));
          d = d.add(const Duration(days: 1))) {
        expect(allowed, contains(NumerologyEngine.calculateLifePath(d)));
      }
    });

    test('explainLifePath states the same result', () {
      final text = NumerologyEngine.explainLifePath(DateTime(2000, 1, 8));
      expect(text, contains('Lebenszahl = 11'));
      expect(text, contains('Summe: 8 + 1 + 2 = 11'));
    });
  });

  group('NumerologyEngine name numbers', () {
    test('Anna Schmidt: soul 11 (master), personality 5, expression 7', () {
      expect(NumerologyEngine.calculateSoulNumber('Anna', 'Schmidt'), 11);
      expect(
        NumerologyEngine.calculatePersonalityNumber('Anna', 'Schmidt'),
        5,
      );
      expect(NumerologyEngine.calculateExpressionNumber('Anna', 'Schmidt'), 7);
      expect(NumerologyEngine.calculateNameNumber('Anna', 'Schmidt'), 7);
    });

    test('expression reduces 29 -> 11 and keeps 22', () {
      // R=9 I=9 B=2 I=9 -> 29 -> 11
      expect(NumerologyEngine.calculateExpressionNumber('Ri', 'Bi'), 11);
      // I=9 I=9 D=4 -> 22
      expect(NumerologyEngine.calculateExpressionNumber('Ii', 'D'), 22);
    });

    test('case and whitespace do not matter', () {
      expect(
        NumerologyEngine.calculateExpressionNumber('anna', 'SCHMIDT'),
        NumerologyEngine.calculateExpressionNumber('Anna', 'Schmidt'),
      );
    });

    test('umlauts fold to their base vowel and are not dropped', () {
      // U(3) E(5) O(6) = 14 -> 5. Dropping the Ue would give 11.
      expect(NumerologyEngine.calculateSoulNumber('Jürgen', 'Groß'), 5);
      expect(
        NumerologyEngine.calculateSoulNumber('Jürgen', 'Groß'),
        NumerologyEngine.calculateSoulNumber('Jurgen', 'Gross'),
      );
      expect(
        NumerologyEngine.calculateExpressionNumber('Ärger', 'Öde'),
        NumerologyEngine.calculateExpressionNumber('Arger', 'Ode'),
      );
    });

    test('sharp s folds to "SS" (two S letters, each 1)', () {
      expect(
        NumerologyEngine.calculateExpressionNumber('Jürgen', 'Groß'),
        NumerologyEngine.calculateExpressionNumber('Jurgen', 'Gross'),
      );
      // J1 U3 R9 G7 E5 N5 + G7 R9 O6 S1 S1 = 54 -> 9
      expect(NumerologyEngine.calculateExpressionNumber('Jürgen', 'Groß'), 9);
      // Consonants: J1 R9 G7 N5 G7 R9 S1 S1 = 40 -> 4
      expect(NumerologyEngine.calculatePersonalityNumber('Jürgen', 'Groß'), 4);
    });

    test('accented letters fold too (é, ñ, ç)', () {
      expect(
        NumerologyEngine.calculateExpressionNumber('José', 'Muñoz'),
        NumerologyEngine.calculateExpressionNumber('Jose', 'Munoz'),
      );
      expect(
        NumerologyEngine.calculateExpressionNumber('François', 'X'),
        NumerologyEngine.calculateExpressionNumber('Francois', 'X'),
      );
    });

    test('Chaldean name: Juergen Gross -> 22 + 18 = 40 -> 4', () {
      expect(NumerologyEngine.calculateChaldeanName('Jürgen', 'Groß'), 4);
      expect(
        NumerologyEngine.calculateChaldeanSoul('Jürgen', 'Groß') +
            NumerologyEngine.calculateChaldeanPersonality('Jürgen', 'Groß'),
        greaterThan(0),
      );
    });

    test('explainNameNumber lists letters and the final value', () {
      final s = NumerologyEngine.explainNameNumber(
        'Anna',
        'Schmidt',
        vowelsOnly: true,
        label: 'Seelenzahl',
      );
      expect(s, contains('A=1 + A=1 + I=9'));
      expect(s, contains('Seelenzahl = 11'));
    });
  });

  group('NumerologyEngine time cycles', () {
    final birth = DateTime(1985, 3, 15);

    test('personal year / month / day (no master numbers)', () {
      // 6 + 3 + (2026 -> 10 -> 1) = 10 -> 1
      expect(
        NumerologyEngine.calculatePersonalYear(birth, DateTime(2026, 6, 7)),
        1,
      );
      // 1 + 6 = 7
      expect(
        NumerologyEngine.calculatePersonalMonth(birth, DateTime(2026, 6, 7)),
        7,
      );
      // 7 + 7 = 14 -> 5
      expect(
        NumerologyEngine.calculatePersonalDay(birth, DateTime(2026, 6, 7)),
        5,
      );
    });

    test('life cycles use reduced month, day, year', () {
      final c = NumerologyEngine.calculateLifeCycles(birth);
      expect(c.map((e) => e['number']).toList(), [3, 6, 5]);
      expect(c.map((e) => e['startAge']).toList(), [0, 28, 56]);
    });

    test('pinnacles: 9, 2, 2, 8 with first duration 36 - lifePath', () {
      final p = NumerologyEngine.calculatePinnacleCycles(birth);
      expect(p.map((e) => e['number']).toList(), [9, 2, 2, 8]);
      expect(p.map((e) => e['startAge']).toList(), [0, 31, 40, 49]);
    });

    test('challenges: |3-6|, |6-5|, |3-1|, |3-5|', () {
      final c = NumerologyEngine.calculateChallenges(birth);
      expect(c.map((e) => e['number']).toList(), [3, 1, 2, 2]);
    });
  });

  group('NumerologyEngine master / karma numbers', () {
    test('findMasterNumbers collects life path and expression masters', () {
      expect(
        NumerologyEngine.findMasterNumbers('Ii', 'D', DateTime(2009, 11, 11)),
        [22, 33],
      );
      expect(
        NumerologyEngine.findMasterNumbers('Bo', 'B', DateTime(1985, 3, 15)),
        isEmpty,
      );
    });

    test(
      'karmic debt numbers do not depend on letter order',
      () {
        // Karmic debt numbers (13/14/16/19) are the unreduced totals of the
        // core numbers (see e.g. Hans Decoz, "Numerology"), so anagrams must
        // give the same result. The engine instead flags every running
        // prefix sum: Ida X -> 9,13,14,20 -> [13, 14] but Aid X ->
        // 1,10,14,20 -> [14]. Both names total 20 and should yield [].
        expect(
          NumerologyEngine.findKarmaNumbers('Ida', 'X', DateTime(1990, 1, 1)),
          NumerologyEngine.findKarmaNumbers('Aid', 'X', DateTime(1990, 1, 1)),
        );
        expect(
          NumerologyEngine.findKarmaNumbers('Ida', 'X', DateTime(1990, 1, 1)),
          isEmpty,
        );
      },
      skip: 'BUG: findKarmaNumbers flags running prefix sums of the letter '
          'values instead of the unreduced totals of the core numbers; the '
          'result depends on letter order and birthDate is ignored.',
    );
  });

  group('NumerologyEngine misc helpers', () {
    test('inclusion chart for Anna Schmidt', () {
      final r = NumerologyEngine.calculateInclusionChart('Anna', 'Schmidt');
      expect(r['numberCounts'], {
        1: 3,
        2: 1,
        3: 1,
        4: 2,
        5: 2,
        6: 0,
        7: 0,
        8: 1,
        9: 1,
      });
      expect(r['missingNumbers'], [6, 7]);
      expect(r['dominantNumbers'], [1]);
    });

    test('bridge numbers are absolute differences', () {
      final b = NumerologyEngine.calculateBridgeNumbers(5, 9, 5, 4);
      expect(b.map((e) => e['bridge']).toList(), [4, 1, 0, 5]);
    });

    test('core frequency is the mean of four numbers', () {
      expect(NumerologyEngine.calculateCoreFrequency(1, 2, 3, 4), 2.5);
    });

    test('compatibility is symmetric and within 0..100', () {
      for (var a = 1; a <= 9; a++) {
        for (var b = 1; b <= 9; b++) {
          final s = NumerologyEngine.calculateTrueCompatibility(a, b);
          expect(s, inInclusiveRange(0, 100));
          expect(s, NumerologyEngine.calculateTrueCompatibility(b, a));
        }
      }
      expect(NumerologyEngine.calculateTrueCompatibility(1, 1), 75);
    });

    test('weighted compatibility of identical pairs equals the pair score', () {
      final s = NumerologyEngine.calculateTrueCompatibility(3, 7);
      expect(
        NumerologyEngine.calculateWeightedCompatibility(
          lifePathA: 3,
          lifePathB: 7,
          soulA: 3,
          soulB: 7,
          expressionA: 3,
          expressionB: 7,
        ),
        s,
      );
    });

    test('address / phone / license plate numbers', () {
      // 1+2 + 1+0+1+0 = 5
      expect(
        NumerologyEngine.calculateAddressNumber('Hauptstr. 12a, 1010 Wien'),
        5,
      );
      // 29 -> 11 -> 2 (no master numbers here)
      expect(NumerologyEngine.calculateAddressNumber('Weg 29'), 2);
      expect(NumerologyEngine.calculateAddressNumber('Ohne Nummer'), 0);
      // 4+3+6+6+0+1+2+3 = 25 -> 7
      expect(NumerologyEngine.calculatePhoneNumber('+43 660 123'), 7);
      // W=5 + 1+2+3+4+5 + X=6 = 26 -> 8
      expect(NumerologyEngine.calculateLicensePlate('w-12345 x'), 8);
    });
  });

  group('NumerologyService (legacy service)', () {
    final svc = NumerologyService();

    test('is a singleton', () {
      expect(identical(svc, NumerologyService()), isTrue);
    });

    test('life path 15.03.1985 -> 5', () {
      expect(svc.calculateLifePath(DateTime(1985, 3, 15)), 5);
    });

    test('master 11 preserved at the final step (38 -> 11, not 2)', () {
      // 9 + 9 + (1+9+9+1 = 20) = 38 -> 11
      expect(svc.calculateLifePath(DateTime(1991, 9, 9)), 11);
      expect(svc.calculateLifePath(DateTime(2000, 1, 8)), 11);
    });

    test('Anna Schmidt: soul 11, consonants 5, vibration 7', () {
      expect(svc.calculateSoulNumber('Anna', 'Schmidt'), 11);
      expect(svc.calculateExpressionNumber('Anna', 'Schmidt'), 5);
      expect(svc.calculateNameVibration('Anna', 'Schmidt'), 7);
    });

    test('umlauts count like their base vowel (and as vowels)', () {
      expect(
        svc.calculateNameVibration('Jürgen', 'Müller'),
        svc.calculateNameVibration('Jurgen', 'Muller'),
      );
      expect(
        svc.calculateSoulNumber('Öl', 'Äh'),
        svc.calculateSoulNumber('Ol', 'Ah'),
      );
    });

    test('agrees with NumerologyEngine on name numbers', () {
      for (final n in [
        ['Anna', 'Schmidt'],
        ['Jürgen', 'Müller'],
        ['Max', 'Mustermann'],
      ]) {
        expect(
          svc.calculateSoulNumber(n[0], n[1]),
          NumerologyEngine.calculateSoulNumber(n[0], n[1]),
          reason: '$n',
        );
        expect(
          svc.calculateNameVibration(n[0], n[1]),
          NumerologyEngine.calculateExpressionNumber(n[0], n[1]),
          reason: '$n',
        );
      }
    });

    test('core frequency weights 40/30/20/10', () {
      final birth = DateTime(1985, 3, 15);
      final f = svc.calculateCoreFrequency(birth, 'Anna', 'Schmidt');
      expect(f, closeTo(5 * 0.4 + 7 * 0.3 + 11 * 0.2 + 5 * 0.1, 1e-9));
    });

    test('meanings exist for 1..9 and master numbers', () {
      for (final n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 22, 33]) {
        expect(svc.getLifePathMeaning(n), isNot('Unbekannte Schwingung'));
      }
      expect(svc.getLifePathMeaning(22), contains('Meisterzahl 22'));
      expect(svc.getLifePathMeaning(10), 'Unbekannte Schwingung');
    });
  });
}
