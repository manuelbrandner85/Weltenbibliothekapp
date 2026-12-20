import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/akten/akten_modell.dart';
import 'package:weltenbibliothek/data/heilkunde/alltag.dart';
import 'package:weltenbibliothek/data/heilkunde/entheogene.dart';
import 'package:weltenbibliothek/data/heilkunde/ernaehrung.dart';
import 'package:weltenbibliothek/data/heilkunde/hausmittel.dart';
import 'package:weltenbibliothek/data/heilkunde/heilkunde_modell.dart';
import 'package:weltenbibliothek/data/heilkunde/pflanzen.dart';
import 'package:weltenbibliothek/data/heilkunde/traditionen.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/hausapotheke_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/hausmittel_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/heilkunde_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/pflanzen_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/studien_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/tagesplan_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/visionen_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/wissen_screens.dart';

Future<void> _show(WidgetTester tester, Widget page) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 40000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    key: UniqueKey(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 40000),
        textScaler: TextScaler.linear(1.6),
      ),
      child: page,
    ),
  ));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

HeilPflanze _pflanze(String id) => heilPflanzen.firstWhere((p) => p.id == id);

const _antwort = '{"resultList":{"result":[{"id":"1","source":"MED",'
    '"title":"Effect of &lt;i&gt;Matricaria&lt;/i&gt; tea",'
    '"pubType":"randomized controlled trial; journal article",'
    '"journalTitle":"Journal","pubYear":"2026"}]}}';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('80 Pflanzen, jede mit Foto, Warnung und gültigen Angaben', () {
    expect(heilPflanzen, hasLength(80));
    expect(heilPflanzen.map((p) => p.id).toSet(), hasLength(80));
    for (final p in heilPflanzen) {
      expect(p.achtung.length, greaterThan(80), reason: p.id);
      expect(p.hilft, isNotEmpty, reason: p.id);
      expect(p.hilft.every(beschwerden.containsKey), isTrue, reason: p.id);
      expect(p.monate.every((m) => m >= 1 && m <= 12), isTrue, reason: p.id);
      for (final d in p.doppel) {
        expect(d.unterschied, isNotEmpty, reason: '${p.id}: ${d.name}');
      }
    }
  });

  test('geschützte und gefährlich verwechselbare Arten: kein Sammelmonat', () {
    for (final id in [
      'arnika',
      'eibisch',
      'islaendisch_moos',
      'schluesselblume',
      'tausendgueldenkraut',
      'enzian',
      'engelwurz',
      'kuemmel',
      'huflattich',
      'beinwell',
    ]) {
      expect(_pflanze(id).monate, isEmpty, reason: id);
      expect(_pflanze(id).schutz, isNotEmpty, reason: id);
    }
  });

  test('Bilder liegen bei und nennen Urheber und Lizenz', () {
    final bilder = <AktenBild>[
      for (final p in heilPflanzen) ...[
        p.bild,
        for (final d in p.doppel)
          if (d.bild case final b?) b,
      ],
      for (final t in heiltraditionen) t.bild,
      for (final e in ernaehrungThemen) e.bild,
      apothekeBild,
      tagesplanBild,
      studienBild,
      for (final v in visionsPflanzen) v.bild,
    ];
    for (final b in bilder) {
      final datei = File('pages_extra/${b.datei}');
      expect(datei.existsSync(), isTrue, reason: b.datei);
      expect(datei.lengthSync(), lessThan(260 * 1024), reason: b.datei);
      expect(b.herkunft, matches(RegExp('CC|gemeinfrei')), reason: b.datei);
      expect(b.url, startsWith('https://commons.wikimedia.org/'));
    }
  });

  test('Pflanzen der Visionen: vollständig und ohne Rezept', () {
    expect(visionsPflanzen.map((v) => v.id).toSet(),
        hasLength(visionsPflanzen.length));
    // No dose, no preparation, no extraction anywhere.
    final rezept = RegExp(
        r'\d+\s*(mg|g\b|gramm|ml|milligramm)|extrahier|extrakt|aufkoch|'
        r'zubereit|dosis|dosier|einweich|kochen sie|man nehme',
        caseSensitive: false);
    for (final v in visionsPflanzen) {
      final alles = [
        v.kurz,
        v.herkunft,
        ...v.geschichte,
        v.wirkung,
        v.risiken,
      ].join(' ');
      expect(rezept.hasMatch(alles), isFalse, reason: v.id);
      expect(v.risiken.length, greaterThan(60), reason: v.id);
      expect(v.recht, isNotEmpty, reason: v.id);
      expect(v.quellen.any((q) => q.url.contains('psychonautwiki.org')),
          isTrue,
          reason: v.id);
      expect(v.quellen.any((q) => q.url.contains('erowid.org')), isTrue,
          reason: v.id);
    }
    expect(visionsGrundregeln.join(' '), contains('112'));
  });

  test('jedes Hausmittel nennt den Arzt und passende Pflanzen', () {
    expect(hausmittelThemen, hasLength(22));
    for (final h in hausmittelThemen) {
      expect(h.arzt, isNotEmpty, reason: h.id);
      expect('${h.arzt} ${h.notruf}', isNot(contains('[')), reason: h.id);
      expect(pflanzenZu(h), hasLength(h.pflanzen.length), reason: h.id);
      expect(h.pflanzen, isNotEmpty, reason: h.id);
      if (h.notruf.isNotEmpty) expect(h.notruf, contains('112'));
    }
  });

  test('Völker, Ernährung und Saison sind vollständig', () {
    expect(heiltraditionen, hasLength(14));
    expect(ernaehrungThemen, hasLength(14));
    expect(saisonKalender.keys.toSet(), {for (var m = 1; m <= 12; m++) m});
  });

  test('die Suche findet auch Volksnamen und das Thema', () {
    expect(findePflanzen('feldkamille').single.id, 'kamille');
    expect(findePflanzen('', 'schlaf').map((p) => p.id), contains('baldrian'));
    expect(findePflanzen('xyz'), isEmpty);
  });

  test('Studien: Titel ohne Zeichen, Art auf Deutsch, keine doppelt', () async {
    final liste = await holeStudien('Matricaria chamomilla',
        client: MockClient((_) async => http.Response(_antwort, 200)));
    expect(liste, hasLength(1));
    expect(liste.single.titel, 'Effect of Matricaria tea');
    expect(liste.single.art, 'Studie mit Menschen');
    expect(liste.single.url, 'https://europepmc.org/article/MED/1');
  });

  testWidgets('alle Seiten passen auf ein schmales Handy', (tester) async {
    for (final seite in <Widget>[
      const HeilkundeScreen(),
      const PflanzenScreen(),
      PflanzeScreen(pflanze: _pflanze('baerlauch')),
      const KraeuterJahrScreen(monat: 5),
      const KraeuterJahrScreen(monat: 12),
      const HausmittelScreen(),
      HausmittelThemaScreen(thema: hausmittelThemen.first),
      const TraditionenScreen(),
      TraditionScreen(tradition: heiltraditionen.first),
      const ErnaehrungScreen(),
      ErnaehrungThemaScreen(thema: ernaehrungThemen.first),
      const HausapothekeScreen(),
      const TagesplanScreen(),
      const StudienScreen(),
      const VisionenScreen(),
      for (final v in visionsPflanzen) VisionsPflanzeScreen(pflanze: v),
    ]) {
      await _show(tester, seite);
      expect(tester.takeException(), isNull, reason: '${seite.runtimeType}');
      expect(
          find.textContaining('ersetzen keinen ärztlichen Rat'), findsOneWidget,
          reason: '${seite.runtimeType}');
    }
  });

  testWidgets('Bärlauch zeigt seine giftigen Doppelgänger', (tester) async {
    await _show(tester, PflanzeScreen(pflanze: _pflanze('baerlauch')));
    expect(find.text('Maiglöckchen, giftig'), findsOneWidget);
    expect(find.text('Herbstzeitlose, giftig'), findsOneWidget);
  });

  testWidgets('Studien: ein Ausfall wird gesagt und lässt sich wiederholen',
      (tester) async {
    var kaputt = true;
    final client = MockClient((_) async =>
        kaputt ? http.Response('', 503) : http.Response(_antwort, 200));
    await _show(
        tester, StudienScreen(pflanze: _pflanze('kamille'), client: client));
    expect(find.textContaining('nicht laden'), findsOneWidget);
    kaputt = false;
    await tester.tap(find.text('Noch einmal'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Effect of Matricaria tea'), findsOneWidget);
  });

  testWidgets('Tagesplan merkt sich Auswahl und Haken', (tester) async {
    final heute = DateTime(2026, 5, 2);
    await _show(tester, TagesplanScreen(heute: heute));
    await tester.tap(find.text('In meinen Plan').first);
    await tester.pump();
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('1 von 1 geschafft'), findsOneWidget);
    await _show(tester, TagesplanScreen(heute: heute));
    expect(find.textContaining('1 von 1 geschafft'), findsOneWidget);
    await _show(
        tester, TagesplanScreen(heute: heute.add(const Duration(days: 1))));
    expect(find.textContaining('0 von 1 geschafft'), findsOneWidget);
    expect(find.textContaining('an 1 Tag dabei'), findsOneWidget);
  });

  testWidgets('Hausapotheke merkt sich, was da ist', (tester) async {
    await _show(tester, const HausapothekeScreen());
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pump(const Duration(milliseconds: 100));
    await _show(tester, const HausapothekeScreen());
    expect(find.textContaining('1 von 31'), findsOneWidget);
  });
}
