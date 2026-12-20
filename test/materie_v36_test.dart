// Materie: tools sorted by question, inputs that survive a change of tabs,
// the own live point, calculated chances, open questions and the Macht-Netz.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/macht_netz.dart';
import 'package:weltenbibliothek/screens/materie/event_predictor_screen.dart';
import 'package:weltenbibliothek/screens/materie/power_network_mapper_screen.dart';
import 'package:weltenbibliothek/screens/materie/tools/osint_tools_hub.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche_quellen.dart';
import 'package:weltenbibliothek/services/ereignis_aussichten.dart';
import 'package:weltenbibliothek/services/macht_netz_service.dart';
import 'package:weltenbibliothek/widgets/karten/karten_live_pin.dart';
import 'package:weltenbibliothek/widgets/wb/wb_behalten.dart';

/// Every tool the area had before, plus the three pages nothing led to.
const _alle = {
  'manipulation', 'bild', 'quervergleich', 'archive', 'netz', 'machtnetz', //
  'power_network', 'pinnwand', 'ereignisse', 'konflikte', 'fluege',
  'ausfaelle', 'cyber', 'personen', 'telefon', 'domain', 'ip', 'versionen',
  'krypto', 'passwort', 'email', 'vorhersage', 'prognosen', 'laender',
  'wirtschaft', 'reise', 'geo', 'seekabel',
};

class _Aussichten extends EreignisAussichten {
  const _Aussichten({this.kaputt = false});
  final bool kaputt;

  @override
  Future<List<BebenAussicht>> beben() async {
    if (kaputt) throw StateError('offline');
    return const [
      BebenAussicht(
          was: 'Stärke 7 oder mehr, weltweit',
          zeitraum: 'in den nächsten 30 Tagen',
          anzahl: 711,
          prozent: 68),
    ];
  }

  @override
  Future<SonnenAussicht> sonne() async => SonnenAussicht(
      DateTime(2026, 12, 19), const [20, 15, 10], const [1, 1, 0]);

  @override
  Future<SturmAussicht> sturm() async =>
      SturmAussicht(3.33, DateTime.utc(2026, 12, 22, 21));
}

class _Tipps extends TippQuelle {
  _Tipps({this.drin = true});
  final bool drin;
  final gesendet = <(String, bool)>[];

  @override
  bool get angemeldet => drin;

  @override
  Future<TippDaten> laden() async => TippDaten(
        const {'uno-mitglieder-2028': TippStand(3, 1)},
        {for (final g in gesendet) g.$1: g.$2},
      );

  @override
  Future<void> tippen(String frage, bool ja) async => gesendet.add((frage, ja));
}

class _Netz extends MachtNetzService {
  const _Netz();

  @override
  Future<List<MachtDetail>> details(String id) async => const [
        MachtDetail('Geschäftsführung', ['Probe Person']),
      ];
}

