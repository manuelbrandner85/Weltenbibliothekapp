// Mystics, with the original pictures from pages_extra.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/energie/mystiker.dart';
import 'package:weltenbibliothek/data/energie/mystiker_quiz.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/mystiker_mensch_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/mystiker_quiz_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/mystiker_screen.dart';
import 'package:weltenbibliothek/widgets/cinematic/wb_remote_asset.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    bilderOrdner();
    await interAlsAsset();
    for (final f in Directory('pages_extra/energie/mystiker').listSync()) {
      if (f is! File) continue;
      WBRemoteAsset.legeHin(
          'pages:energie/mystiker/${f.uri.pathSegments.last}',
          f.readAsBytesSync());
    }
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 3600}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'energie_mystiker_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('overview and quiz', (t) async {
    SharedPreferences.setMockInitialValues({});
    await shot(t, 'start', MystikerScreen(jetzt: DateTime(2026, 12, 21)),
        height: 6400);
    await shot(t, 'quiz', const MystikerQuizScreen());
    await shot(t, 'ergebnis',
        MystikerQuizScreen(wahl: [for (final _ in mystikFragen) 2]),
        height: 4800);
    await shot(t, 'zeit', const MystikerZeitScreen(), height: 6400);
  });

  testWidgets('one voice', (t) async {
    SharedPreferences.setMockInitialValues({});
    await shot(t, 'hildegard',
        MystikerMenschScreen(mensch: mystikerMitId('hildegard')!),
        height: 9600);
    await shot(
        t, 'rumi', MystikerMenschScreen(mensch: mystikerMitId('rumi')!),
        height: 9600);
  });
}
