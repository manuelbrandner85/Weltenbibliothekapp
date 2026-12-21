// The circle of lights: globe with lights, a chosen light, empty, new light.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/lichtkreis_neu_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/lichtkreis_screen.dart';
import 'package:weltenbibliothek/services/energie/lichtkreis.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

class _Probe implements LichtkreisQuelle {
  const _Probe(this.lichter);
  final List<Map<String, dynamic>> lichter;

  @override
  Future<Map<String, dynamic>> liste() async =>
      {'konto': true, 'lichter': lichter};
  @override
  Future<void> neu(String fuer, String gruss, String ort,
      {required bool mitName}) async {}
  @override
  Future<void> mit(String licht, {required bool an}) async {}
  @override
  Future<void> weg(String licht) async {}
  @override
  Future<bool> melde(String licht, String grund, String notiz) async => true;
  @override
  void Function() hoere(void Function() neu) => () {};
}

void main() {
  final jetzt = DateTime.utc(2026, 12, 21, 20);
  Map<String, dynamic> licht(int i, String fuer, String ort,
          {String gruss = '',
          String name = '',
          int mit = 0,
          bool dabei = false,
          bool mein = false}) =>
      {
        'id': 'l$i',
        'fuer': fuer,
        'gruss': gruss,
        'ort': ort,
        'name': name,
        'created_at': jetzt.subtract(Duration(hours: i * 9)).toIso8601String(),
        'expires_at': jetzt
            .add(const Duration(days: 7) - Duration(hours: i * 9))
            .toIso8601String(),
        'mit': mit,
        'dabei': dabei,
        'mein': mein,
        'entfernbar': mein,
      };
  final lichter = [
    licht(0, 'Oma', 'DE-BY',
        gruss: 'Komm gut wieder auf die Beine.', mein: true),
    licht(1, 'Mut für die Prüfung', 'AT-7',
        name: 'Sternengucker', mit: 6, dabei: true),
    licht(2, 'Lena', 'DE-HH', gruss: 'Ich denke an dich.', mit: 14),
    licht(3, 'Frieden', 'CH-ZH', mit: 41),
    licht(4, 'Papa', 'IT', mit: 2),
    licht(5, 'unsere Katze', 'ES'),
    licht(6, 'einen Neuanfang', 'NO', mit: 3),
    licht(7, 'Yusuf', 'TR', mit: 1),
  ];

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp(prefs: {'lichtkreis_ort_v1': 'DE-BY'});
    bilderOrdner();
    await interAlsAsset();
    WBRemoteAsset.legeHin(
        'pages:energie/lichtkreis/erde_nacht.webp',
        File('pages_extra/energie/lichtkreis/erde_nacht.webp')
            .readAsBytesSync());
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_lichtkreis_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('circle of lights', (t) async {
    await shot(
        t,
        'liste',
        LichtkreisScreen(
            key: const ValueKey(1), quelle: _Probe(lichter), jetzt: jetzt),
        height: 7600);
    await shot(
        t,
        'gewaehlt',
        LichtkreisScreen(
            key: const ValueKey(2),
            quelle: _Probe(lichter),
            jetzt: jetzt,
            gewaehlt: 'l2'));
    await shot(
        t,
        'leer',
        LichtkreisScreen(
            key: const ValueKey(3), quelle: const _Probe([]), jetzt: jetzt),
        height: 4400);
    final kreis = Lichtkreis(_Probe(lichter));
    await shot(t, 'neu', LichtkreisNeuScreen(kreis), height: 3000);
    kreis.dispose();
    await shot(t, 'ort', const LichtkreisOrtScreen());
  });
}
