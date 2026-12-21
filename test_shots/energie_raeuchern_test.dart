import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/energie/raeuchern_daten.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/raeuchern_ritual_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/raeuchern_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/raeuchern_stoff_screen.dart';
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
    final ordner = Directory('pages_extra/energie/raeuchern');
    if (!ordner.existsSync()) return;
    for (final f in ordner.listSync()) {
      if (f is! File) continue;
      WBRemoteAsset.legeHin('pages:energie/raeuchern/${f.uri.pathSegments.last}',
          f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340, Future<void> Function()? open}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_raeuchern_$name', w,
          folder: '', height: height, open: open);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  final mischung = mischeFuer(Absicht.klaeren);

  testWidgets('pages', (t) async {
    await shot(t, 'mischen', const RaeuchernScreen(), height: 4600);
    await shot(t, 'stoffe', const RaeuchernScreen(reiter: 1), height: 4600);
    await shot(t, 'sicherheit', const RaeuchernScreen(reiter: 2),
        height: 6000);
    await shot(t, 'wissen', const RaeuchernScreen(reiter: 3), height: 7600);
    await shot(t, 'stoff', RaeucherStoffScreen(stoff: raeucherStoff('salbei')),
        height: 5200);
  });

  testWidgets('ritual', (t) async {
    await shot(t, 'pruefung',
        RaeucherRitualScreen(absicht: Absicht.klaeren, mischung: mischung),
        height: 3600);
    await shot(
        t,
        'ritual',
        GefuehrteSitzungScreen(
          titel: 'Raum klären',
          schritte: raeucherSchritte(Absicht.klaeren, mischung),
          vorher: '',
          abschluss: const SizedBox(),
          vorschau: 1,
        ),
        height: 3200);
  });
}
