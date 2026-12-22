// The detective tools of the Tresor: investigating, witnesses, dossiers,
// money trail, who knew what, progress per room and looking around a room.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/tresor/tresor_ermitteln.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_ermitteln_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_geld_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_mappe.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_panorama_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_zeugen_screen.dart';
import 'package:weltenbibliothek/services/tresor_ton.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'tresor_ermitteln_fixture.dart';
import 'tresor_fixture.dart';
import 'tresor_interaktiv_fixture.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

/// The fixtures share some files; every file once.
List<TresorAkte> _einmal(List<TresorAkte> akten) =>
    {for (final a in akten) a.id: a}.values.toList();

final _raum = TresorGruppe(
    'vorhang',
    'Kriege und Vorwände',
    _einmal([
      ermChile,
      ...tresorInteraktivAkten.take(3),
      ...tresorBeispiel.take(4),
    ]));

final _stand = TresorFortschritt(
    gelesen: {ermChile.id, tresorBeispiel.first.id},
    geloest: {tresorBeispielFall.id},
    ermittelt: {ermChile.id});

/// The right answers, with the third one wrong on purpose.
List<int> _antworten() {
  final e = tresorErmittlungBauen(ermChile, chileBeweise, alle: ermittelnAlle);
  final f = e.fragen;
  return [
    for (var i = 0; i < f.length; i++)
      i == 2 ? (f[i].richtig + 1) % f[i].antworten.length : f[i].richtig,
  ];
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    tresorTonErlaubt = false;
    tresorBilderAusNetz = false;
    final ordner = Directory('pages_extra/tresor');
    for (final f in ordner.listSync(recursive: true).whereType<File>()) {
      final pfad = f.path
          .replaceAll(r'\', '/')
          .split('pages_extra/tresor/')
          .last
          .replaceFirst(RegExp(r'\.webp$'), '');
      WBRemoteAsset.legeHin(tresorBild(pfad), f.readAsBytesSync());
    }
    // Until the wide photo of the room is published, the photo of the room
    // stands in for it, so the picture shows the marks at all.
    final pano = File('pages_extra/tresor/panorama/staat.webp');
    if (!pano.existsSync()) {
      WBRemoteAsset.legeHin(tresorPanoramaBild('staat'),
          File('pages_extra/tresor/raum_staat.webp').readAsBytesSync());
    }
  });

  testWidgets('start', (tester) async {
    await werkstattShot(
        tester,
        'tresor_ermitteln_start',
        TresorErmittelnScreen(ermChile,
            beweise: chileBeweise, faelle: const [], alle: ermittelnAlle),
        height: 2340,
        folder: '',
        check: () => expect(find.text('Nächste Spur aufdecken'), findsOneWidget));
  });

  testWidgets('mitten drin', (tester) async {
    final a = _antworten();
    await werkstattShot(
        tester,
        'tresor_ermitteln_fragen',
        TresorErmittelnScreen(ermChile,
            beweise: chileBeweise,
            faelle: const [],
            alle: ermittelnAlle,
            antworten: a.take(3).toList()),
        height: 4200,
        folder: '',
        // The list builds lazily: scroll to the wrong answer first.
        open: () => tester.scrollUntilVisible(find.text('Daneben.'), 400,
            scrollable: find.byType(Scrollable).first),
        check: () => expect(find.text('Daneben.'), findsOneWidget));
  });

  testWidgets('urteil', (tester) async {
    await werkstattShot(
        tester,
        'tresor_ermitteln_urteil',
        TresorErmittelnScreen(ermChile,
            beweise: chileBeweise,
            faelle: const [],
            alle: ermittelnAlle,
            antworten: _antworten(),
            urteil: 'umstritten'),
        height: 4600,
        folder: '',
        open: () => tester.scrollUntilVisible(
            find.text('Was die Quellen sagen'), 400,
            scrollable: find.byType(Scrollable).first),
        check: () {
          expect(find.text('Was die Quellen sagen'), findsOneWidget);
          expect(find.textContaining('Die Quellenlage ist: Akten liegen vor'),
              findsOneWidget);
        });
  });

  testWidgets('liste', (tester) async {
    await werkstattShot(tester, 'tresor_ermitteln_liste',
        TresorErmittlungenScreen(akten: [ermChile, ...tresorBeispiel], stand: _stand),
        height: 2340, folder: '');
  });

  testWidgets('zeuge', (tester) async {
    final z = tresorZitateVon(ermKissinger, ermittelnBeweise);
    expect(z, isNotEmpty);
    await werkstattShot(
        tester,
        'tresor_zeuge',
        TresorZeugeScreen(ermKissinger,
            zitate: z,
            kiErlaubt: false,
            fragen: const [
              'Wie war das Wetter in Santiago?',
              'Was sagten Sie Pinochet über Allende?',
            ]),
        height: 4600,
        folder: '',
        check: () {
          expect(find.textContaining('kein Wortlaut belegt'), findsOneWidget);
          expect(find.textContaining('großen Dienst'), findsWidgets);
        });
  });

  testWidgets('zeugen wahl', (tester) async {
    await werkstattShot(
        tester,
        'tresor_zeugen_wahl',
        TresorZeugenWahlScreen(ermChile.personen, titel: 'Zeugen: ${ermChile.titel}'),
        height: 2340,
        folder: '');
  });

  testWidgets('dossier', (tester) async {
    await werkstattShot(
        tester,
        'tresor_dossier',
        TresorDossierScreen(ermKissinger,
            dossier: const TresorDossier(ermKissinger,
                leben: '1923–2023',
                bio: 'Henry Kissinger war von 1969 bis 1975 '
                    'Sicherheitsberater und von 1973 bis 1977 '
                    'Außenminister der Vereinigten Staaten.',
                rollen: [
                  TresorRolle('Nationaler Sicherheitsberater',
                      von: '1969', bis: '1975'),
                  TresorRolle('Außenminister der Vereinigten Staaten',
                      von: '1973', bis: '1977'),
                ],
                quellen: [
                  TresorBioQuelle('Wikipedia: Henry Kissinger',
                      'https://de.wikipedia.org/wiki/Henry_Kissinger',
                      lizenz: 'CC BY-SA 4.0'),
                ]),
            akten: ermittelnAkten,
            zitate: tresorZitateVon(ermKissinger, ermittelnBeweise)),
        height: 3600,
        folder: '',
        check: () => expect(find.text('Rolle in 1 Akte'), findsOneWidget));
  });

  testWidgets('personen', (tester) async {
    await werkstattShot(
        tester,
        'tresor_personen',
        TresorPersonenScreen(
            akten: [ermChile, ...tresorBeispiel],
            personen: const [ermNixon, ermKissinger, ermHelms, ermAllende]),
        height: 2340,
        folder: '');
  });

  testWidgets('geld', (tester) async {
    await werkstattShot(
        tester,
        'tresor_geld',
        TresorGeldScreen(beweise: ermittelnBeweise, akten: ermittelnAkten),
        height: 3400,
        folder: '',
        check: () => expect(find.byType(TresorGeldBild), findsOneWidget));
  });

  testWidgets('geld chile', (tester) async {
    await werkstattShot(
        tester,
        'tresor_geld_quelle',
        TresorGeldScreen(
            beweise: ermittelnBeweise, akten: ermittelnAkten, start: 'chile'),
        height: 3000,
        folder: '',
        open: () => tester.tap(find.text('ITT → Allendes Gegenkandidat').first),
        check: () => expect(find.textContaining('Mittelsmann'), findsWidgets));
  });

  testWidgets('wissen', (tester) async {
    await werkstattShot(
        tester,
        'tresor_wissen',
        TresorWissenScreen(beweise: ermittelnBeweise, akten: ermittelnAkten),
        height: 3000,
        folder: '',
        check: () => expect(find.byType(TresorWissenBild), findsOneWidget));
  });

  testWidgets('panorama', (tester) async {
    await werkstattShot(tester, 'tresor_panorama',
        TresorPanoramaScreen(_raum, vorschau: true, stand: _stand),
        height: 2340,
        folder: '',
        check: () => expect(find.byType(RawImage), findsOneWidget));
  });

  testWidgets('raum', (tester) async {
    await werkstattShot(tester, 'tresor_raum_ermittler',
        TresorRaumScreen(_raum, vorschau: true, stand: _stand),
        height: 3000,
        folder: '',
        check: () => expect(find.text('Dein Stand in diesem Raum'), findsOneWidget));
  });

  testWidgets('fortschritt', (tester) async {
    await werkstattShot(
        tester,
        'tresor_fortschritt',
        TresorFortschrittScreen(
            akten: _einmal(
                [ermChile, ...tresorBeispiel, ...tresorInteraktivAkten]),
            stand: _stand,
            faelle: tresorBeispielFaelle),
        height: 3400,
        folder: '');
  });

  testWidgets('offen', (tester) async {
    await werkstattShot(
        tester,
        'tresor_offen',
        TresorOffenScreen(_raum,
            stand: tresorRaumStand(_raum.eintraege, _stand,
                faelle: tresorBeispielFaelle)),
        height: 3400,
        folder: '');
  });
}
