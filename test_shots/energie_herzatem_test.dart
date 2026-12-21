import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/herzatem_screen.dart';
import 'package:weltenbibliothek/services/energie/herzatem_uebung.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

final _verlauf = [
  for (final (tag, vor, nach) in [
    (20, 74, 66),
    (18, 71, 70),
    (17, 80, 69),
    (15, 76, 68),
  ])
    HerzatemEintrag(
      zeit: DateTime(2026, 12, tag, 20, 15),
      minuten: 5,
      proMinute: 6,
      vorher: vor,
      nachher: nach,
      artVorher: PulsArt.brust,
      artNachher: PulsArt.brust,
    ),
];

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    bilderOrdner();
    await interAlsAsset();
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_herzatem_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('start',
      (t) => shot(t, 'start', HerzatemScreen(verlauf: _verlauf), height: 5200));

  for (final (schritt, hoehe) in [
    (HerzatemSchritt.pulsVorher, 2600.0),
    (HerzatemSchritt.atmen, 2340.0),
    (HerzatemSchritt.ergebnis, 3600.0),
  ]) {
    testWidgets(
        schritt.name,
        (t) => shot(t, schritt.name.toLowerCase(),
            HerzatemScreen(vorschau: schritt, verlauf: _verlauf),
            height: hoehe));
  }
}
