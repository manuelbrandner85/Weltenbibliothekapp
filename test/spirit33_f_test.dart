// Paket F (Spirit 33): one card per day, stable crystal order, reminder days.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/runen_grundlage.dart';
import 'package:weltenbibliothek/services/crystal_match.dart';
import 'package:weltenbibliothek/services/neumond_wuensche.dart';
import 'package:weltenbibliothek/services/mantra_serie.dart';
import 'package:weltenbibliothek/services/spirit_erinnerung_plan.dart';
import 'package:weltenbibliothek/services/tageskarte.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Tageskarte', () {
    TageskartenZug zug(String tag, String karte) => TageskartenZug(
        tag: tag, karte: karte, gezogen: DateTime(2026, 12, 22, 9));

    test('the same day keeps the first card', () {
      final (liste, erste) =
          TageskartenRegel.eintragen(const [], zug('2026-12-22', 'Der Stern'));
      final (danach, zweite) =
          TageskartenRegel.eintragen(liste, zug('2026-12-22', 'Der Turm'));
      expect(erste.karte, 'Der Stern');
      expect(zweite.karte, 'Der Stern');
      expect(danach, hasLength(1));
    });

    test('a new day brings a new card, newest first', () {
      final (liste, _) =
          TageskartenRegel.eintragen(const [], zug('2026-12-22', 'Der Stern'));
      final (danach, neu) =
          TageskartenRegel.eintragen(liste, zug('2026-12-23', 'Der Mond'));
      expect(neu.karte, 'Der Mond');
      expect(danach.map((z) => z.tag), ['2026-12-23', '2026-12-22']);
      expect(
          TageskartenRegel.vonHeute(danach, DateTime(2026, 12, 22, 23))?.karte,
          'Der Stern');
      expect(TageskartenRegel.vonHeute(danach, DateTime(2026, 12, 24)), isNull);
    });

    test('question and note stay with their day', () {
      final (liste, _) =
          TageskartenRegel.eintragen(const [], zug('2026-12-22', 'Der Stern'));
      final neu = TageskartenRegel.aendere(liste, '2026-12-22',
          frage: 'Was hilft mir?', notiz: 'Ruhig geblieben');
      expect(neu.single.frage, 'Was hilft mir?');
      expect(neu.single.notiz, 'Ruhig geblieben');
      expect(neu.single.karte, 'Der Stern');
    });

    test('stored: drawing twice on one day gives the same rune', () async {
      SharedPreferences.setMockInitialValues({});
      final tag = DateTime(2026, 12, 22, 8);
      final a = await Tageskarte.ziehe(TageskartenArt.rune,
          karte: 'Fehu', jetzt: tag);
      final b = await Tageskarte.ziehe(TageskartenArt.rune,
          karte: 'Uruz', jetzt: tag.add(const Duration(hours: 10)));
      expect(a.karte, 'Fehu');
      expect(b.karte, 'Fehu');
      final c = await Tageskarte.ziehe(TageskartenArt.rune,
          karte: 'Uruz', jetzt: DateTime(2026, 12, 23, 8));
      expect(c.karte, 'Uruz');
      expect(await Tageskarte.verlauf(TageskartenArt.rune), hasLength(2));
    });
  });

  group('Runen', () {
    test('24 runes with a meaning, every name once', () {
      expect(runenGrundlage, hasLength(24));
      expect({for (final r in runenGrundlage) r.name}, hasLength(24));
      for (final r in runenGrundlage) {
        expect(runenKraft(r.name), isNotEmpty, reason: r.name);
      }
    });
  });

  group('Kristall-Finder', () {
    test('the order does not change from day to day', () {
      for (final g in crystalGoals) {
        final heute = rankCrystals(g, day: DateTime(2026, 12, 22));
        final morgen = rankCrystals(g, day: DateTime(2026, 12, 23));
        expect(morgen.map((c) => c.name), heute.map((c) => c.name),
            reason: g.name);
      }
    });

    test('equal stones stand in alphabetical order', () {
      for (final g in crystalGoals) {
        final liste = rankCrystals(g, chakra: 'Herz');
        for (var i = 1; i < liste.length; i++) {
          final a = crystalFitPoints(liste[i - 1], g, chakra: 'Herz');
          final b = crystalFitPoints(liste[i], g, chakra: 'Herz');
          expect(a, greaterThanOrEqualTo(b));
          if (a == b) {
            expect(liste[i - 1].name.compareTo(liste[i].name), lessThan(0),
                reason: '${g.name}: ${liste[i - 1].name} / ${liste[i].name}');
          }
        }
      }
    });
  });

  group('Erinnerungs-Termine', () {
    test('new moon evenings lie ahead, at 18 o clock, about a month apart',
        () {
      final jetzt = DateTime(2026, 12, 22, 12);
      final abende = NeumondErinnerung.termine(0, jetzt);
      expect(abende, hasLength(3));
      for (final a in abende) {
        expect(a.isAfter(jetzt), isTrue);
        expect(a.hour, 18);
      }
      for (var i = 1; i < abende.length; i++) {
        final tage = abende[i].difference(abende[i - 1]).inDays;
        expect(tage, inInclusiveRange(28, 31));
      }
    });

    test('biorhythm: the curves cross the middle line on their days', () {
      final geburt = DateTime(2000, 1, 1);
      final wechsel =
          ErinnerungsTermine.biorhythmusWechsel(geburt, geburt, tage: 30);
      List<String> am(int tag) => [
            for (final (d, welche) in wechsel)
              if (d == DateTime(2000, 1, 1 + tag)) ...welche,
          ];
      // Body 23 days: half way after 11.5 days, so the change shows on day 12.
      expect(am(12), contains('Körper'));
      // Feeling 28 days: exactly on the line on day 14 and day 28.
      expect(am(14), contains('Gefühl'));
      expect(am(28), contains('Gefühl'));
      // Mind 33 days: half way after 16.5 days.
      expect(am(17), contains('Geist'));
      expect(am(13), isEmpty);
      // Every day lies ahead.
      for (final (d, _) in wechsel) {
        expect(d.isAfter(geburt), isTrue);
      }
    });

    test('daily times start with the next one still to come', () {
      final jetzt = DateTime(2026, 12, 22, 9, 30);
      final morgens = ErinnerungsTermine.taeglich(8 * 60, jetzt, tage: 3);
      expect(morgens.first, DateTime(2026, 12, 23, 8));
      expect(morgens, hasLength(3));
      final abends = ErinnerungsTermine.taeglich(20 * 60, jetzt, tage: 3);
      expect(abends.first, DateTime(2026, 12, 22, 20));
    });

    test('bind rune day 7 and mantra mornings', () {
      expect(ErinnerungsTermine.binderuneTag7(DateTime(2026, 12, 22)),
          DateTime(2026, 12, 28, 19));
      final tage = ErinnerungsTermine.mantraTage(
          DateTime(2026, 12, 1), DateTime(2026, 12, 15, 12));
      // Started on 1 December: the mornings of 16 to 21 December are left.
      expect(tage.first, DateTime(2026, 12, 16, 8));
      expect(tage.last, DateTime(2026, 12, 21, 8));
      expect(tage, hasLength(6));
      // The reminder reads the first day the mantra journey writes.
      expect(mantra21Schluessel, MantraSerie.startSchluessel);
    });
  });
}
