import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/energie/klartraum_techniken.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/klartraum_erinnerung_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/klartraum_morgen_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/klartraum_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/klartraum_statistik_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/klartraum_tag_screen.dart';
import 'package:weltenbibliothek/services/energie/klartraum_kurs.dart';

import 'werkstatt/shot.dart';

void main() {
  setUpAll(() => werkstattSetUp(prefs: {
        'klartraum_kurs_v1': '{"fertig":8,"zuletzt":"2026-12-20"}',
        'klartraum_erinnerung_an': true,
        'klartraum_naechte_v1':
            '[{"tag":"2026-12-21","erinnert":true,"klar":true,"technik":"mild"}]',
      }));

  testWidgets(
      'course',
      (t) => werkstattShot(
          t, 'energie_klartraum_kurs', const KlartraumScreen(),
          height: 7600));
  testWidgets(
      'lesson',
      (t) => werkstattShot(
          t, 'energie_klartraum_lektion', const KlartraumTagScreen(9)));
  testWidgets(
      'technique',
      (t) => werkstattShot(t, 'energie_klartraum_technik',
          KlartraumTechnikScreen(klartraumTechniken.first)));
  testWidgets(
      'morning',
      (t) => werkstattShot(t, 'energie_klartraum_morgen',
          KlartraumMorgenScreen(jetzt: DateTime(2026, 12, 21, 7)),
          height: 3000));
  testWidgets(
      'reminders',
      (t) => werkstattShot(t, 'energie_klartraum_erinnerung',
          const KlartraumErinnerungScreen()));
  testWidgets(
      'statistics',
      (t) => werkstattShot(
          t,
          'energie_klartraum_statistik',
          KlartraumStatistikScreen(KlartraumStatistik([
            for (var i = 0; i < 20; i++)
              KlartraumNacht(
                  tag: klartraumTagKey(DateTime(2026, 12, 21 - i)),
                  erinnert: i % 3 != 2,
                  klar: i % 9 == 0,
                  technik: i.isEven ? 'mild' : 'keine'),
          ], const [], DateTime(2026, 12, 21, 8))),
          height: 3200));
}
