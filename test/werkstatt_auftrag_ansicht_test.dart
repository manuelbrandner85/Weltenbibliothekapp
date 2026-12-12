import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/godmode_service.dart';
import 'package:weltenbibliothek/widgets/werkstatt/werkstatt_auftrag_ansicht.dart';

import '../test_shots/werkstatt/fake_api.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(body: child),
    );

void main() {
  test('order rows read plan, questions, checks and pictures', () {
    final r = werkstattBeispiel('ready');
    expect(r.isReady, isTrue);
    expect(r.isRunning, isFalse);
    expect(r.progress, 100);
    expect(r.checks.length, 8);
    expect(r.checks.where((c) => c.ok).length, 6);
    expect(r.checks.where((c) => c.skipped).length, 2);
    expect(r.shots.first.path, '412/shots/1/merkliste.png');
    expect(r.answers.single.antwort, 'Neueste zuerst');

    final broken = GodModeRequest.fromJson({
      'id': 'x',
      'status': 'building',
      'progress': 250,
      'questions': 'kaputt',
      'checks': ['kein', 'objekt'],
      'shots': [7, null, 'a/b.png'],
    });
    expect(broken.progress, 100);
    expect(broken.questions, isEmpty);
    expect(broken.checks, isEmpty);
    expect(broken.shots.single.path, 'a/b.png');
    expect(broken.isRunning, isTrue);
  });

  testWidgets('plan approval sends the suggested answers', (tester) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = FakeWerkstattApi();
    await tester.pumpWidget(_wrap(WerkstattAuftragAnsicht(
      request: werkstattBeispiel('awaiting_answers'),
      api: api,
      pollEvery: const Duration(days: 1),
    )));
    await tester.pump();

    expect(find.text('15 %'), findsOneWidget);
    expect(find.text('Neueste zuerst'), findsOneWidget);
    expect(find.text('Ja, klein und dezent'), findsOneWidget);

    final second = find.widgetWithText(TextField, 'Ja, klein und dezent');
    await tester.ensureVisible(second);
    await tester.pump();
    await tester.enterText(second, 'Nein');
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Freigeben und bauen'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Freigeben und bauen'));
    await tester.pump();

    expect(api.calls, ['answer']);
    expect(api.lastAnswers.length, 2);
    expect(api.lastAnswers[0].antwort, 'Neueste zuerst');
    expect(api.lastAnswers[1].antwort, 'Nein');
  });

  testWidgets('go-live asks first and then merges', (tester) async {
    final api = FakeWerkstattApi();
    await tester.pumpWidget(_wrap(WerkstattAuftragAnsicht(
      request: werkstattBeispiel('ready'),
      api: api,
      pollEvery: const Duration(days: 1),
    )));
    await tester.pump();

    expect(find.text('Vorschau bereit'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Live bringen'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Live bringen'));
    await tester.pumpAndSettle();
    expect(find.text('Live bringen?'), findsOneWidget);
    expect(api.calls, isEmpty);

    await tester.tap(find.widgetWithText(FilledButton, 'Live bringen').last);
    await tester.pumpAndSettle();
    expect(api.calls, ['live']);
  });

  testWidgets('running order can be cancelled, live order reverted',
      (tester) async {
    final api = FakeWerkstattApi();
    await tester.pumpWidget(_wrap(WerkstattAuftragAnsicht(
      request: werkstattBeispiel('building'),
      api: api,
      pollEvery: const Duration(days: 1),
    )));
    await tester.pump();
    expect(find.text('Live bringen'), findsNothing);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Abbrechen'));
    await tester.pumpAndSettle();
    expect(api.calls, ['cancel']);

    await tester.pumpWidget(_wrap(WerkstattAuftragAnsicht(
      key: const ValueKey('live'),
      request: werkstattBeispiel('merged'),
      api: api,
      pollEvery: const Duration(days: 1),
    )));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Rückgängig machen'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Rückgängig machen'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Rückgängig'));
    await tester.pumpAndSettle();
    expect(api.calls, ['cancel', 'revert']);
  });

  test('status words are plain German', () {
    expect(werkstattStatusLabel('awaiting_answers'), 'Wartet auf dich');
    expect(werkstattStatusLabel('ready'), 'Vorschau bereit');
    expect(werkstattStatusLabel('merged'), 'Live');
    expect(werkstattStatusLabel('reverted'), 'Rückgängig');
    expect(werkstattStatusLabel('irgendwas'), 'Wartend');
  });
}
