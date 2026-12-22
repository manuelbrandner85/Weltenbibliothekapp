// Paket F (Spirit 33): Kristalle in three tabs, Heilige Geometrie, the look
// back on wishes, the reminders and the Tarot learning mode.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/calculators/heilige_geometrie_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/kristalle_screen.dart';
import 'package:weltenbibliothek/screens/energie/calculators/tarot_lexicon_screen.dart';
import 'package:weltenbibliothek/screens/energie/erinnerungen_screen.dart';
import 'package:weltenbibliothek/screens/energie/wuensche_rueckblick_screen.dart';
import 'package:weltenbibliothek/services/energie/sigillen.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _satz = 'Ich finde eine Arbeit, die mir Freude macht';

void main() {
  Sigille sigille(String id, SigillenArt art, SigillenMaterial m,
          {DateTime? bis}) =>
      Sigille(
        id: id,
        am: DateTime(2026, 11, 20),
        wunsch: _satz,
        striche: sigillenZeichen(sigillenRest(_satz, ohneVokale: true), art, 2),
        material: m,
        geladenAm: bis == null ? null : DateTime(2026, 11, 20),
        ruhtBis: bis,
      );
  final alle = [
    sigille('a', SigillenArt.stab, SigillenMaterial.holz,
        bis: DateTime(2026, 12, 18)),
    sigille('c', SigillenArt.spiegel, SigillenMaterial.tinte,
        bis: DateTime(2027)),
  ];

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp(prefs: {
      SigillenBuch.schluessel: jsonEncode([for (final s in alle) s.toJson()]),
    });
    bilderOrdner();
    await interAlsAsset();
  });

  Future<void> shot(WidgetTester t, String name, Widget w,
      {double height = 2340}) async {
    debugNetworkImageHttpClientProvider = SeitenBilderClient.new;
    try {
      await werkstattShot(t, 'spirit33_f_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('Kristalle: drei Reiter', (t) async {
    await shot(t, 'kristalle_finden', const KristalleScreen());
    await shot(t, 'kristalle_sammlung',
        const KristalleScreen(key: ValueKey(1), startReiter: 1));
    await shot(t, 'kristalle_foto',
        const KristalleScreen(key: ValueKey(2), startReiter: 2));
  });

  testWidgets('Heilige Geometrie', (t) async {
    await shot(t, 'geometrie_formen', const HeiligeGeometrieScreen());
    await shot(t, 'geometrie_bauen',
        const HeiligeGeometrieScreen(key: ValueKey(1), startReiter: 1));
  });

  testWidgets('Wünsche-Rückblick und Erinnerungen', (t) async {
    await shot(t, 'rueckblick', const WuenscheRueckblickScreen(),
        height: 3200);
    await shot(t, 'erinnerungen', const ErinnerungenScreen(), height: 3600);
  });

  testWidgets('Tarot-Lernmodus', (t) async {
    await shot(t, 'tarot_lernen', const TarotLexiconScreen(lernen: true));
  });
}
