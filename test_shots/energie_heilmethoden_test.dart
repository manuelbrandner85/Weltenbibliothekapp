// Suppressed healing methods, with the original pictures from pages_extra.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/heilmethoden.dart';
import 'package:weltenbibliothek/data/energie/heilmethoden_modell.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/heilmethoden_fall_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/heilmethoden_screen.dart';
import 'package:weltenbibliothek/services/energie/heilmethoden_speicher.dart';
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
    for (final f in Directory('pages_extra/energie/heilmethoden').listSync()) {
      if (f is! File) continue;
      WBRemoteAsset.legeHin(
          'pages:energie/heilmethoden/${f.uri.pathSegments.last}',
          f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 3600}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_heilmethoden_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('overview and cases', (t) async {
    SharedPreferences.setMockInitialValues({});
    await shot(t, 'start', const HeilmethodenScreen(), height: 6400);
    await shot(t, 'hamer', HeilFallScreen(fall: heilFallMitId('hamer')!),
        height: 9600);
    var stand = const HeilStand();
    for (var i = 0; i < heilFragen.length; i++) {
      stand = stand.mitAntwort(i, HeilAntwort.nein);
    }
    await HeilSpeicher.sichere('reich', stand.mitUrteil(HeilUrteil.offen));
    await shot(t, 'reich', HeilFallScreen(fall: heilFallMitId('reich')!),
        height: 11200);
  });
}
