import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/energie/reiki_daten.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/reiki_screen.dart';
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
    final ordner = Directory('pages_extra/energie/reiki');
    if (!ordner.existsSync()) return;
    for (final f in ordner.listSync()) {
      if (f is! File) continue;
      WBRemoteAsset.legeHin('pages:energie/reiki/${f.uri.pathSegments.last}',
          f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340, Future<void> Function()? open}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_reiki_$name', w,
          folder: '', height: height, open: open);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('pages', (t) async {
    await shot(t, 'sitzung', const ReikiScreen(), height: 5600);
    await shot(t, 'positionen', const ReikiScreen(reiter: 1),
        height: 5200, open: () => t.tap(find.textContaining('4. ')));
    await shot(t, 'herkunft', const ReikiScreen(reiter: 2), height: 9600);
    await shot(t, 'studien', const ReikiScreen(reiter: 3), height: 5200);
  });

  testWidgets('running session', (t) async {
    await shot(
        t,
        'uebung',
        GefuehrteSitzungScreen(
          titel: 'Reiki für dich',
          schritte: reikiSchritte(
              bereich: ReikiBereich.ganz, minuten: 2, selbst: true),
          vorher: '',
          abschluss: const SizedBox(),
          vorschau: 5,
        ),
        height: 3200);
  });
}
