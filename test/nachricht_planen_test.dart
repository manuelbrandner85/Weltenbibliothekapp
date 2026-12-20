import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/cloudflare_api_service.dart';
import 'package:weltenbibliothek/services/geplante_nachrichten.dart';
import 'package:weltenbibliothek/widgets/chat/nachricht_planen.dart';

void main() {
  test('the time reads like a person would say it', () {
    final n = DateTime(2026, 12, 20, 9);
    expect(planZeit(DateTime(2026, 12, 20, 18, 5), n), 'Heute, 18:05');
    expect(planZeit(DateTime(2026, 12, 21, 7), n), 'Morgen, 07:00');
    expect(planZeit(DateTime(2026, 12, 24, 18), n), '24.12., 18:00');
  });

  testWidgets('a refusal keeps the text, a planned one can be taken back',
      (tester) async {
    final weg = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PlanenBlatt(
          text: 'Bis später',
          farbe: Colors.blue,
          planen: (_) async => throw const ChatSendRefused('Zu viele.', 400),
          laden: () async =>
              [GeplanteNachricht('a', 'Guten Morgen', DateTime.now())],
          loeschen: (id) async => weg.add(id),
        ),
      ),
    ));
    await tester.pump();
    await tester.tap(find.text('In 1 Stunde'));
    await tester.pump();
    expect(find.text('Zu viele.'), findsOneWidget);
    await tester.tap(find.byTooltip('Nicht senden'));
    await tester.pump();
    expect(weg, ['a']);
    expect(find.text('Guten Morgen'), findsNothing);
  });
}
