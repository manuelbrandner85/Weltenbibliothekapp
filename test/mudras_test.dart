import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/mudras.dart';
import 'package:weltenbibliothek/screens/energie/mudras_screen.dart';

Future<void> _show(WidgetTester tester, Widget page) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(360, 5000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 5000),
        textScaler: TextScaler.linear(1.6),
      ),
      child: page,
    ),
  ));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  test('jede Handhaltung hat ein Foto mit Urheber und eine Anleitung', () {
    expect(mudras.map((m) => m.id).toSet(), hasLength(mudras.length));
    for (final b in [mudraRolle, for (final m in mudras) m.bild]) {
      final datei = File('pages_extra/${b.datei}');
      expect(datei.existsSync(), isTrue, reason: b.datei);
      expect(datei.lengthSync(), lessThan(260 * 1024), reason: b.datei);
      expect(b.herkunft, matches(RegExp('CC|gemeinfrei')), reason: b.datei);
      expect(b.herkunft, isNot(contains('KI')), reason: b.datei);
    }
    for (final m in mudras) {
      expect(m.schritte.length, greaterThanOrEqualTo(3), reason: m.id);
      expect(m.geschichte.length, greaterThan(80), reason: m.id);
    }
  });

  testWidgets('die Liste öffnet eine Handhaltung', (tester) async {
    await _show(tester, const MudrasScreen());
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(mudras.first.name));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('So geht es'), findsOneWidget);
    expect(find.text(mudras.first.schritte.first), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
