import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/reiki_bilder.dart';
import 'package:weltenbibliothek/data/energie/reiki_daten.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/reiki_screen.dart';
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

  test('zwölf Positionen, jeder Bereich hat welche', () {
    expect(reikiPositionen, hasLength(12));
    expect(reikiPositionen.map((p) => p.id).toSet(), hasLength(12));
    expect(reikiFuer(ReikiBereich.ganz), hasLength(12));
    for (final b in ReikiBereich.values) {
      expect(reikiFuer(b), isNotEmpty, reason: b.label);
    }
  });

  test('die Sitzung dauert so lange wie gewählt', () {
    final s =
        reikiSchritte(bereich: ReikiBereich.ganz, minuten: 3, selbst: true);
    expect(sitzungsSekunden(s), 12 * 180);
    final andere =
        reikiSchritte(bereich: ReikiBereich.ganz, minuten: 3, selbst: false);
    expect(andere.first.text, isNot(s.first.text));
  });

  test('Fotos sind da und haben Urheber, Quellen sind sicher', () {
    for (final b in reikiBilder.values) {
      expect(File('pages_extra/${b.datei}').existsSync(), isTrue,
          reason: b.datei);
      expect(b.herkunft, matches(RegExp('CC|gemeinfrei')));
    }
    for (final k in [...reikiKapitel, ...reikiStudien]) {
      expect(k.quellen, isNotEmpty, reason: k.titel);
      for (final q in k.quellen) {
        expect(q.url, startsWith('https://'));
      }
      if (k.bild != null) expect(reikiBilder, contains(k.bild));
    }
  });

  test('der Atemtakt zählt Runden', () {
    const s =
        SitzungsSchritt(titel: 'a', text: 'b', sekunden: 27, ein: 4, aus: 5);
    expect(s.runden, 3);
    expect(s.takt(0), (1, true));
    expect(s.takt(4), (1, false));
    expect(s.takt(9), (2, true));
    expect(s.takt(27).$1, 3);
  });

  test('Sitzungen werden gespeichert, zu kurze nicht', () async {
    const p = UebungsProtokoll.reiki;
    expect(await p.merke('Kopf', 59), isFalse);
    expect(await p.merke('Kopf', 120, am: DateTime(2026, 12, 20, 9)), isTrue);
    expect(await p.merke('Beine', 60, am: DateTime(2026, 12, 21, 9)), isTrue);
    final alle = await p.alle();
    expect(alle.map((e) => e.art), ['Beine', 'Kopf']);
    final b = UebungsBilanz.aus(alle, DateTime(2026, 12, 21, 12));
    expect((b.anzahl, b.minuten, b.tageAmStueck), (2, 3, 2));
    expect(await UebungsProtokoll.qigong.alle(), isEmpty);
  });

  test('kaputte Daten werfen keinen Fehler', () async {
    SharedPreferences.setMockInitialValues(
        {'energie_reiki_sitzungen': '[{"am":"x"},5]'});
    expect(await UebungsProtokoll.reiki.alle(), isEmpty);
    SharedPreferences.setMockInitialValues(
        {'energie_reiki_sitzungen': 'kaputt'});
    expect(await UebungsProtokoll.reiki.alle(), isEmpty);
  });

  for (var i = 0; i < 4; i++) {
    testWidgets('Reiter $i passt auf ein schmales Handy',
        (t) => _zeig(t, ReikiScreen(reiter: i)));
  }

  testWidgets('die Sitzung öffnet sich', (t) async {
    await _zeig(t, const ReikiScreen());
    await _tipp(t, find.text('Sitzung öffnen'));
    // The mood question comes first now.
    if (find.text('Überspringen').evaluate().isNotEmpty) {
      await _tipp(t, find.text('Überspringen'));
    }
    expect(find.text('24 Minuten'), findsOneWidget);
    expect(find.text('Starten'), findsOneWidget);
  });
}
