import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/energie/inneres_kind_sitzungen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/inneres_kind_brief_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/inneres_kind_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/inneres_kind_sitzung_screen.dart';
import 'package:weltenbibliothek/services/energie/inneres_kind_gespraech.dart';

import 'energie_shot.dart';

void main() {
  setUpAll(() => energieSetUp('inneres_kind', prefs: {
        'inneres_kind_briefe_v1':
            '[{"id":"1","am":"2026-12-20T20:00:00.000Z","alter":7,"text":"Ich bin es, du, nur viele Jahre später."}]',
        'inneres_kind_gespraeche_v1':
            '[{"id":"1","am":"2026-12-19T20:00:00.000Z","sitzung":"spiel","antworten":[],"bei":null}]',
      }));

  testWidgets(
      'start',
      (t) => energieShot(
          t, 'energie_inneres_kind_start', const InneresKindScreen(),
          height: 6400));
  testWidgets(
      'question',
      (t) => energieShot(t, 'energie_inneres_kind_frage',
          SitzungScreen(inneresKindSitzungen[1])));
  testWidgets(
      'choice',
      (t) => energieShot(
          t,
          'energie_inneres_kind_wahl',
          SitzungScreen(
            inneresKindSitzungen[1],
            offen: Gespraech(
                id: '9',
                am: DateTime(2026, 12, 21),
                sitzung: 'angst',
                antworten: const [
                  DialogAntwort('a', 'Wovor hattest du als Kind Angst?',
                      'Vor dem Keller.'),
                  DialogAntwort(
                      'b',
                      'Was hast du damals gemacht, wenn die Angst kam?',
                      'Laut gesungen.'),
                ],
                bei: 'c'),
          )));
  testWidgets(
      'letter',
      (t) => energieShot(
          t, 'energie_inneres_kind_brief', const KindBriefScreen(),
          height: 3200));
}
