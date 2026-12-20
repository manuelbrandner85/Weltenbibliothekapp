// Preview pictures of the birth signs from all over the world, the yearly
// horoscope, the numbers, the planetary hours and the good day.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/jahreshoroskop_screen.dart';
import 'package:weltenbibliothek/screens/energie/stunden_tage_screens.dart';
import 'package:weltenbibliothek/screens/energie/weltzeichen_screens.dart';
import 'package:weltenbibliothek/screens/energie/zahlen_screens.dart';
import 'package:weltenbibliothek/services/spirit_people.dart';
import 'package:weltenbibliothek/widgets/energie/geburt_seite.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

final _ich = GeburtDaten(
  istIch: true,
  geschlecht: 'female',
  person: SpiritPerson(
    id: 'me',
    firstName: 'Maria',
    birthDate: DateTime(1990, 6, 15),
    hour: 12,
    minute: 30,
    place: 'Berlin',
    latitude: 52.52,
    longitude: 13.405,
  ),
);

final _ohneZeit = GeburtDaten(
  istIch: false,
  person: SpiritPerson(
    id: 'x',
    firstName: 'Tom',
    birthDate: DateTime(2000, 2, 4),
  ),
);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  final now = DateTime(2026, 12, 20, 15);
  final screens = <String, Widget>{
    'china': ChinesischScreen(daten: _ich),
    'china_ohne_zeit': ChinesischScreen(daten: _ohneZeit),
    'maya_baum': MayaKeltenScreen(daten: _ich, jetzt: now),
    'indien': VedischScreen(daten: _ich, jetzt: now),
    'indien_ohne_zeit': VedischScreen(daten: _ohneZeit, jetzt: now),
    'feng_shui': FengShuiScreen(daten: _ich),
    'jahreshoroskop': JahreshoroskopScreen(daten: _ich, jetzt: now),
    'lo_shu': LoShuScreen(daten: _ich),
    'namen':
        const NamenVergleichScreen(namen: ['Maria Muster', 'Maria Beispiel']),
    'planetenstunden': PlanetenstundenScreen(jetzt: now, lat: 52.5, lng: 13.4),
    'guter_tag': GuterTagScreen(jetzt: now, lat: 52.5, lng: 13.4),
  };
  for (final e in screens.entries) {
    testWidgets(e.key, (tester) async {
      await werkstattShot(tester, 'zeichen_${e.key}', e.value,
          height: 6800, folder: 'spirit');
    });
  }
}
