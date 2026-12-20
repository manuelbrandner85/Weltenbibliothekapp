// The hidden teachings in Energie, with the real pictures from pages_extra.
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/geheimlehren.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/meister.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/mysterien.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/nahtod.dart';
import 'package:weltenbibliothek/data/verborgene_lehren/rv_ziele.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/geheimlehren_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/meister_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/mysterien_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/nahtod_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/traumwissen_screen.dart';
import 'package:weltenbibliothek/screens/energie/verborgene_lehren/verborgene_lehren_screen.dart';
import 'package:weltenbibliothek/screens/ursprung/tools/rv_trainer_screen.dart';
import 'package:weltenbibliothek/services/rv_blindversuch.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340, Future<void> Function()? open}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'lehren_$name', w,
          folder: '', height: height, open: open);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  Future<void> warte(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)));
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('door and lists', (t) async {
    await shot(t, 'tuer', const VerborgeneLehrenScreen());
    await shot(t, 'geheim', const GeheimlehrenScreen(), height: 4200);
    await shot(t, 'geheim_eine', GeheimschriftScreen(schrift: geheimschriften[0]),
        height: 5200);
    await shot(t, 'meister', const MeisterListeScreen(), height: 4600);
    await shot(t, 'meister_eine', MeisterScreen(mensch: meister[0]),
        height: 4600);
  });

  testWidgets('mysteries', (t) async {
    await shot(t, 'mysterien', const MysterienScreen());
    await shot(t, 'mysterien_start', MysterienWegScreen(weg: mysterienWege[0]),
        height: 3000);
    await shot(
        t, 'mysterien_station', MysterienWegScreen(weg: mysterienWege[1], start: 2),
        height: 4000);
  });

  testWidgets('dreams', (t) async {
    await shot(t, 'traum', const TraumwissenScreen(), height: 5600,
        open: () async {
      await t.enterText(find.byType(TextField),
          'Ich stand am Meer und verlor einen Zahn.');
      await t.pump();
      await t.tap(find.text('In den alten Büchern nachsehen'));
      await warte(t);
    });
  });

  testWidgets('near death', (t) async {
    await shot(t, 'nahtod', const NahtodArchivScreen(), height: 7600);
    await shot(t, 'nahtod_bericht',
        NahtodBerichtScreen(bericht: nahtodBerichte[3]),
        height: 3600);
  });

  testWidgets('blind test', (t) async {
    final runde = RvRunde(
        bilder: [rvZiele[0], rvZiele[8], rvZiele[20], rvZiele[35]],
        ziel: 1,
        salz: 'beispiel');
    Widget seite() => RvTrainerScreen(
        world: WBWorld.energie, neueRunde: () => runde);
    Future<void> bis(String knopf) async {
      await t.tap(find.text('Starten'));
      await t.pump();
      for (var i = 0; i < 3; i++) {
        await t.enterText(find.byType(TextField), 'hoch, hell, am Wasser');
        await t.tap(find.text('Weiter'));
        await t.pump();
      }
      await t.drag(
          find.bySemanticsLabel('Zeichenfläche'), const Offset(120, 160));
      await t.pump();
      if (knopf.isEmpty) return;
      await t.tap(find.text(knopf));
      await warte(t);
    }

    await shot(t, 'rv_start', seite(), height: 3600);
    await shot(t, 'rv_zeichnen', seite(), open: () => bis(''));
    await shot(t, 'rv_wahl', seite(),
        height: 3000, open: () => bis('Vier Bilder zeigen'));
    await shot(t, 'rv_ergebnis', seite(), height: 6000, open: () async {
      await bis('Vier Bilder zeigen');
      await t.tap(find.byKey(ValueKey('wahl_${rvZiele[8].id}')));
      await warte(t);
    });
  });
}
