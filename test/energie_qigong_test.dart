import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/qigong_bilder.dart';
import 'package:weltenbibliothek/data/energie/qigong_daten.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/qigong_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/reiki_sitzung_screen.dart';
import 'package:weltenbibliothek/services/energie/reiki_ablage.dart';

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

  test('acht Brokate und acht Figuren, alle vollständig', () {
    expect(achtBrokate, hasLength(8));
    expect(taichiFolge, hasLength(8));
    final alle = uebungenVon(QigongReihe.beides);
    expect(alle.map((u) => u.id).toSet(), hasLength(16));
    for (final u in alle) {
      expect(u.schritte.length, greaterThanOrEqualTo(3), reason: u.id);
      expect(u.aus, greaterThanOrEqualTo(u.ein), reason: u.id);
    }
  });

  test('jedes Programm trifft seine Zeit', () {
    for (final r in QigongReihe.values) {
      for (final m in qigongMinuten) {
        final s = qigongSchritte(r, m);
        final grund = '${r.label}, $m Minuten';
        expect(sitzungsSekunden(s) / 60, closeTo(m, m * 0.12), reason: grund);
        for (final x in s.where((x) => x.mitAtem)) {
          expect(x.runden, greaterThanOrEqualTo(3), reason: grund);
          expect(x.sekunden % (x.ein + x.aus), 0, reason: grund);
        }
      }
    }
  });

  test('Tai Chi endet immer mit dem Abschluss', () {
    for (final m in qigongMinuten) {
      expect(qigongProgramm(QigongReihe.beides, m).last.id, 'abschluss');
      expect(qigongProgramm(QigongReihe.taichi, m).last.id, 'abschluss');
    }
  });

  test('Fotos sind da, Quellen sind sicher', () {
    for (final b in qigongBilder.values) {
      expect(File('pages_extra/${b.datei}').existsSync(), isTrue,
          reason: b.datei);
    }
    for (final k in qigongWissen) {
      expect(k.quellen, isNotEmpty);
      for (final q in k.quellen) {
        expect(q.url, startsWith('https://'));
      }
      if (k.bild != null) expect(qigongBilder, contains(k.bild));
    }
  });

  for (var i = 0; i < 4; i++) {
    testWidgets('Reiter $i passt auf ein schmales Handy',
        (t) => _zeig(t, QigongScreen(reiter: i)));
  }

  testWidgets('Tage am Stück stehen auf der Seite', (t) async {
    final jetzt = DateTime.now();
    await UebungsProtokoll.qigong.merke('Tai Chi', 300, am: jetzt);
    await UebungsProtokoll.qigong.merke('Tai Chi', 300,
        am: DateTime(jetzt.year, jetzt.month, jetzt.day - 1, 9));
    await _zeig(t, const QigongScreen());
    expect(find.text('2 Tage am Stück'), findsOneWidget);
  });

  testWidgets('das Programm öffnet sich', (t) async {
    await _zeig(t, const QigongScreen());
    await _tipp(t, find.text('Tai Chi').last);
    await _tipp(t, find.text('10 Minuten'));
    await _tipp(t, find.text('Programm öffnen'));
    // The mood question comes first now.
    if (find.text('Überspringen').evaluate().isNotEmpty) {
      await _tipp(t, find.text('Überspringen'));
    }
    expect(find.text('Starten'), findsOneWidget);
  });
}
