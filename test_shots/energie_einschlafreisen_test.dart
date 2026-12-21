import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/energie/einschlafreisen_katalog.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/einschlafreisen_hoeren_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/einschlafreisen_screen.dart';

import 'energie_shot.dart';

void main() {
  setUpAll(() => energieSetUp('einschlafreisen', prefs: {
        'einschlafreisen_stand_v1':
            '{"stellen":{"philemon":9},"zuletzt":"philemon"}',
      }));

  testWidgets(
      'list',
      (t) => energieShot(
          t, 'energie_einschlafreisen_liste', const EinschlafreisenScreen(),
          height: 3600));
  testWidgets(
      'story',
      (t) => energieShot(t, 'energie_einschlafreisen_hoeren',
          EinschlafHoerenScreen(einschlafGeschichten[2]),
          height: 3400));
  testWidgets(
      'dark',
      (t) => energieShot(t, 'energie_einschlafreisen_dunkel',
          EinschlafHoerenScreen(einschlafGeschichten[2], dunkel: true)));
}
