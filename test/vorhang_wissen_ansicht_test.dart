// The new pages of Vorhang on a narrow phone with large text.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/app_tricks.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/gemaelde.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/geheimbund_originale.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/geheimschriften.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/handbuecher.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/handschriften.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/protokolle.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/schriften.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/app_tricks_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/gemaelde_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/geheimschrift_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/original_regal.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/schrift_raetsel.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/schwellen_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/wissen_seiten.dart';
import 'package:weltenbibliothek/services/vorhang/schwellentest.dart';

Future<void> _zeige(WidgetTester t, Widget seite,
    {double hoehe = 9000, bool ruhig = false, double text = 1.6}) async {
  t.view.physicalSize = Size(360, hoehe);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: ThemeData.dark(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(text), disableAnimations: ruhig),
      child: child!,
    ),
    home: seite,
  ));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _ende(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 30));
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final uebersichten = <String, Widget>{
    'Geheime Schriften': const GeheimeSchriftenScreen(),
    'Selbst durchschauen': const SelbstDurchschauenScreen(),
    'Ungelöste Schriften': const SchriftenScreen(),
    'Kammer der Handschriften': const HandschriftenScreen(),
    'Handbücher der Beeinflussung': const HandbuecherScreen(),
    'Protokolle des Übernatürlichen': const ProtokolleScreen(),
    'Geheimbünde von innen': const GeheimbundOriginaleScreen(),
    'Geheimschriften-Werkstatt': const GeheimschriftScreen(),
    'Tricks in Apps': const AppTricksScreen(),
    'Verborgenes in Gemälden': const GemaeldeScreen(),
    'Akten': const VorhangAktenScreen(),
  };
  for (final e in uebersichten.entries) {
    testWidgets('Übersicht ${e.key}', (t) async {
      await _zeige(t, e.value);
      expect(find.text(e.key), findsWidgets);
      expect(t.takeException(), isNull);
      await _ende(t);
    });
  }

  testWidgets('Akten führen zu den Geheimbünden', (t) async {
    await _zeige(t, const VorhangAktenScreen());
    await t.tap(find.text('Geheimbünde von innen'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text(geheimbundOriginale.first.titel), findsWidgets);
    await _ende(t);
  });

  testWidgets('jeder Eintrag passt auf die Seite', (t) async {
    for (final e in [
      ...schriften,
      ...handschriften,
      ...handbuecher,
      ...protokolle,
      ...geheimbundOriginale,
    ]) {
      await _zeige(t, OriginalEintragScreen(e, extra: schriftRaetsel(e.id)),
          hoehe: 14000);
      expect(t.takeException(), isNull, reason: e.id);
      expect(find.text('Was belegt ist'), findsOneWidget, reason: e.id);
      await _ende(t);
    }
  });

  group('Werkstatt', () {
    for (final g in geheimschriften) {
      testWidgets(g.titel, (t) async {
        await _zeige(t, WerkbankScreen(g));
        expect(find.text('An Freunde schicken'), findsOneWidget);
        if (g.art != Verfahren.enigma) {
          await t.tap(find.text('Lesen'));
          await t.pump();
          if (g.art == Verfahren.freimaurer) {
            expect(find.bySemanticsLabel('Zeichen für A'), findsOneWidget);
          } else {
            expect(find.textContaining('TREFFEN'), findsWidgets);
          }
        }
        expect(t.takeException(), isNull);
        await _ende(t);
      });
    }

    testWidgets('Cäsar knacken', (t) async {
      await _zeige(t, WerkbankScreen(geheimschriften.first));
      await t.tap(find.text('Lesen'));
      await t.pump();
      await t.enterText(find.byType(TextField),
          'ZNK GUTKY XKOTK SUXMKTY OTY ATJ JGY RKHKT OY ZNK YINUKTK');
      await t.tap(find.text('Knacken ohne Schlüssel'));
      await t.pump();
      expect(find.text('Schritte: 6'), findsOneWidget);
      await _ende(t);
    });
  });

  group('App-Tricks', () {
    for (final trick in appTricks) {
      testWidgets(trick.titel, (t) async {
        await _zeige(t, AppTrickScreen(trick));
        expect(find.text('Übung: nachgebaut, nichts davon ist echt'),
            findsOneWidget);
        await t.pump(const Duration(seconds: 13));
        expect(t.takeException(), isNull);
        await t.tap(find.text('Gleich zur Auflösung'));
        await t.pump();
        expect(find.text('Was das Recht sagt'), findsOneWidget);
        await _ende(t);
      });
    }

    testWidgets('Cookies ablehnen kostet sechs Tipps', (t) async {
      await _zeige(
          t,
          const AppTrickScreen(AppTrick(
            id: 'cookies',
            titel: 'x',
            auftrag: 'x',
            trick: 'x',
            abwehr: 'x',
            recht: 'x',
            quellen: [],
          )));
      await t.tap(find.text('Weitere Informationen und Einstellungen'));
      await t.pump();
      for (final name in const [
        'Werbung nach Maß',
        'Messung deines Verhaltens',
        'Berechtigtes Interesse',
        '214 Partner',
      ]) {
        await t.tap(find.descendant(
            of: find.ancestor(
                of: find.text(name), matching: find.byType(MergeSemantics)),
            matching: find.byType(InkWell)));
        await t.pump(const Duration(milliseconds: 300));
      }
      await t.tap(find.text('Auswahl speichern'));
      await t.pump();
      expect(find.text('Geschafft, mit 6 Tipps statt einem.'), findsOneWidget);
      await _ende(t);
    });

    testWidgets('Kündigen und Nein sagen', (t) async {
      AppTrick trick(String id) => appTricks.firstWhere((x) => x.id == id);
      await _zeige(t, AppTrickScreen(trick('abmelden')));
      for (final knopf in const [
        'Weitere Angaben zur Mitgliedschaft',
        'Mitgliedschaft verwalten',
        'Auf meine Vorteile verzichten',
        'Angebot ablehnen und fortfahren',
        'Abo beenden',
      ]) {
        await t.tap(find.text(knopf));
        await t.pump();
      }
      expect(find.textContaining('Gekündigt, nach 5 Tipps'), findsOneWidget);
      await _ende(t);

      await _zeige(t, AppTrickScreen(trick('schuldgefuehl')));
      for (final nein in const [
        'Nein danke, ich zahle gern zu viel',
        'Nein, mir ist Wissen egal',
        'Doch, das ist mir gleich',
      ]) {
        await t.tap(find.text(nein));
        await t.pump();
      }
      expect(find.textContaining('Standhaft!'), findsOneWidget);
      await _ende(t);
    });
  });

  group('Gemälde', () {
    for (final g in gemaelde) {
      testWidgets('${g.titel} auf dem kleinen Handy', (t) async {
        await _zeige(t, GemaeldeSuche(g), hoehe: 640);
        expect(find.text('0 von ${g.funde.length} gefunden'), findsOneWidget);
        expect(t.takeException(), isNull);
        await _ende(t);
      });
    }

    testWidgets('antippen, daneben, Tipp, alles gefunden', (t) async {
      final g = gemaelde.firstWhere((x) => x.id == 'arnolfini');
      await _zeige(t, GemaeldeSuche(g), hoehe: 2400, text: 1);
      final feld = t.getRect(
          find.byWidgetPredicate((w) => w is WissenBild && w.bild == g.bild));
      Future<void> tippe(double x, double y) async {
        await t.tapAt(feld.topLeft + Offset(feld.width * x, feld.height * y));
        await t.pump();
      }

      await tippe(.02, .5);
      expect(find.textContaining('Hier ist nichts'), findsOneWidget);
      final f = g.funde.first;
      await tippe((f.links + f.rechts) / 2, (f.oben + f.unten) / 2);
      expect(find.text('1 von ${g.funde.length} gefunden'), findsOneWidget);
      expect(find.text(f.text), findsOneWidget);
      for (var i = 1; i < g.funde.length; i++) {
        await t.tap(find.text('Einen Tipp bitte'));
        await t.pump();
        await t.tap(find.text('Stelle zeigen'));
        await t.pump();
      }
      expect(find.text('Alles gefunden!'), findsOneWidget);
      expect(find.text('Einen Tipp bitte'), findsNothing);
      await _ende(t);
    });
  });

  group('Unterschwelliges', () {
    testWidgets('ruhiges Handy bekommt nur den Test ohne Einblendung',
        (t) async {
      await _zeige(t, const SchwellenTestScreen(), ruhig: true);
      expect(find.text('Test mit kurzer Einblendung'), findsNothing);
      expect(find.text('Test ohne Einblendung'), findsOneWidget);
      expect(find.textContaining('Epilepsie'), findsOneWidget);
      expect(t.takeException(), isNull);
      await _ende(t);
    });

    for (final blitz in [true, false]) {
      testWidgets('ganzer Durchlauf, Einblendung: $blitz', (t) async {
        await _zeige(t, SchwellenTestScreen(zufall: Random(3)));
        await t.tap(find.text(
            blitz ? 'Test mit kurzer Einblendung' : 'Test ohne Einblendung'));
        await t.pump();
        for (var i = 0; i < 15; i++) {
          expect(find.text('Durchgang ${i + 1} von 15'), findsOneWidget);
          await t.tap(find.text('Zeigen'));
          await t.pump();
          if (blitz) {
            expect(find.text('Gleich …'), findsOneWidget);
            // Never more than one picture per second.
            await t.pump(const Duration(milliseconds: 990));
            expect(find.text('Gleich …'), findsOneWidget);
            for (var k = 0; k < 120; k++) {
              if (find.text('Nein, nichts').evaluate().isNotEmpty) break;
              await t.pump(const Duration(milliseconds: 16));
            }
          } else {
            await t.tap(find.text('Weiter'));
            await t.pump();
          }
          await t.tap(find.text('Nein, nichts'));
          await t.pump();
          final wort = find.text(schwellenWoerter.first);
          await t.tap(wort.evaluate().isNotEmpty ? wort : find.text('Kreis'));
          await t.pump();
        }
        expect(find.textContaining('schweren Bildern richtig'), findsOneWidget);
        expect(find.text('Wie kurz war es wirklich?'),
            blitz ? findsOneWidget : findsNothing);
        expect(t.takeException(), isNull);
        await _ende(t);
      });
    }
  });
}
