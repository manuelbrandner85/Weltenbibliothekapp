import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/models/spirit_tools_models.dart';
import 'package:weltenbibliothek/services/spirit_calculations/all_spirit_tools_engine.dart';

EnergieProfile profile(String first, String last, DateTime birth) =>
    EnergieProfile(
      username: 'tester',
      firstName: first,
      lastName: last,
      birthDate: birth,
      birthPlace: 'Wien',
    );

void main() {
  group('BiorhythmData.calculate', () {
    final birth = DateTime.utc(1990, 1, 1);

    BiorhythmData after(int days) =>
        BiorhythmData.calculate(birth, birth.add(Duration(days: days)));

    test('all three curves start at zero on the birth day', () {
      final b = after(0);
      expect(b.physical, closeTo(0, 1e-12));
      expect(b.emotional, closeTo(0, 1e-12));
      expect(b.intellectual, closeTo(0, 1e-12));
    });

    test('periods are 23 / 28 / 33 days', () {
      expect(after(23).physical, closeTo(0, 1e-9));
      expect(after(28).emotional, closeTo(0, 1e-9));
      expect(after(33).intellectual, closeTo(0, 1e-9));
      expect(after(23 * 5 + 3).physical, closeTo(after(3).physical, 1e-9));
      expect(after(28 * 4 + 9).emotional, closeTo(after(9).emotional, 1e-9));
      expect(
        after(33 * 3 + 11).intellectual,
        closeTo(after(11).intellectual, 1e-9),
      );
    });

    test('emotional peaks at day 7 and troughs at day 21', () {
      expect(after(7).emotional, closeTo(1, 1e-12));
      expect(after(21).emotional, closeTo(-1, 1e-12));
      expect(after(14).emotional, closeTo(0, 1e-12));
    });

    test('matches sin(2*pi*t/T) for arbitrary days', () {
      for (final d in [1, 10, 100, 1000, 12345]) {
        final b = after(d);
        expect(b.physical, closeTo(math.sin(2 * math.pi * d / 23), 1e-12));
        expect(b.emotional, closeTo(math.sin(2 * math.pi * d / 28), 1e-12));
        expect(
          b.intellectual,
          closeTo(math.sin(2 * math.pi * d / 33), 1e-12),
        );
      }
    });

    test('all three return to zero after lcm(23, 28, 33) = 21252 days', () {
      final b = after(21252);
      expect(b.physical, closeTo(0, 1e-9));
      expect(b.emotional, closeTo(0, 1e-9));
      expect(b.intellectual, closeTo(0, 1e-9));
    });

    test('values stay within [-1, 1]', () {
      for (var d = 0; d < 400; d++) {
        final b = after(d);
        for (final v in [b.physical, b.emotional, b.intellectual]) {
          expect(v, inInclusiveRange(-1.0, 1.0));
        }
      }
    });
  });

  group('AllSpiritToolsEngine', () {
    test('cycles: 7-year cycle and Saturn phase follow the age', () {
      final now = DateTime.now();
      // Born on Jan 1 -> completed age is exactly 29 for the whole year.
      final p = profile('Anna', 'Schmidt', DateTime(now.year - 29, 1, 1));
      final r = AllSpiritToolsEngine.calculateCycles(p);
      expect(r.cycle7Year, 29 % 7 + 1);
      expect(r.saturnPhase, 'Erster Return');
      expect(r.cycleAlignment, inInclusiveRange(0.0, 100.0));
      expect(r.profileName, 'Anna Schmidt');
    });

    test('cycles: young profile is before the Saturn return', () {
      final now = DateTime.now();
      final p = profile('Max', 'Muster', DateTime(now.year - 20, 1, 1));
      final r = AllSpiritToolsEngine.calculateCycles(p);
      expect(r.saturnPhase, 'Vor-Return');
      expect(r.cycle7Year, 20 % 7 + 1);
    });

    test('energy field works for a regular name', () {
      final p = profile('Anna', 'Schmidt', DateTime(1985, 3, 15));
      final r = AllSpiritToolsEngine.calculateEnergyField(p);
      expect(r.overallFieldStrength, inInclusiveRange(0.0, 100.0));
      expect(r.coherence, inInclusiveRange(0.0, 100.0));
    });

    test(
      'energy field does not crash for a name without a/e/i/o/u',
      () {
        // "Glynn Wynn" is a real name containing no a/e/i/o/u/ae/oe/ue.
        // _calculateSoulNumber filters the vowels and then calls
        // Iterable.reduce on an empty iterable -> StateError("No element").
        final p = profile('Glynn', 'Wynn', DateTime(1985, 3, 15));
        expect(
          () => AllSpiritToolsEngine.calculateEnergyField(p),
          returnsNormally,
        );
      },
      skip: 'BUG: AllSpiritToolsEngine._calculateSoulNumber (and '
          '_calculateExpression for names without letters) use '
          'Iterable.reduce on a possibly empty iterable and throw '
          'StateError for vowel-less names such as "Glynn Wynn".',
    );
  });
}
