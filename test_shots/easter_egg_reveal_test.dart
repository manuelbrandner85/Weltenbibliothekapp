// Previews of the hidden area: each stage reveal, the stage overview, the
// riddle path, the star chamber and the portal game.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/easter_egg/easter_egg_unlock.dart';
import 'package:weltenbibliothek/screens/easter_egg/geheimnis_stufen.dart';
import 'package:weltenbibliothek/screens/easter_egg/geheimnisse_screen.dart';
import 'package:weltenbibliothek/screens/easter_egg/portal_defense_game_screen.dart';
import 'package:weltenbibliothek/screens/easter_egg/raetselpfad_screen.dart';
import 'package:weltenbibliothek/screens/easter_egg/sternenkammer_screen.dart';
import 'package:weltenbibliothek/services/points_service.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  for (final s in geheimnisStufen) {
    testWidgets('reveal ${s.id}', (tester) async {
      await werkstattShot(tester, 'enthuellung_${s.id}',
          EasterEggReveal(points: s.ab + 20, stufe: s),
          folder: 'easteregg');
    });
  }

  testWidgets('stage overview', (tester) async {
    PointsService.instance.total.value = 6520;
    PointsService.instance.worlds.value = const {'materie': 1200, 'energie': 400};
    await werkstattShot(
        tester,
        'geheimnisse_uebersicht',
        GeheimnisseScreen(
            onHiddenFacts: () {},
            onPortalAchievements: () {},
            onSharePortal: () {},
            onAbout: () {}),
        height: 6000,
        folder: 'easteregg');
  });

  testWidgets('riddle path', (tester) async {
    await werkstattShot(tester, 'raetselpfad', const RaetselpfadScreen(),
        folder: 'easteregg');
  });

  testWidgets('star chamber', (tester) async {
    await werkstattShot(tester, 'sternenkammer', const SternenkammerScreen(),
        folder: 'easteregg');
  });

  testWidgets('portal game', (tester) async {
    SharedPreferences.setMockInitialValues({
      'portal_defense_highscore': 1240,
      'portal_defense_total_games': 7,
      'portal_defense_total_orbs_killed': 312,
    });
    await werkstattShot(tester, 'portal_spiel', const PortalDefenseGameScreen(),
        folder: 'easteregg');
  });
}
