import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/kraftort_heute_ort_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/kraftort_heute_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/kraftort_heute_teile_screen.dart';
import 'package:weltenbibliothek/services/energie/kraftort_heute_wahl.dart';
import 'package:weltenbibliothek/widgets/karten/karten_welten.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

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
      await werkstattShot(t, 'energie_kraftort_heute_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('start without a place',
      (t) => shot(t, 'ohne_ort', const KraftortHeuteScreen(besuche: [])));

  testWidgets(
      'Munich',
      (t) => shot(
          t,
          'start',
          KraftortHeuteScreen(
            ort: const MeinOrt('München', 48.137, 11.575),
            tag: DateTime(2026, 12, 21),
            besuche: [
              KraftortBesuch('Altötting', DateTime(2026, 10, 3),
                  notiz: 'Der Kerzenduft und die vielen kleinen Bilder.'),
            ],
          ),
          height: 5600));

  testWidgets(
      'one place',
      (t) => shot(
          t,
          'ort',
          KraftortOrtScreen(
              ort: energieOrte.firstWhere((o) => o.name == 'Untersberg'),
              km: 117),
          height: 5600));
}
