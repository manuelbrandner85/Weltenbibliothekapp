// The lock over a closed area and over the whole app.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/restriction_guard.dart';
import 'package:weltenbibliothek/widgets/restriction_gate.dart';

import 'werkstatt/shot.dart';

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('closed area', (tester) async {
    await werkstattShot(
        tester,
        'sperre_bereich',
        Scaffold(
          backgroundColor: const Color(0xFF0B0A09),
          appBar: AppBar(backgroundColor: const Color(0xFF0B0A09)),
          body: RestrictionLockView(
            title: 'Chat gesperrt',
            info: RestrictionInfo(
                scope: 'chat',
                reason: 'Beleidigung',
                until: DateTime(2026, 12, 27, 18, 30)),
          ),
        ),
        height: 1277,
        folder: 'sperre');
  });

  testWidgets('closed account', (tester) async {
    await werkstattShot(
        tester,
        'sperre_konto',
        const Scaffold(
          backgroundColor: Color(0xFF0B0A09),
          body: RestrictionLockView(
            title: 'Dein Konto ist gesperrt',
            info: RestrictionInfo(scope: 'all', reason: 'Regelverstoß'),
          ),
        ),
        height: 1277,
        folder: 'sperre');
  });
}
