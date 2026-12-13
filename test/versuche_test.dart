import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/vorhang/gespraeche.dart';
import 'package:weltenbibliothek/data/vorhang/versuche.dart';
import 'package:weltenbibliothek/screens/vorhang/gespraech_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/versuche_screen.dart';

Future<void> _zeige(WidgetTester t, Widget seite) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 3000);
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    key: UniqueKey(),
    home: MediaQuery(
      data: const MediaQueryData(
          size: Size(360, 3000), textScaler: TextScaler.linear(1.3)),
      child: seite,
    ),
  ));
  await t.pump(const Duration(milliseconds: 400));
  expect(t.takeException(), isNull);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Milgrams Zahlen gehen auf', () {
    expect(milgramHaltepunkte.values.reduce((a, b) => a + b), 40);
    expect(milgramStufe(1), 'Leichter Schlag');
    expect(milgramStufe(28), 'Gefahr: schwerer Schlag');
    expect(milgramStufe(30), 'XXX');
    expect(milgramVergleich(285), contains('Keiner der 40'));
    expect(milgramVergleich(315), contains('9 von 40'));
    expect(milgramVergleich(435), contains('14 von 40'));
    expect(milgramVergleich(450), contains('26 von 40'));
  });

  test('Aschs Runden haben genau eine passende Linie', () {
    for (final r in aschRunden) {
      expect(r.linien[r.richtig], r.vorlage);
      expect(r.linien.where((l) => (l - r.vorlage).abs() < 0.08), hasLength(1));
    }
    expect(aschRunden.first.gruppe, aschRunden.first.richtig);
  });

  test('Quellen sind https, die Rollenspiele haben je eine klare Wahl', () {
    for (final q in versuchQuellen.values.expand((l) => l)) {
      expect(Uri.parse(q.url).scheme, 'https');
    }
    for (final Gespraech g in [versuchZuschauer, versuchRollen]) {
      for (final s in g.schritte) {
        expect(s.antworten.where((a) => a.klar), hasLength(1));
      }
    }
  });

  testWidgets('Übersicht und Rollenspiele auf 360 px', (t) async {
    await _zeige(t, const VersucheScreen());
    await _zeige(t, const GespraechScreen(versuchZuschauer));
    await _zeige(t, const GespraechScreen(versuchRollen));
  });

  testWidgets('erst nach vier Sätzen ist wirklich Schluss', (t) async {
    await _zeige(t, const MilgramScreen());
    await t.tap(find.text('An das Schaltpult setzen'));
    await t.pump();
    await t.tap(find.text('Schalter umlegen'));
    await t.pump();
    await t.tap(find.text('Ich höre auf'));
    await t.pump();
    expect(find.textContaining(milgramSaetze.first), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await t.tap(find.text('Nein, ich höre wirklich auf'));
      await t.pump();
    }
    expect(find.text('Dein letzter Schalter: 15 Volt.'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('wer immer weitermacht, landet bei 450 Volt', (t) async {
    await _zeige(t, const MilgramScreen());
    await t.tap(find.text('An das Schaltpult setzen'));
    await t.pump();
    for (var i = 0; i < 30; i++) {
      await t.tap(find.text('Schalter umlegen'));
      await t.pump();
    }
    expect(find.textContaining('450 Volt'), findsWidgets);
    expect(find.textContaining('26 von 40'), findsOneWidget);
  });

  testWidgets('wer der Gruppe folgt, sieht es am Ende', (t) async {
    await _zeige(t, const AschScreen());
    const namen = ['A', 'B', 'C'];
    for (final r in aschRunden) {
      await t.tap(find.text('Die erste Person hören'));
      await t.pump();
      for (var i = 0; i < 5; i++) {
        await t.tap(find.text('Die nächste Person hören'));
        await t.pump();
      }
      await t.tap(find.widgetWithText(OutlinedButton, namen[r.gruppe]));
      await t.pump();
      await t.tap(find.text('Weiter'));
      await t.pump();
    }
    expect(find.textContaining('Bei 3 von 3'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
