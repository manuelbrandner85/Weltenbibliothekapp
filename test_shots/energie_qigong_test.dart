import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/energie/qigong_daten.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/qigong_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/reiki_sitzung_screen.dart';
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
    final ordner = Directory('pages_extra/energie/qigong');
    if (!ordner.existsSync()) return;
    for (final f in ordner.listSync()) {
      if (f is! File) continue;
      WBRemoteAsset.legeHin('pages:energie/qigong/${f.uri.pathSegments.last}',
          f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340, Future<void> Function()? open}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_qigong_$name', w,
          folder: '', height: height, open: open);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('pages', (t) async {
    await shot(t, 'ueben', const QigongScreen(), height: 4200);
    await shot(t, 'brokate', const QigongScreen(reiter: 1),
        height: 5600, open: () => t.tap(find.textContaining('2. Den Bogen')));
    await shot(t, 'taichi', const QigongScreen(reiter: 2),
        height: 5600, open: () => t.tap(find.textContaining('6. Wolken')));
    await shot(t, 'wissen', const QigongScreen(reiter: 3), height: 8200);
  });

  testWidgets('running programme', (t) async {
    await shot(
        t,
        'uebung',
        GefuehrteSitzungScreen(
          titel: 'Acht Brokate, 5 Minuten',
          schritte: qigongSchritte(QigongReihe.brokate, 5),
          vorher: '',
          abschluss: const SizedBox(),
          vorschau: 2,
        ),
        height: 3200);
  });
}
