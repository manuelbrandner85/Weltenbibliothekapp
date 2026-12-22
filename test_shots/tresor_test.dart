// The Tresor: overview, entries, the unlock list of the root admin and the
// interactive tools.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/tresor/tresor_look.dart';
import 'package:weltenbibliothek/data/tresor/tresor_modell.dart';
import 'package:weltenbibliothek/data/tresor/tresor_raum.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_analyse_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_archiv_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_bausteine.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_chat_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_epstein_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_faelle_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_folgen_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_fragen_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_mappe.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_mitlesen_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_netz_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_pinnwand_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_suche_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_tuer.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_vergleich_screen.dart';
import 'package:weltenbibliothek/screens/materie/tresor/tresor_zeitleiste_screen.dart';
import 'package:weltenbibliothek/screens/shared/admin/tresor_admin_section.dart';
import 'package:weltenbibliothek/screens/shared/unified_world_map_screen.dart';
import 'package:weltenbibliothek/services/nachrichten/mitteilung.dart';
import 'package:weltenbibliothek/services/tresor_archiv_service.dart';
import 'package:weltenbibliothek/services/tresor_service.dart';
import 'package:weltenbibliothek/services/tresor_ton.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'tresor_epstein_fixture.dart';
import 'tresor_fixture.dart';
import 'tresor_interaktiv_fixture.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

final _raum = [
  for (final r in (jsonDecode(tresorEpsteinJson) as List).cast<Map>())
    TresorRaumZeile.aus(r)
];

/// Answers without a server; [darf] says whether the person is unlocked.
class _HinweisTresor extends TresorService {
  _HinweisTresor(this.darf, {this.anfrage = ''});
  final bool darf;
  final String anfrage;
  String? gesendet;

  @override
  Future<TresorStatus> status() async =>
      TresorStatus(darf: darf, anfrage: anfrage);

  @override
  Future<String> anfragen(String text) async {
    gesendet = text;
    return 'offen';
  }

  @override
  Future<List<TresorAkte>> eintraege({bool neu = false}) async =>
      tresorInteraktivAkten;

  @override
  Future<Set<String>> themen() async => {};
}

