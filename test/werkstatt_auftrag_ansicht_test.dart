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
    expect(r.shots.last.vorher, isTrue);
    expect(r.steps.every((s) => s.fertig), isTrue);
    expect(r.wishes.first.erledigt, isTrue);
    expect(r.changes.single.jetzt, contains('wählst du'));
    expect(r.answers.single.antwort, 'Neueste zuerst');

    final broken = GodModeRequest.fromJson({
      'id': 'x',
      'status': 'building',
      'progress': 250,
      'questions': 'kaputt',
      'checks': ['kein', 'objekt'],
      'shots': [7, null, 'a/b.png'],
      'steps': 'kaputt',
      'wishes': [3, null],
      'resume_at': 'nie',
    });
    expect(broken.progress, 100);
    expect(broken.questions, isEmpty);
    expect(broken.checks, isEmpty);
    expect(broken.shots.single.path, 'a/b.png');
    expect(broken.isRunning, isTrue);
    expect(broken.steps, isEmpty);
    expect(broken.wishes, isEmpty);
    expect(broken.resumeAt, isNull);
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

  Future<void> zeige(WidgetTester tester, GodModeRequest r, FakeWerkstattApi api,
      {Duration poll = const Duration(days: 1)}) async {
    tester.view.physicalSize = const Size(900, 4200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_wrap(
        WerkstattAuftragAnsicht(request: r, api: api, pollEvery: poll)));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('a question is answered by tapping or in own words',
      (tester) async {
    final api = FakeWerkstattApi();
    await zeige(tester, werkstattBeispiel('awaiting_answers'), api);
    await tester.tap(find.text('Von A bis Z'));
    await tester.pump();
    await tester.tap(find.text('Freigeben und bauen'));
    await tester.pump();
    expect(api.lastAnswers.first.antwort, 'Von A bis Z');

    await tester.tap(find.text('Etwas anderes'));
    await tester.pump();
    await tester.enterText(
        find.widgetWithText(TextField, 'Deine Antwort').first, 'Ganz zufällig');
    await tester.tap(find.text('Freigeben und bauen'));
    await tester.pump();
    expect(api.lastAnswers.first.antwort, 'Ganz zufällig');
  });

  testWidgets('a big order offers its parts', (tester) async {
    final api = FakeWerkstattApi();
    await zeige(
        tester, werkstattBeispiel('awaiting_answers', gross: true), api);
    expect(find.text('Teil 2: Wahl merken'), findsOneWidget);
    expect(find.text('Alles auf einmal bauen'), findsOneWidget);
    await tester.tap(find.text('In 2 Teilen bauen'));
    await tester.pump();
    expect(api.calls, ['teilen']);
  });

  testWidgets('live diary: plain lines, details on tap, message to Claude',
      (tester) async {
    final r = werkstattBeispiel('building');
    final api = FakeWerkstattApi(next: r, events: werkstattTagebuch());
    await zeige(tester, r, api, poll: const Duration(seconds: 3));

    expect(find.text('SCHRITTE, 1 VON 4 FERTIG'), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
    expect(find.text('Gelesen'), findsOneWidget);
    expect(find.text('Ändert: Bibliothek'), findsOneWidget);
    expect(find.textContaining('.dart'), findsNothing);
    await tester.tap(find.text('Ändert: Bibliothek'));
    await tester.pump();
    expect(find.textContaining('merkliste.dart'), findsOneWidget);

    api.events = [
      ...api.events,
      const WerkstattEreignis(id: 9, kind: 'claude', text: 'Jetzt prüfe ich.'),
    ];
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.text('Jetzt prüfe ich.'), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextField, 'Schreib Claude etwas dazu'), 'Größer');
    await tester.tap(find.byTooltip('Senden'));
    await tester.pump();
    await tester.pump();
    expect(api.calls, ['nachricht']);
    expect(api.lastText, 'Größer');
    expect(find.text('Größer'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('report: changes, wishes, rule and questions afterwards',
      (tester) async {
    final api = FakeWerkstattApi();
    await zeige(
        tester,
        werkstattBeispiel('ready', regel: 'Menüs immer oben rechts.'),
        api);
    expect(find.text('Merkliste lässt sich sortieren'), findsOneWidget);
    expect(find.text('Zu finden: Bibliothek, dann Merkliste'), findsOneWidget);
    expect(find.text('Vorher'), findsWidgets);
    expect(find.textContaining('Nur zum Teil erfüllt.'), findsOneWidget);
    await tester.tap(find.text('Ja, immer so'));
    await tester.pump();
    await tester.enterText(
        find.widgetWithText(TextField, 'Frag Claude etwas dazu'), 'Warum so?');
    await tester.tap(find.byTooltip('Senden'));
    await tester.pump();
    await tester.pump();
    expect(api.calls, ['regel true', 'frage']);
  });

  testWidgets('a pause can be ended early', (tester) async {
    final api = FakeWerkstattApi();
    await zeige(
        tester,
        werkstattBeispiel('paused', mehr: {
          'resume_at': DateTime.now()
              .toUtc()
              .add(const Duration(hours: 1))
              .toIso8601String(),
        }),
        api);
    expect(find.text('Pause'), findsOneWidget);
    await tester.tap(find.text('Jetzt weitermachen'));
    await tester.pump();
    expect(api.calls, ['retry']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('order opened from a notification loads itself', (tester) async {
    final api = FakeWerkstattApi();
    await tester.pumpWidget(MaterialApp(
        theme: ThemeData.dark(),
        home: WerkstattAuftragScreen(id: 'x', api: api)));
    await tester.pump();
    await tester.pump();
    expect(find.text('Der Auftrag konnte nicht geladen werden.'),
        findsOneWidget);
    api.next = werkstattBeispiel('merged');
    await tester.tap(find.text('Nochmal versuchen'));
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.text('Live'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('status words are plain German', () {
    expect(werkstattStatusLabel('paused'), 'Pause');
    expect(werkstattStatusLabel('awaiting_answers'), 'Wartet auf dich');
    expect(werkstattStatusLabel('ready'), 'Vorschau bereit');
    expect(werkstattStatusLabel('merged'), 'Live');
    expect(werkstattStatusLabel('reverted'), 'Rückgängig');
    expect(werkstattStatusLabel('irgendwas'), 'Wartend');
  });
}
