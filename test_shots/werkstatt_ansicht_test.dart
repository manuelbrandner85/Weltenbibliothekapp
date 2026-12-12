// Preview pictures of the Werkstatt order screen (plan with questions,
// building, preview ready) for the shots branch.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/widgets/werkstatt/werkstatt_auftrag_ansicht.dart';

import 'werkstatt/fake_api.dart';
import 'werkstatt/shot.dart';

Widget _sheet(String status) => Scaffold(
      backgroundColor: const Color(0xFF0A0907),
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 780,
          decoration: const BoxDecoration(
            color: Color(0xFF161311),
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: WerkstattAuftragAnsicht(
            request: werkstattBeispiel(status),
            api: FakeWerkstattApi(),
            accent: const Color(0xFFE8C36A),
            onOpenUrl: (_) {},
            pollEvery: const Duration(days: 1),
          ),
        ),
      ),
    );

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('werkstatt plan', (t) async {
    await werkstattShot(t, 'werkstatt_plan', _sheet('awaiting_answers'),
        folder: '');
  });
  testWidgets('werkstatt baut', (t) async {
    await werkstattShot(t, 'werkstatt_baut', _sheet('building'), folder: '');
  });
  testWidgets('werkstatt vorschau', (t) async {
    await werkstattShot(t, 'werkstatt_vorschau', _sheet('ready'), folder: '');
  });
}
