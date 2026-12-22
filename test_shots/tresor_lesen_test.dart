// Reading tools of the Tresor: marks in a file, the notebook, listening to a
// file, the magnifier and the before/after slider.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/tresor/tresor_heft.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';
import 'package:weltenbibliothek/data/tresor/tresor_stuecke.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_heft_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_hoeren_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_lupe.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_mappe.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_stuecke_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_vergleich_screen.dart';
import 'package:weltenbibliothek/services/tresor_heft_service.dart';
import 'package:weltenbibliothek/services/tresor_ton.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'tresor_fixture.dart';
import 'tresor_interaktiv_fixture.dart';
import 'tresor_stuecke_fixture.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _seite = '${WBRemoteAsset.pagesBase}/tresor/papier.webp';
const _tuer = '${WBRemoteAsset.pagesBase}/tresor/tuer_blatt.webp';

void main() {
  final akte = tresorBeispiel.first;
  final stueck = tresorBeispielStuecke.firstWhere((s) => s.teil == 'dokument');
  final kapitel = tresorLangeKapitel(akte, tresorBeispielStuecke, const []);
  final marken = [
    if (akte.kurz.length > 30)
      TresorMarke(
          id: 'm1',
          akteId: akte.id,
          akteTitel: akte.titel,
          ort: tresorOrtKurz('Worum es geht'),
          ortTitel: 'Kurzfassung · Worum es geht',
          start: 0,
          ende: 30,
          zitat: akte.kurz.substring(0, 30),
          notiz: 'Mit dem Original vergleichen.',
          geaendert: DateTime(2026, 12, 21)),
    if (kapitel.isNotEmpty && kapitel.first.text.length > 120)
      TresorMarke(
          id: 'm2',
          akteId: akte.id,
          akteTitel: akte.titel,
          ort: tresorOrtKapitel(kapitel.first.titel),
          ortTitel: 'Ganze Geschichte · ${kapitel.first.titel}',
          start: 40,
          ende: 110,
          zitat: kapitel.first.text.substring(40, 110),
          farbe: 'gruen',
          geaendert: DateTime(2026, 12, 21)),
    if (stueck.text.length > 50)
      TresorMarke(
          id: 'm3',
          akteId: akte.id,
          akteTitel: akte.titel,
          ort: tresorOrtStueck(stueck.id),
          ortTitel: 'Dokumente · ${stueck.titel}',
          start: 10,
          ende: 50,
          zitat: stueck.text.substring(10, 50),
          farbe: 'rosa',
          notiz: 'Wer hat das unterschrieben?',
          geaendert: DateTime(2026, 12, 22)),
  ];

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
    TresorHeftService.instance.vorlegen(marken);
  });

  testWidgets('markiert_kurz', (tester) async {
    await werkstattShot(tester, 'tresor_lesen_markiert_kurz',
        TresorAkteScreen(akte, vorschau: true, stuecke: tresorBeispielStuecke),
        height: 3000,
        folder: '',
        check: () => expect(find.text('Akte anhören'), findsOneWidget));
  });

  testWidgets('markiert_kapitel', (tester) async {
    await werkstattShot(
        tester,
        'tresor_lesen_markiert_kapitel',
        TresorAkteScreen(akte,
            vorschau: true,
            stufe: TresorStufe.ganz,
            stuecke: tresorBeispielStuecke),
        height: 3000,
        folder: '');
  });

  testWidgets('markiert_dokument', (tester) async {
    final fach = tresorFaecher.firstWhere((f) => f.id == 'dokumente');
    await werkstattShot(tester, 'tresor_lesen_markiert_dokument',
        TresorFachScreen(akte, fach, tresorBeispielStuecke),
        height: 2340, folder: '');
  });

  testWidgets('heft', (tester) async {
    await werkstattShot(
        tester, 'tresor_lesen_heft', TresorHeftScreen(akten: [akte]),
        height: 2600,
        folder: '',
        check: () => expect(find.text('Als PDF öffnen'), findsOneWidget));
  });

  testWidgets('heft_leer', (tester) async {
    TresorHeftService.instance.vorlegen(const []);
    addTearDown(() => TresorHeftService.instance.vorlegen(marken));
    await werkstattShot(tester, 'tresor_lesen_heft_leer',
        const TresorHeftScreen(),
        height: 2340, folder: '');
  });

  testWidgets('hoeren', (tester) async {
    await werkstattShot(tester, 'tresor_lesen_hoeren',
        TresorHoerenScreen(akte, stuecke: tresorBeispielStuecke, start: 1),
        height: 2600,
        folder: '',
        check: () => expect(find.textContaining('Teil 2 von'), findsOneWidget));
  });

  testWidgets('lupe', (tester) async {
    await werkstattShot(tester, 'tresor_lesen_lupe',
        const TresorLupeScreen('Seite', _seite, nachweis: 'Weltenbibliothek'),
        height: 2340,
        folder: '',
        open: () => tester.tapAt(const Offset(200, 500)).then(
            (_) => tester.tapAt(const Offset(200, 500))));
  });

  testWidgets('schieber', (tester) async {
    final mitBild = TresorAkte(
      id: jfkAkte.id,
      welt: jfkAkte.welt,
      rubrik: jfkAkte.rubrik,
      art: jfkAkte.art,
      titel: jfkAkte.titel,
      url: jfkAkte.url,
      versionen: [
        for (final v in jfkAkte.versionen)
          TresorVersion(v.titel, v.url, v.datum, v.stand,
              v.datum == '2017' ? _tuer : _seite),
      ],
    );
    await werkstattShot(
        tester, 'tresor_lesen_schieber', TresorVergleichScreen(mitBild),
        height: 3400, folder: '');
  });

  testWidgets('schieber_gross', (tester) async {
    await werkstattShot(
        tester,
        'tresor_lesen_schieber_gross',
        const TresorSchieberScreen(
            titel: 'Fassungen',
            vorher: _tuer,
            nachher: _seite,
            vorherText: '2017',
            nachherText: '2025'),
        height: 2340,
        folder: '');
  });
}
