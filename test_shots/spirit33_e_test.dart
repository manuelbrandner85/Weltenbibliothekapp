// Paket E (Spirit 33): the exercise player in a pause, "Deine Praxis" and
// the Atemmeister with 4-7-8.
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/erdung_schritte.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/kraftort_heute_teile_screen.dart';
import 'package:weltenbibliothek/screens/energie/deine_praxis_screen.dart';
import 'package:weltenbibliothek/screens/energie/wim_hof_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/breath_hold_timer_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/breathmaster_screen.dart';
import 'package:weltenbibliothek/services/spirit_praxis.dart';
import 'package:weltenbibliothek/widgets/spirit/uebung_player.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

final _jetzt = DateTime(2026, 12, 22, 20);

final _praxis = [
  for (final (tag, werkzeug, min, v, n) in [
    (1, 'Meditation', 10, 2, 4),
    (3, 'Atemmeister', 5, 2, 3),
    (8, 'Erdung', 15, 3, 4),
    (9, 'Meditation', 20, 3, 4),
    (12, 'Mantra-Praxis', 8, 2, 4),
    (15, 'Atemmeister', 5, 3, 4),
    (16, 'Meditation', 10, 2, 4),
    (19, 'Atemmeister', 5, 2, 4),
    (20, 'Erdung', 20, 3, 3),
    (21, 'Mudras', 5, 3, 4),
    (22, 'Meditation', 15, 2, 4),
  ])
    PraxisEintrag(
      werkzeug: werkzeug,
      wann: DateTime(2026, 12, tag, 7, 30),
      minuten: min,
      vorher: v,
      nachher: n,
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
      await werkstattShot(t, 'spirit33_e_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('uebung_player_pause', (t) {
    final u = erdungUebung('Waldbaden')!;
    final schritte = [
      for (final s in erdungSchritte(u, 40))
        UebungSchritt(s.titel, s.text, s.sekunden),
    ];
    return shot(
        t,
        'uebung_player_pause',
        AusbauSeite(titel: 'Waldbaden', children: [
          UebungPlayer(
            werkzeug: 'Erdung',
            schritte: schritte,
            vorschauPausiert: 2,
          ),
        ]),
        height: 3000);
  });

  testWidgets(
      'deine_praxis',
      (t) => shot(t, 'deine_praxis',
          DeinePraxisScreen(vorschau: _praxis, jetzt: _jetzt),
          height: 5200));

  testWidgets(
      'deine_praxis_leer',
      (t) => shot(t, 'deine_praxis_leer',
          DeinePraxisScreen(vorschau: const [], jetzt: _jetzt)));

  testWidgets(
      'atemmeister_478',
      (t) => shot(
          t,
          'atemmeister_478',
          const BreathmasterScreen(startMuster: BreathmasterScreen.muster478),
          height: 4200));

  testWidgets('wim_hof_start',
      (t) => shot(t, 'wim_hof_start', const WimHofScreen(), height: 4000));

  testWidgets(
      'atem_anhalten_co2',
      (t) => shot(t, 'atem_anhalten_co2',
          const BreathHoldTimerScreen(vorschauBest: 84, vorschauArt: 1),
          height: 3400));
}
