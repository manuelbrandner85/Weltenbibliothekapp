import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/energie/meridiane_punkte.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/meridiane_punkt_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/meridiane_screen.dart';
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
    final ordner = Directory('pages_extra/energie/meridiane');
    if (!ordner.existsSync()) return;
    for (final f in ordner.listSync()) {
      if (f is! File) continue;
      WBRemoteAsset.legeHin('pages:energie/meridiane/${f.uri.pathSegments.last}',
          f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340, Future<void> Function()? open}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_meridiane_$name', w,
          folder: '', height: height, open: open);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('pages', (t) async {
    final jetzt = DateTime(2026, 12, 21, 14);
    await shot(t, 'punkte', MeridianeScreen(jetzt: jetzt), height: 7600);
    await shot(t, 'folgen', MeridianeScreen(reiter: 1, jetzt: jetzt),
        height: 3200);
    await shot(t, 'uhr', MeridianeScreen(reiter: 2, jetzt: jetzt),
        height: 5200);
    await shot(t, 'wissen', MeridianeScreen(reiter: 3, jetzt: jetzt),
        height: 4600);
    await shot(
        t,
        'punkt',
        DruckPunktScreen(
            punkt: druckPunkte.firstWhere((p) => p.id == 'Di4')),
        height: 4600);
  });
}
