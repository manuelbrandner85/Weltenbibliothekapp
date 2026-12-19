// Personal library, Weltenbibliothek 7.0 part B (points 38 to 47): the pure
// logic behind "Mein Weg", "Für dich", "Entdecken", "Zeitreise",
// "Wissenstresor", "Weltblick" and the reading trace.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/mein_wissen/buch_begleiter.dart'
    show kapitelFuerKi;
import 'package:weltenbibliothek/screens/mein_wissen/forschungsraeume_screen.dart';
import 'package:weltenbibliothek/screens/mein_wissen/ohne_internet_screen.dart'
    show speicherText;
import 'package:weltenbibliothek/screens/mein_wissen/tresor_screen.dart'
    show tresorPasst;
import 'package:weltenbibliothek/services/mein_wissen/forschungsraum.dart';
import 'package:weltenbibliothek/services/mein_wissen/lese_hilfe.dart';
import 'package:weltenbibliothek/services/mein_wissen/lese_spur.dart';
import 'package:weltenbibliothek/services/mein_wissen/tresor.dart';
import 'package:weltenbibliothek/services/mein_wissen/weltblick.dart';
import 'package:weltenbibliothek/services/mein_wissen/wissen_worte.dart';
import 'package:weltenbibliothek/services/mein_wissen/wissens_profil.dart';
import 'package:weltenbibliothek/services/mein_wissen/zeitreise.dart';

import '../test_shots/werkstatt/inter_asset.dart';

Kandidat _k(String id, String titel, String welt, [String text = '']) =>
    Kandidat(
        quelle: 'lehre',
        id: id,
        titel: titel,
        untertitel: '',
        welt: welt,
        text: text);

/// Rooms in memory: records the invitation switch and refuses invitations
/// like the database does.
class _Raeume implements RaumSpeicher {
  bool erlaubt = true;
  final gesetzt = <bool>[];

  @override
  bool get angemeldet => true;
  @override
  Future<List<Forschungsraum>> meine() async => [
        Forschungsraum.aus({
          'id': 'e',
          'title': 'Die Katharer',
          'owner_name': 'Anna',
          'is_owner': false,
          'state': 'invited',
          'members': 0,
          'items': 0,
          'topic': '',
        }),
      ];
  @override
  Future<String> neu(String titel, String thema) async => 'x';
  @override
  Future<void> loeschen(String raumId) async {}
  @override
  Future<void> einladen(String raumId, String name) async =>
      throw const RaumFehler(
          'Diese Person möchte keine Einladungen in Forschungsräume.');
  @override
  Future<void> antworten(String raumId, bool annehmen) async {}
  @override
  Future<void> verlassen(String raumId) async {}
  @override
  Future<void> entferneMitglied(String raumId, String userId) async {}
  @override
  Future<List<RaumPerson>> personen(String raumId) async => const [];
  @override
  Future<List<RaumEintrag>> eintraege(String raumId) async => const [];
  @override
  Future<void> lege(String raumId, String art, String text,
      {String? url}) async {}
  @override
  Future<void> entferneEintrag(String id) async {}
  @override
  Future<bool> einladungenErlaubt() async => erlaubt;
  @override
  Future<void> setzeEinladungen(bool e) async {
    gesetzt.add(e);
    erlaubt = e;
  }

  final gesperrt = <String>[];
  @override
  Future<void> sperren(String raumId) async => gesperrt.add(raumId);
  @override
  Future<int> gesperrte() async => gesperrt.length;
  @override
  Future<void> sperrenAufheben() async => gesperrt.clear();
}

