import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/geheimlehren.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/meister.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/mysterien.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/nahtod.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/rv_ziele.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/traumbilder.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/geheimlehren_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/meister_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/mysterien_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/nahtod_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/traumwissen_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/verborgene_lehren_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/rv_trainer_screen.dart';
import 'package:weltenbibliothek/services/rv_blindversuch.dart';

/// Narrow phone with large letters.
Future<void> _zeige(WidgetTester t, Widget seite,
    {double schrift = 1.6}) async {
  t.view.physicalSize = const Size(720, 1480);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: ThemeData.dark(),
    home: MediaQuery(
      data: MediaQueryData(
          size: const Size(360, 740), textScaler: TextScaler.linear(schrift)),
      child: seite,
    ),
  ));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _bis(WidgetTester t, Finder f) async {
  await t.scrollUntilVisible(f, 260,
      scrollable: find.byType(Scrollable).first, maxScrolls: 200);
  await t.pump(const Duration(milliseconds: 100));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('the door shows all six ways', (t) async {
    await _zeige(t, const VerborgeneLehrenScreen());
    for (final s in const [
      'Geheimlehren im Original',
      'Mysterienschulen',
      'Selbstversuch nach Geheimakte',
      'Traumwissen der Völker',
      'Vergessene Meister',
      'Samadhi und Qigong',
    ]) {
      await _bis(t, find.text(s));
      expect(find.text(s), findsOneWidget);
    }
    expect(t.takeException(), isNull);
  });

  testWidgets('every teaching, master and report fits a narrow phone',
      (t) async {
    for (final s in <Widget>[
      const GeheimlehrenScreen(),
      const MeisterListeScreen(),
      const MysterienScreen(),
      for (final g in geheimschriften) GeheimschriftScreen(schrift: g),
      for (final m in meister) MeisterScreen(mensch: m),
      for (final b in nahtodBerichte) NahtodBerichtScreen(bericht: b),
      for (final b in traumBilder) TraumBildScreen(bild: b),
    ]) {
      await _zeige(t, s);
      expect(t.takeException(), isNull, reason: '$s');
      await t.drag(find.byType(Scrollable).first, const Offset(0, -6000));
      await t.pump(const Duration(milliseconds: 200));
      expect(t.takeException(), isNull, reason: '$s');
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('walk through Eleusis to the end', (t) async {
    final weg = mysterienWege.first;
    await _zeige(t, MysterienWegScreen(weg: weg), schrift: 1);
    await _bis(t, find.text('Losgehen'));
    await t.tap(find.text('Losgehen'));
    await t.pump();
    for (var i = 0; i < weg.stationen.length; i++) {
      expect(find.text('Station ${i + 1} von ${weg.stationen.length}'),
          findsOneWidget);
      final knopf = find.byType(FilledButton);
      await _bis(t, find.text('Das wissen wir nicht'));
      await _bis(t, knopf);
      await t.tap(knopf);
      await t.pump();
    }
    expect(find.text(weg.danach), findsOneWidget);
  });

  testWidgets('dream text leads to readings, diary fills the field', (t) async {
    await _zeige(
        t,
        TraumwissenScreen(
            traeume: () async =>
                const [TagebuchTraum('Am Meer', 'Ich verlor einen Zahn')]),
        schrift: 1);
    await t.tap(find.text('Aus meinem Traumtagebuch wählen'));
    await t.pumpAndSettle();
    await t.tap(find.text('Am Meer'));
    await t.pumpAndSettle();
    await _bis(t, find.text('2 Bilder gefunden'));
    expect(find.text('2 Bilder gefunden'), findsOneWidget);
    await _bis(t, find.textContaining('keine Vorhersagen'));
    expect(t.takeException(), isNull);
  });

  testWidgets('near-death filter and help at the end', (t) async {
    await _zeige(t, const NahtodArchivScreen(), schrift: 1);
    final chip = find.widgetWithText(FilterChip, 'Rückblick auf das Leben');
    await t.ensureVisible(chip);
    await t.pump();
    await t.tap(chip);
    await t.pump();
    final zahl = find.textContaining('von ${nahtodBerichte.length} Berichten');
    await _bis(t, zahl);
    expect(zahl, findsOneWidget);
    await _bis(t, find.textContaining('0800 111 0 111'));
    expect(find.textContaining('0800 111 0 111'), findsOneWidget);
  });

  testWidgets('blind test: hidden until the choice, then counted', (t) async {
    final runde = RvRunde(
        bilder: [rvZiele[0], rvZiele[5], rvZiele[12], rvZiele[30]],
        ziel: 2,
        salz: 'test');
    await _zeige(t, RvTrainerScreen(neueRunde: () => runde), schrift: 1.3);
    expect(find.textContaining(runde.siegel), findsOneWidget);
    expect(find.textContaining(runde.klartext), findsNothing);
    await t.tap(find.text('Starten'));
    await t.pump();
    for (final w in ['rund', 'kalt', 'hell']) {
      await t.enterText(find.byType(TextField), w);
      expect(find.byKey(ValueKey('wahl_${runde.zielBild.id}')), findsNothing);
      await t.tap(find.text('Weiter'));
      await t.pump();
    }
    await t.drag(find.bySemanticsLabel('Zeichenfläche'), const Offset(60, 40));
    await t.pump();
    expect(find.text('Letzten Strich löschen'), findsOneWidget);
    await t.tap(find.text('Vier Bilder zeigen'));
    await t.pump();
    expect(find.text('Welches Bild war dein Ziel?'), findsOneWidget);
    await t.tap(find.byKey(ValueKey('wahl_${runde.zielBild.id}')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Treffer'), findsOneWidget);
    await _bis(t, find.text('1 von 1 richtig'));
    expect(find.text('1 von 1 richtig'), findsOneWidget);
    await _bis(t, find.text(runde.klartext));
    expect(t.takeException(), isNull);
  });
}
