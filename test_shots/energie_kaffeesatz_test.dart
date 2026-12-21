// Coffee grounds and wax: start, cup, marks, reading, lexicon.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/energie/kaffeesatz.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/kaffeesatz_lesen_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/kaffeesatz_lexikon_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/kaffeesatz_screen.dart';
import 'package:weltenbibliothek/services/energie/kaffeesatz.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  final lesung = TassenLesung(
    id: '1',
    am: DateTime(2026, 12, 20, 9),
    art: SatzArt.kaffeesatz,
    // The picture of the page is a cup from above; without it the plain
    // fallback shows.
    foto: 'pages_extra/energie/kaffeesatz/kopf.webp',
    seiten: 832 / 1216,
    tasse: const Tasse(.5, .5, .25, 0),
    marken: [
      TassenMarke(tassenForm('Vogel')!, .7, .5),
      TassenMarke(tassenForm('Wolke')!, .45, .35),
      TassenMarke(tassenForm('Schlüssel')!, .5, .52, deutlich: true),
    ],
    frage: 'Soll ich den neuen Kurs anfangen?',
  );

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp(prefs: {
      TassenBuch.schluessel: jsonEncode([lesung.toJson()]),
    });
    bilderOrdner();
    await interAlsAsset();
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_kaffeesatz_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('coffee grounds and wax', (t) async {
    await shot(t, 'start', const KaffeesatzScreen(), height: 6400);
    await shot(
        t, 'wachs', const KaffeesatzScreen(key: ValueKey(1), art: SatzArt.wachs),
        height: 7600);
    for (final s in KaffeesatzSchritt.values) {
      await shot(
          t, s.name, KaffeesatzLesenScreen(lesung, key: ValueKey(s), start: s),
          height: s == KaffeesatzSchritt.deutung ? 6200 : 3800);
    }
    await shot(t, 'lexikon', const KaffeesatzLexikonScreen());
  });
}
