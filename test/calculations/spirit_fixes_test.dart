import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/crystal_library.dart';
import 'package:weltenbibliothek/data/spirit_tables.dart';
import 'package:weltenbibliothek/data/tarot_major_arcana_22.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/services/spirit_calculations/all_spirit_tools_engine.dart';
import 'package:weltenbibliothek/services/spirit_calculations/archetype_engine.dart';
import 'package:weltenbibliothek/services/spirit_calculations/gematria_engine.dart';
import 'package:weltenbibliothek/services/spirit_calculations/letter_normalizer.dart';
import 'package:weltenbibliothek/services/spirit_calculations/numerology_engine.dart';

EnergieProfile _profile(DateTime birth,
        {String first = 'Anna', String place = 'Wien'}) =>
    EnergieProfile(
      username: 'tester',
      firstName: first,
      lastName: 'Schmidt',
      birthDate: birth,
      birthPlace: place,
    );

void main() {
  test('Umlaute und Akzente fallen nicht weg', () {
    expect(normalizeLetters('Łukasz Müß'), 'LUKASZ MUSS');
    expect(GematriaEngine.calculateLatinSimple('Jörg'),
        GematriaEngine.calculateLatinSimple('Jorg'));
  });

  test('Lateinische Namen ergeben Werte in den anderen Schriften', () {
    final latin = RegExp('[A-Za-z]');
    final hebrew = GematriaEngine.toHebrew('Jürgen Groß');
    final greek = GematriaEngine.toGreek('Jürgen Groß');
    final arabic = GematriaEngine.toArabic('Jürgen Groß');
    for (final s in [hebrew, greek, arabic]) {
      expect(latin.hasMatch(s), isFalse, reason: s);
    }
    expect(GematriaEngine.calculateHebrewStandard(hebrew), greaterThan(0));
    expect(GematriaEngine.calculateGreekIsopsephy(greek), greaterThan(0));
    expect(GematriaEngine.calculateArabicAbjad(arabic), greaterThan(0));
    expect(GematriaEngine.toHebrew('שלום'), 'שלום');
  });

  test('Gipfel rechnen bei Meisterzahlen mit der Grundzahl', () {
    int secondStart(DateTime d) =>
        NumerologyEngine.calculatePinnacleCycles(d)[1]['startAge'] as int;
    expect(secondStart(DateTime(2000, 1, 8)), 34); // 11 -> 2
    expect(secondStart(DateTime(2000, 9, 29)), 32); // 22 -> 4
    expect(secondStart(DateTime(2009, 11, 11)), 30); // 33 -> 6
  });

  test('Partnerwert kennt Meisterzahlen', () {
    expect(NumerologyEngine.calculateTrueCompatibility(11, 22),
        NumerologyEngine.calculateTrueCompatibility(2, 4));
    expect(NumerologyEngine.getCompatibilityDescription(33, 1),
        NumerologyEngine.getCompatibilityDescription(6, 1));
  });

  test('Energiefeld steht bei Meisterzahlen nicht immer auf 100 %', () {
    // Lebenszahl 22 -> 4, Seelenzahl 11 -> 2, Ausdruckszahl 7.
    final r = AllSpiritToolsEngine.calculateEnergyField(
        _profile(DateTime(2000, 9, 29)));
    expect(r.overallFieldStrength, closeTo(98 / 216 * 100, 0.01));
  });

  test('Selbstbeobachtung zählt nur echte Einträge', () {
    final p = _profile(DateTime(1985, 3, 15));
    expect(AllSpiritToolsEngine.calculateSelfObservation(p).totalEntries, 0);
    final now = DateTime.now();
    final r = AllSpiritToolsEngine.calculateSelfObservation(p, journalDates: [
      now,
      now,
      now.subtract(const Duration(days: 3)),
      now.subtract(const Duration(days: 90)),
    ]);
    expect(r.totalEntries, 4);
    expect(r.metacognitiveLevel, closeTo(2 / 30 * 100, 0.01));
  });

  test('Platzhalter-Geburtsdaten werden nicht verrechnet', () {
    expect(_profile(DateTime(1985, 3, 15)).forCalculation, isNotNull);
    expect(_profile(DateTime(1990)).forCalculation, isNotNull);
    expect(_profile(DateTime(1990), place: '').forCalculation, isNull);
    expect(_profile(DateTime(2000), first: 'Gast', place: '').forCalculation,
        isNull);
    expect(EnergieProfile.fromJson({'username': 'x'}).forCalculation, isNull);
  });

  test('Element-Harmonie der Archetypen', () {
    int score(String a, String b, String c) =>
        ArchetypeEngine.calculateIntegrationScore(
            {'element': a}, {'element': b}, {'element': c});
    expect(score('Feuer', 'Feuer', 'Feuer'), 100);
    expect(score('Feuer', 'Luft', 'Wasser'), 50);
  });

  test('Eingebaute Inhalte sind vollständig', () {
    const counts = {
      'moon_rituals': 8,
      'dream_symbols': 50,
      'chakra_symptoms': 56,
      'ancestral_rituals': 8,
      'shamanic_journey_guides': 6,
      'astrology_meanings': 22,
      'hd_meanings': 89,
    };
    counts.forEach((table, n) {
      expect(spiritTableFallback(table), hasLength(n), reason: table);
    });
    expect(crystalLibrary, hasLength(71));
    expect(tarotMajorArcana22, hasLength(22));
  });

  test('Ohne Server kommen die eingebauten Inhalte', () async {
    final rows = await loadSpiritTable(
        'moon_rituals', () async => throw Exception('offline'));
    expect(rows, hasLength(8));
  });
}
