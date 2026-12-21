// Lines of a birth chart on the world map; there are no map tiles in tests.
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/ortslinien_karte_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/ortslinien_screen.dart';
import 'package:weltenbibliothek/services/energie/ortslinien_rechnung.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/widgets/energie/geburt_seite.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

GeburtDaten _maria({bool zeit = true}) => GeburtDaten(
      istIch: true,
      geschlecht: 'female',
      person: SpiritPerson(
          id: 'me',
          firstName: 'Maria',
          birthDate: DateTime(1990, 6, 15),
          hour: zeit ? 12 : null,
          minute: zeit ? 30 : null,
          place: 'Berlin',
          latitude: 52.52,
          longitude: 13.405),
    );

const _orte = [
  LinienOrt('Berlin', 52.52, 13.405),
  LinienOrt('Lissabon', 38.72, -9.14),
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
      await werkstattShot(t, 'energie_ortslinien_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets(
      'result',
      (t) => shot(t, 'start', OrtslinienScreen(daten: _maria(), orte: _orte),
          height: 7200));

  testWidgets(
      'without a birth time',
      (t) => shot(t, 'ohne_zeit',
          OrtslinienScreen(daten: _maria(zeit: false), orte: const []),
          height: 3200));

  testWidgets(
      'big map with a place',
      (t) => shot(
          t,
          'karte',
          OrtslinienKarteScreen(
              linien: ortslinien(_maria().utc),
              orte: _orte,
              start: _orte.last)));
}
