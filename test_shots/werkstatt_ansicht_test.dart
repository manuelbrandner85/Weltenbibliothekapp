// Preview pictures of the Werkstatt order screen (plan with questions,
// building, preview ready) for the shots branch.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/widgets/werkstatt/werkstatt_auftrag_ansicht.dart';

import 'werkstatt/fake_api.dart';
import 'werkstatt/shot.dart';

Widget _sheet(String status, {bool gross = false, String? regel, double hoehe = 780}) {
  final r = werkstattBeispiel(status, gross: gross, regel: regel);
  return Scaffold(
      backgroundColor: const Color(0xFF0A0907),
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: hoehe,
          decoration: const BoxDecoration(
            color: Color(0xFF161311),
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: WerkstattAuftragAnsicht(
            request: r,
            api: FakeWerkstattApi(
                next: r,
                events:
                    status == 'awaiting_answers' ? const [] : werkstattTagebuch()),
            accent: const Color(0xFFE8C36A),
            onOpenUrl: (_) {},
            pollEvery: const Duration(days: 1),
          ),
        ),
      ),
    );
}

void main() {
  setUpAll(werkstattSetUp);

  for (final (String name, Widget w) in [
    ('werkstatt_plan', _sheet('awaiting_answers', gross: true, hoehe: 1650)),
    ('werkstatt_baut', _sheet('building', hoehe: 1650)),
    (
      'werkstatt_vorschau',
      _sheet('ready', regel: 'Menüs stehen immer oben rechts.', hoehe: 2300)
    ),
  ]) {
    testWidgets(name, (t) async {
      await werkstattShot(t, name, w,
          folder: '', height: name == 'werkstatt_vorschau' ? 6500 : 4700);
    });
  }
}
