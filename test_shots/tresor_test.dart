// The Tresor: overview, entries and the unlock list of the root admin.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_screen.dart';
import 'package:weltenbibliothek/screens/shared/admin/tresor_admin_section.dart';
import 'package:weltenbibliothek/services/tresor_service.dart';

import 'tresor_fixture.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  TresorAkteScreen akte(String id) =>
      TresorAkteScreen(tresorBeispiel.firstWhere((e) => e.id == id));

  final seiten = <String, (Widget, double)>{
    'uebersicht': (TresorScreen(eintraege: tresorBeispiel), 4200),
    'abkommen': (akte('epstein-abkommen'), 4200),
    'protokolle': (akte('protokolle-original'), 4800),
    'majestic': (akte('majestic-12'), 3600),
    'admin': (
      Scaffold(
        backgroundColor: const Color(0xFF0A0907),
        body: SafeArea(
          child: TresorAdminSection(
            accent: const Color(0xFFEBBE3A),
            demoTreffer: const [
              TresorTreffer('3', 'Dora', 'Dora M.', '', false),
              TresorTreffer('4', 'DORA', 'Dora K.', '', true),
            ],
            demo: [
              TresorFreigabe('1', 'Ben (ben)', DateTime(2026, 12, 20)),
              TresorFreigabe('2', 'Clara (clara)', DateTime(2026, 12, 18)),
            ],
          ),
        ),
      ),
      2340
    ),
  };
  for (final MapEntry(key: name, value: (seite, hoehe)) in seiten.entries) {
    testWidgets(name, (tester) async {
      await werkstattShot(tester, 'tresor_$name', seite,
          height: hoehe, folder: '');
    });
  }
}