void main() {
  group('Forschungsräume: Einladungen', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      GoogleFonts.config.allowRuntimeFetching = false;
      await interAlsAsset();
    });
    testWidgets(
        'an invitation shows only title and inviter, the switch turns invitations off',
        (tester) async {
      GoogleFonts.config.allowRuntimeFetching = false;
      tester.view.physicalSize = const Size(1200, 8000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final s = _Raeume();
      await tester
          .pumpWidget(MaterialApp(home: ForschungsraeumeScreen(speicher: s)));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      Finder t(String s) => find.textContaining(s, findRichText: true);
      expect(t('Die Katharer'), findsWidgets);
      expect(t('Anna lädt dich ein'), findsWidgets);
      expect(t('30 Tage'), findsWidgets);
      expect(t('Was ist belegt'), findsNothing);
      await tester.tap(t('Andere dürfen mich einladen').first);
      await tester.pump();
      expect(s.gesetzt, [false]);
      await tester.tap(t('Von Anna nicht mehr einladen').first);
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(s.gesperrt, ['e']);
    });
  });

  group('Wichtige Worte', () {
    test('capitalised words once, endings cut, fillers out', () {
      final w = wichtigeWorte(
          'Die Templer bauten Kathedralen. Viele Templer und eine Kathedrale. Heute nicht.');
      expect(w.map((x) => x.anzeige), ['Templer', 'Kathedralen']);
      expect(wortStamm('Symbole'), wortStamm('Symbol'));
      expect(wortStamm('Äther'), 'aether');
    });
  });

  group('Wissensprofil', () {
    final jetzt = DateTime(2026, 12, 19);
    final signale = [
      Signal(
          titel: 'Die Templer',
          welt: 'vorhang',
          quelle: 'akte',
          id: 'a/1',
          zeit: jetzt),
      Signal(
          titel: 'Templer und Gral',
          welt: 'vorhang',
          quelle: 'akte',
          id: 'a/2',
          zeit: jetzt),
      Signal(
          titel: 'Templer und Gral',
          welt: 'vorhang',
          quelle: 'akte',
          id: 'a/2',
          zeit: jetzt),
      Signal(
          titel: 'Die Pyramiden',
          welt: 'materie',
          quelle: 'akte',
          id: 'a/3',
          zeit: jetzt),
    ];

    test('counts every entry once and finds the quietest world', () {
      final p = WissensProfil.aus(signale, jetzt: jetzt);
      expect(p.anzahl, 3);
      expect(p.welten['vorhang']!.anzahl, 2);
      expect(p.welten['energie']!.anzahl, 0);
      expect(p.leisesteWelt, 'energie');
      expect(p.themen.first.anzeige, 'Templer');
    });

    test('stages of the path', () {
      expect(wegStufe(0), 'Noch nicht betreten');
      expect(wegStufe(1), 'Erste Schritte');
      expect(wegStufe(12), 'Vertieft');
      expect(bisNaechsteStufe(2), 2);
      expect(bisNaechsteStufe(99), 0);
      expect(wegFortschritt(99), 1);
    });

    test('a forgotten theme (factor 0) is gone', () {
      final p = WissensProfil.aus(signale,
          jetzt: jetzt, vorlieben: {wortStamm('Templer'): 0});
      expect(p.themen.map((t) => t.anzeige), isNot(contains('Templer')));
    });

    test('recommends with a reason, skips known and refused entries', () {
      final p = WissensProfil.aus(signale, jetzt: jetzt);
      final kandidaten = [
        _k('x1', 'Templer in Portugal', 'materie'),
        _k('x2', 'Heilpflanzen im Garten', 'ursprung'),
        _k('x3', 'Der Gral der Templer', 'energie'),
      ];
      final e = empfehle(p, kandidaten);
      expect(e.map((x) => x.kandidat.id), containsAll(['x1', 'x3']));
      expect(e.map((x) => x.kandidat.id), isNot(contains('x2')));
      expect(e.first.gruende.first, contains('Templer'));
      final ohne = empfehle(p, kandidaten,
          bekannt: {'lehre|x1'}, abgelehnt: {'lehre|x3'});
      expect(ohne, isEmpty);
    });
  });

  group('Verbindungen', () {
    final kandidaten = [
      _k('a', 'Die Pyramiden von Gizeh', 'materie'),
      _k('b', 'Pyramiden und Sterne', 'ursprung'),
      _k('c', 'Kristalle heilen', 'energie'),
    ];

    test('two worlds share a word; the same seed gives the same pairs', () {
      final v = verbindungen(kandidaten, 7);
      expect(v, hasLength(1));
      expect(v.single.wort, 'Pyramiden');
      expect({v.single.a.welt, v.single.b.welt}, {'materie', 'ursprung'});
      expect(verbindungen(kandidaten, 7).single.a.id, v.single.a.id);
    });
  });

  group('Zeitreise', () {
    test('reads German time spans', () {
      Zeitspanne z(String s) => leseZeit(s, heute: 2026)!;
      expect((z('1717 bis heute').von, z('1717 bis heute').bis), (1717, 2026));
      expect(
          (z('12. bis 14. Jahrhundert').von, z('12. bis 14. Jahrhundert').bis),
          (1100, 1399));
      expect(z('3. Jh. v. Chr. bis heute').von, -300);
      expect(z('5. Jt. v. Chr. bis heute').von, -5000);
      expect(z('um 380 v. Chr.').von, -380);
      expect(z('vor 780.000 Jahren bis heute').von, 2026 - 780000);
      expect(z('über 2.100 Jahre').von, 2026 - 2100);
      expect((z('1899 und 1995').von, z('1899 und 1995').bis), (1899, 1995));
      expect(z('heute').von, 2026);
      expect(z('98').von, 98);
      expect(leseZeit('Post vom Amt'), isNull);
    });

    test('epochs follow each other without gaps', () {
      final e = epochen(2026);
      for (var i = 1; i < e.length; i++) {
        expect(e[i].von, e[i - 1].bis + 1, reason: e[i].name);
      }
      expect(e.last.bis, 2026);
    });

    test('finds things of the app in a time, oldest first', () {
      final f = zeitFunde(1100, 1399, heute: 2026);
      expect(f, isNotEmpty);
      for (var i = 1; i < f.length; i++) {
        expect(f[i].jahr >= f[i - 1].jahr, isTrue);
      }
      expect(f.every((x) => x.jahr >= 1100 && x.jahr <= 1399), isTrue);
      expect(zeitFunde(-14000000000, -3001).any((x) => x.art == 'Zeitleiste'),
          isTrue);
    });

    test('years for the screen', () {
      expect(jahrText(1517), '1517');
      expect(jahrText(-380), '380 v. Chr.');
      expect(jahrText(-13800000000), 'vor 13,8 Mrd. Jahren');
      expect(jahrText(-2500000), 'vor 3 Mio. Jahren');
    });
  });

  group('Wissenstresor', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('keeps a passage once, edits, deletes', () async {
      final a = await Tresor.lege(
          art: 'stelle', text: 'Am Anfang war das Wort.', titel: 'Buch');
      await Tresor.lege(
          art: 'stelle', text: 'Am Anfang war das Wort.', titel: 'Buch');
      expect(await Tresor.alle(), hasLength(1));
      await Tresor.aendere(a.mitNotiz('Schön'));
      expect((await Tresor.alle()).single.notiz, 'Schön');
      await Tresor.entferne(a.id);
      expect(await Tresor.alle(), isEmpty);
    });

    test('exports Markdown with all parts', () {
      final md = tresorAlsMarkdown(
        eigene: [
          TresorEintrag(
              id: '1',
              art: 'stelle',
              text: 'Zeile eins\nZeile zwei',
              zeit: DateTime(2026, 12, 19),
              titel: 'Faust',
              notiz: 'Merken'),
          TresorEintrag(
              id: '2',
              art: 'notiz',
              text: '',
              notiz: 'Eigene Idee',
              zeit: DateTime(2026, 12, 18)),
        ],
        gemerkt: const [TresorZeile('Die Templer', 'Vorhang')],
        lesezeichen: const [TresorZeile('Faust', '')],
        stand: DateTime(2026, 12, 19),
      );
      expect(md, startsWith('# Mein Wissenstresor'));
      expect(md, contains('> Zeile eins\n> Zeile zwei'));
      expect(md, contains('— Faust, 19.12.2026'));
      expect(md, contains('Meine Notiz: Merken'));
      expect(md, contains('Eigene Idee'));
      expect(md, contains('- Die Templer (Vorhang)'));
      expect(md, contains('- Faust'));
      expect(tresorAlsMarkdown(eigene: const []), endsWith('Noch leer.'));
    });

    test('search ignores case', () {
      expect(tresorPasst('TEMPL', ['Die Templer']), isTrue);
      expect(tresorPasst('', ['x']), isTrue);
      expect(tresorPasst('Gral', ['Templer']), isFalse);
    });
  });

  group('Lesespur', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('remembers, pauses, forgets a word, deletes', () async {
      await LeseSpur.merke(
          quelle: 'buch',
          id: 'faust',
          titel: 'Faust',
          welt: 'vorhang',
          text: 'Mephisto und Gretchen');
      await LeseSpur.merke(
          quelle: 'buch',
          id: 'faust',
          titel: 'Faust',
          welt: 'vorhang',
          text: 'Mephisto');
      expect(await LeseSpur.alle(), hasLength(1),
          reason: 'same page within 30 minutes');
      await LeseSpur.vergissWort(wortStamm('Mephisto'));
      expect((await LeseSpur.alle()).single.worte, isNot(contains('Mephisto')));
      await LeseSpur.setzePausiert(true);
      await LeseSpur.merke(
          quelle: 'lehre', id: 'x', titel: 'Neu', welt: 'energie');
      expect(await LeseSpur.alle(), hasLength(1));
      await LeseSpur.loeschen();
      expect(await LeseSpur.alle(), isEmpty);
    });

    test('feedback changes factors, forgetting sets zero', () async {
      await Vorlieben.rueckmeldung('lehre|x', ['templ'], true);
      expect((await Vorlieben.themen())['templ'], 1.5);
      await Vorlieben.rueckmeldung('lehre|y', ['templ'], false);
      expect((await Vorlieben.abgelehnt()), contains('lehre|y'));
      await Vorlieben.vergiss('templ');
      expect((await Vorlieben.themen())['templ'], 0);
      await Vorlieben.loeschen();
      expect(await Vorlieben.themen(), isEmpty);
    });
  });

  group('Weltblick', () {
    test('reads earthquakes, strongest first', () {
      final b = lesePlanetBeben({
        'items': [
          {
            'mag': 4.6,
            'placeDe': 'Ort A',
            'time': '2026-12-19T06:00:00Z',
            'depthKm': 10
          },
          {
            'mag': 6.1,
            'place': 'Place B',
            'time': '2026-12-19T05:00:00Z',
            'tsunami': true
          },
          {'mag': 'x', 'time': 'kaputt'},
        ],
      });
      expect(b.map((x) => x.staerke), [6.1, 4.6]);
      expect(b.first.tsunami, isTrue);
      expect(b.last.ort, 'Ort A');
    });

    test('space weather, ISS, weather and Wikipedia', () {
      final kp = leseKp({
        'items': [
          {'time': '2026-12-19 06:00', 'kp': 5.3, 'level': 'Sturm'},
          {'time': '2026-12-19 03:00', 'kp': 2},
        ],
      })!;
      expect(kp.kp, 5.3);
      expect(kp.verlauf, [2.0, 5.3]);
      expect(kp.bedeutung, contains('Sturm'));
      expect(leseKp({'items': []}), isNull);

      final iss = leseIss({
        'iss': {
          'lat': 50.0,
          'lon': 10.0,
          'altitudeKm': 420,
          'visibility': 'eclipsed'
        },
      })!;
      expect(iss.gebiet, 'über Europa');
      expect(iss.imSchatten, isTrue);
      expect(grobesGebiet(-70, 0), 'über der Antarktis');
      expect(grobesGebiet(0, -150), 'über dem Pazifik');
      expect(koordinaten(52.52, -13.4), '52,5° N, 13,4° W');

      final w = leseWetter({
        'current': {
          'temperature_2m': 3.4,
          'wind_speed_10m': 12,
          'weather_code': 61,
          'is_day': 0
        },
      })!;
      expect(w.beschreibung, 'Regen');
      expect(w.tag, isFalse);
      expect(wetterText(1234), 'Wetter unbekannt');

      final wiki = leseWiki({
        'nachrichten': [
          {
            'text': ' Etwas ist passiert. ',
            'url': 'https://de.wikipedia.org/wiki/X'
          },
          {'text': ''},
        ],
        'tag': [
          {'jahr': 1903, 'text': 'Motorflug'},
          {'jahr': 'x', 'text': 'kaputt'},
        ],
      });
      expect(wiki.nachrichten.single.text, 'Etwas ist passiert.');
      expect(wiki.tag.single.jahr, 1903);
    });

    test('natural events keep only titled ones', () {
      final e = leseEreignisse({
        'items': [
          {
            'titleDe': 'Waldbrand',
            'categoryDe': 'Feuer',
            'last': '2026-12-18T00:00:00Z',
            'links': [
              {'url': 'https://eonet'}
            ]
          },
          {'title': ''},
        ],
      });
      expect(e.single.titel, 'Waldbrand');
      expect(e.single.url, 'https://eonet');
    });
  });

  group('Lesebegleiter und Räume', () {
    test('page text for the AI ends at a sentence', () {
      final lang = List.filled(400, 'Ein Satz hier.').join(' ');
      final s = stelleFuerKi(lang, max: 100);
      expect(s.length <= 100, isTrue);
      expect(s, endsWith('.'));
      expect(stelleFuerKi('  kurz   und  knapp '), 'kurz und knapp');
    });

    test('chapter text keeps whole paragraphs under the limit', () {
      final t = kapitelFuerKi(['Erster.', '', 'Zweiter.', 'x' * 50], max: 30);
      expect(t, 'Erster.\n\nZweiter.');
    });

    test('reads the AI answer', () {
      final e = StelleErklaert.aus({
        'einfach': 'Ganz einfach.',
        'worte': [
          {'wort': 'Retorte', 'bedeutung': 'Glasgefäß'},
          {'wort': ''},
        ],
      })!;
      expect(e.worte.single.wort, 'Retorte');
      expect(StelleErklaert.aus({'einfach': ''}), isNull);
    });

    test('room checks before sending', () {
      expect(pruefeRaumTitel('ab'), isNotNull);
      expect(pruefeRaumTitel('Die Templer'), isNull);
      expect(pruefeLink('javascript:alert(1)'), isNotNull);
      expect(pruefeLink('https://de.wikipedia.org/wiki/Templer'), isNull);
      final r = Forschungsraum.aus({
        'id': 'r1',
        'title': 'Templer',
        'owner_name': 'Anna',
        'is_owner': false,
        'state': 'invited',
        'members': 2,
        'items': 0,
        'updated_at': '2026-12-19T10:00:00Z',
      });
      expect(r.eingeladen, isTrue);
      expect(r.meiner, isFalse);
      expect(r.von, 'Anna');
    });

    test('storage sizes in plain words', () {
      expect(speicherText(800 * 1024), '800 KB');
      expect(speicherText(1536 * 1024), '1,5 MB');
    });
  });
}
