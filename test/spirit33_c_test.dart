// Package C (numbers): quiz not guessable, Malkuth reachable, the name
// comparison against the first name, pairs of numbers without percentages,
// archetypes and the personal hermetic law explained honestly.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/energie/zahlen_screens.dart';
import 'package:weltenbibliothek/services/spirit_calculations/archetype_engine.dart';
import 'package:weltenbibliothek/services/spirit_calculations/kabbalah_engine.dart';
import 'package:weltenbibliothek/services/spirit_calculations/numerology_engine.dart';
import 'package:weltenbibliothek/services/spirit_calculations/numerology_quiz_logik.dart';

void main() {
  group('Quiz', () {
    test('the right answer lands on every position, not in the middle', () {
      final platz = List.filled(4, 0);
      var mitte = 0;
      var rand = 0;
      for (var seed = 0; seed < 400; seed++) {
        final f = zahlenFrage(
          id: 'x',
          frage: 'Lebenszahl?',
          richtig: 7,
          typischeFehler: const [7, 2],
          erklaerung: '',
          zufall: Random(seed),
        );
        expect(f.antworten, hasLength(4));
        expect(f.antworten.toSet(), hasLength(4), reason: 'keine Dopplung');
        expect(f.antworten[f.richtig], '7');
        platz[f.richtig]++;
        final sortiert = [for (final a in f.antworten) int.parse(a)]..sort();
        final rang = sortiert.indexOf(7);
        if (rang == 1 || rang == 2) {
          mitte++;
        } else {
          rand++;
        }
      }
      for (final p in platz) {
        expect(p, greaterThan(60), reason: 'Plätze: $platz');
      }
      // The solution is sometimes the smallest or largest number, so
      // "take the one in the middle" does not work.
      expect(rand, greaterThan(60));
      expect(mitte, lessThan(340));
    });

    test('at most one typical mistake, never the right number', () {
      for (var seed = 0; seed < 100; seed++) {
        final falsch = ablenker(11, Random(seed), typischeFehler: const [2, 4]);
        expect(falsch, hasLength(3));
        expect(falsch, isNot(contains(11)));
        expect(
            falsch.where((n) => n == 2 || n == 4).length, lessThanOrEqualTo(2));
        expect(falsch.toSet(), hasLength(3));
      }
    });

    test('mixing keeps the right answer', () {
      const f = QuizFrage(
        id: 'a',
        frage: 'Wer?',
        antworten: ['Cheiro', 'Pythagoras', 'Jung', 'Kepler'],
        richtig: 0,
        erklaerung: '',
      );
      final orte = <int>{};
      for (var seed = 0; seed < 50; seed++) {
        final g = f.gemischt(Random(seed));
        expect(g.antworten[g.richtig], 'Cheiro');
        expect(g.antworten.toSet(), f.antworten.toSet());
        orte.add(g.richtig);
      }
      expect(orte, hasLength(4));
    });

    test('questions about the own numbers have the real answers', () {
      final geburt = DateTime(1990, 6, 15);
      final heute = DateTime(2026, 12, 22);
      final fragen = eigeneFragen(
        geburt: geburt,
        vorname: 'Maria',
        nachname: 'Muster',
        heute: heute,
        zufall: Random(3),
      );
      String antwort(String id) {
        final f = fragen.firstWhere((f) => f.id == id);
        return f.antworten[f.richtig];
      }

      expect(antwort('eigen_lebenszahl'),
          '${NumerologyEngine.calculateLifePath(geburt)}');
      expect(antwort('eigen_jahr'),
          '${NumerologyEngine.calculatePersonalYear(geburt, heute)}');
      expect(antwort('eigen_ausdruck'),
          '${NumerologyEngine.calculateExpressionNumber('Maria', 'Muster')}');
    });

    test('wrong answers come back first and leave once answered right', () {
      final fragen = [
        for (final id in ['a', 'b', 'c'])
          QuizFrage(
              id: id,
              frage: id,
              antworten: const ['1', '2'],
              richtig: 0,
              erklaerung: ''),
      ];
      var falsch = merkeAntwort(<String>{}, 'c', false);
      expect(
          wiederholungZuerst(fragen, falsch).map((f) => f.id), ['c', 'a', 'b']);
      falsch = merkeAntwort(falsch, 'c', true);
      expect(falsch, isEmpty);
      expect(
          wiederholungZuerst(fragen, falsch).map((f) => f.id), ['a', 'b', 'c']);
    });
  });

  group('Kabbala', () {
    test('Malkuth is reachable when the sum is exactly 10', () {
      // 1 + 1 + (2+0+0+6 = 8) = 10.
      expect(KabbalahEngine.sephiraNummer(DateTime(2006, 1, 1)), 10);
      expect(KabbalahEngine.sephiraWeg(DateTime(2006, 1, 1)), contains('10'));
    });

    test('Kether and the others stay reachable', () {
      // 9 + 9 + (2+0+0+8 = 10 → 1) = 19 → 10 → 1.
      expect(KabbalahEngine.sephiraNummer(DateTime(2008, 9, 9)), 1);
      final alle = <int>{};
      for (var d = DateTime(1950);
          d.year < 2010;
          d = d.add(const Duration(days: 7))) {
        final n = KabbalahEngine.sephiraNummer(d);
        expect(n, inInclusiveRange(1, 10));
        alle.add(n);
      }
      expect(alle, hasLength(10));
    });
  });

  group('Namen vergleichen', () {
    test('every name is compared with the first, not only the last', () {
      final zeilen = namenVergleichen(['Anna', 'Ben', 'Clara']);
      expect(zeilen, hasLength(3));
      expect(zeilen.first.naehe, isNull);
      final erste = zeilen.first.zahl;
      for (final z in zeilen.skip(1)) {
        expect(z.naehe, NumerologyEngine.compatibilityKind(erste, z.zahl));
      }
    });

    test('pairs of numbers never come as a percentage', () {
      for (final a in zahlenMitMeister) {
        for (final b in zahlenMitMeister) {
          final (titel, grund) = NumerologyEngine.compatibilityReason(a, b);
          expect('$titel $grund', isNot(contains('%')));
          expect('$titel $grund', isNot(contains('Prozent')));
          expect(NumerologyEngine.compatibilityKind(a, b),
              NumerologyEngine.compatibilityKind(b, a));
        }
      }
      expect(NumerologyEngine.compatibilityKind(1, 5), ZahlenNaehe.verwandt);
      expect(NumerologyEngine.compatibilityKind(3, 7), ZahlenNaehe.verschieden);
    });
  });

  group('Archetypen', () {
    test('the number rule is shown as the app\'s own rule', () {
      expect(ArchetypeEngine.zuordnungHinweis, contains('Spielregel'));
      expect(ArchetypeEngine.archetypNummer(1), 1);
      expect(ArchetypeEngine.archetypNummer(13), 1);
      expect(ArchetypeEngine.archetypNummer(22), 10);
      expect(ArchetypeEngine.archetypNummer(33), 9);
      expect(ArchetypeEngine.zuordnungWeg(33), contains('33 minus 24 = 9'));
      expect(ArchetypeEngine.zuordnungWeg(5), isNot(contains('minus')));
    });

    test('shadow sits six places further', () {
      for (var z = 1; z <= 12; z++) {
        final s = ArchetypeEngine.schattenNummer(z);
        expect((s - z) % 12, 6);
        expect(ArchetypeEngine.calculateShadowArchetype(z)['name'],
            ArchetypeEngine.archetyp(s)['name']);
      }
    });

    test('elements are compared in words', () {
      expect(ArchetypeEngine.elementNaehe('Feuer', 'Feuer'), 'gleich');
      expect(ArchetypeEngine.elementNaehe('Feuer', 'Luft'), 'verwandt');
      expect(ArchetypeEngine.elementNaehe('Äther', 'Erde'), 'verwandt');
      expect(ArchetypeEngine.elementNaehe('Feuer', 'Wasser'), 'verschieden');
    });
  });
}
