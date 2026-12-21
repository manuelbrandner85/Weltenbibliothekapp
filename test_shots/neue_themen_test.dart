// The new files of the archive: every area, one topic of each, and the lists
// of admissions and witnesses.
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/akten/akten_katalog.dart';
import 'package:weltenbibliothek/data/akten/elfter_september.dart';
import 'package:weltenbibliothek/data/akten/elitentreffen.dart';
import 'package:weltenbibliothek/data/akten/gedankenkontrolle.dart';
import 'package:weltenbibliothek/data/akten/geheimtechnik.dart';
import 'package:weltenbibliothek/data/akten/geleugnet.dart';
import 'package:weltenbibliothek/data/akten/mondlandung.dart';
import 'package:weltenbibliothek/data/akten/schattenregierung.dart';
import 'package:weltenbibliothek/data/akten/ufo_bergungen.dart';
import 'package:weltenbibliothek/data/akten/verbotene_archaeologie.dart';
import 'package:weltenbibliothek/screens/shared/akten/akten_screen.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

Future<void> _shot(WidgetTester t, String name, Widget w,
    {double height = 6400}) async {
  debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
  try {
    await werkstattShot(t, 'themen_$name', w, folder: '', height: height);
  } finally {
    debugNetworkImageHttpClientProvider = null;
  }
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    bilderOrdner();
    await interAlsAsset();
  });

  testWidgets('lists of the worlds', (t) async {
    await _shot(
        t,
        'liste_vorhang',
        const AktenUebersichtScreen(
            world: WBWorld.vorhang, title: 'Akten', bereiche: aktenVorhang),
        height: 3600);
    await _shot(
        t,
        'liste_materie',
        const AktenUebersichtScreen(
            world: WBWorld.materie, title: 'Akten', bereiche: aktenMaterie),
        height: 3000);
  });

  for (final b in const [
    geleugnetBereich,
    schattenregierungBereich,
    elitentreffenBereich,
    gedankenkontrolleBereich,
    elfterSeptemberBereich,
    geheimtechnikBereich,
    mondlandungBereich,
    ufoBergungenBereich,
    verboteneArchaeologieBereich,
  ]) {
    testWidgets('area ${b.id}', (t) async {
      await _shot(
          t, '${b.id}_liste', AktenBereichScreen(world: WBWorld.vorhang, bereich: b),
          height: 3000);
      await _shot(t, '${b.id}_akte',
          AktenThemaScreen(world: WBWorld.vorhang, thema: b.themen.first),
          height: 9000);
    });
  }
}
