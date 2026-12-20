// The Tresor: overview, entries, the unlock list of the root admin and the
// interactive tools.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_analyse_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_bausteine.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_chat_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_faelle_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_folgen_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_mitlesen_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_netz_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_pinnwand_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_suche_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_vergleich_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_zeitleiste_screen.dart';
import 'package:weltenbibliothek/screens/shared/admin/tresor_admin_section.dart';
import 'package:weltenbibliothek/screens/shared/unified_world_map_screen.dart';
import 'package:weltenbibliothek/services/tresor_service.dart';

import 'tresor_fixture.dart';
import 'tresor_interaktiv_fixture.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  TresorAkteScreen akte(String id) => TresorAkteScreen(
      tresorInteraktivAkten.firstWhere((e) => e.id == id),
      vorschau: true);
  final alle = tresorInteraktivAkten;

  final seiten = <String, (Widget, double)>{
    'uebersicht': (TresorScreen(eintraege: tresorBeispiel), 5200),
    'kennedy_akte': (akte('kennedy-rede-1961'), 3400),
    'netz': (
      TresorNetzScreen(
          akten: alle,
          personen: tresorBeispielPersonen,
          verbindungen: tresorBeispielVerbindungen,
          start: 'epstein'),
      3400
    ),
    'netz_northwoods': (
      TresorNetzScreen(
          akten: alle,
          personen: tresorBeispielPersonen,
          verbindungen: tresorBeispielVerbindungen,
          start: 'mcnamara'),
      3000
    ),
    'zeitleiste': (TresorZeitleisteScreen(akten: alle, startSeite: 4), 2600),
    'karte': (
      UnifiedWorldMapScreen(
          world: 'materie',
          kacheln: false,
          tresorAkten: alle,
          tresorZuerst: true),
      2340
    ),
    'pinnwaende': (
      TresorPinnwandListeScreen(
          akten: alle, bretter: tresorBeispielBretter, ich: 'ich'),
      2340
    ),
    'pinnwand': (
      TresorPinnwandScreen(tresorBeispielBrett,
          akten: alle,
          personen: tresorBeispielPersonen,
          ich: 'ich',
          zettel: tresorBeispielZettel,
          faeden: tresorBeispielFaeden),
      2340
    ),
    'analyse': (
      TresorAnalyseScreen(
          alle.firstWhere((e) => e.id == 'northwoods-original'),
          analyse: tresorBeispielAnalyse),
      3000
    ),
    'vergleich': (TresorVergleichScreen(jfkAkte), 3000),
    'faelle': (
      TresorFaelleScreen(
          faelle: tresorBeispielFaelle,
          akten: alle,
          geloest: const {'fall-epstein-abkommen'}),
      2600
    ),
    'fall_frage': (
      TresorFallScreen(tresorBeispielFall,
          akten: alle, antworten: const [1, 2, 0]),
      3000
    ),
    'mitlesen': (
      TresorMitlesenScreen(kennedyRede, abspielen: false, startSekunde: 40),
      3600
    ),
    'suche': (
      TresorSucheScreen(
          akten: alle, suche: 'Guantanamo', funde: tresorBeispielFunde),
      2340
    ),
    'chat': (
      TresorChatScreen(
          akten: alle, nachrichten: tresorBeispielChat, ich: 'ich'),
      2340
    ),
    'hinweise': (
      TresorFolgenScreen(
          akten: alle, themen: const {'alles', 'rubrik:Machenschaften'}),
      3400
    ),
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

  testWidgets('ampel', (tester) async {
    await werkstattShot(tester, 'tresor_ampel', akte('protokolle-original'),
        height: 2340,
        folder: '',
        open: () => tester.tap(find.byType(TresorAmpelPunkt).first),
        check: () => expect(find.text('Rot: widerlegt'), findsWidgets));
  });

  testWidgets('fall_geloest', (tester) async {
    var punkte = -1;
    await werkstattShot(
        tester,
        'tresor_fall_geloest',
        TresorFallScreen(tresorBeispielFall,
            akten: alle,
            antworten: const [1, 0, 1],
            punkteGeben: (f, p) => punkte = p),
        height: 2800,
        folder: '',
        open: () async {
          await tester.ensureVisible(find.text('Zur Lösung'));
          await tester.tap(find.text('Zur Lösung'));
        },
        check: () {
          expect(punkte, 50);
          expect(find.text('Fall gelöst · 50 Punkte'), findsOneWidget);
        });
  });

  testWidgets('pinnwand_faden', (tester) async {
    await werkstattShot(
        tester,
        'tresor_pinnwand_faden',
        TresorPinnwandScreen(tresorBeispielBrett,
            akten: alle,
            personen: tresorBeispielPersonen,
            ich: 'ich',
            zettel: tresorBeispielZettel,
            faeden: tresorBeispielFaeden),
        height: 2340,
        folder: '',
        open: () async {
          await tester.tap(find.text('Faden ziehen'));
          await tester.pump();
          await tester.tap(find.text('Freigegeben erst 1997 durch die Prüfstelle für die JFK-Akten. Warum so spät?'));
          await tester.pump();
          await tester.tap(find.text('John F. Kennedy'));
        },
        check: () =>
            expect(find.text('Tippe auf die erste Karte.'), findsOneWidget));
  });
}
