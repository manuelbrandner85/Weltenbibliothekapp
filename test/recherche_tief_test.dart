import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/screens/materie/recherche_tief/aenderungen_screen.dart';
import 'package:weltenbibliothek/screens/materie/recherche_tief/akte_pdf.dart';
import 'package:weltenbibliothek/screens/materie/recherche_tief/beobachten_screen.dart';
import 'package:weltenbibliothek/screens/materie/recherche_tief/partner_screen.dart';
import 'package:weltenbibliothek/screens/materie/recherche_tief/tiefer_graben_screen.dart';
import 'package:weltenbibliothek/screens/materie/recherche_tief/video_kapitel_screen.dart';
import 'package:weltenbibliothek/services/recherche_abo_service.dart';
import 'package:weltenbibliothek/services/recherche_tief_service.dart';
import 'package:weltenbibliothek/services/youtube_service.dart';

import '../test_shots/tief_fixture.dart';

Map<String, dynamic> get _fixture =>
    jsonDecode(tiefFixtureJson) as Map<String, dynamic>;

RtInitial _initial({List<RtConflict>? conflicts}) {
  final f = _fixture;
  return RtInitial(
    evidence: RtEvidence.fromJson(f['evidence'] as Map<String, dynamic>),
    conflicts: conflicts,
    counter: RtCounter.fromJson(f['counter'] as Map<String, dynamic>),
    leads: [
      for (final l in f['leads'] as List)
        RtLead.fromJson(l as Map<String, dynamic>),
    ],
    chain: RtChain.fromJson(f['chain'] as Map<String, dynamic>),
  );
}

/// Watches and interests in memory.
class _Store implements RechercheAboStore {
  final list = <RtWatch>[];
  RtInterests saved = const RtInterests(false, []);
  int partnerCalls = 0;

  @override
  bool get signedIn => true;

  @override
  Future<List<RtWatch>> watches() async => [...list];

  @override
  Future<void> addWatch(String topic, {required bool person}) async =>
      list.add(RtWatch(
          id: '${list.length + 1}',
          topic: topic,
          person: person,
          since: DateTime(2026, 12, 12),
          lastHit: null));

  @override
  Future<void> removeWatch(String id) async =>
      list.removeWhere((w) => w.id == id);

  @override
  Future<RtInterests> interests() async => saved;

  @override
  Future<void> setInterests(bool optedIn, List<String> topics) async =>
      saved = optedIn
          ? RtInterests(true, rtCleanTopics(topics))
          : const RtInterests(false, []);

  @override
  Future<List<RtPartner>> partners() async {
    partnerCalls++;
    return const [
      RtPartner('mira', ['mindestlohn'])
    ];
  }
}

