// Lenormand cards with the original pictures from pages_extra.
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/lenormand_karten_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/lenormand_screen.dart';
import 'package:weltenbibliothek/services/energie/lenormand_legung.dart';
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
    for (final f in Directory('pages_extra/energie/lenormand').listSync()) {
      if (f is! File) continue;
      WBRemoteAsset.legeHin(
          'pages:energie/lenormand/${f.uri.pathSegments.last}',
          f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_lenormand_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  LenormandLegung legung(LenormandArt a) => LenormandLegung.neu(a,
      jetzt: DateTime(2026, 12, 21, 18, 30),
      frage: 'Was hilft mir bei der neuen Arbeit?',
      zufall: Random(7));

  testWidgets('start and spreads', (t) async {
    await shot(t, 'start', const LenormandScreen(), height: 4200);
    await shot(t, 'tag', LenormandScreen(legung: legung(LenormandArt.tag)),
        height: 3600);
    await shot(t, 'drei', LenormandScreen(legung: legung(LenormandArt.drei)),
        height: 3600);
    await shot(t, 'neun', LenormandScreen(legung: legung(LenormandArt.neun)),
        height: 4800);
    await shot(t, 'tafel', LenormandScreen(legung: legung(LenormandArt.tafel)),
        height: 4200);
  });

  testWidgets('cards and history', (t) async {
    await shot(t, 'karten', const LenormandKartenScreen(), height: 6400);
    await shot(t, 'karte', const LenormandKarteScreen(24, zweite: 27),
        height: 4200);
    await shot(t, 'geschichte', const LenormandGeschichteScreen(),
        height: 4600);
    await shot(t, 'leer', const LenormandLegungenScreen());
  });
}
