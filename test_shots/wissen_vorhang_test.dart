// Geheime Schriften, Selbst durchschauen, protocols and secret societies.
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/app_tricks.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/gemaelde.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/geheimschriften.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/handbuecher.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/handschriften.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/schriften.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/app_tricks_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/gemaelde_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/geheimschrift_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/original_regal.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/schrift_raetsel.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/schwellen_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/wissen_seiten.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    bilderOrdner();
    seitenBilderHin(const ['vorhang/ton_tafel.webp']);
    await interAlsAsset();
    // The puzzles use the fixed-width font of the phone.
    final roboto = File('${Platform.environment['FLUTTER_ROOT']}'
            '/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf')
        .readAsBytesSync();
    await (FontLoader('monospace')
          ..addFont(Future.value(ByteData.sublistView(roboto))))
        .load();
  });

  Future<void> bild(WidgetTester t, String name, Widget seite,
      {double hoehe = 2340, Future<void> Function()? open}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    await werkstattShot(t, 'wissen_v_$name', seite,
        height: hoehe, folder: '', open: open);
    debugNetworkImageHttpClientProvider = null;
  }

  final seiten = <String, (Widget, double)>{
    'tuer_schriften': (const GeheimeSchriftenScreen(), 2340),
    'tuer_selbst': (const SelbstDurchschauenScreen(), 2340),
    'schriften': (const SchriftenScreen(), 3400),
    'handschriften': (const HandschriftenScreen(), 5200),
    'handbuecher': (const HandbuecherScreen(), 3400),
    'protokolle': (const ProtokolleScreen(), 3000),
    'geheimbuende': (const GeheimbundOriginaleScreen(), 3000),
    'akten': (const VorhangAktenScreen(), 2340),
    'werkstatt': (const GeheimschriftScreen(), 3000),
    'apptricks': (const AppTricksScreen(), 2340),
    'gemaelde': (const GemaeldeScreen(), 4200),
    'schwelle': (const SchwellenTestScreen(), 4600),
  };
  for (final s in seiten.entries) {
    testWidgets(s.key, (t) => bild(t, s.key, s.value.$1, hoehe: s.value.$2));
  }

  for (final id in const [
    'voynich',
    'linear_a',
    'rongorongo',
    'kryptos',
    'phaistos',
    'beale',
  ]) {
    testWidgets(
        'schrift $id',
        (t) => bild(
            t,
            'schrift_$id',
            OriginalEintragScreen(schriften.firstWhere((e) => e.id == id),
                extra: schriftRaetsel(id)),
            hoehe: 6200));
  }
  testWidgets(
      'eine Handschrift',
      (t) => bild(
          t, 'handschrift', OriginalEintragScreen(handschriften.first),
          hoehe: 4200));
  testWidgets(
      'ein Handbuch',
      (t) => bild(t, 'handbuch',
          OriginalEintragScreen(handbuecher.firstWhere((e) => e.id == 'sabotage')),
          hoehe: 5200));

  for (final g in geheimschriften) {
    testWidgets(
        g.titel,
        (t) => bild(t, 'chiffre_${g.art.name}', WerkbankScreen(g),
            hoehe: 4600));
  }
  testWidgets(
      'Freimaurer lesen',
      (t) => bild(t, 'chiffre_tastatur',
              WerkbankScreen(geheimschriften.firstWhere((g) => g.art == Verfahren.freimaurer)),
              hoehe: 3400, open: () async {
            await t.tap(find.text('Lesen'));
            await t.pump();
          }));

  for (final a in appTricks) {
    testWidgets(a.titel,
        (t) => bild(t, 'trick_${a.id}', AppTrickScreen(a)));
  }
  testWidgets(
      'Auflösung',
      (t) => bild(t, 'trick_loesung',
              AppTrickScreen(appTricks.firstWhere((a) => a.id == 'schuldgefuehl')),
              hoehe: 4000, open: () async {
            await t.tap(find.text('Ja, ich bin dabei'));
            await t.pump();
          }));

  // Every painting with all areas, to check the frames on the picture itself.
  for (final g in gemaelde) {
    testWidgets(
        g.titel,
        (t) => bild(t, 'bild_${g.id}', GemaeldeSuche(g), hoehe: 3000,
                open: () async {
              for (var i = 0; i < g.funde.length; i++) {
                await t.ensureVisible(find.text('Einen Tipp bitte'));
                await t.pump();
                await t.tap(find.text('Einen Tipp bitte'));
                await t.pump();
                await t.ensureVisible(find.text('Stelle zeigen'));
                await t.pump();
                await t.tap(find.text('Stelle zeigen'));
                await t.pump();
              }
              await t.drag(find.byType(ListView), const Offset(0, 3000));
              await t.pump(const Duration(seconds: 1));
            }));
  }

  testWidgets(
      'Schwelle antworten',
      (t) => bild(t, 'schwelle_wahl', SchwellenTestScreen(zufall: Random(2)),
              open: () async {
            await t.tap(find.text('Test ohne Einblendung'));
            await t.pump();
            await t.tap(find.text('Zeigen'));
            await t.pump();
            await t.tap(find.text('Weiter'));
            await t.pump();
            await t.tap(find.text('Nein, nichts'));
            await t.pump();
          }));
  testWidgets(
      'Schwelle Ergebnis',
      (t) => bild(t, 'schwelle_ergebnis', SchwellenTestScreen(zufall: Random(2)),
              hoehe: 3400, open: () async {
            await t.tap(find.text('Test ohne Einblendung'));
            await t.pump();
            for (var i = 0; i < 15; i++) {
              await t.tap(find.text('Zeigen'));
              await t.pump();
              await t.tap(find.text('Weiter'));
              await t.pump();
              await t.tap(find.text(i % 3 == 0
                  ? 'Ja, etwas erkannt'
                  : 'Nein, nichts'));
              await t.pump();
              final kreis = find.text('Kreis');
              await t.tap(
                  kreis.evaluate().isEmpty ? find.text('GARTEN') : kreis);
              await t.pump();
            }
          }));
}
