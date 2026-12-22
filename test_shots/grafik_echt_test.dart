// Drawings that now lie on real photos and photographed materials: seal,
// world map, clay tablet, slate keys, paper, scope and the Tresor panoramas.
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/sigillen_bild_screen.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/cards/media_compass_card.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/models/thread.dart';
import 'package:weltenbibliothek/screens/shared/versiegelt/wachssiegel.dart';
import 'package:weltenbibliothek/screens/ursprung/planet/planetenmuster_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/urhimmel_screen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/geheimschrift_zeichen.dart';
import 'package:weltenbibliothek/screens/vorhang/wissen/schrift_raetsel.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';
import 'package:weltenbibliothek/widgets/live/live_stage_panels.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _bilder = [
  'versiegelt/siegel_ganz.webp',
  'versiegelt/siegel_gebrochen.webp',
  'vorhang/ton_tafel.webp',
  'vergessen/urhimmel_land.webp',
  'energie/lichtkreis/erde_nacht.webp',
  'energie/sigillen/papier.webp',
];

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    bilderOrdner();
    await interAlsAsset();
    for (final b in _bilder) {
      WBRemoteAsset.legeHin(
          'pages:$b', File('pages_extra/$b').readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'grafik_echt_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  Widget seite(List<Widget> kinder) => Scaffold(
        backgroundColor: const Color(0xFF0B0B0E),
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.all(20), children: kinder),
        ),
      );

  testWidgets('small drawings on real material', (t) async {
    final text = TextEditingController(text: 'loge');
    await shot(
        t,
        'teile',
        seite([
          const Row(children: [
            WachsSiegel(gebrochen: false),
            SizedBox(width: 24),
            WachsSiegel(gebrochen: true),
          ]),
          const SizedBox(height: 24),
          const SizedBox(
              height: 92, child: WorldDotMap(51.18, -1.83, Color(0xFFE7C15A))),
          const SizedBox(height: 24),
          ZahlenRaetsel(zufall: Random(4)),
          const SizedBox(height: 24),
          FreimaurerTastatur(text, () {}),
          const SizedBox(height: 24),
          const FreimaurerText('Licht im Osten'),
          const SizedBox(height: 24),
          const MediaCompassCard(
            loading: false,
            mentioned: {'Spiegel'},
            points: [
              MediaCompassPoint(name: 'Spiegel', xAxis: -0.3, yAxis: 0.6),
              MediaCompassPoint(name: 'Welt', xAxis: 0.35, yAxis: 0.55),
              MediaCompassPoint(name: 'Nachdenkseiten', xAxis: -0.5, yAxis: -0.6),
              MediaCompassPoint(name: 'Tichys Einblick', xAxis: 0.6, yAxis: -0.4),
            ],
          ),
        ]),
        height: 6200);
  });

  testWidgets('skies and drawing pages', (t) async {
    await shot(t, 'planeten', const PlanetenMusterScreen(), height: 4200);
    await shot(t, 'urhimmel', const UrhimmelScreen(), height: 4200);
    await shot(t, 'urhimmel_kuppel', const UrhimmelScreen(kuppel: true),
        height: 4200);
    await shot(t, 'sigille_zeichnen',
        const SigilleZeichnenScreen(buchstaben: ['F', 'N', 'D']));
  });

  testWidgets('panoramas of the Tresor rooms', (t) async {
    final dateien = Directory('pages_extra/tresor/panorama')
        .listSync()
        .whereType<File>()
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    await shot(
        t,
        'tresor_panoramen',
        seite([
          for (final f in dateien) ...[
            Text(f.uri.pathSegments.last,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            AspectRatio(
              aspectRatio: 3,
              child: Image.memory(f.readAsBytesSync(),
                  fit: BoxFit.cover, cacheWidth: 1200),
            ),
            const SizedBox(height: 8),
          ],
        ]),
        height: 9000);
  });
}
