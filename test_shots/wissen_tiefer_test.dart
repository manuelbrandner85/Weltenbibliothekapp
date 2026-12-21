// Preview pictures: "Eine Ebene tiefer" and "Die versiegelte Akte".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/data/akten/akten_katalog.dart';
import 'package:weltenbibliothek/data/versiegelt/versiegelte_akten.dart';
import 'package:weltenbibliothek/screens/shared/versiegelt/versiegelte_akte_inhalt_screen.dart';
import 'package:weltenbibliothek/screens/shared/versiegelt/versiegelte_akte_screen.dart';
import 'package:weltenbibliothek/screens/wissen/eine_ebene_tiefer_screen.dart';
import 'package:weltenbibliothek/services/eine_ebene_tiefer.dart';
import 'package:weltenbibliothek/services/original_werk.dart';
import 'package:weltenbibliothek/services/versiegelte_akte_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

/// No network here, so every original shows a scan from pages_extra.
class _Probe extends OriginalWerkService {
  @override
  Future<List<OriginalSeite>> seiten(OriginalWerk werk) async => const [
        OriginalSeite(
            'https://weltenbibliothek-web.pages.dev/versiegelt/mesmer_seite.webp'),
      ];
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    bilderOrdner();
    seitenBilderHin(const [
      'versiegelt/siegel_ganz.webp',
      'versiegelt/siegel_gebrochen.webp',
      'vorhang/ton_tafel.webp',
    ]);
    await interAlsAsset();
  });

  Future<void> shot(WidgetTester tester, String name, Widget screen,
      {double height = 2340, Future<void> Function()? open}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(tester, name, screen,
          height: height, folder: '', open: open);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('one level deeper, article', (tester) async {
    await shot(
        tester,
        'tiefer_artikel',
        EineEbeneTieferScreen(
          world: WBWorld.materie,
          thema: tieferFuerArtikel(
              id: 'mat_002',
              titel: 'Ein Artikel aus Materie',
              beschreibung: 'Worum es geht, in zwei kurzen Sätzen. Danach '
                  'geht es Stufe für Stufe hinab bis zum Original.',
              text: ''),
          service: _Probe(),
        ),
        height: 3600);
  });

  testWidgets('one level deeper, button and dossier', (tester) async {
    final akte = alleAktenBereiche.first.themen.first;
    await shot(
        tester,
        'tiefer_knopf',
        Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: EbeneTieferKnopf(
                  world: WBWorld.vorhang, thema: tieferFuerAkte(akte)),
            ),
          ),
        ),
        height: 700);
  });

  testWidgets('sealed files of the week', (tester) async {
    for (final woche in [1, 2, 3, 7]) {
      final jetzt = DateTime.utc(2026, 12, 15 + 7 * woche, 12);
      await shot(
          tester,
          'versiegelt_${VersiegelteWoche(jetzt).akte.id}',
          VersiegelteAkteScreen(
              key: ValueKey(woche), world: WBWorld.vorhang, jetzt: jetzt),
          height: 4600);
    }
  });

  testWidgets('seal broken', (tester) async {
    final jetzt = DateTime.utc(2026, 12, 22, 12);
    final akte = VersiegelteWoche(jetzt).akte;
    await shot(tester, 'versiegelt_geloest',
        VersiegelteAkteScreen(world: WBWorld.energie, jetzt: jetzt),
        height: 4600, open: () async {
      await tester.enterText(find.byType(TextField), akte.loesungen.first);
      await tester.tap(find.text('Siegel brechen'));
      await tester.pump(const Duration(seconds: 1));
    });
  });

  testWidgets('opened files', (tester) async {
    for (final id in ['kensington', 'poyais', 'perkins']) {
      await shot(
          tester,
          'versiegelt_offen_$id',
          VersiegelteAkteInhaltScreen(
              key: ValueKey(id),
              world: WBWorld.ursprung,
              akte: versiegelteAkten.firstWhere((a) => a.id == id)),
          height: 8200);
    }
  });
}
