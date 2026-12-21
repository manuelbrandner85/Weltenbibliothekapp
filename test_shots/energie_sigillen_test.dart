// Sigils: start, making one, the three materials, resting and looking back.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show debugNetworkImageHttpClientProvider;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/sigillen_bild_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/sigillen_ritual_screen.dart';
import 'package:weltenbibliothek/screens/energie/ausbau/sigillen_screen.dart';
import 'package:weltenbibliothek/services/energie/sigillen.dart';

import 'seiten_bilder.dart';
import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _satz = 'Ich finde eine Arbeit, die mir Freude macht';

void main() {
  final jetzt = DateTime(2026, 12, 21, 18);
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
    sigille('b', SigillenArt.dicht, SigillenMaterial.wachs),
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
      await werkstattShot(t, 'energie_sigillen_$name', w,
          folder: '', height: height);
    } finally {
      debugNetworkImageHttpClientProvider = null;
    }
  }

  testWidgets('sigils', (t) async {
    await shot(t, 'start', SigillenScreen(jetzt: jetzt), height: 5600);
    for (final m in SigillenMaterial.values) {
      await shot(t, 'neu_${m.name}',
          SigilleNeuScreen(key: ValueKey(m), wunsch: _satz, material: m),
          height: 4200);
    }
    await shot(t, 'zurueck', SigilleScreen(alle[0], jetzt: jetzt),
        height: 3800);
    await shot(t, 'ruht', SigilleScreen(alle[2], jetzt: jetzt));
    await shot(t, 'aufladen',
        SigilleRitualScreen(sigille: alle[1], vergangen: 60));
    await shot(t, 'zeichnen',
        const SigilleZeichnenScreen(buchstaben: ['F', 'N', 'D']));
  });
}
