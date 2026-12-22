// "Vergessenes Wissen" and "Versunkene Zeiten" with their real pictures.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/config/enhanced_app_themes.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/raetsel_geraete.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/tafeln.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/verbotene_buecher.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/verlorene_bibliotheken.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/versunkene_orte.dart';
import 'package:weltenbibliothek/data/ursprung/vergessen/verworfene_entdeckungen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/entdeckung_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/fund_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/kuesten_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/sprachen_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/tafel_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/urhimmel_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/vergessen/vergessen_screen.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

Future<void> _shot(WidgetTester tester, String name, Widget seite,
    {Future<void> Function()? open}) async {
  debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
  try {
    await werkstattShot(tester, 'vergessen_$name',
        Theme(data: EnhancedAppThemes.darkTheme, child: seite),
        folder: '', height: 4200, open: open);
  } finally {
    debugNetworkImageHttpClientProvider = null;
  }
}

void main() {
  setUpAll(() async {
    await werkstattSetUp();
    bilderOrdner();
    seitenBilderHin(const [
      'vergessen/urhimmel_land.webp',
      'vorhang/ton_tafel.webp',
    ]);
    GoogleFonts.config.allowRuntimeFetching = false;
    await interAlsAsset();
  });

  Tafel tafel(String id) => keilschriftTafeln.firstWhere((t) => t.id == id);

  final seiten = <String, Widget>{
    'wissen_tuer': const VergessenesWissenScreen(),
    'zeiten_tuer': const VersunkeneZeitenScreen(),
    'buecher': const VerboteneBuecherScreen(),
    'buch': FundScreen(verboteneBuecher.first),
    'bibliotheken': const VerloreneBibliothekenScreen(),
    'geraete': const RaetselGeraeteScreen(),
    'antikythera': FundScreen(raetselGeraete.first),
    'sprachen': const SterbendeSprachenScreen(),
    'raten': EntdeckungRatenScreen(zufall: math.Random(3)),
    'tafeln': const TafelListeScreen(),
    'entdeckung': FundScreen(verworfeneEntdeckungen.first),
    'bagdad': FundScreen(raetselGeraete[1]),
    'dresdner_codex': FundScreen(
        verloreneBibliotheken.firstWhere((f) => f.titel.contains('Maya'))),
    'doggerland': VersunkeneOrteScreen.seite(
        versunkeneOrte.firstWhere((f) => f.id == 'doggerland')),
    'himmel_stonehenge': const UrhimmelScreen(),
    'himmel_nabta': const UrhimmelScreen(ort: 'nabta_playa'),
    'himmel_gizeh': const UrhimmelScreen(ort: 'gizeh', kuppel: true),
  };
  for (final e in seiten.entries) {
    testWidgets(e.key, (tester) async {
      await _shot(tester, e.key, e.value);
    });
  }

  testWidgets('tablets', (tester) async {
    for (final id in ['urnammu', 'amarna', 'wurzel']) {
      final t = tafel(id);
      await _shot(tester, 'tafel_$id', TafelScreen(t), open: () async {
        for (final w in t.zeilen.first.worte) {
          await tester.tap(find.widgetWithText(ChoiceChip, w.umschrift));
          await tester.pump();
        }
      });
    }
  });
}
