// Hidden knowledge of the world Materie: the two doors and their pages.
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/verborgen/akten_offen.dart';
import 'package:weltenbibliothek/data/verborgen/darknet_akten.dart';
import 'package:weltenbibliothek/data/verborgen/forscher.dart';
import 'package:weltenbibliothek/data/verborgen/orte_oben.dart';
import 'package:weltenbibliothek/data/verborgen/tonbaender.dart';
import 'package:weltenbibliothek/data/verborgen/zahlensender.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/widgets/cinematic_intro.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/antrag_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/darknet_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/fall_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/orte_oben_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/sperrfrist_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/verborgene_akten_screen.dart';
import 'package:weltenbibliothek/screens/materie/verborgen/verborgene_recherche_screen.dart';
import 'package:weltenbibliothek/services/frag_den_staat.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  final seiten = <String, (Widget, double)>{
    'darknet': (const DarknetScreen(), 2340),
    'oberflaeche': (const OberflaecheScreen(), 2340),
    'tueren': (const TuerenScreen(), 7200),
    'darknet_akten': (const DarknetAktenScreen(), 2340),
    'silkroad': (VerborgenFallScreen(fall: darknetAkten.first), 4200),
    'cicada': (VerborgenFallScreen(fall: darknetLegenden.first), 4800),
    'akten': (const VerborgeneAktenScreen(), 3000),
    'paar': (SchwaerzungsPaarScreen(schwaerzungsPaare.first), 3600),
    'paar_stationen': (SchwaerzungsPaarScreen(schwaerzungsPaare[4]), 3600),
    'fristen': (SperrfristScreen(jetzt: DateTime(2026, 12, 20)), 3600),
    'antrag': (
      const AntragSchreibenScreen(Behoerde(
          name: 'Bundesministerium der Verteidigung',
          kuerzel: 'bundesministerium-der-verteidigung',
          ebene: 'Bund',
          anfragen: 3,
          hinweis: '')),
      2800
    ),
    'familie': (const FamilieScreen(), 2800),
    'ort': (OrtObenScreen(orteVonOben.first), 2800),
    'sender': (VerborgenFallScreen(fall: zahlensender[1]), 3600),
    'tonband': (VerborgenFallScreen(fall: tonbaender.first), 4200),
    'majorana': (VerborgenFallScreen(fall: verschwundene[1]), 6400),
    'recherche': (const VerborgeneRechercheScreen(), 2340),
  };
  for (final MapEntry(key: name, value: (seite, hoehe)) in seiten.entries) {
    testWidgets(name, (tester) async {
      debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
      try {
        await werkstattShot(tester, 'verborgen_$name', seite,
            height: hoehe, folder: '');
      } finally {
        debugNetworkImageHttpClientProvider = null;
      }
    });
  }

  testWidgets('switch in the search', (tester) async {
    await werkstattShot(tester, 'verborgen_schalter',
        Scaffold(body: CinematicIntro(onSubmit: (_) {})),
        folder: '', open: () async {
      await tester.tapAt(const Offset(200, 60));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Nur Verborgenes'));
    });
  });
}
