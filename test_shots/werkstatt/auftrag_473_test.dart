// Preview pictures for order 473: the negotiation simulator in the Vorhang
// world (list, a round in play, the result page). No server.

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/vorhang/verhandlungen.dart';
import 'package:weltenbibliothek/screens/vorhang/verhandlung_screen.dart';
import 'package:weltenbibliothek/services/verhandlung_engine.dart';

import 'inter_asset.dart';
import 'shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  final auto = verhandlungen.firstWhere((v) => v.id == 'auto');

  testWidgets('verhandlung_liste', (t) async {
    await werkstattShot(t, 'auftrag_473_liste', const VerhandlungenScreen());
  });

  testWidgets('verhandlung_runde', (t) async {
    final e = VerhandlungEngine(auto)
      ..zug(ZugArt.fragen)
      ..zug(ZugArt.kriterium);
    await werkstattShot(
      t,
      'auftrag_473_runde',
      VerhandlungScreen(auto, engine: e),
      height: 3600,
    );
  });

  testWidgets('verhandlung_auswertung', (t) async {
    final e = VerhandlungEngine(auto)
      ..zug(ZugArt.fragen)
      ..zug(ZugArt.kriterium)
      ..zug(ZugArt.eigenesAngebot)
      ..zug(ZugArt.schweigen)
      ..zug(ZugArt.annehmen);
    await werkstattShot(
      t,
      'auftrag_473_auswertung',
      VerhandlungScreen(auto, engine: e),
      height: 3600,
    );
  });
}
