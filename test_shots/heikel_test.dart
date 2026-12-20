// Sensitive content: forbidden signs, borrowed books, plants of visions.
//
// Symbol pages load their Commons pictures through CachedNetworkImage. Its
// cache asks path_provider for a folder, which has no platform in a test
// (MissingPluginException), and a test has no net anyway. So the symbol
// pictures show their stand-in here, as in test/symbole_ansicht_test.dart;
// the page itself is photographed in full.
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/heilkunde/entheogene.dart';
import 'package:weltenbibliothek/data/symbole/symbol_lexikon.dart';
import 'package:weltenbibliothek/data/vorhang_wissen/handbuecher.dart';
import 'package:weltenbibliothek/screens/ursprung/heilkunde/visionen_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/symbole/symbol_bild.dart';
import 'package:weltenbibliothek/screens/vorhang/symbole/symbol_detail_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/original_regal.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    symbolBilderAusNetz = false;
  });
  tearDownAll(() => symbolBilderAusNetz = true);

  final seiten = <String, (Widget, double)>{
    'visionen': (const VisionenScreen(), 4200),
    'ayahuasca': (VisionsPflanzeScreen(pflanze: visionsPflanzen.first), 5600),
    'hexenkraeuter': (
      VisionsPflanzeScreen(
          pflanze: visionsPflanzen.firstWhere((p) => p.id == 'hexenkraeuter')),
      5600
    ),
    'hakenkreuz': (
      SymbolDetailScreen(symbol: symbolNachId('extrem_hakenkreuz')!),
      4800
    ),
    'pkk': (SymbolDetailScreen(symbol: symbolNachId('extrem_pkk')!), 4800),
    'hamas': (SymbolDetailScreen(symbol: symbolNachId('extrem_hamas')!), 4800),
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