/// A list only builds what is near the screen; a tall view lays out the
/// whole page, so the tests can look at every part without scrolling.
Future<void> _pump(WidgetTester tester, Widget w, {double height = 2400}) async {
  tester.view.physicalSize = Size(1080, height);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: w));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  test('the fixture is a real answer: primary sources first, each with a link',
      () {
    final ev = _initial().evidence;
    expect(ev.items, isNotEmpty);
    expect(ev.items.first.strength, RtStrength.belegt);
    final firstReport =
        ev.items.indexWhere((i) => i.strength != RtStrength.belegt);
    expect(
        ev.items
            .skip(firstReport)
            .every((i) => i.strength != RtStrength.belegt),
        isTrue);
    for (final i in ev.items) {
      expect(i.url, startsWith('http'));
      expect(i.source, isNotEmpty);
    }
    final chain = _initial().chain!;
    expect(chain.levels, 3);
    for (final e in chain.edges) {
      expect(e.proofUrl, startsWith('https://'));
    }
  });

  test('unknown strengths stay open', () {
    expect(rtStrengthOf('belegt'), RtStrength.belegt);
    expect(rtStrengthOf('quatsch'), RtStrength.offen);
    expect(rtStrengthOf(null), RtStrength.offen);
  });

  test('the service sends the right requests and reads the answers', () async {
    final seen = <String>[];
    final svc = RechercheTiefService(
      auth: () => const {'X-Supabase-Token': 't'},
      client: MockClient((req) async {
        seen.add('${req.method} ${req.url.path}');
        expect(req.headers['X-Supabase-Token'], 't');
        switch (req.url.path) {
          case '/api/recherche-tief/belege':
            expect(req.url.queryParameters['q'], 'Mindestlohn');
            return http.Response.bytes(
                utf8.encode(jsonEncode(_fixture['evidence'])), 200);
          case '/api/recherche-tief/widersprueche':
            expect(jsonDecode(req.body), {'topic': 'Mindestlohn'});
            return http.Response(
                jsonEncode({
                  'conflicts': [
                    {
                      'kind': 'zahl',
                      'about': 'euro',
                      'method': 'ki-geprueft',
                      'a': {
                        'quote': 'A',
                        'source': 'S1',
                        'url': 'https://a',
                        'figure': '12 Euro',
                        'strength': 'belegt'
                      },
                      'b': {
                        'quote': 'B',
                        'source': 'S2',
                        'url': 'https://b',
                        'figure': '13 Euro',
                        'strength': 'berichtet'
                      },
                    }
                  ]
                }),
                200);
          case '/api/recherche-tief/vergleich':
            expect(req.url.queryParameters['bis'], '20261204083642');
            return http.Response.bytes(utf8.encode(tiefDiffJson), 200);
          case '/api/recherche-tief/geldgeber':
            return http.Response(
                jsonEncode({
                  'topic': 'x',
                  'unavailable': true,
                  'error': 'Wikidata antwortet gerade nicht.'
                }),
                200);
        }
        return http.Response('{}', 404);
      }),
    );
    final ev = await svc.belege('Mindestlohn');
    expect(ev.primary, isNotEmpty);
    final c = await svc.widersprueche('Mindestlohn');
    expect(c.single.checkedByMachine, isTrue);
    expect(c.single.b.strength, RtStrength.berichtet);
    final d = await svc.vergleich('de.wikipedia.org/wiki/Mindestlohn',
        '20250426124009', '20261204083642');
    expect(d.count('geaendert'), 12);
    expect(d.ops.length, lessThan(60));
    expect(d.same, greaterThan(100));
    await expectLater(
        svc.geldgeber('x'),
        throwsA(isA<RtNetError>().having(
            (e) => e.message, 'message', 'Wikidata antwortet gerade nicht.')));
    expect(seen.first, 'GET /api/recherche-tief/belege');
  });

  test('errors reach the reader in plain words', () async {
    final svc = RechercheTiefService(
        client: MockClient((_) async => http.Response(
            jsonEncode({
              'error': 'Bitte ein Thema mit mindestens drei Zeichen eingeben.'
            }),
            400)));
    await expectLater(
        svc.belege('ab'),
        throwsA(isA<RtNetError>()
            .having((e) => e.message, 'message', contains('drei Zeichen'))));
    final offline = RechercheTiefService(
        client: MockClient((_) async => throw Exception('offline')));
    await expectLater(
        offline.belege('Mindestlohn'),
        throwsA(isA<RtNetError>()
            .having((e) => e.message, 'message', contains('Internet'))));
  });

  test('the file has all five parts and every source with its strength', () {
    final i = _initial();
    final sections = rtAkteSections(RtAkte(
      topic: 'Mindestlohn',
      created: DateTime(2026, 12, 12),
      evidence: i.evidence,
      counter: i.counter,
      leads: i.leads!,
      chain: i.chain,
    ));
    expect(sections.map((s) => s.title),
        ['Kurzfassung', 'Zeitleiste', 'Netz', 'Offene Fragen', 'Quellen']);
    expect(sections.first.lines.first, 'Thema: Mindestlohn');
    expect(sections[2].lines.first, startsWith('Ebene 1:'));
    final sources = sections.last.lines.join('\n');
    for (final item in i.evidence.items) {
      expect(sources, contains(item.url));
    }
    expect(sources, contains('[belegt]'));
  });

  test('the PDF font gets only signs it can draw', () async {
    expect(rtPdfSafe('„Höhe“ – 13,90 € … ✓'), '"Höhe" - 13,90 EUR ... ?');
    final bytes = await rtAktePdf(RtAkte(
        topic: 'Mindestlohn',
        created: DateTime(2026, 12, 12),
        evidence: _initial().evidence));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('topics for matching are cleaned', () {
    expect(rtCleanTopics([' Mindestlohn ', 'mindestlohn', 'ab', 'Rente']),
        ['Mindestlohn', 'Rente']);
    expect(rtCleanTopics([for (var i = 0; i < 15; i++) 'Thema $i']).length, 10);
  });

<<<<<<< Updated upstream
  testWidgets(
      'original sources come first, then reports, then the deeper parts',
      (tester) async {
    await _pump(
        tester, TieferGrabenScreen(initial: _initial(), store: _Store()));
=======
  testWidgets('original sources come first, then reports, then the deeper parts', (tester) async {
    await _pump(tester, TieferGrabenScreen(initial: _initial(), store: _Store()), height: 60000);
>>>>>>> Stashed changes
    expect(find.text('Originalquellen'), findsOneWidget);
    final primaryY = tester.getTopLeft(find.text('Originalquellen')).dy;
    final reportsY = tester.getTopLeft(find.text('Berichte darüber')).dy;
    expect(primaryY, lessThan(reportsY));
    expect(find.text('Widersprüche suchen'), findsOneWidget);
<<<<<<< Updated upstream
    await tester.scrollUntilVisible(find.text('Ebene 3'), 400,
        scrollable: find.byType(Scrollable).first);
=======
>>>>>>> Stashed changes
    expect(find.text('Ebene 3'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Ebene 3')).dy, greaterThan(reportsY));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a contradiction shows both quotes side by side', (tester) async {
    final conflict = RtConflict.fromJson({
      'kind': 'zahl',
      'about': 'Opfer',
      'a': {
        'quote': 'starben 3.000 Menschen',
        'source': 'Quelle A',
        'url': 'https://a',
        'figure': '3.000 Menschen',
        'strength': 'berichtet'
      },
      'b': {
        'quote': 'forderte 4.500 Menschen',
        'source': 'Quelle B',
        'url': 'https://b',
        'figure': '4.500 Menschen',
        'strength': 'belegt'
      },
    });
<<<<<<< Updated upstream
    await _pump(
        tester,
        TieferGrabenScreen(
            initial: _initial(conflicts: [conflict]), store: _Store()));
    await tester.scrollUntilVisible(find.text('3.000 Menschen'), 400,
        scrollable: find.byType(Scrollable).first);
=======
    await _pump(tester, TieferGrabenScreen(initial: _initial(conflicts: [conflict]), store: _Store()), height: 60000);
>>>>>>> Stashed changes
    final a = tester.getTopLeft(find.text('3.000 Menschen'));
    final b = tester.getTopLeft(find.text('4.500 Menschen'));
    expect(a.dy, b.dy);
    expect(a.dx, lessThan(b.dx));
    expect(find.text('Quelle A'), findsOneWidget);
    expect(find.text('Quelle B'), findsOneWidget);
  });

  testWidgets('watching can be switched on and is listed and deleted',
      (tester) async {
    final store = _Store();
    await _pump(tester, BeobachtenScreen(store: store, initial: const []));
    expect(find.text('Du beobachtest noch nichts.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Olaf Scholz');
    await tester.tap(find.text('Person (mit Abstimmungen)'));
    await tester.tap(find.text('Beobachten'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(store.list.single.person, isTrue);
    expect(find.text('Olaf Scholz'), findsOneWidget);
    await tester.tap(find.byTooltip('Nicht mehr beobachten'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(store.list, isEmpty);
  });

  testWidgets(
      'matching is off until switched on, switching off deletes the topics',
      (tester) async {
    final store = _Store();
    await _pump(
        tester,
        PartnerScreen(
            store: store,
            initialInterests: const RtInterests(false, ['Mindestlohn'])));
    expect(find.text('Passende Mitglieder'), findsNothing);
    await tester.tap(find.text('Ich möchte gefunden werden'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(store.saved.optedIn, isTrue);
    expect(find.text('mira'), findsOneWidget);
    await tester.tap(find.text('Ich möchte gefunden werden'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(store.saved.optedIn, isFalse);
    expect(store.saved.topics, isEmpty);
  });

  testWidgets('the page comparison lists what changed', (tester) async {
    await _pump(
        tester,
        AenderungenScreen(
          url: 'de.wikipedia.org/wiki/Mindestlohn',
          versions: [
            RtVersion('20261204083642', DateTime(2026, 12, 4)),
            RtVersion('20250426124009', DateTime(2025, 4, 26)),
          ],
<<<<<<< Updated upstream
          initial:
              RtDiff.fromJson(jsonDecode(tiefDiffJson) as Map<String, dynamic>),
        ));
    expect(find.textContaining('12 umformuliert'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Umformuliert').first, 400,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Vorher'), findsWidgets);
=======
          initial: RtDiff.fromJson(jsonDecode(tiefDiffJson) as Map<String, dynamic>),
        ),
        height: 120000);
    expect(find.textContaining('12 umformuliert'), findsOneWidget);
    expect(find.text('Umformuliert'), findsNWidgets(12));
    expect(find.text('Vorher'), findsNWidgets(12));
    expect(find.text('Gestrichen'), findsNWidgets(5));
>>>>>>> Stashed changes
  });

  testWidgets('video chapters and claims show without a player',
      (tester) async {
    await _pump(
        tester,
        VideoKapitelScreen(
          player: false,
          video: const YoutubeVideo(
              videoId: 'abcdefghijk',
              title: 'Brücke',
              channel: '',
              thumbnail: '',
              published: '',
              description: ''),
          initial: RtVideo.fromJson({
            'from': 'eingefuegt',
            'chapters': [
              {
                'start': 0,
                'clock': '0:00',
                'title': 'Anfang',
                'points': ['Begrüßung']
              },
              {'start': 30, 'clock': '0:30', 'title': 'Bau', 'points': []},
            ],
            'claims': [
              {
                'start': 30,
                'clock': '0:30',
                'quote': 'Die Brücke wurde 1912 gebaut',
                'claim': 'Die Brücke wurde 1912 gebaut.'
              },
            ],
          }),
        ));
    expect(find.text('Anfang'), findsOneWidget);
    expect(find.text('0:30'), findsWidgets);
    expect(find.text('Die Brücke wurde 1912 gebaut.'), findsOneWidget);
    expect(find.textContaining('eingefügten Transkript'), findsOneWidget);
  });
}
