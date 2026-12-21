import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/meridiane_punkte.dart';
import 'package:weltenbibliothek/data/energie/meridiane_tafeln.dart';
import 'package:weltenbibliothek/data/energie/meridiane_uhr.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/meridiane_punkt_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/meridiane_screen.dart';
import 'package:weltenbibliothek/services/energie/meridiane_ablage.dart';

Future<void> _zeig(WidgetTester tester, Widget seite) async {
  const hoehe = 9000.0;
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, hoehe);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, hoehe),
        textScaler: TextScaler.linear(1.3),
      ),
      child: seite,
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(tester.takeException(), isNull);
}

Future<void> _tipp(WidgetTester tester, Finder ziel) async {
  await tester.tap(ziel);
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
  expect(tester.takeException(), isNull);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('35 Punkte, jeder vollständig', () {
    expect(druckPunkte, hasLength(35));
    expect(druckPunkte.map((p) => p.id).toSet(), hasLength(35));
    for (final p in druckPunkte) {
      expect(p.lage, isNotEmpty, reason: p.id);
      expect(p.tradition, isNotEmpty, reason: p.id);
      expect(p.sekunden, inInclusiveRange(60, 180), reason: p.id);
      expect(p.url, startsWith('https://'), reason: p.id);
    }
    for (final a in MeridianAnsicht.values) {
      expect(punkteAuf(a), isNotEmpty, reason: a.label);
    }
  });

  test('wichtige Punkte sind in der Schwangerschaft gesperrt', () {
    for (final id in ['Di4', 'Mi6', 'Gb21', 'Bl60', 'KG4']) {
      expect(druckPunkte.firstWhere((p) => p.id == id).schwanger, isTrue,
          reason: id);
    }
  });

  test('jeder Meridian hat seine eigene Tafel mit Herkunft', () {
    expect(meridianTafeln.keys.toSet(), {for (final m in meridiane) m.kuerzel});
    expect({for (final b in meridianTafeln.values) b.datei}, hasLength(12));
    for (final b in meridianTafeln.values) {
      final f = File('pages_extra/${b.datei}');
      expect(f.existsSync(), isTrue, reason: b.datei);
      expect(f.lengthSync(), lessThan(300 * 1024), reason: b.datei);
      expect(b.herkunft, startsWith('Wellcome Collection'));
      expect(b.url, startsWith('https://'));
    }
  });

  test('zwölf Meridiane füllen den ganzen Tag', () {
    expect(meridiane, hasLength(12));
    for (var h = 0; h < 24; h++) {
      expect(
          meridiane.where((m) => h == m.von || h == (m.von + 1) % 24).length,
          1,
          reason: '$h Uhr');
    }
    expect(meridianUm(0).name, 'Gallenblase');
    expect(meridianUm(8).name, 'Magen');
    expect(meridianUm(23).zeit, '23 bis 1 Uhr');
  });

  test('Kürzel passen zu den Meridianen, Abfolgen zu den Punkten', () {
    expect(meridianKuerzel('Di11'), 'Di');
    expect(meridianKuerzel('3E5'), '3E');
    final kuerzel = {for (final m in meridiane) m.kuerzel};
    for (final p in druckPunkte) {
      expect({...kuerzel, 'KG', 'LG', 'Yintang'},
          contains(meridianKuerzel(p.id)));
    }
    final ids = {for (final p in druckPunkte) p.id};
    for (final f in druckFolgen) {
      expect(ids, containsAll(f.punkte), reason: f.name);
    }
  });

  test('doppelte Punkte bekommen zwei Seiten', () {
    final di4 = druckPunkte.firstWhere((p) => p.id == 'Di4');
    final kg12 = druckPunkte.firstWhere((p) => p.id == 'KG12');
    expect(druckSchritte(di4), hasLength(2));
    expect(druckSchritte(kg12), hasLength(1));
  });

  test('gemerkte Punkte bleiben', () async {
    expect(await MeridianeAblage.setGemerkt({'Pe6', 'Di4'}), isTrue);
    expect(await MeridianeAblage.gemerkt(), {'Di4', 'Pe6'});
  });

  for (var i = 0; i < 4; i++) {
    testWidgets(
        'Reiter $i passt auf ein schmales Handy',
        (t) => _zeig(t,
            MeridianeScreen(reiter: i, jetzt: DateTime(2026, 12, 21, 14))));
  }

  testWidgets('Schwangerschaft sperrt Mi6', (t) async {
    SharedPreferences.setMockInitialValues(
        {'energie_meridiane_schwanger': true});
    await _zeig(
        t,
        DruckPunktScreen(
            punkt: druckPunkte.firstWhere((p) => p.id == 'Mi6')));
    expect(find.text('In der Schwangerschaft gesperrt'), findsOneWidget);
    expect(find.text('Mit Uhr drücken'), findsNothing);
  });

  testWidgets('ein Punkt lässt sich merken', (t) async {
    await _zeig(t, DruckPunktScreen(punkt: druckPunkte.first));
    await _tipp(t, find.text('Punkt merken'));
    expect(find.text('Gemerkt'), findsOneWidget);
    expect(await MeridianeAblage.gemerkt(), {druckPunkte.first.id});
  });
}
