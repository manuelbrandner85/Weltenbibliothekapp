// The exhibits inside a file of the Tresor.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/data/tresor/tresor_stuecke.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_mappe.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_stuecke_screen.dart';

import 'tresor_fixture.dart';
import 'tresor_stuecke_fixture.dart';
import 'werkstatt/shot.dart';

void main() {
  final akte = tresorBeispiel.first;
  setUp(() => tresorBilderAusNetz = false);

  testWidgets('akte', (tester) async {
    await werkstattShot(
        tester,
        'tresor_stuecke_akte',
        TresorAkteScreen(akte, vorschau: true, stuecke: tresorBeispielStuecke),
        height: 2600,
        folder: '',
        check: () => expect(find.text('Beweisstücke'), findsOneWidget));
  });

  for (final f in tresorFaecher) {
    testWidgets(f.id, (tester) async {
      await werkstattShot(tester, 'tresor_stuecke_${f.id}',
          TresorFachScreen(akte, f, tresorBeispielStuecke),
          height: f.id == 'bilder' ? 1500 : 1100, folder: '');
    });
  }

  testWidgets('original', (tester) async {
    final fach = tresorFaecher.firstWhere((f) => f.id == 'nachrichten');
    await werkstattShot(tester, 'tresor_stuecke_original',
        TresorFachScreen(akte, fach, tresorBeispielStuecke),
        height: 1000, folder: '',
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
        height: 1500,
        folder: '',
        check: () => expect(
            find.textContaining('Der Plan auf dem Schreibtisch'),
            findsWidgets));
  });
}
