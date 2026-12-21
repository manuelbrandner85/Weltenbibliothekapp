// The live sky with the real star data and the real Milky Way picture.
import 'dart:io';

import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/kraftort_heute_teile_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/sternenhimmel_blick_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/sternenhimmel_screen.dart';
import 'package:weltenbibliothek/services/energie/sternenhimmel_himmel.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _berlin = MeinOrt('Berlin', 52.52, 13.405);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    bilderOrdner();
    await interAlsAsset();
    for (final ordner in [
      'pages_extra/energie/sternenhimmel',
      'pages_extra/ursprung/himmel/mond',
    ]) {
      for (final f in Directory(ordner).listSync()) {
        if (f is! File) continue;
        WBRemoteAsset.legeHin(
            'pages:${ordner.substring('pages_extra/'.length)}/'
            '${f.uri.pathSegments.last}',
            f.readAsBytesSync());
      }
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_sternenhimmel_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets(
      'start without a place', (t) => shot(t, 'ohne_ort', const SternenhimmelScreen()));

  testWidgets(
      'start with a place',
      (t) => shot(
          t,
          'start',
          SternenhimmelScreen(
              ort: _berlin, zeit: DateTime.utc(2026, 12, 21, 21)),
          height: 5600));

  testWidgets(
      'winter night with Orion',
      (t) => shot(
          t,
          'winter',
          SternenhimmelBlickScreen(
              ort: _berlin,
              zeit: DateTime.utc(2026, 12, 21, 21),
              richtung: (28, 160),
              sensoren: false)));

  testWidgets(
      'summer night with the Milky Way',
      (t) => shot(
          t,
          'sommer',
          SternenhimmelBlickScreen(
              ort: const MeinOrt('Teneriffa', 28.29, -16.63),
              zeit: DateTime.utc(2026, 7, 14, 23, 30),
              richtung: (24, 185),
              sensoren: false)));

  testWidgets(
      'dusk towards the sun',
      (t) => shot(
          t,
          'mond',
          SternenhimmelBlickScreen(
              ort: _berlin,
              zeit: DateTime.utc(2026, 12, 21, 18),
              ziel: const HimmelsTreffer.koerper('moon'),
              sensoren: false)));
}
