// Preview pictures of the free tools (Weltenbibliothek 7.0, items 1-20).
// Only screens that need no network: the search tools are shown empty.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/materie/tools/frei/bildwerkstatt_tools.dart';
import 'package:weltenbibliothek/screens/materie/tools/frei/film_tool.dart';
import 'package:weltenbibliothek/screens/materie/tools/frei/frei_lesen_screens.dart';
import 'package:weltenbibliothek/screens/materie/tools/frei/freie_programme_tool.dart';
import 'package:weltenbibliothek/screens/materie/tools/frei/gestalten_tools.dart';
import 'package:weltenbibliothek/screens/materie/tools/frei/passwort_tool.dart';
import 'package:weltenbibliothek/screens/materie/tools/frei/rechner_tool.dart';
import 'package:weltenbibliothek/screens/materie/tools/osint_tools_hub.dart';
import 'package:weltenbibliothek/services/frei/bild_werkzeuge.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

/// A calm sky with a dark round stone on a bar, drawn in code.
Rgba _beispielFoto() {
  const w = 480, h = 360;
  final b = Rgba.leer(w, h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = b.index(x, y);
      final dx = x - 240, dy = y - 200;
      final stein = dx * dx / 1.4 + dy * dy < 90 * 90;
      final boden = y > 280;
      final himmel = 0.6 + 0.4 * y / h;
      b.daten[i] = stein ? 70 : (boden ? 120 : (110 * himmel).round());
      b.daten[i + 1] = stein ? 64 : (boden ? 96 : (160 * himmel).round());
      b.daten[i + 2] = stein ? 60 : (boden ? 70 : (230 * himmel).round());
      b.daten[i + 3] = 255;
      if (stein) {
        final glanz = math.max(0, 60 - (dx + 40).abs() - (dy + 40).abs());
        b.daten[i] += glanz;
        b.daten[i + 1] += glanz;
        b.daten[i + 2] += glanz;
      }
    }
  }
  return b;
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  testWidgets('hub with the new tiles', (tester) async {
    await werkstattShot(tester, 'werkzeuge_hub', const OsintToolsHub(),
        height: 5200, folder: 'frei');
  });

  testWidgets('calculator', (tester) async {
    await werkstattShot(
        tester, 'rechner', const RechnerTool(query: '5 km in Meilen'),
        folder: 'frei');
  });

  testWidgets('code picture', (tester) async {
    await werkstattShot(tester, 'code_bild', const CodeBildTool(),
        height: 3200, folder: 'frei');
  });

  testWidgets('mockup', (tester) async {
    await werkstattShot(tester, 'mockup', const MockupTool(), folder: 'frei');
  });

  testWidgets('free programs', (tester) async {
    await werkstattShot(
        tester, 'freie_programme', const FreieProgrammeTool(query: 'Photoshop'),
        folder: 'frei');
  });

  testWidgets('password check', (tester) async {
    await werkstattShot(tester, 'passwort', const PasswortTool(),
        folder: 'frei');
  });

  testWidgets('edit picture', (tester) async {
    await werkstattShot(
        tester, 'bild_bearbeiten', BildBearbeitenTool(start: _beispielFoto()),
        height: 3000, folder: 'frei');
  });

  testWidgets('cut out', (tester) async {
    await werkstattShot(
        tester, 'freistellen', FreistellenTool(start: _beispielFoto()),
        folder: 'frei');
  });

  testWidgets('paint away', (tester) async {
    await werkstattShot(
        tester, 'wegmalen', WegmalenTool(start: _beispielFoto()),
        folder: 'frei');
  });

  testWidgets('shrink, empty', (tester) async {
    await werkstattShot(tester, 'bild_verkleinern', const BildVerkleinernTool(),
        height: 1800, folder: 'frei');
  });

  testWidgets('free article, empty', (tester) async {
    await werkstattShot(tester, 'artikel_frei', const ArtikelFreiTool(),
        height: 1800, folder: 'frei');
  });

  testWidgets('free books, empty', (tester) async {
    await werkstattShot(tester, 'freie_buecher', const FreieBuecherTool(),
        height: 1800, folder: 'frei');
  });

  testWidgets('film finder, empty', (tester) async {
    await werkstattShot(tester, 'film_finder', const FilmFinderTool(),
        height: 1800, folder: 'frei');
  });
}
