import 'dart:io';

import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/energie/pilgerweg_wege.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/pilgerweg_gehen_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/pilgerweg_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/pilgerweg_station_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/pilgerweg_weg_screen.dart';
import 'package:weltenbibliothek/services/energie/pilgerweg_stand.dart';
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
    // The pictures of this feature are not online yet.
    final ordner = Directory('pages_extra/energie/pilgerweg');
    for (final f in ordner.listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      WBRemoteAsset.legeHin(
          'pages:energie/pilgerweg/$name', f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_pilgerweg_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  PilgerStand unterwegs() => PilgerStand(aktiv: 'camino', wege: {
        'camino': [
          PilgerEintrag(DateTime(2026, 10, 4), 24200, PilgerArt.standort),
          PilgerEintrag(DateTime(2026, 11, 1), 68900, PilgerArt.hand),
          PilgerEintrag(DateTime(2026, 12, 20), 5400, PilgerArt.schritte),
        ],
      });

  testWidgets(
      'choice',
      (t) =>
          shot(t, 'start', PilgerwegScreen(stand: PilgerStand()), height: 7200));

  testWidgets(
      'on the way',
      (t) => shot(t, 'weg',
          PilgerWegScreen(weg: pilgerWege.first, stand: unterwegs()),
          height: 7200));

  testWidgets(
      'walk',
      (t) => shot(t, 'gehen',
          PilgerGehenScreen(weg: pilgerWege.first, stand: unterwegs())));

  testWidgets(
      'station',
      (t) => shot(
          t,
          'station',
          PilgerStationScreen(
              weg: pilgerWege.first,
              station: pilgerWege.first.stationen
                  .firstWhere((s) => s.name == 'Cruz de Ferro'),
              erreicht: DateTime(2026, 12, 20)),
          height: 3000));
}
