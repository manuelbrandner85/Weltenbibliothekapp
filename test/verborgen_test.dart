import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_katalog.dart';
import 'package:weltenbibliothek/data/verborgen/akten_offen.dart';
import 'package:weltenbibliothek/data/verborgen/darknet.dart';
import 'package:weltenbibliothek/data/verborgen/darknet_akten.dart';
import 'package:weltenbibliothek/data/verborgen/familie.dart';
import 'package:weltenbibliothek/data/verborgen/forscher.dart';
import 'package:weltenbibliothek/data/verborgen/orte_oben.dart';
import 'package:weltenbibliothek/data/verborgen/patente.dart';
import 'package:weltenbibliothek/data/verborgen/sperrfristen.dart';
import 'package:weltenbibliothek/data/verborgen/tonbaender.dart';
import 'package:weltenbibliothek/data/verborgen/verborgen_modell.dart';
import 'package:weltenbibliothek/data/verborgen/zahlensender.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/widgets/cinematic_intro.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/antrag_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/darknet_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/fall_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/orte_oben_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/sperrfrist_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/verborgene_akten_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/verborgene_recherche_screen.dart';
import 'package:weltenbibliothek/services/app_suche/app_suche_verborgen.dart';
import 'package:weltenbibliothek/services/door_service.dart';
import 'package:weltenbibliothek/services/frag_den_staat.dart';
import 'package:weltenbibliothek/services/sperrfrist_erinnerung.dart';
import 'package:weltenbibliothek/services/verborgene_recherche.dart';

const _seiten = 'https://weltenbibliothek-web.pages.dev/';

const _alle = <VerborgenFall>[
  ...darknetAkten,
  ...darknetLegenden,
  ...geheimeErfindungen,
  ...zahlensender,
  ...tonbaender,
  ...verschwundene,
];

void _https(String url, String wo) {
  final u = Uri.tryParse(url);
  expect(u != null && u.scheme == 'https' && u.host.contains('.'), isTrue,
      reason: '$wo: $url');
  expect(url.contains(' '), isFalse, reason: '$wo: $url');
}

/// A small phone with large type.
/// A [hoehe] above 800 shows a long page at once.
Future<void> _zeige(WidgetTester tester, Widget seite,
    {double hoehe = 800}) async {
  tester.view.physicalSize = Size(360, hoehe);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: ThemeData.dark(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: const TextScaler.linear(1.6)),
      child: child!,
    ),
    home: seite,
  ));
  await tester.pump(const Duration(milliseconds: 600));
}

