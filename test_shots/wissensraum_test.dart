// Preview pictures of the knowledge rooms (Weltenbibliothek 7.0, items
// 28-30 and 32-37). Without network: the services are replaced by small
// local stand-ins, so the pictures show the layout with sample results.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/symbole/symbol_lexikon.dart';
import 'package:weltenbibliothek/data/wissensraum/weltbibliothek_spirituell.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/models/thread.dart';
import 'package:weltenbibliothek/screens/wissensraum/archiv_menschheit_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/geschichtsbuch_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/kb_spuren_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/rat_der_vier_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/symbol_dna_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/universum_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/vier_welten_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/wahrheitslabor_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/weltbibliothek_screen.dart';
import 'package:weltenbibliothek/screens/wissensraum/wr_raeume.dart';
import 'package:weltenbibliothek/services/claim_check.dart';
import 'package:weltenbibliothek/services/frei/frei_quellen.dart';
import 'package:weltenbibliothek/services/mentor_service.dart';
import 'package:weltenbibliothek/services/wissensraum/kb_spurbaum.dart';
import 'package:weltenbibliothek/services/wissensraum/symbol_dna.dart';
import 'package:weltenbibliothek/services/wissensraum/wahrheitslabor.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _ordner = 'wissensraum';

KbSpur _beispielSpur() {
  final s = KbSpur.neu('BlackRock', jetzt: DateTime(2026, 12, 19, 10));
  final fink = s.oeffne('Larry Fink', grund: 'KI-Pfad: Person');
  fink.quellen = [
    const SpurQuelle('Larry Fink, Wikipedia', 'https://de.wikipedia.org/wiki/Larry_Fink'),
  ];
  s.oeffne('Weltwirtschaftsforum', grund: 'Verwandtes Thema').notiz =
      'Fink sitzt im Stiftungsrat, laut Seite des WEF.';
  s.zurueck();
  s.zurueck();
  s.oeffne('Vanguard', grund: 'Aus dem Netzwerk');
  s.oeffne('Indexfonds', grund: 'Eigene Suche');
  return s;
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  testWidgets('rooms row', (tester) async {
    await werkstattShot(
        tester,
        'raeume_reihe',
        const Scaffold(
          backgroundColor: Color(0xFF0B0C10),
          body: Center(child: WrRaeumeReihe(welt: 'ursprung', world: WBWorld.ursprung)),
        ),
        height: 900,
        folder: _ordner);
  });

  testWidgets('four worlds', (tester) async {
    await werkstattShot(
        tester,
        'vier_welten',
        VierWeltenScreen(thema: 'Pyramiden', weltSuche: (_, __) async => const []),
        height: 4200,
        folder: _ordner);
  });

  testWidgets('universe', (tester) async {
    await werkstattShot(tester, 'universum', const UniversumScreen(thema: 'Göbekli Tepe'),
        height: 3600, folder: _ordner);
  });

  testWidgets('council of four', (tester) async {
    await werkstattShot(
        tester,
        'rat_der_vier',
        RatDerVierScreen(
          frage: 'Wer baute Göbekli Tepe?',
          fragen: (frage, welt) async => MentorResponse(
            reply: 'Beispielantwort für die Vorschau aus der Sicht der Welt '
                '$welt. In der App antwortet hier der Mentor mit Fundstellen.',
            modelUsed: 'vorschau',
          ),
        ),
        height: 3600,
        folder: _ordner);
  });

  testWidgets('trail tree', (tester) async {
    final s = _beispielSpur();
    await werkstattShot(tester, 'spurbaum', KbSpurScreen(spur: s),
        height: 2800, folder: _ordner);
    await werkstattShot(tester, 'spuren_liste', KbSpurenScreen(laden: () async => [s]),
        height: 2000, folder: _ordner);
  });

  testWidgets('history book', (tester) async {
    await werkstattShot(tester, 'geschichtsbuch', const GeschichtsbuchScreen(),
        height: 3400, folder: _ordner);
    await werkstattShot(
        tester, 'kapitel_antike', KapitelScreen(index: 3, bilder: (_) async => null),
        height: 5600, folder: _ordner);
  });

  testWidgets('archive of mankind', (tester) async {
    await werkstattShot(
        tester,
        'archiv',
        ArchivMenschheitScreen(
          epocheId: 'mittelalter',
          quellen: ArchivQuellen(
            bilder: (_) async => const [],
            schriften: (_) async => const [
              FreiTreffer(
                titel: 'The Book of Kells, described',
                quelle: 'Internet Archive',
                link: 'https://archive.org/details/bookofkells',
                art: FreiArt.archiv,
                jahr: '1914',
              ),
            ],
            buecher: (_) async => const [
              FreiTreffer(
                titel: 'The Story of the Middle Ages',
                autor: 'Samuel B. Harding',
                quelle: 'Project Gutenberg',
                link: 'https://www.gutenberg.org/ebooks/10000',
                art: FreiArt.buch,
              ),
            ],
          ),
        ),
        height: 3600,
        folder: _ordner);
  });

  testWidgets('symbol dna', (tester) async {
    final s = alleSymbole.reduce((a, b) =>
        SymbolDna.von(b).glieder.length > SymbolDna.von(a).glieder.length ? b : a);
    await werkstattShot(tester, 'symbol_dna', SymbolDnaScreen(symbol: s),
        height: 6400, folder: _ordner);
  });

  testWidgets('truth lab', (tester) async {
    await werkstattShot(
        tester,
        'wahrheitslabor',
        WahrheitslaborScreen(
          aussage: 'Alle wissen es längst: Die Regierung verschweigt die '
              'Wahrheit über das Wetter!',
          quelle: 'https://www.beispiel.example/artikel',
          dienste: LaborDienste(
            werSagtEs: (_) async => const [
              Herausgeber(
                  id: 'Q1',
                  name: 'Beispiel-Portal',
                  beschreibung: 'Vorschau-Eintrag ohne echten Verlag',
                  land: 'Deutschland',
                  gegruendet: '2015'),
            ],
            archivKopie: (_) async => null,
            pruefungen: (a) async => ClaimCheck(a, const [], const [
              FactCheck(
                  claim: 'Vorschau: eine veröffentlichte Prüfung',
                  verdict: 'Falsch',
                  publisher: 'Beispiel-Prüfstelle',
                  url: 'https://example.org/check'),
            ], const []),
            forschung: (_) async => const [],
            bibliothek: (_) async => const [],
            einordnung: (_, __) async => '',
          ),
        ),
        height: 4800,
        folder: _ordner);
  });

  testWidgets('world library', (tester) async {
    await werkstattShot(tester, 'weltbibliothek', const WeltbibliothekScreen(),
        height: 4200, folder: _ordner);
    await werkstattShot(
        tester,
        'tradition_buddhismus',
        TraditionScreen(
            tradition: traditionMitId('buddhismus')!, suche: (_) async => const []),
        height: 2800,
        folder: _ordner);
  });
}
