// The exhibits inside a file of the Tresor.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/data/tresor/tresor_stuecke.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_mappe.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_stuecke_screen.dart';
import 'package:weltenbibliothek/services/tresor_ton.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'tresor_fixture.dart';
import 'tresor_stuecke_fixture.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  final akte = tresorBeispiel.first;
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    tresorTonErlaubt = false;
    tresorBilderAusNetz = false;
    for (final f in Directory('pages_extra/tresor').listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last.split('.').first;
      WBRemoteAsset.legeHin(tresorBild(name), File(f.path).readAsBytesSync());
    }
  });

  testWidgets('akte', (tester) async {
    await werkstattShot(
        tester,
        'tresor_stuecke_akte',
        TresorAkteScreen(akte, vorschau: true, stuecke: tresorBeispielStuecke),
        height: 5200,
        folder: '',
        check: () => expect(find.text('Beweisstücke'), findsOneWidget));
  });

  for (final f in tresorFaecher) {
    testWidgets(f.id, (tester) async {
      await werkstattShot(tester, 'tresor_stuecke_${f.id}',
          TresorFachScreen(akte, f, tresorBeispielStuecke),
          height: 2340, folder: '');
    });
  }

  testWidgets('original', (tester) async {
    final fach = tresorFaecher.firstWhere((f) => f.id == 'nachrichten');
    await werkstattShot(tester, 'tresor_stuecke_original',
        TresorFachScreen(akte, fach, tresorBeispielStuecke),
        height: 2340, folder: '',
        open: () => tester.tap(find.byIcon(Icons.translate_rounded)),
        check: () =>
            expect(find.textContaining('Joint Chiefs'), findsOneWidget));
  });

  testWidgets('kapitel', (tester) async {
    await werkstattShot(
        tester,
        'tresor_stuecke_kapitel',
        TresorAkteScreen(akte,
            vorschau: true,
            stufe: TresorStufe.ganz,
            stuecke: tresorBeispielStuecke),
        height: 4200,
        folder: '',
        check: () => expect(
            find.textContaining('Der Plan auf dem Schreibtisch'),
            findsWidgets));
  });

  testWidgets('volltext', (tester) async {
    final fach = tresorFaecher.firstWhere((f) => f.id == 'dokumente');
    final liste = tresorImFach(tresorBeispielStuecke, fach);
    await werkstattShot(
        tester,
        'tresor_stuecke_volltext',
        TresorFachScreen(akte, fach, tresorBeispielStuecke,
            start: liste.indexWhere((s) => s.hatVolltext)),
        height: 2600,
        folder: '',
        check: () {
          expect(find.text('VOLLTEXT'), findsOneWidget);
          expect(find.textContaining('Lemnitzer, Vorsitzender'), findsOneWidget);
        });
  });

  testWidgets('abschrift', (tester) async {
    final fach = tresorFaecher.firstWhere((f) => f.id == 'aufnahmen');
    final liste = tresorImFach(tresorBeispielStuecke, fach);
    await werkstattShot(
        tester,
        'tresor_stuecke_abschrift',
        TresorFachScreen(akte, fach, tresorBeispielStuecke,
            start: liste.indexWhere((s) => s.abschrift.isNotEmpty)),
        height: 2600,
        folder: '',
        check: () {
          expect(find.text('ABSCHRIFT'), findsOneWidget);
          expect(find.text('ZUSAMMENFASSUNG'), findsOneWidget);
          expect(find.text('Quelle öffnen'), findsOneWidget);
          expect(find.text('1:15'), findsOneWidget);
        });
  });
}
