// Paket A of Spirit 33: "Mein Spirit-Tag", the one diary and the glossary.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/spirit_glossar.dart';
import 'package:weltenbibliothek/models/energie_profile.dart';
import 'package:weltenbibliothek/screens/energie/spirit_tool_info.dart';
import 'package:weltenbibliothek/services/spirit_diary.dart';
import 'package:weltenbibliothek/services/spirit_tag_karte.dart';
import 'package:weltenbibliothek/services/spirit_tagebuch.dart';
import 'package:weltenbibliothek/services/spirit_tagebuch_quellen.dart';

SpiritDiaryEntry _e(String id, DateTime when, String tool, String text) =>
    SpiritDiaryEntry(
        id: id, when: when, tool: tool, text: text, delete: () async {});

final _maria = EnergieProfile(
  username: 'test',
  firstName: 'Maria',
  lastName: 'Muster',
  birthDate: DateTime(1990, 5, 17),
  birthPlace: 'Berlin',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Glossar', () {
    test('knows the common words of every system', () {
      for (final w in [
        'Aszendent',
        'Häuser',
        'Trigon',
        'Quadrat',
        'Opposition',
        'Konjunktion',
        'Sextil',
        'Transit',
        'rückläufig',
        'Ba-Zi-Säulen',
        'Tagesmeister',
        'Himmelsstamm',
        'Erdzweig',
        'Kin',
        'Ton',
        'Siegel',
        'Dasha',
        'Nakshatra',
        'Mahadasha',
        'HD-Tor',
        'HD-Kanal',
        'Zentrum',
        'Typ',
        'Autorität',
        'Profil',
        'Rune',
        'Binderune',
        'Futhark',
        'Sephira',
        'Pfad',
        'Lebenszahl',
        'Meisterzahl',
        'Karmazahl',
      ]) {
        expect(glossar(w), isNotNull, reason: w);
      }
    });

    test('ignores case, spaces, hyphens and umlaut spellings', () {
      expect(glossar('ba zi säulen'), glossar('Ba-Zi-Säulen'));
      expect(glossar('Ba-Zi-Saeulen'), glossar('Ba-Zi-Säulen'));
      expect(glossar('TRIGON'), spiritGlossar['Trigon']);
      expect(glossar('Xyzq'), isNull);
      expect(glossar('  '), isNull);
    });

    test('every text is a calm, whole sentence', () {
      spiritGlossar.forEach((wort, text) {
        expect(text.trim(), endsWith('.'), reason: wort);
        expect(text.length, greaterThan(30), reason: wort);
        expect(text.toLowerCase(), isNot(contains('verschwörung')));
      });
    });
  });

  group('Mein Spirit-Tag', () {
    test('biorhythm words follow the wave and its crossings', () {
      expect(bioStand(0, 23), BioStand.wechsel);
      expect(bioStand(5, 23), BioStand.hoch);
      // sin is still above 0 on day 11 and below on day 12.
      expect(bioStand(11, 23), BioStand.hoch);
      expect(bioStand(12, 23), BioStand.wechsel);
      expect(bioStand(17, 23), BioStand.tief);
      expect(bioStand(23, 23), BioStand.wechsel);
      expect(
          tageSeitGeburt(DateTime(2026, 1, 1), DateTime(2026, 1, 11, 23)), 10);
    });

    test('without a birth date: moon, hour and card', () {
      // Full moon on 24 December 2026, 01:28 UTC.
      final tag = spiritTag(DateTime.utc(2026, 12, 24, 2));
      expect(tag.zeilen.map((z) => z.label),
          ['Mond heute', 'Planetenstunde jetzt', 'Tageskarte']);
      expect(tag.zeilen.first.text, startsWith('Vollmond im Zeichen Krebs'));
      expect(tag.zeilen.last.knopf, 'Karte ziehen');
      expect(tag.zeilen[1].text, contains('Mitte Deutschlands'));
      expect(tag.satz, startsWith('Es ist Vollmond'));
    });

    test('with a birth date: transit, biorhythm and number too', () {
      final now = DateTime(2026, 12, 22, 10);
      final tag = spiritTag(now,
          profile: _maria, karte: 'Der Magier', lat: 48.14, lng: 11.58);
      final labels = tag.zeilen.map((z) => z.label).toList();
      expect(labels, contains('Dein Transit heute'));
      expect(labels, contains('Biorhythmus heute'));
      expect(labels.any((l) => l.startsWith('Tageszahl ')), isTrue);
      final karte = tag.zeilen.firstWhere((z) => z.label == 'Tageskarte');
      expect(karte.text, 'Der Magier');
      expect(karte.knopf, isNull);
      expect(
          tag.zeilen.firstWhere((z) => z.label == 'Planetenstunde jetzt').text,
          isNot(contains('Mitte Deutschlands')));
      expect(tag.satz, contains('Deine Tageszahl'));
    });

    test('every line opens a tool, every day of a year', () {
      for (var i = 0; i < 365; i++) {
        final now = DateTime(2026, 1, 1, 9).add(Duration(days: i, hours: i));
        final tag = spiritTag(now, profile: _maria, transite: const []);
        for (final z in tag.zeilen) {
          expect(kSpiritToolInfo, contains(z.tool), reason: z.tool);
          expect(z.text.length, greaterThan(5));
        }
        final bio =
            tag.zeilen.firstWhere((z) => z.label == 'Biorhythmus heute');
        expect(
            bio.text,
            matches(RegExp(
                r'^Körper (hoch|tief|Wechseltag), Gefühl (hoch|tief|Wechseltag), '
                r'Geist (hoch|tief|Wechseltag)\.$')));
        expect(tag.satz, endsWith('.'));
        expect(tag.satz, isNot(contains('..')));
      }
    });
  });

  group('Ein Tagebuch', () {
    final all = [
      _e('a', DateTime(2026, 12, 1), 'Traum', 'Ein Fluss'),
      _e('b', DateTime(2026, 12, 3), 'Tarot', 'Der Stern'),
      _e('c', DateTime(2026, 12, 2), 'Traum', 'Ein Haus am Meer'),
      _e('d', DateTime(2026, 11, 30), 'Lenormand', 'Reiter, Klee'),
    ];

    test('filters by tool and words, newest first', () {
      expect(spiritDiaryFilter(all).map((e) => e.id), ['b', 'c', 'a', 'd']);
      expect(
          spiritDiaryFilter(all, tool: 'Traum').map((e) => e.id), ['c', 'a']);
      expect(spiritDiaryFilter(all, query: 'meer haus').single.id, 'c');
      expect(spiritDiaryFilter(all, tool: 'Tarot', query: 'fluss'), isEmpty);
    });

    test('chips are counted, most entries first', () {
      final tools = spiritDiaryTools(all);
      expect(tools.first.key, 'Traum');
      expect(tools.first.value, 2);
      expect(tools.map((t) => t.key), ['Traum', 'Lenormand', 'Tarot']);
    });

    test('own entries of tools are read and a broken list hides nothing',
        () async {
      SharedPreferences.setMockInitialValues({
        'lenormand_legungen_v1': jsonEncode([
          {
            'id': 'l1',
            'am': '2026-12-20T08:00:00.000Z',
            'art': 'drei',
            'karten': [1, 2, 3],
            'person': 29,
            'frage': 'Wie wird die Woche?',
            'notiz': '',
          },
        ]),
        'zeichen_alltag_v1': jsonEncode([
          {
            'id': 'z1',
            'am': '2026-12-19T15:00:00.000Z',
            'art': 'feder',
            'was': 'Eine weiße Feder',
            'stimmung': 'ruhig',
            'notiz': 'Am Fenster',
          },
        ]),
        'energie_kraftort_besuche_v1': jsonEncode([
          {
            'name': 'Externsteine',
            'zeit': '2026-12-18T11:00:00.000',
            'notiz': 'Sehr still',
          },
        ]),
        'energie_pilgerweg_v1': jsonEncode({
          'wege': {
            'camino': [
              {'zeit': '2026-12-17T09:00:00.000', 'm': 1200, 'art': 'hand'},
              {'zeit': '2026-12-17T18:00:00.000', 'm': 800, 'art': 'hand'},
            ],
          },
        }),
        // Damaged: must not stop the others.
        'sigillen_v1': 'kein json',
      });
      final funde = await weitereTagebuecher();
      String text(String id) =>
          funde.eintraege.firstWhere((f) => f.id == id).text;
      expect(text('lenormand_l1'), contains('Reiter, Klee, Schiff'));
      expect(text('lenormand_l1'), contains('Frage: Wie wird die Woche?'));
      expect(text('zeichen_z1'),
          'Feder: Eine weiße Feder\nStimmung: Ruhig\nAm Fenster');
      expect(text('kraftort_2026-12-18T11:00:00.000'),
          'Besucht: Externsteine\nSehr still');
      final pilger =
          funde.eintraege.where((f) => f.tool == 'Pilgerweg').toList();
      expect(pilger, hasLength(1));
      expect(pilger.single.text, 'Jakobsweg: 2,0 Kilometer gegangen');
      for (final f in funde.eintraege) {
        if (f.werkzeug != null) {
          // Old titles lead to the tool that took them in.
          expect(kSpiritToolInfo, contains(spiritToolZiel(f.werkzeug!)),
              reason: f.werkzeug);
        }
      }
      // Nothing was written back.
      final prefs = await SharedPreferences.getInstance();
      expect(
          prefs.getString('zeichen_alltag_v1'), contains('Eine weiße Feder'));
    });

    test('a journal entry the tool also wrote into the diary shows once', () {
      final at = DateTime(2026, 12, 20, 9);
      final own = [
        _e('n', at.add(const Duration(seconds: 2)), 'Gematria',
            'Gematria-Tagebuch, Buchstabenwert 57\n😊 Heute war ein guter Tag'),
      ];
      expect(
          isCopyInDiary('Heute war ein guter Tag\nStimmung: Freude', at, own),
          isTrue);
      expect(
          isCopyInDiary(
              'Heute war ein guter Tag', at.add(const Duration(hours: 2)), own),
          isFalse);
      expect(isCopyInDiary('Etwas anderes', at, own), isFalse);
    });

    test('a diary text is title and text, empty parts left out', () {
      expect(SpiritTagebuch.tagebuchText('Runen', 'Fehu'), 'Runen\nFehu');
      expect(SpiritTagebuch.tagebuchText('  ', 'Fehu'), 'Fehu');
      expect(SpiritTagebuch.tagebuchText('', ''), '');
    });
  });
}