final _mitBild = TresorAkte(
  id: 'beispiel',
  welt: 'materie',
  rubrik: 'Leaks',
  art: 'dokument',
  titel: 'Beispiel für eine Akte mit Foto',
  url: 'https://www.archives.gov/',
  kurz: 'So sieht eine Akte mit einem echten Foto und seinem Bildnachweis aus.',
  analyse: tresorBeispiel[2].analyse,
  gegen: tresorBeispiel[2].gegen,
  bildUrl: '${WBRemoteAsset.pagesBase}/tresor/raum_leaks.webp',
  bildQuelle: 'Nur zur Vorschau',
  geschichte: [for (final e in tresorBeispiel) e.analyse].join('\n\n'),
);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    tresorTonErlaubt = false;
    tresorBilderAusNetz = false;
    for (final f
        in Directory('pages_extra/tresor').listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last.split('.').first;
      WBRemoteAsset.legeHin(tresorBild(name), File(f.path).readAsBytesSync());
    }
  });

  TresorAkteScreen akte(String id) => TresorAkteScreen(
      tresorInteraktivAkten.firstWhere((e) => e.id == id),
      vorschau: true);
  final alle = tresorInteraktivAkten;

  final seiten = <String, (Widget, double)>{
    'uebersicht': (
      TresorScreen(
          eintraege: tresorBeispiel,
          heute: DateTime(2026, 12, 21),
          stand: TresorFortschritt(gelesen: {
            for (final e in tresorBeispiel.take(5)) e.id,
          }, geloest: const {
            'fall-epstein-abkommen'
          })),
      9000
    ),
    'raum': (
      TresorRaumScreen(tresorGruppen(tresorBeispiel).first,
          vorschau: true,
          stand: TresorFortschritt(gelesen: {tresorBeispiel.first.id})),
      3400
    ),
    for (final t in [0.0, 0.3, 0.5, 0.62, 0.76, 0.9])
      'tuer_${(t * 100).round()}': (TresorTuer(onFertig: () {}, stand: t), 2340),
    'mappe_zu': (
      TresorAkteScreen(alle.first, vorschau: true, deckel: 0),
      2340
    ),
    'mappe_auf': (
      TresorAkteScreen(alle.first, vorschau: true, deckel: 0.68),
      2340
    ),
    'akte_geschichte': (
      TresorAkteScreen(_mitBild, vorschau: true, stufe: TresorStufe.ganz),
      3000
    ),
    'akte_foto': (TresorAkteScreen(_mitBild, vorschau: true), 3000),
    'akte_original': (
      TresorAkteScreen(alle.firstWhere((e) => e.auszug.isNotEmpty),
          vorschau: true, stufe: TresorStufe.original),
      3000
    ),
    'verschlossen': (TresorScreen(service: _HinweisTresor(false)), 2340),
    'angefragt': (
      TresorScreen(service: _HinweisTresor(false, anfrage: 'offen')),
      2340
    ),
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
    'archiv': (const TresorArchivScreen(), 3000),
    for (final t in tresorRaumTeile.keys)
      'epstein_$t': (
        TresorEpsteinScreen(zeilen: _raum, teil: t, kacheln: false),
        3200
      ),
    'epstein_brief': (
      TresorBriefScreen(
          _raum.firstWhere((z) => z.id == 'epstein-mail-mit-2019')),
      1800
    ),
    'fragen': (
      TresorFragenScreen(
          akten: alle,
          frage: 'Was ist an Operation Northwoods belegt?',
          antwort: const TresorAntwort(
              'Die Vereinigten Stabschefs schlugen 1962 vorgetäuschte '
              'Angriffe vor, um einen Krieg gegen Kuba zu begründen [1]. '
              'Der Plan wurde nicht ausgeführt [1].',
              [
                TresorBelegstelle(
                    1, 'northwoods-original', 'Operation Northwoods')
              ])),
      2600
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
            demoAnfragen: [
              TresorAnfrage('5', 'Emil (emil)', 'Ich forsche seit Jahren zu MKUltra.', DateTime(2026, 12, 21)),
            ],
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

  testWidgets('mitlesen_original', (tester) async {
    await werkstattShot(
        tester,
        'tresor_mitlesen_original',
        TresorMitlesenScreen(kennedyRede, abspielen: false, startSekunde: 40),
        height: 3600,
        folder: '', open: () async {
      expect(find.textContaining('Ich möchte über unsere'), findsOneWidget);
      expect(find.textContaining('I want to talk'), findsNothing);
      await tester.tap(find.text('Original (Englisch)'));
    }, check: () {
      expect(find.textContaining('I want to talk'), findsOneWidget);
      expect(find.textContaining('Ich möchte über unsere'), findsNothing);
    });
  });

  for (final darf in [true, false]) {
    testWidgets('hinweis_tippen_$darf', (tester) async {
      final vorher = TresorService.instance;
      TresorService.instance = _HinweisTresor(darf);
      addTearDown(() => TresorService.instance = vorher);
      bool? offen;
      await werkstattShot(
          tester,
          'tresor_hinweis_${darf ? 'offen' : 'gesperrt'}',
          Builder(
              builder: (context) => Scaffold(
                      body: Center(
                          child: TextButton(
                    onPressed: () async {
                      // The future ends when the page closes again.
                      final f = oeffneMitteilung(context,
                          {'type': 'tresor', 'entry_id': kennedyRede.id});
                      offen = await f;
                    },
                    child: const Text('Hinweis'),
                  )))),
          height: 2340,
          folder: '',
          open: () => tester.tap(find.text('Hinweis')),
          check: () {
            expect(find.byType(TresorAkteScreen),
                darf ? findsOneWidget : findsNothing);
            expect(offen, darf ? isNull : isFalse);
          });
    });
  }

  testWidgets('zugang_anfragen', (tester) async {
    final s = _HinweisTresor(false);
    await werkstattShot(
        tester, 'tresor_zugang_anfragen', TresorScreen(service: s),
        height: 2340,
        folder: '',
        open: () async {
          await tester.tap(find.text('Zugang anfragen'));
          await tester.pump(const Duration(milliseconds: 400));
          await tester.enterText(find.byType(TextField), 'Bitte');
          await tester.tap(find.text('Anfrage senden'));
        },
        check: () {
          expect(s.gesendet, 'Bitte');
          expect(find.text('Zugang angefragt'), findsOneWidget);
        });
  });

  testWidgets('tuer_laeuft_und_oeffnet', (tester) async {
    await werkstattShot(tester, 'tresor_tuer_offen',
        TresorScreen(service: _HinweisTresor(true)),
        height: 2340, folder: '', open: () async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }, check: () {
      expect(find.byType(TresorTuer), findsNothing);
      expect(find.text('Frag den Tresor'), findsOneWidget);
    });
  });

  testWidgets('ampel', (tester) async {
    await werkstattShot(tester, 'tresor_ampel', akte('protokolle-original'),
        height: 2340,
        folder: '',
        open: () => tester.tap(find.byType(TresorAmpelPunkt).first),
        check: () => expect(find.text('Nachgewiesene Fälschung'), findsWidgets));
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
