import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/energie/ayurveda_fragen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/ayurveda_fragen_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/ayurveda_screen.dart';
import 'package:weltenbibliothek/services/energie/ayurveda_ablage.dart';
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
    final ordner = Directory('pages_extra/energie/ayurveda');
    if (!ordner.existsSync()) return;
    for (final f in ordner.listSync()) {
      if (f is! File) continue;
      WBRemoteAsset.legeHin('pages:energie/ayurveda/${f.uri.pathSegments.last}',
          f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340, Future<void> Function()? open}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_ayurveda_$name', w,
          folder: '', height: height, open: open);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  final jetzt = DateTime(2026, 12, 21);

  testWidgets('before the first answer', (t) async {
    await shot(t, 'leer', AyurvedaScreen(jetzt: jetzt), height: 3600);
    await shot(t, 'frage', const AyurvedaFragenScreen());
  });

  testWidgets('with results', (t) async {
    for (final (monat, vata) in [(10, 5), (12, 12)]) {
      await AyurvedaAblage.merke(AyurvedaEintrag(DateTime(2026, monat, 3), {
        for (final (i, f) in doshaFragen.indexed)
          f.id: i < vata
              ? Dosha.vata
              : i < 17
                  ? Dosha.pitta
                  : Dosha.kapha,
      }));
    }
    await shot(t, 'ergebnis', AyurvedaScreen(jetzt: jetzt), height: 6800);
    await shot(t, 'essen', AyurvedaScreen(reiter: 1, jetzt: jetzt),
        height: 5200);
    await shot(t, 'tag', AyurvedaScreen(reiter: 2, jetzt: jetzt),
        height: 6200);
    await shot(t, 'wissen', AyurvedaScreen(reiter: 3, jetzt: jetzt),
        height: 7200);
  });
}
