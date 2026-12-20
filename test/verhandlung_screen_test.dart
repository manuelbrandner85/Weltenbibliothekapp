import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/data/vorhang/verhandlungen.dart';
import 'package:weltenbibliothek/screens/vorhang/verhandlung_screen.dart';
import 'package:weltenbibliothek/services/verhandlung_ai_service.dart';

// Small phone with large text: the offer bar and the move buttons must fit.
Future<void> _zeige(WidgetTester t, Widget seite) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(320, 9000);
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    key: UniqueKey(),
    home: MediaQuery(
      data: const MediaQueryData(
          size: Size(320, 9000), textScaler: TextScaler.linear(1.3)),
      child: seite,
    ),
  ));
  await t.pump(const Duration(milliseconds: 400));
  expect(t.takeException(), isNull);
}

/// Lets a page or dialog finish opening or closing.
Future<void> _ruhig(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Liste zeigt alle Lagen', (t) async {
    await _zeige(t, const VerhandlungenScreen());
    for (final v in verhandlungen) {
      expect(find.text(v.titel), findsOneWidget);
    }
  });

  testWidgets('Mit der KI geht es sofort los, ohne gespielte Runde', (t) async {
    await _zeige(t, VerhandlungScreen(verhandlungen.first));
    await t.tap(find.text('Frei mit der KI verhandeln'));
    await _ruhig(t);
    expect(find.byType(VerhandlungKiScreen), findsOneWidget);

    await _zeige(t, const VerhandlungenScreen());
    await t.tap(find.text('Gleich mit der KI verhandeln'));
    await _ruhig(t);
    expect(find.byType(VerhandlungKiWahl), findsOneWidget);
    await t.tap(find.text(verhandlungen.last.titel));
    await _ruhig(t);
    expect(find.byType(VerhandlungKiScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Jede Lage passt auf ein kleines Handy', (t) async {
    for (final v in verhandlungen) {
      await _zeige(t, VerhandlungScreen(v));
      await t.tap(find.text('Ein Stück entgegenkommen'));
      await t.pump();
      expect(t.takeException(), isNull, reason: v.id);
      // Splitting the difference can already end in a deal.
      if (find.text('Noch einmal').evaluate().isEmpty) {
        await t.tap(find.text('Aussteigen, Plan B nehmen'));
        await t.pump();
      }
      expect(t.takeException(), isNull, reason: v.id);
      expect(find.text('Noch einmal'), findsOneWidget);
    }
  });

  testWidgets('Spielen bis zur Auswertung und neu starten', (t) async {
    final v = verhandlungen.firstWhere((x) => x.id == 'auto');
    await _zeige(t, VerhandlungScreen(v));
    expect(find.text(v.eroeffnung), findsOneWidget);
    expect(find.text('Neutralen Maßstab nennen'), findsOneWidget);

    await t.tap(find.text('Neutralen Maßstab nennen'));
    await t.pump();
    expect(find.textContaining('Maßstab von außen'), findsOneWidget);
    expect(t.takeException(), isNull);

    await t.tap(find.text('Angebot annehmen'));
    await t.pump();
    expect(find.text('Noch einmal'), findsOneWidget);
    expect(find.text('Frei mit der KI verhandeln'), findsOneWidget);
    expect(find.textContaining('Fisher'), findsOneWidget);
    expect(find.textContaining('Lektion:'), findsWidgets);
    expect(t.takeException(), isNull);

    await t.tap(find.text('Noch einmal'));
    await t.pump();
    expect(find.text('Neutralen Maßstab nennen'), findsOneWidget);
  });

  testWidgets('KI-Modus zeigt Antwort und Fehler verstaendlich', (t) async {
    final v = verhandlungen.first;
    var ok = true;
    final client = MockClient((req) async {
      expect(req.url.path, '/api/vorhang/verhandlung');
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      expect(body['text'], 'Was ist Ihnen wichtig?');
      if (!ok) return http.Response('{}', 429);
      return http.Response(
          jsonEncode({
            'antwort': 'Mir ist wichtig, dass das Budget passt.',
            'angebot': 3300,
            'taktik_erkannt': 'fragen',
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    });
    await _zeige(t,
        VerhandlungKiScreen(v, service: VerhandlungAiService(client: client)));
    await t.enterText(find.byType(TextField), 'Was ist Ihnen wichtig?');
    await t.tap(find.text('Senden'));
    await t.pumpAndSettle();
    expect(
        find.text('Mir ist wichtig, dass das Budget passt.'), findsOneWidget);
    expect(find.text('Erkannt: Nach dem Warum fragen'), findsOneWidget);
    expect(find.text('3.300 € brutto im Monat'), findsOneWidget);

    ok = false;
    await t.enterText(find.byType(TextField), 'Was ist Ihnen wichtig?');
    await t.tap(find.text('Senden'));
    await t.pumpAndSettle();
    expect(find.textContaining('Bitte warte eine Minute'), findsOneWidget);
    // The text is back in the field.
    expect(t.widget<TextField>(find.byType(TextField)).controller?.text,
        'Was ist Ihnen wichtig?');
  });
}
