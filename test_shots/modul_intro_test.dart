// Preview pictures of the module intros: one intro per world with its real
// photo from pages_extra/intros (read from disk, no network) and the entry in
// the settings that shows the intros again.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/modul_intros.dart';
import 'package:weltenbibliothek/services/modul_intro_service.dart';
import 'package:weltenbibliothek/widgets/wb/wb_modul_intro.dart';

import 'werkstatt/shot.dart';

Widget _intro(String id) {
  final intro = modulIntroById(id)!;
  final bytes = File('pages_extra/intros/${intro.image}').readAsBytesSync();
  // hold: null keeps the picture still on screen for the shot.
  return ModulIntroView(intro: intro, image: MemoryImage(bytes), hold: null);
}

void main() {
  setUpAll(werkstattSetUp);

  for (final id in const [
    'materie:bibliothek',
    'energie:spirit:kristalle',
    'vorhang:symbole',
    'ursprung:zeitleiste',
  ]) {
    testWidgets('intro $id', (tester) async {
      await werkstattShot(
          tester, 'intro_${id.replaceAll(':', '_')}', _intro(id),
          folder: 'intros');
    });
  }

  testWidgets('settings entry', (tester) async {
    await werkstattShot(
      tester,
      'intro_einstellung',
      Scaffold(
        backgroundColor: const Color(0xFF000004),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF14110F),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0x40E7C77A)),
              ),
              child: ModulIntrosResetTile(
                  service: ModulIntroService(enabled: false)),
            ),
          ),
        ),
      ),
      height: 900,
      folder: 'intros',
    );
  });
}
