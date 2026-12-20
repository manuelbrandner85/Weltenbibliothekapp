import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/onboarding/konto_wahl_screen.dart';
import 'package:weltenbibliothek/services/konto_wahl.dart';
import 'package:weltenbibliothek/services/offline_sync_service.dart';
import 'package:weltenbibliothek/services/sende_status.dart';
import 'package:weltenbibliothek/services/username_availability_service.dart';
import 'package:weltenbibliothek/widgets/sende_leiste.dart';

bool _fragen({
  bool hatProfil = false,
  bool warSchonDa = false,
  bool hatKonto = false,
  bool wartet = false,
  String? wahl,
  bool amStart = true,
}) =>
    KontoWahl.mussFragen(
      hatProfil: hatProfil,
      warSchonDa: warSchonDa,
      hatKonto: hatKonto,
      wartetAufTeam: wartet,
      wahl: wahl,
      amStart: amStart,
    );

Map<String, Object?> _zeile(int versuche, {String grund = ''}) => {
      'id': 'x',
      'type': 'OfflineActionType.sendMessage',
      'data': jsonEncode({
        'message': 'Hallo',
        'realm': 'energie',
        if (grund.isNotEmpty) OfflineSyncService.grundKey: grund,
      }),
      'timestamp': '2026-12-20T10:00:00.000',
      'retry_count': versuche,
      'user_id': 'ich',
    };

void main() {
  test('gefragt wird nur, wer auf diesem Handy noch kein Konto hat', () {
    expect(_fragen(), isTrue);
    expect(_fragen(hatProfil: true), isFalse);
    expect(_fragen(warSchonDa: true), isFalse);
    expect(_fragen(hatKonto: true), isFalse);
    expect(_fragen(wartet: true), isFalse);
    expect(_fragen(wahl: KontoWahl.neu), isFalse);
  });

  test('wer sich nur umsieht, wird vor dem Anlegen noch einmal gefragt', () {
    expect(_fragen(wahl: KontoWahl.spaeter), isFalse);
    expect(_fragen(wahl: KontoWahl.spaeter, amStart: false), isTrue);
  });

  test('ein Eintrag der Warteschlange wartet oder nennt den Grund', () {
    final wartet = WartenderEintrag.ausZeile(_zeile(0), (o) => o == 'ich')!;
    expect(wartet.fehler, isNull);
    expect(wartet.text, 'Hallo');
    expect(wartet.welt, 'energie');
    final weg = WartenderEintrag.ausZeile(
        _zeile(-1, grund: 'Zu lang.'), (o) => o == 'ich')!;
    expect(weg.fehler, 'Zu lang.');
  });

  test('der Text eines anderen Kontos bleibt verborgen', () {
    final e = WartenderEintrag.ausZeile(_zeile(0), (_) => false)!;
    expect(e.fremd, isTrue);
    expect(e.text, isEmpty);
  });

  testWidgets('ein vergebener Name öffnet kein Konto, nur die Anfrage',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    UsernameAvailabilityService.instance
      ..findNames = ((_) async => ['Mondlicht'])
      ..ownName = (() async => null);
    await tester.pumpWidget(const MaterialApp(home: KontoFindenScreen()));
    await tester.enterText(find.byType(TextField), 'Mondlicht');
    await tester.tap(find.text('Weiter'));
    await tester.pumpAndSettle();
    expect(find.text('Das bin ich'), findsOneWidget);
    expect(find.textContaining('vergleicht das Team'), findsOneWidget);
    await tester.tap(find.text('Das bin ich'));
    await tester.pumpAndSettle();
    expect(find.text('Anfrage senden'), findsOneWidget);
  });

  testWidgets('die Leiste verschwindet, sobald alles gesendet ist',
      (tester) async {
    SendeStatus.instance.zeige();
    await tester.pumpWidget(MaterialApp(
      builder: (_, child) => SendeLeiste(child: child!),
      home: const Text('Inhalt'),
    ));
    SendeStatus.instance.zeige(warten: 1);
    await tester.pump();
    // With internet it is usually gone within a moment.
    expect(find.text(wartetText(1)), findsNothing);
    await tester.pump(const Duration(seconds: 6));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Etwas von dir wartet auf Internet'), findsOneWidget);

    SendeStatus.instance.zeige(fehler: 2);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('2 Sachen von dir wurden nicht gesendet'), findsOneWidget);

    SendeStatus.instance.zeige();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Ansehen'), findsNothing);
    expect(find.text('Inhalt'), findsOneWidget);
  });
}