void _handy(WidgetTester tester, {double hoehe = 800}) {
  tester.view.physicalSize = Size(360 * 3, hoehe * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('tools', () {
    test('every tool is there exactly once', () {
      final ids = [
        for (final t in kMaterieTools)
          for (final x in t.tools) x.id,
      ];
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids, hasLength(50));
      expect(ids, containsAll(_alle));
    });

    test('every tile is a question', () {
      for (final t in kMaterieTools) {
        expect(t.label, endsWith('?'));
        expect(t.tools, isNotEmpty, reason: t.label);
      }
    });

    test('the search knows the new entries', () async {
      final q = appSuche.quelle('werkzeug')! as LokaleQuelle;
      for (final wort in [
        'Tiefer graben',
        'Themen beobachten',
        'Quervergleich',
        'Macht-Netz',
        'Ereignis-Vorhersage',
      ]) {
        expect((await q.suche(wort)).map((t) => t.titel), contains(wort));
      }
    });

    testWidgets('a typed word survives a look at the next tool',
        (tester) async {
      _handy(tester);
      final tile = MaterieToolTile('netz', Icons.search, 'Probe?', '', [
        MaterieTool('eins', 'Eins', '',
            (_) => const Scaffold(body: TextField(key: Key('feld')))),
        MaterieTool(
            'zwei', 'Zwei', '', (_) => const Scaffold(body: Text('Seite 2'))),
      ]);
      await tester.pumpWidget(MaterialApp(home: MaterieToolHost(tile: tile)));
      await tester.enterText(find.byKey(const Key('feld')), 'Pyramide');
      await tester.tap(find.text('Zwei'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Seite 2'), findsOneWidget);
      expect(find.text('Pyramide'), findsNothing);
      await tester.tap(find.text('Eins'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Pyramide'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  testWidgets('WBBehalten keeps the page of a TabBarView', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar:
              TabBar(tabs: [Tab(text: 'A'), Tab(text: 'B'), Tab(text: 'C')]),
          body: TabBarView(children: [
            WBBehalten(child: TextField()),
            Text('b'),
            Text('c'),
          ]),
        ),
      ),
    ));
    await tester.enterText(find.byType(TextField), 'Entwurf');
    await tester.tap(find.text('C'));
    await tester.pumpAndSettle();
    expect(find.text('Entwurf'), findsNothing);
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.text('Entwurf'), findsOneWidget);
  });

  group('live point', () {
    test('the position is rounded to about one kilometre', () {
      final p = livePunktGerundet(52.520008, 13.404954);
      expect(p.latitude, 52.52);
      expect(p.longitude, 13.4);
    });

    testWidgets('nothing is chosen unless the person says so', (tester) async {
      _handy(tester);
      final wahl = <LivePunktWahl?>[];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => wahl.add(await kartenLivePunktWaehlen(
                  context,
                  farbe: Colors.blue,
                  flaeche: Colors.black)),
              child: const Text('auf'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('auf'));
      await tester.pumpAndSettle();
      expect(
          find.textContaining('Es wird noch nichts gesendet'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect(wahl, [null]);

      await tester.tap(find.text('auf'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mitte der Karte nehmen'));
      await tester.pumpAndSettle();
      expect(wahl, [null, LivePunktWahl.mitte]);
    });
  });

  group('chances', () {
    test('Poisson chance from counted events', () {
      // One event a year: 63 % within a year.
      expect(chanceInProzent(anzahl: 10, beobachtet: 3650, tage: 365),
          closeTo(63.2, 0.1));
      expect(chanceInProzent(anzahl: 0, beobachtet: 3650, tage: 365), 0);
      expect(chanceInProzent(anzahl: 5, beobachtet: 0, tage: 365), 0);
    });

    test('never promises certainty', () {
      expect(prozentText(0), 'unter 1 %');
      expect(prozentText(99.9), 'über 99 %');
      expect(prozentText(68.4), '68 %');
    });

    test('newest solar forecast wins, broken rows are left out', () {
      Map<String, Object?> zeile(String tag, Object? m) => {
            'date': tag,
            for (var i = 1; i <= 3; i++) 'm_class_${i}_day': m,
            for (var i = 1; i <= 3; i++) 'x_class_${i}_day': 1,
          };
      final s = parseSonne([
        zeile('2026-12-18T00:00:00', 25),
        zeile('2026-12-19T00:00:00', 20),
        zeile('2026-12-20T00:00:00', null),
      ])!;
      expect(s.datum, DateTime(2026, 12, 19));
      expect(s.stark, [20, 20, 20]);
      expect(parseSonne({'error': 1}), isNull);
    });

    test('only forecast values count for the storm', () {
      final s = parseSturm([
        {'time_tag': '2026-12-19T00:00:00', 'kp': 8.0, 'observed': 'observed'},
        {
          'time_tag': '2026-12-21T03:00:00',
          'kp': 5.33,
          'observed': 'predicted'
        },
        {'time_tag': '2026-12-21T06:00:00', 'kp': 2, 'observed': 'predicted'},
      ])!;
      expect(s.kp, 5.33);
      expect(s.wann, DateTime.utc(2026, 12, 21, 3));
      expect(s.text, contains('Norden Europas'));
      expect(parseSturm(const []), isNull);
    });
  });

  group('open questions', () {
    test('ids fit the server and are unique', () {
      final ids = [...offeneFragen.map((f) => f.id), ...frueheresThema.keys];
      expect(ids.toSet(), hasLength(ids.length));
      for (final id in ids) {
        expect(id, matches(RegExp(r'^[a-z0-9][a-z0-9-]{1,79}$')));
        expect(fragenTitel(id), isNot(id));
      }
      for (final f in offeneFragen) {
        expect(f.url, startsWith('https://'));
      }
    });

    test('a question runs until the end of its last day', () {
      final f = offeneFragen.first;
      expect(f.laeuft(DateTime(2027, 12, 31, 23)), isTrue);
      expect(f.laeuft(DateTime(2028, 1, 1, 1)), isFalse);
    });

    test('votes are counted as yes and no', () {
      final s = zaehleTipps([
        {'prediction_id': 'a', 'vote': 1},
        {'prediction_id': 'a', 'vote': 0},
        {'prediction_id': 'a', 'vote': 1},
        {'prediction_id': '', 'vote': 1},
      ]);
      expect(s.keys, ['a']);
      expect((s['a']!.ja, s['a']!.nein), (2, 1));
    });

    testWidgets('tipping saves the answer', (tester) async {
      _handy(tester, hoehe: 2400);
      final tipps = _Tipps();
      await tester.pumpWidget(MaterialApp(
        home: EventPredictorScreen(
            aussichten: const _Aussichten(), tipps: tipps, reiter: 1),
      ));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Ja').first);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tipps.gesendet, [(offeneFragen.first.id, true)]);
      expect(find.textContaining('Dein Tipp: Ja'), findsWidgets);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a failed source says so and offers a retry', (tester) async {
      _handy(tester);
      await tester.pumpWidget(MaterialApp(
        home: EventPredictorScreen(
            aussichten: const _Aussichten(kaputt: true), tipps: _Tipps()),
      ));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Die Erdbebenwarte antwortet gerade nicht.'),
          findsOneWidget);
      expect(find.text('Noch einmal'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('Macht-Netz', () {
    test('links point to known entries and nobody to himself', () {
      final ids = machtOrte.map((o) => o.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      for (final l in machtLinks) {
        expect(ids, contains(l.von));
        expect(ids, contains(l.zu));
        expect(l.von, isNot(l.zu));
        expect(l.prozent != null, l.bezug == MachtBezug.anteil);
        expect(l.jahr != null, l.bezug == MachtBezug.anteil);
      }
    });

    test('a link reads right from both ends', () {
      const l = MachtLink('a', 'b', MachtBezug.anteil, 7.5, 2025);
      expect(bezugText(l, 'b'), 'hält hier 7,5 % (Stand 2025)');
      expect(bezugText(l, 'a'), 'Anteil von 7,5 % (Stand 2025)');
      const t = MachtLink('a', 'b', MachtBezug.tochter);
      expect(bezugText(t, 'b'), 'steht darüber');
      expect(bezugText(t, 'a'), 'gehört dazu');
    });

    Map<String, Object?> angabe(String id,
            {String rang = 'normal', bool ende = false}) =>
        {
          'rank': rang,
          'mainsnak': {
            'datavalue': {
              'value': {'id': id}
            }
          },
          if (ende) 'qualifiers': {'P582': <Object?>[]},
        };

    test('former and withdrawn statements are left out', () {
      final d = parseMachtDetails({
        'entities': {
          'Q1': {
            'claims': {
              'P169': [
                angabe('Q10', ende: true),
                angabe('Q11'),
                angabe('Q12', rang: 'deprecated'),
              ],
              'P127': [angabe('Q20'), angabe('Q21', rang: 'preferred')],
            }
          }
        }
      }, 'Q1');
      expect(d['Geschäftsführung'], ['Q11']);
      expect(d['Eigentümer und Anteilseigner'], ['Q21']);
      expect(parseMachtDetails('kaputt', 'Q1'), isEmpty);
    });

    test('names come in German first', () {
      expect(
          parseMachtNamen({
            'entities': {
              'Q1': {
                'labels': {
                  'de': {'value': 'Eins'},
                  'en': {'value': 'One'}
                }
              },
              'Q2': {
                'labels': {
                  'en': {'value': 'Two'}
                }
              },
              'Q3': {'labels': <String, Object?>{}},
            }
          }),
          {'Q1': 'Eins', 'Q2': 'Two'});
    });

    testWidgets('search opens an entry with its links and leadership',
        (tester) async {
      _handy(tester);
      await tester.pumpWidget(
          const MaterialApp(home: PowerNetworkMapperScreen(service: _Netz())));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.enterText(find.byType(TextField), 'youtube');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('YouTube'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Google'), findsOneWidget);
      expect(find.text('steht darüber'), findsOneWidget);
      expect(find.text('Probe Person'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
