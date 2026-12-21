import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/energie/geistfuehrer_lehre.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/geistfuehrer_screen.dart';

import 'energie_shot.dart';

void main() {
  setUpAll(() => energieSetUp('geistfuehrer', prefs: {
        'geistfuehrer_begegnungen_v1':
            '[{"id":"2","am":"2026-12-20T20:00:00.000Z","reise":"wald","weg":[],"felder":{"name":"Maren","gestalt":"Eine alte Frau mit grauem Mantel","botschaft":"Du darfst langsam gehen"}},'
                '{"id":"1","am":"2026-12-12T20:00:00.000Z","reise":"meer","weg":[],"felder":{"name":"Maren","gestalt":"Am Ufer, mit einer Laterne"}}]',
      }));

  testWidgets(
      'gallery',
      (t) => energieShot(
          t, 'energie_geistfuehrer_galerie', const GeistfuehrerScreen(),
          height: 5000));
  testWidgets(
      'tradition',
      (t) => energieShot(t, 'energie_geistfuehrer_lehre',
          FuehrerLehreScreen(fuehrerLehren.last)));
}
