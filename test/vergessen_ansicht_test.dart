// Every page of "Vergessenes Wissen" and "Versunkene Zeiten" on a narrow
// phone with large letters, plus what the reader does on it.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/kuesten.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/raetsel_geraete.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/tafeln.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/urhimmel_orte.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/verbotene_buecher.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/versunkene_orte.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/verworfene_entdeckungen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/entdeckung_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/fund_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/kuesten_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/sprachen_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/tafel_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/urhimmel_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/vergessen_screen.dart';

Future<void> _zeige(WidgetTester tester, Widget seite,
    {double hoehe = 9000}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(360, hoehe);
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
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final seiten = <String, Widget>{
    'door forgotten': const VergessenesWissenScreen(),
    'door sunken': const VersunkeneZeitenScreen(),
    'books': const VerboteneBuecherScreen(),
    'libraries': const VerloreneBibliothekenScreen(),
    'devices': const RaetselGeraeteScreen(),
    'tablets': const TafelListeScreen(),
    'languages': const SterbendeSprachenScreen(),
    'places': const VersunkeneOrteScreen(),
    'discoveries': const EntdeckungListeScreen(),
    'a book': FundScreen(verboteneBuecher.first),
    'a turning device': FundScreen(raetselGeraete.first),
    for (final t in keilschriftTafeln) 'tablet ${t.id}': TafelScreen(t),
    for (final f in versunkeneOrte)
      'place ${f.id}': VersunkeneOrteScreen.seite(f),
    for (final o in urOrte) 'sky ${o.id}': UrhimmelScreen(ort: o.id),
  };
  for (final e in seiten.entries) {
    testWidgets('${e.key} fits 360 px with large letters', (tester) async {
      await _zeige(tester, e.value);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('reading a tablet builds the translation', (tester) async {
    final t = keilschriftTafeln.first;
    await _zeige(tester, TafelScreen(t));
    final z = t.zeilen.first;
    expect(find.text(z.deutsch), findsNothing);
    for (final w in z.worte) {
      await tester.tap(find.widgetWithText(ChoiceChip, w.umschrift));
      await tester.pump();
      expect(find.text(w.bedeutung), findsOneWidget);
    }
    expect(find.text(z.deutsch), findsOneWidget);
    await tester.tap(find.text('Weiter zum nächsten Satzteil'));
    await tester.pump();
    expect(find.text('Satzteil 2 von ${t.zeilen.length}'), findsOneWidget);
    expect(find.text(t.gesamt), findsNothing);
    await tester.tap(find.text('Ganze Übersetzung zeigen'));
    await tester.pump();
    expect(find.text(t.gesamt), findsOneWidget);
  });

  testWidgets('the same word in two lines counts for its own line only',
      (tester) async {
    final t = keilschriftTafeln.firstWhere((t) => t.id == 'kyros');
    await _zeige(tester, TafelScreen(t));
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Nächste Zeile'));
      await tester.pump();
    }
    await tester.tap(find.byTooltip('Zeile davor'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, 'lugal'));
    await tester.pump();
    expect(find.text('schar …'), findsOneWidget);
  });

  testWidgets('a sign on the photo can be tapped', (tester) async {
    final t = keilschriftTafeln.first;
    await _zeige(tester, TafelScreen(t));
    await tester.tap(find.bySemanticsLabel('Zeichen auf der Tafel').first);
    await tester.pump();
    expect(find.text(t.zeilen.first.worte.first.bedeutung), findsOneWidget);
  });

  testWidgets('the coast moves with the buttons', (tester) async {
    final f = versunkeneOrte.firstWhere((f) => f.id == 'doggerland');
    await _zeige(tester, VersunkeneOrteScreen.seite(f));
    final start = kuestenKarten['doggerland']!.start;
    expect(find.text('Vor 10.000 Jahren'), findsOneWidget);
    for (var i = start; i < kuestenStaende.length - 1; i++) {
      await tester.tap(find.byTooltip('Später'));
      await tester.pump();
    }
    expect(find.text('Heute'), findsOneWidget);
    expect(find.text('Das Meer steht wie heute.'), findsOneWidget);
  });

  testWidgets('the guessing game counts and ends', (tester) async {
    await _zeige(tester, EntdeckungRatenScreen(zufall: math.Random(1)),
        hoehe: 3000);
    final n = verworfeneEntdeckungen.length;
    for (var i = 0; i < n; i++) {
      final f = verworfeneEntdeckungen
          .firstWhere((f) => find.text(f.titel).evaluate().isNotEmpty);
      await tester.tap(
          find.text(bestaetigt.contains(f.id) ? 'Bestätigt' : 'Widerlegt'));
      await tester.pump();
      expect(find.textContaining('Richtig.'), findsOneWidget);
      await tester
          .tap(find.text(i == n - 1 ? 'Ergebnis' : 'Nächste Behauptung'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    expect(find.text('$n von $n richtig'), findsOneWidget);
  });

  testWidgets('the sky changes with place and year', (tester) async {
    await _zeige(tester, const UrhimmelScreen(), hoehe: 6000);
    expect(find.text('2500 v. Chr.'), findsWidgets);
    await tester.tap(find.byTooltip('100 Jahre zurück'));
    await tester.pump();
    expect(find.text('2600 v. Chr.'), findsOneWidget);
    await tester.tap(find.text('Goseck').first);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('4900 v. Chr.'), findsWidgets);
  });
}
