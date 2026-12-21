// Secret tests of the mind, with the original pictures from pages_extra.
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/geistversuche.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/geistversuche_akte_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/geistversuche_gedanken_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/geistversuche_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/geistversuche_zufall_screen.dart';
import 'package:weltenbibliothek/services/energie/geistversuche_speicher.dart';
import 'package:weltenbibliothek/services/rv_blindversuch.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    bilderOrdner();
    await interAlsAsset();
    for (final f in Directory('pages_extra/energie/geistversuche').listSync()) {
      if (f is! File) continue;
      WBRemoteAsset.legeHin(
          'pages:energie/geistversuche/${f.uri.pathSegments.last}',
          f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 3600}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_geistversuche_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('overview and files', (t) async {
    SharedPreferences.setMockInitialValues({});
    await GeistSpeicher.merkeLauf(ZufallsLauf(
        wann: DateTime(2026, 12, 20),
        hoch: true,
        reihen: const [104, 99, 108, 96, 101, 103, 97, 110, 100, 98]));
    await shot(t, 'start', const GeistversucheScreen(), height: 9600);
    for (final id in ['price', 'mars', 'mkultra', 'gateway']) {
      await shot(t, id, GeistAkteScreen(versuch: geistVersuchMitId(id)!),
          height: 9600);
    }
  });

  testWidgets('own tests', (t) async {
    SharedPreferences.setMockInitialValues({});
    await shot(t, 'zufall', const ZufallScreen());
    await shot(
        t,
        'zufall_linie',
        Scaffold(
          backgroundColor: const Color(0xFF0B0B0E),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: ZufallsLinie(ZufallsLauf(
                  wann: DateTime(2026, 12, 21),
                  hoch: true,
                  reihen: const [
                    104, 99, 108, 96, 101, 103, 97, 110, 100, 98, //
                  ])),
            ),
          ),
        ),
        height: 1600);
    for (final s in GedankenSchritt.values) {
      await shot(t, 'gedanken_${s.name}',
          GedankenScreen(schritt: s, neueRunde: () => RvRunde.neu(Random(3))),
          height: s == GedankenSchritt.waehlen ? 4800 : 3600);
    }
  });
}
