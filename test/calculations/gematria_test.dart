import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/spirit_calculations/gematria_engine.dart';

void main() {
  group('Hebrew gematria', () {
    test('Shalom (שלום) = 376 standard, 936 gadol (final mem = 600)', () {
      expect(GematriaEngine.calculateHebrewStandard('שלום'), 376);
      expect(GematriaEngine.calculateHebrewGadol('שלום'), 936);
    });

    test('Chai (חי) = 18, Emet (אמת) = 441', () {
      expect(GematriaEngine.calculateHebrewStandard('חי'), 18);
      expect(GematriaEngine.calculateHebrewStandard('אמת'), 441);
      expect(GematriaEngine.calculateHebrewGematria('אמת'), 441);
    });

    test('Mispar Katan reduces the standard value (376 -> 16 -> 7)', () {
      expect(GematriaEngine.calculateHebrewKatan('שלום'), 7);
    });

    test('Mispar Siduri uses ordinals 1..22 (Emet = 1 + 13 + 22)', () {
      expect(GematriaEngine.calculateHebrewSiduri('אמת'), 36);
    });

    test('final letters equal their normal forms in the standard method', () {
      expect(
        GematriaEngine.calculateHebrewStandard('ך'),
        GematriaEngine.calculateHebrewStandard('כ'),
      );
      expect(GematriaEngine.calculateHebrewGadol('ץ'), 900);
    });

    test('non-Hebrew characters are ignored', () {
      expect(GematriaEngine.calculateHebrewStandard('abc 123'), 0);
    });
  });

  group('Latin / English gematria', () {
    test('simple ordinal: LOVE = 12 + 15 + 22 + 5 = 54', () {
      expect(GematriaEngine.calculateLatinSimple('LOVE'), 54);
      expect(GematriaEngine.calculateLatinSimple('love'), 54);
      expect(GematriaEngine.calculateOrdinalGematria('Love!'), 54);
    });

    test('English (x6) gematria: COMPUTER = 666', () {
      expect(GematriaEngine.calculateEnglishGematria('computer'), 666);
    });

    test('English gematria is always 6 x the simple ordinal value', () {
      for (final w in ['Wahrheit', 'Licht', 'Weltenbibliothek', 'xyz']) {
        expect(
          GematriaEngine.calculateEnglishGematria(w),
          6 * GematriaEngine.calculateLatinSimple(w),
        );
      }
    });

    test('Pythagorean reduction: LOVE 54 -> 9', () {
      expect(GematriaEngine.calculatePythagorean('LOVE'), 9);
      expect(GematriaEngine.calculateReducedGematria('LOVE'), 9);
    });
  });

  group('Greek isopsephy and Arabic abjad', () {
    test('ΙΗΣΟΥΣ = 888 and ΑΒΡΑΞΑΣ = 365', () {
      expect(GematriaEngine.calculateGreekIsopsephy('ΙΗΣΟΥΣ'), 888);
      expect(GematriaEngine.calculateIsopsephy('ΑΒΡΑΞΑΣ'), 365);
    });

    test('final sigma counts like sigma (200)', () {
      expect(GematriaEngine.calculateGreekIsopsephy('ς'), 200);
      expect(GematriaEngine.calculateGreekIsopsephy('σ'), 200);
    });

    test('Allah (الله) = 1 + 30 + 30 + 5 = 66', () {
      expect(GematriaEngine.calculateArabicAbjad('الله'), 66);
    });
  });
}
