// Lord of the year, tarot birth cards, book oracle, new moon wishes and the
// shared list of people.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/buecher/buch_katalog.dart';
import 'package:weltenbibliothek/data/jahresherrscher_texte.dart';
import 'package:weltenbibliothek/services/buchorakel.dart';
import 'package:weltenbibliothek/services/buecher_service.dart';
import 'package:weltenbibliothek/services/jahresherrscher.dart';
import 'package:weltenbibliothek/services/moon_calculator.dart';
import 'package:weltenbibliothek/services/neumond_wuensche.dart';
import 'package:weltenbibliothek/services/spirit_diary.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/services/tarot_geburtskarte.dart';

/// Serves small books; without net only those in [handy].
class _Dienst extends BuecherService {
  _Dienst({this.netz = true, this.handy = const {}});
  final bool netz;
  final Set<String> handy;

  @override
  Future<BuchInhalt> laden(String id) async {
    if (!netz && !handy.contains(id)) throw BuchFehler.keinNetz;
    return _buch(id);
  }

  @override
  Future<Set<String>> aufDemHandy() async => handy;
}

const _satz = 'Der Weg beginnt dort, wo der Wanderer stehen bleibt und sich '
    'fragt, wohin ihn seine Schritte eigentlich tragen sollen. ';

BuchInhalt _buch(String id) => BuchInhalt.fromJson({
      'id': id,
      'title': 'Beispiel',
      'chapters': [
        {
          'title': 'Vorrede',
          'blocks': [
            {'t': 'p', 'x': 'Diese Vorrede darf nie gezogen werden. $_satz'},
          ],
        },
        {
          'title': 'Vom Weg',
          'blocks': [
            {'t': 'h', 'x': 'Erstes Stück'},
            {'t': 'p', 'x': 'Zu kurz.'},
            {'t': 'p', 'x': _satz * 2},
            {'t': 'h', 'x': 'Anmerkung des Herausgebers'},
            {'t': 'p', 'x': 'Auch diese Anmerkung bleibt weg. $_satz'},
          ],
        },
      ],
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Jahresherrscher', () {
    test('the house follows the age and starts again after twelve years', () {
      final birth = DateTime(1990, 6, 15);
      const houses = {0: 1, 1: 2, 11: 12, 12: 1, 24: 1, 35: 12, 36: 1, 41: 6};
      houses.forEach((age, house) {
        expect(Profektionsjahr(birth, age).haus, house, reason: '$age');
      });
    });

    test('the ruler belongs to the sign counted from the ascendant', () {
      final birth = DateTime(1990, 6, 15);
      String ruler(int asc, int age) => jahresherrscherNamen[
          Profektionsjahr(birth, age, aszendent: asc).herrscher!];
      // Aries rising: first year Mars, third year Gemini, so Mercury.
      expect(ruler(0, 0), 'Mars');
      expect(ruler(0, 2), 'Merkur');
      expect(ruler(0, 3), 'Mond');
      expect(ruler(0, 4), 'Sonne');
      // Traditional rulers, not Pluto, Uranus and Neptune.
      expect(ruler(7, 0), 'Mars');
      expect(ruler(10, 0), 'Saturn');
      expect(ruler(11, 0), 'Jupiter');
      // Virgo rising, 41 years: sixth house is Aquarius.
      expect(ruler(5, 41), 'Saturn');
      expect(Profektionsjahr(birth, 3).herrscher, isNull);
      expect(herrscherTexte, hasLength(jahresherrscherNamen.length));
      expect(zeichenHerrscher, hasLength(12));
    });

    test('the year changes on the birthday itself', () {
      final birth = DateTime(1990, 6, 15);
      expect(lebensalter(birth, DateTime(2026, 6, 14, 23, 59)), 35);
      expect(lebensalter(birth, DateTime(2026, 6, 15)), 36);
      final y = Profektionsjahr(birth, 36);
      expect(y.beginn, DateTime(2026, 6, 15));
      expect(y.ende, DateTime(2027, 6, 15));
      expect(lebensalter(birth, DateTime(1990)), 0);
    });

    test('29 February falls on 1 March in common years', () {
      final birth = DateTime(2000, 2, 29);
      expect(lebensalter(birth, DateTime(2025, 2, 28)), 24);
      expect(lebensalter(birth, DateTime(2025, 3, 1)), 25);
      expect(lebensalter(birth, DateTime(2028, 2, 28)), 27);
      expect(lebensalter(birth, DateTime(2028, 2, 29)), 28);
    });

    test('the list holds twelve years and never starts before birth', () {
      final birth = DateTime(1990, 6, 15);
      expect(profektionsjahre(birth, 36).map((y) => y.alter),
          [for (var a = 34; a < 46; a++) a]);
      expect(profektionsjahre(birth, 0).first.alter, 0);
      expect(profektionsjahre(birth, 1).first.alter, 0);
    });
  });

  group('Tarot-Geburtskarte', () {
    List<int> cards(int y, int m, int d) =>
        TarotGeburtskarten(DateTime(y, m, d)).zahlen;

    test('known sums', () {
      // 15 + 6 + 1990 = 2011, 2+0+1+1 = 4.
      expect(cards(1990, 6, 15), [4]);
      // 10 + 3 + 1985 = 1998, sum 27, 2+7 = 9.
      expect(cards(1985, 3, 10), [9]);
      // 4 + 2 + 1981 = 1987, sum 25, 2+5 = 7.
      expect(cards(1981, 2, 4), [7]);
      // 1 + 1 + 1974 = 1976, sum 23, 2+3 = 5.
      expect(cards(1974, 1, 1), [5]);
      // 1 + 1 + 1982 = 1984, sum 22: the Fool and the Emperor.
      expect(cards(1982, 1, 1), [22, 4]);
      // 1 + 1 + 1972 = 1974, sum 21.
      expect(cards(1972, 1, 1), [21, 3]);
      // 1 + 1 + 1988 = 1990, sum 19, then 10, then 1.
      expect(cards(1988, 1, 1), [19, 10, 1]);
      // 1 + 1 + 1997 = 1999, sum 28, then 10, then 1.
      expect(cards(1997, 1, 1), [10, 1]);
    });

    test('the names belong to the numbers, 22 is the Fool', () {
      final fool = TarotGeburtskarten(DateTime(1982, 1, 1));
      expect(fool.karten.map((k) => k.name).first, 'Der Narr');
      expect(fool.karten.last.index, 4);
      expect(fool.weg, '1984 → 22 → 4');
      final sun = TarotGeburtskarten(DateTime(1988, 1, 1));
      expect(sun.karten.map((k) => k.index), [19, 10, 1]);
      expect(
          TarotGeburtskarten(DateTime(1997, 1, 1)).weg, '1999 → 28 → 10 → 1');
    });

    test('every birthday of 130 years ends in one to three cards', () {
      for (var d = DateTime.utc(1900);
          d.year < 2030;
          d = d.add(const Duration(days: 1))) {
        final z = TarotGeburtskarten(d).zahlen;
        expect(z.length, inInclusiveRange(1, 3), reason: '$d');
        expect(z.length == 3, z.first == 19, reason: '$d');
        expect(z.first, inInclusiveRange(1, 22));
        expect(z.last, inInclusiveRange(1, 9));
      }
    });
  });

  group('Buchorakel', () {
    test('every book of the oracle is in the catalogue', () {
      for (final id in orakelBuecher) {
        expect(buchMitId(id), isNotNull, reason: id);
      }
      expect(orakelBuecher.toSet(), hasLength(orakelBuecher.length));
    });

    test('passages stand word for word at their place in the real books', () {
      String plain(String t) => t
          .replaceAll(RegExp(r'\[\d+\]'), '')
          .replaceAll(RegExp(r'[ \t]+\d{1,4}(?=\n|$)'), '')
          .trimLeft();
      for (final id in orakelBuecher) {
        final buch = leseBuch(
            File('pages_extra/buecher/texte/$id.json').readAsBytesSync());
        final chance = Random(7);
        BuchStelle? before;
        for (var i = 0; i < 40; i++) {
          final s = zieheStelle(buch, chance, nicht: before);
          expect(s, isNotNull, reason: id);
          final chapter = buch.kapitel[s!.stelle.kapitel];
          expect(s.kapitel, chapter.titel);
          final text = chapter.bloecke.map((b) => b.text).join('\n');
          expect(plain(text.substring(s.stelle.zeichen)), startsWith(s.text),
              reason: '$id ${s.stelle.kapitel}/${s.stelle.zeichen}');
          expect(s.text.length, inInclusiveRange(60, 620), reason: id);
          expect(s.stelle, isNot(before));
          before = s.stelle;
        }
      }
    });

    test('prefaces, headings and notes are never drawn', () {
      final chance = Random(1);
      for (var i = 0; i < 50; i++) {
        final s = zieheStelle(_buch('i_ging'), chance)!;
        expect(s.kapitel, 'Vom Weg');
        expect(s.text, startsWith('Der Weg beginnt'));
      }
    });

    test('without internet a book from the phone is taken and named', () async {
      BuecherService.instance = _Dienst(netz: false, handy: {'i_ging'});
      addTearDown(() => BuecherService.instance = BuecherService());
      var local = 0;
      for (var seed = 0; seed < 12; seed++) {
        final zug = await Buchorakel(zufall: Random(seed)).ziehe();
        expect(zug.stelle.buchId, 'i_ging');
        if (zug.vomHandy) local++;
      }
      expect(local, greaterThan(0));
      await expectLater(Buchorakel().ziehe(buchId: 'edda_simrock'),
          throwsA(isA<BuchFehler>()));
      BuecherService.instance = _Dienst(netz: false);
      await expectLater(Buchorakel().ziehe(), throwsA(isA<BuchFehler>()));
    });
  });

  group('Neumond-Wünsche', () {
    test('a wish comes back at the first full moon after it', () {
      // New moon 9 December 2026, full moon 24 December 2026, 01:28 UTC.
      final newMoon = nextMoonPhase(DateTime.utc(2026, 12, 1), 0);
      expect(
          newMoon.difference(DateTime.utc(2026, 12, 9, 0, 52)).inMinutes.abs(),
          lessThan(10));
      final w =
          Wunsch(id: 'a', text: 'Ruhe', am: DateTime.utc(2026, 12, 9, 18));
      final full = w.vollmond;
      expect(full.difference(DateTime.utc(2026, 12, 24, 1, 28)).inMinutes.abs(),
          lessThan(10));
      final day = full.toLocal();
      expect(
          w.faellig(DateTime(day.year, day.month, day.day - 1, 23)), isFalse);
      expect(w.faellig(DateTime(day.year, day.month, day.day)), isTrue);
      expect(w.faellig(DateTime(day.year, day.month, day.day + 5)), isTrue);
    });

    test('a wish under way waits for the next full moon, others are done', () {
      final seen = DateTime.utc(2026, 12, 24, 12);
      final w = Wunsch(id: 'a', text: 'Ruhe', am: DateTime.utc(2026, 12, 9))
          .mit(stand: WunschStand.unterwegs, zuletzt: seen);
      expect(w.faellig(DateTime(2026, 12, 26)), isFalse);
      expect(w.vollmond.difference(seen).inDays, inInclusiveRange(28, 30));
      expect(w.mit(stand: WunschStand.erfuellt).faellig(DateTime(2027, 6)),
          isFalse);
    });

    test('write, change, look back and delete survive a new start', () async {
      expect(await NeumondWuensche.alle(), isEmpty);
      expect(
          await NeumondWuensche.neu('  Mehr Zeit  ',
              jetzt: DateTime(2026, 12, 9)),
          isTrue);
      expect(
          await NeumondWuensche.neu('Neue Arbeit',
              jetzt: DateTime(2026, 12, 10)),
          isTrue);
      var all = await NeumondWuensche.alle();
      expect(all.map((w) => w.text), ['Neue Arbeit', 'Mehr Zeit']);
      await NeumondWuensche.aendere(all.last.mit(
          stand: WunschStand.erfuellt,
          gedanke: 'Schön',
          zuletzt: DateTime(2026, 12, 24)));
      all = await NeumondWuensche.alle();
      expect(all.last.stand, WunschStand.erfuellt);
      expect(all.last.gedanke, 'Schön');
      expect(all.last.zuletzt, DateTime(2026, 12, 24));
      await NeumondWuensche.loesche(all.first.id);
      expect((await NeumondWuensche.alle()).single.text, 'Mehr Zeit');
    });

    test('a damaged entry does not hide the others', () async {
      SharedPreferences.setMockInitialValues({
        NeumondWuensche.schluessel: jsonEncode([
          {'id': 'x'},
          Wunsch(id: 'b', text: 'Heil', am: DateTime(2026, 12, 9)).toJson(),
        ]),
      });
      expect((await NeumondWuensche.alle()).single.text, 'Heil');
    });

    test('the Spirit diary shows the wishes and can delete them', () async {
      await NeumondWuensche.neu('Mehr Ruhe', jetzt: DateTime(2026, 12, 9, 20));
      Future<List<SpiritDiaryEntry>> wishes() async => [
            for (final e in await SpiritDiary.deviceEntries())
              if (e.tool == 'Neumond-Wünsche') e,
          ];
      final e = (await wishes()).single;
      expect(e.text, contains('Mehr Ruhe'));
      expect(e.when, DateTime(2026, 12, 9, 20));
      await e.delete();
      expect(await wishes(), isEmpty);
    });

    test('reminders are off at first and only lie in the future', () async {
      expect(await NeumondErinnerung.an(), isFalse);
      expect(await NeumondErinnerung.plane(), isTrue);
      final now = DateTime(2026, 12, 20, 15);
      for (final phase in [0.0, 180.0]) {
        final t = NeumondErinnerung.termine(phase, now);
        expect(t, hasLength(3));
        for (final d in t) {
          expect(d.isAfter(now), isTrue);
          expect(d.hour, NeumondErinnerung.stunde);
          // The moon itself falls on that day.
          final moon =
              nextMoonPhase(DateTime(d.year, d.month, d.day).toUtc(), phase)
                  .toLocal();
          expect((moon.month, moon.day), (d.month, d.day));
        }
        expect(t[1].difference(t[0]).inDays, inInclusiveRange(28, 31));
      }
      // In the evening of the full moon its reminder is over.
      final full = NeumondErinnerung.termine(180, now).first;
      expect(
          NeumondErinnerung.termine(180, full.add(const Duration(hours: 1)))
              .first
              .isAfter(full.add(const Duration(days: 27))),
          isTrue);
    });
  });

  group('Meine Menschen', () {
    final me = SpiritPerson(
        id: 'me',
        firstName: 'Maria',
        lastName: 'Muster',
        birthDate: DateTime(1990, 6, 15));

    AlteAngabe chart(String id, String name, String birth,
            {String? time, String? place}) =>
        AlteAngabe.ausZeile('natal_charts', {
          'id': id,
          'label': name,
          'birth_date': birth,
          'birth_time': time,
          'birth_place': place,
          if (place != null) 'birth_latitude': 48.1,
          if (place != null) 'birth_longitude': 11.6,
        })!;

    test('people of older tools come over once, the user does not', () {
      final out = menschenUebernehmen(const [], [
        AlteAngabe.ausPartner(
            {'id': '1', 'name': 'Tom Beispiel', 'birthDate': '2000-02-04'})!,
        chart('2', 'tom beispiel', '2000-02-04', time: '08:05', place: 'Ulm'),
        chart('3', 'Maria Muster', '1990-06-15'),
      ], ich: me);
      expect(out, hasLength(1));
      final tom = out.single;
      expect((tom.firstName, tom.lastName), ('Tom', 'Beispiel'));
      expect((tom.hour, tom.minute, tom.place), (8, 5, 'Ulm'));
    });

    test('nothing already entered is overwritten', () {
      final known = SpiritPerson(
          id: 'k',
          firstName: 'Tom',
          lastName: 'Beispiel',
          birthDate: DateTime(2000, 2, 4),
          hour: 6,
          minute: 0,
          place: 'Köln',
          latitude: 50.9,
          longitude: 7);
      expect(
          menschenUebernehmen([
            known
          ], [
            chart('2', 'Tom Beispiel', '2000-02-04',
                time: '08:05', place: 'Ulm'),
          ], ich: me),
          isEmpty);
    });

    test('rows without a name or a date are left alone', () {
      expect(AlteAngabe.ausPartner({'id': '1', 'name': '', 'birthDate': 'x'}),
          isNull);
      expect(
          AlteAngabe.ausZeile('natal_charts',
              {'id': '1', 'label': 'Ich', 'birth_date': '1990-06-15'}),
          isNull);
    });

    test('a person keeps all data as calculation input', () {
      final p = SpiritPerson(
              id: 'p',
              firstName: 'Tom',
              birthDate: DateTime(2000, 2, 4),
              hour: 8,
              minute: 5,
              latitude: 48.1,
              longitude: 11.6)
          .alsProfil;
      expect(p.birthTime, '08:05');
      expect(p.birthTimeUnknown, isFalse);
      expect((p.birthLatitude, p.birthLongitude), (48.1, 11.6));
      expect(me.istIch, isTrue);
      expect(me.alsProfil.birthTimeUnknown, isTrue);
    });
  });
}
