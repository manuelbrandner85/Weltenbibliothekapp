import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/energie/fruehere_leben_faelle.dart';
import 'package:weltenbibliothek/data/energie/fruehere_leben_wege.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/fruehere_leben_reise_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/fruehere_leben_screen.dart';

import 'energie_shot.dart';

void main() {
  setUpAll(() => energieSetUp('fruehere_leben', prefs: {
        'fruehere_leben_tagebuch_v1':
            '[{"id":"1","am":"2026-12-20T20:00:00.000Z","reise":"fruehere_leben","weg":["Durch die Tür"],"felder":{"titel":"Das Haus am Fluss","ort":"Ein Dorf im Winter"}}]',
      }));

  testWidgets(
      'start',
      (t) => energieShot(
          t, 'energie_fruehere_leben_start', const FruehereLebenScreen(),
          height: 5200));
  testWidgets(
      'journey',
      (t) => energieShot(
          t,
          'energie_fruehere_leben_reise',
          const ReiseScreen(
              reise: frueheresLebenReise,
              aufschreiben: 'Aufschreiben',
              start: 'c3')));
  testWidgets(
      'case',
      (t) => energieShot(t, 'energie_fruehere_leben_fall',
          LebensFallScreen(lebensFaelle.first),
          height: 4600));
}
