// Sensitive content: borrowed books and plants of visions. Symbol pages
// load cached network pictures, which need a platform; widget tests cover them.
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/heilkunde/entheogene.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/handbuecher.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/visionen_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/original_regal.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  final seiten = <String, (Widget, double)>{
    'visionen': (const VisionenScreen(), 4200),
    'ayahuasca': (VisionsPflanzeScreen(pflanze: visionsPflanzen.first), 5600),
    'hexenkraeuter': (
      VisionsPflanzeScreen(
          pflanze: visionsPflanzen.firstWhere((p) => p.id == 'hexenkraeuter')),
      5600
    ),
    'bernays': (
      OriginalEintragScreen(handbuecher.firstWhere((e) => e.id == 'bernays')),
      4200
    ),
  };
  for (final MapEntry(key: name, value: (seite, hoehe)) in seiten.entries) {
    testWidgets(name, (tester) async {
      debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
      try {
        await werkstattShot(tester, 'heikel_$name', seite,
            height: hoehe, folder: '');
      } finally {
        debugNetworkImageHttpClientProvider = null;
      }
    });
  }
}