/// Scrolls a page to its end, so that every part is laid out once.
Future<void> _bisUnten(WidgetTester tester) async {
  final liste = find.byType(Scrollable).first;
  for (var i = 0; i < 30; i++) {
    await tester.drag(liste, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(tester.takeException(), isNull);
}

void _tor(WidgetTester tester, Object? Function(MethodCall) antwort) {
  final m = tester.binding.defaultBinaryMessenger;
  m.setMockMethodCallHandler(
      DoorService.channel, (call) async => antwort(call));
  addTearDown(() => m.setMockMethodCallHandler(DoorService.channel, null));
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('Inhalt', () {
    test('every case is complete, with its sources', () {
      expect(_alle.map((f) => f.id).toSet(), hasLength(_alle.length));
      for (final f in _alle) {
        expect(f.titel, isNotEmpty);
        expect(f.zeit, isNotEmpty, reason: f.id);
        expect(f.kurz, isNotEmpty, reason: f.id);
        expect(f.belegt, isNotEmpty, reason: f.id);
        expect(f.quellen, isNotEmpty, reason: f.id);
        for (final q in f.quellen) {
          _https(q.url, f.id);
        }
        for (final t in f.toene) {
          _https(t.ton, f.id);
          _https(t.url, f.id);
          expect(t.ton, endsWith('.mp3'));
          expect(t.lizenz, isNotEmpty, reason: t.titel);
          expect(t.herkunft, isNotEmpty, reason: t.titel);
        }
        for (final o in f.originale) {
          _https(o.url, f.id);
          expect(o.manifest.isNotEmpty || o.seiten.isNotEmpty, isTrue);
          for (final s in o.seiten) {
            _https(s.bild, f.id);
            if (s.bild.startsWith(_seiten)) {
              final datei = s.bild.substring(_seiten.length);
              expect(File('pages_extra/$datei').existsSync(), isTrue,
                  reason: datei);
            }
          }
          for (final k in o.erklaerungen.keys) {
            expect(o.seiten.isEmpty || k < o.seiten.length, isTrue,
                reason: '${o.titel} $k');
          }
        }
        for (final b in f.bilder) {
          expect(File('pages_extra/${b.datei}').existsSync(), isTrue,
              reason: b.datei);
          _https(b.url, f.id);
          expect(b.text, isNotEmpty);
        }
      }
    });

    test('tape and station cases can be heard', () {
      for (final f in [...tonbaender, ...zahlensender]) {
        expect(f.toene, isNotEmpty, reason: f.id);
      }
    });

    test('three levels; the deep web leads to databases', () {
      expect(
          netzEbenen.map((e) => e.id), ['oberflaeche', 'deepweb', 'darknet']);
      expect(netzEbenen[1].ziele.length, greaterThan(15));
      for (final z in [
        for (final e in netzEbenen) ...e.ziele,
        ...familieZiele,
        conetProjekt,
      ]) {
        _https(z.url, z.name);
        expect(z.satz, isNotEmpty, reason: z.name);
      }
    });

    test('every door has a valid address and its proof', () {
      expect(gepruefteTueren.map((t) => t.id).toSet(),
          hasLength(gepruefteTueren.length));
      for (final t in gepruefteTueren) {
        final teile = Uri.parse(t.onion).host.split('.');
        expect(DoorService.isOnion(teile.sublist(teile.length - 2).join('.')),
            isTrue,
            reason: t.name);
        expect(t.moreHosts.every(DoorService.isOnion), isTrue, reason: t.name);
        _https(t.normal, t.name);
        _https(t.beleg, t.name);
        expect(t.belegText, isNotEmpty);
      }
    });

    test('drop boxes for whistleblowers come from SecureDrop, no markets', () {
      final boxen = gepruefteTueren.where((t) => t.briefkasten).toList();
      expect(boxen.length, greaterThanOrEqualTo(10));
      for (final t in boxen) {
        expect(t.belegText, contains('SecureDrop'), reason: t.name);
      }
      final verboten = RegExp(r'market|shop|drug|carding|search|suche',
          caseSensitive: false);
      for (final t in gepruefteTueren) {
        expect(verboten.hasMatch('${t.name} ${t.onion}'), isFalse,
            reason: t.name);
      }
    });

    test('both releases of every page are there', () {
      for (final p in schwaerzungsPaare) {
        for (final d in [p.alt, p.neu]) {
          final f = File('pages_extra/$d');
          expect(f.existsSync(), isTrue, reason: d);
          expect(f.lengthSync(), lessThan(260 * 1024), reason: d);
        }
        _https(p.quelle.url, p.id);
      }
    });

    test('places: ids, dates and links to files', () {
      final akten = {
        for (final b in alleAktenBereiche)
          for (final t in b.themen) t.id,
      };
      for (final o in orteVonOben) {
        expect(o.staende, isNotEmpty, reason: o.id);
        expect(o.staende.every((s) => s.jahr < waybackHeute.jahr), isTrue);
        if (o.akte.isNotEmpty) expect(akten, contains(o.akte));
        if (o.fall.isNotEmpty) {
          expect(darknetAkten.map((f) => f.id), contains(o.fall));
        }
        _https(o.quelle.url, o.id);
      }
    });

    test('search entries have their own ids', () {
      final ids = verborgenTreffer().map((t) => t.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('the message of 2012 comes out at four places', () {
      expect(zurueckschieben(cicadaGeheim, cicadaSchluessel),
          startsWith('http://i.imgur.com/m9sYK'));
    });
  });

  group('Sperrfristen', () {
    OffeneFrist von(String id, DateTime jetzt) =>
        kommendeFristen(jetzt).firstWhere((f) => f.frist.id == id);

    test('yearly rules count on, single dates disappear', () {
      final jetzt = DateTime(2026, 12, 20);
      final usa = von('usa_25', jetzt);
      expect(usa.am, DateTime(2026, 12, 31));
      expect(usa.frist.titelFuer(usa.am), contains('2001'));
      expect(von('usa_25', DateTime(2026, 12, 31, 23)).am.year, 2026);
      expect(von('usa_25', DateTime(2027, 1, 1)).am.year, 2027);
      expect(von('nobel', jetzt).frist.titelFuer(von('nobel', jetzt).am),
          contains('1976'));
      expect(von('king', jetzt).am, DateTime(2027, 1, 31));
      expect(kommendeFristen(DateTime(2027, 2, 1)).map((f) => f.frist.id),
          isNot(contains('king')));
      final tage = [for (final f in kommendeFristen(jetzt)) f.am];
      expect(tage, [...tage]..sort());
    });

    test('the words for the waiting time', () {
      final jetzt = DateTime(2026, 12, 20);
      expect(fristDauer(von('usa_25', jetzt), jetzt), 'in 11 Tagen');
      expect(fristDatum(von('usa_25', jetzt)), '31. Dezember 2026');
      expect(fristDatum(von('p26', jetzt)), 'Im Jahr 2041');
      final silvester = DateTime(2026, 12, 31);
      expect(fristDauer(von('usa_25', silvester), silvester), 'heute');
    });

    test('the bell rings at ten and never for what is far away', () {
      final usa = sperrfristen.firstWhere((f) => f.id == 'usa_25');
      final krypta = sperrfristen.firstWhere((f) => f.id == 'krypta');
      final trump = sperrfristen.firstWhere((f) => f.id == 'trump');
      final king = sperrfristen.firstWhere((f) => f.id == 'king');
      expect(SperrfristErinnerung.klingeltAm(usa, DateTime(2026, 12, 20)),
          DateTime(2026, 12, 31, 10));
      expect(SperrfristErinnerung.klingeltAm(usa, DateTime(2026, 12, 31, 12)),
          DateTime(2027, 12, 31, 10));
      expect(SperrfristErinnerung.klingeltAm(king, DateTime(2027, 1, 31, 12)),
          isNull);
      expect(SperrfristErinnerung.klingeltAm(krypta, DateTime(2026, 12, 20)),
          isNull);
      expect(SperrfristErinnerung.klingeltAm(trump, DateTime(2026, 12, 20)),
          isNull);
    });
  });

  group('Netz', () {
    test('the request form opens with everything filled in', () {
      const b = Behoerde(
          name: 'X', kuerzel: 'amt-x', ebene: 'Bund', anfragen: 0, hinweis: '');
      final u = FragDenStaat.antrag(b, ' Akte & Co ', 'Zeile 1\nZeile 2');
      expect(u.host, 'fragdenstaat.de');
      expect(u.path, '/anfrage-stellen/an/amt-x/');
      expect(u.queryParameters,
          {'subject': 'Akte & Co', 'body': 'Zeile 1\nZeile 2'});
      expect('$u', isNot(contains('+')));
    });

    test('bodies with a broken address are left out', () async {
      final dienst = FragDenStaat(client: MockClient((r) async {
        expect(r.url.queryParameters['q'], 'Innen');
        return http.Response.bytes(
            utf8.encode(jsonEncode({
              'objects': [
                {
                  'name': 'Ministerium für Inneres',
                  'slug': 'ministerium-inneres',
                  'jurisdiction': {'name': 'Bund'},
                  'number_of_requests': 7,
                },
                {'name': 'Falsch', 'slug': '../x'},
              ]
            })),
            200);
      }));
      final l = await dienst.suche('Innen');
      expect(l.single.name, 'Ministerium für Inneres');
      expect(l.single.anfragen, 7);
    });

    test('archives: hits, missing ones by name, silence as an error', () async {
      VerborgeneRecherche mit(Object body,
              [int code = 200]) =>
          VerborgeneRecherche(
              client: MockClient((_) async =>
                  http.Response.bytes(utf8.encode(jsonEncode(body)), code)));
      final s = await mit({
        'items': [
          {'title': 'A', 'url': 'https://a.de/1', 'source': 'CIA'},
          {'title': 'B', 'url': 'javascript:1', 'source': 'CIA'},
        ],
        'hasMore': true,
        'failedSources': ['NASA'],
      }).suche('x');
      expect(s.funde.single.titel, 'A');
      expect(s.mehr, isTrue);
      expect(s.ausgefallen, ['NASA']);
      expect(mit({'unavailable': true, 'items': <Object>[]}).suche('x'),
          throwsA(isA<ArchiveStumm>()));
      expect(mit({}, 404).suche('x'), throwsA(isA<ArchiveStumm>()));
    });
  });

  group('Seiten auf kleinem Handy mit großer Schrift', () {
    final seiten = <String, Widget>{
      'darknet': const DarknetScreen(),
      'akten': const VerborgeneAktenScreen(),
      'darknetakten': const DarknetAktenScreen(),
      'legenden': const DarknetLegendenScreen(),
      'schwaerzung': const SchwaerzungScreen(),
      'paar': SchwaerzungsPaarScreen(schwaerzungsPaare.first),
      'fristen': SperrfristScreen(jetzt: DateTime(2026, 12, 20)),
      'antrag': const AntragScreen(),
      'schreiben': const AntragSchreibenScreen(Behoerde(
          name: 'Bundesministerium des Innern und für Heimat',
          kuerzel: 'bmi',
          ebene: 'Bund',
          anfragen: 3,
          hinweis: 'Bitte beachten.')),
      'familie': const FamilieScreen(),
      'erfindungen': const ErfindungenScreen(),
      'orte': const OrteObenScreen(),
      'ort': OrtObenScreen(orteVonOben.first),
      'sender': const ZahlensenderScreen(),
      'baender': const TonbaenderScreen(),
      'forscher': const VerschwundeneScreen(),
      'recherche': const VerborgeneRechercheScreen(),
      for (final f in _alle) 'fall ${f.id}': VerborgenFallScreen(fall: f),
    };
    for (final e in seiten.entries) {
      testWidgets(e.key, (tester) async {
        await _zeige(tester, e.value);
        expect(tester.takeException(), isNull);
        await _bisUnten(tester);
      });
    }
  });

  testWidgets('three levels down, then the doors', (tester) async {
    await _zeige(tester, const OberflaecheScreen(), hoehe: 8000);
    expect(find.text('Wikipedia'), findsOneWidget);
    await tester.tap(find.text('Das Deep Web'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Wikipedia'), findsNothing);
    await tester.tap(find.text('Das Darknet'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Eine Ebene tiefer'), findsNothing);
    expect(find.text('Geprüfte Türen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('older versions get the normal address, not a dead button',
      (tester) async {
    _tor(tester, (_) => false);
    await _zeige(tester, const TuerenScreen());
    await tester.pump();
    expect(find.textContaining('App-Version 5.82.0'), findsOneWidget);
    await _bisUnten(tester);
    expect(find.text('Tür öffnen'), findsNothing);
    expect(find.text('Normale Adresse'), findsWidgets);
  });

  testWidgets('new versions open the door with only its own hosts',
      (tester) async {
    final rufe = <MethodCall>[];
    _tor(tester, (c) {
      rufe.add(c);
      return true;
    });
    await _zeige(tester, const TuerenScreen());
    await tester.pump();
    expect(find.textContaining('App-Version 5.82.0'), findsNothing);
    final knopf = find.text('Tür öffnen').first;
    await tester.ensureVisible(knopf);
    await tester.pump();
    await tester.tap(knopf);
    await tester.pump();
    final args = rufe.last.arguments as Map;
    expect(rufe.last.method, 'open');
    expect(args['url'], gepruefteTueren.first.onion);
    expect(
        args['hosts'], hasLength(1 + gepruefteTueren.first.moreHosts.length));
  });

  testWidgets('the puzzle opens only at the right place', (tester) async {
    await _zeige(tester,
        const Scaffold(body: SingleChildScrollView(child: CicadaRaetsel())));
    expect(find.text('Das Bild im Archiv öffnen'), findsNothing);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(4);
    await tester.pump();
    expect(find.text('Das Bild im Archiv öffnen'), findsOneWidget);
    expect(find.textContaining('imgur'), findsOneWidget);
  });

  testWidgets('the form insists on real words', (tester) async {
    await _zeige(
        tester,
        const AntragSchreibenScreen(Behoerde(
            name: 'Amt', kuerzel: 'amt', ebene: '', anfragen: 0, hinweis: '')),
        hoehe: 4000);
    final knopf = find.text('Auf FragDenStaat öffnen');
    await tester.tap(knopf);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Pünktchen'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a failed search says so and can be repeated', (tester) async {
    var rufe = 0;
    await _zeige(
        tester,
        VerborgeneRechercheScreen(
          thema: 'Gladio',
          recherche: VerborgeneRecherche(client: MockClient((_) async {
            rufe++;
            return rufe == 1
                ? http.Response('', 502)
                : http.Response(
                    jsonEncode({
                      'items': [
                        {
                          'title': 'Memo on Gladio',
                          'url': 'https://a.de/1',
                          'source': 'CIA-Lesesaal',
                        }
                      ],
                      'failedSources': ['NASA-Berichte'],
                    }),
                    200);
          })),
        ),
        hoehe: 4000);
    await tester.pump();
    final nochmal = find.text('Noch einmal');
    await tester.ensureVisible(nochmal);
    await tester.tap(nochmal);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Memo on Gladio'), findsOneWidget);
    expect(find.textContaining('NASA-Berichte'), findsOneWidget);
  });

  testWidgets('a wish for a reminder is kept', (tester) async {
    await _zeige(tester, SperrfristScreen(jetzt: DateTime(2026, 12, 20)),
        hoehe: 8000);
    final schalter = find.text('Erinnere mich').first;
    await tester.tap(schalter);
    await tester.pump(const Duration(milliseconds: 500));
    expect(await SperrfristErinnerung.gemerkte(), {'usa_25'});
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the switch sends the question to the archives', (tester) async {
    var normal = 0;
    await _zeige(
        tester, Scaffold(body: CinematicIntro(onSubmit: (_) => normal++)));
    await tester.tapAt(const Offset(180, 60));
    await tester.pump(const Duration(milliseconds: 700));
    final schalter = find.text('Nur Verborgenes');
    await tester.ensureVisible(schalter);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(schalter);
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Gladio');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(VerborgeneRechercheScreen), findsOneWidget);
    expect(normal, 0);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 1));
  });
}
