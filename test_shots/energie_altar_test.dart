// The altar: list, table by day, candles at night, one candle chosen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/energie/altar.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/altar_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/altar_tisch_screen.dart';
import 'package:weltenbibliothek/services/energie/altar.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  final tag = DateTime(2026, 12, 21, 12);
  final nacht = DateTime(2026, 12, 21, 21);
  AltarDing ding(AltarArt a, double u, double v,
          {double groesse = 1, String stoff = 'Leinen', AltarLicht? licht}) =>
      AltarDing(
          id: a.name,
          art: a,
          u: u,
          v: v,
          groesse: groesse,
          stoff: stoff,
          licht: licht);
  Altar altar(String raum, DateTime jetzt) => Altar(
        id: raum,
        am: DateTime(2026, 12, 20),
        name: 'Für die Familie',
        raum: raum,
        dinge: [
          ding(AltarArt.tuch, .5, .5, groesse: 1.25, stoff: 'Weinrot'),
          ding(AltarArt.blumen, .18, .22),
          ding(AltarArt.figur, .5, .2),
          ding(AltarArt.leuchter, .82, .25,
              licht: AltarLicht(jetzt.subtract(const Duration(minutes: 20)), 60,
                  'für Oma')),
          ding(AltarArt.kerze, .36, .55,
              licht: AltarLicht(
                  jetzt.subtract(const Duration(minutes: 40)), 60, '')),
          ding(AltarArt.kristall, .66, .6),
          ding(AltarArt.steine, .5, .85),
          ding(AltarArt.muschel, .2, .8),
          ding(AltarArt.schale, .84, .8),
        ],
        anliegen: [AltarAnliegen(DateTime(2026, 12, 21, 20), 'für Oma', 60)],
      );

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp(prefs: {
      AltarBuch.schluessel: jsonEncode([altar('fenster', nacht).toJson()]),
    });
    bilderOrdner();
    await interAlsAsset();
    final ordner = Directory('pages_extra/energie/altar');
    if (ordner.existsSync()) {
      for (final f in ordner.listSync().whereType<File>()) {
        WBRemoteAsset.legeHin(
            'pages:energie/altar/${f.uri.pathSegments.last}',
            f.readAsBytesSync());
      }
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_altar_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('altar', (t) async {
    await shot(t, 'start', AltarScreen(jetzt: nacht), height: 5200);
    for (final r in altarRaeume) {
      await shot(
          t,
          '${r.id}_nacht',
          AltarTischScreen(altar(r.id, nacht),
              key: ValueKey(r.id), jetzt: nacht));
    }
    await shot(
        t,
        'tag',
        AltarTischScreen(altar('fenster', tag),
            key: const ValueKey('tag'), jetzt: tag, gewaehlt: 'kristall'));
    await shot(
        t,
        'kerze',
        AltarTischScreen(altar('gewoelbe', nacht),
            key: const ValueKey('kerze'), jetzt: nacht, gewaehlt: 'leuchter'));
  });
}
