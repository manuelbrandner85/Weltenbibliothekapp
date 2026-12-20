import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/shared/livekit_group_call_screen.dart'
    show LiveControlBarPreview, LiveMorePreview;
import 'package:weltenbibliothek/widgets/live/live_more_sheet.dart';

LiveHint? _hint({
  int people = 5,
  bool hand = false,
  bool mic = true,
  bool leads = false,
  bool invite = true,
  String poll = '',
  Set<String> away = const {},
}) =>
    liveHint(
      people: people,
      handRaised: hand,
      micOn: mic,
      leads: leads,
      mayInvite: invite,
      openPoll: poll,
      putAway: away,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('one hint, the most useful first', () {
    expect(_hint(), isNull);
    expect(_hint(people: 1)!.kind, LiveHintKind.alone);
    expect(_hint(people: 1, invite: false), isNull);
    expect(_hint(mic: false)!.kind, LiveHintKind.raiseHand);
    expect(_hint(mic: false, leads: true), isNull);
    expect(_hint(people: 2, mic: false), isNull);
    expect(_hint(mic: false, poll: 'Wann?')!.kind, LiveHintKind.poll);
    expect(_hint(mic: false, hand: true, poll: 'Wann?')!.kind,
        LiveHintKind.handUp);
  });

  test('a hint put away stays away, a new poll shows again', () {
    final first = _hint(poll: 'Wann?')!;
    expect(_hint(poll: 'Wann?', away: {first.key}), isNull);
    expect(_hint(poll: 'Wo?', away: {first.key})!.text, 'Umfrage: Wo?');
  });

  test('the last three, without doubles', () async {
    for (final id in ['quiz', 'klang', 'quiz', 'tafel', 'ki']) {
      await rememberLiveAction(id);
    }
    expect(await loadRecentLiveActions(), ['ki', 'tafel', 'quiz']);
  });

  testWidgets('five buttons at the bottom', (tester) async {
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: LiveControlBarPreview())));
    for (final t in ['Chat', 'Mehr', 'Auflegen']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.text('Umfrage'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final world in ['materie', 'energie', 'vorhang', 'ursprung']) {
    testWidgets('every tool of $world is still there', (tester) async {
      tester.view.physicalSize = const Size(400, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: LiveMorePreview(world: world)));
      await tester.pumpAndSettle();
      for (final t in ['Hand heben', 'Bild zeigen', 'Umfrage', 'Einladen']) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      final groups = {
        'Gemeinsam machen': [
          'Fragerunde', 'Live-Quiz', 'Mitmachen', 'Gemeinsame Tafel', //
          'KI-Hilfe', 'Rundgang',
          world == 'ursprung' ? 'Quantenphysik ansehen' : 'Gemeinsam lesen',
        ],
        'Zeigen und einladen': [
          'Leute und Handzeichen', 'Bildschirm teilen', //
          'Zusammen Video schauen',
        ],
        'Bild und Untertitel': [
          'Kamera: Zoom und Licht', 'Untertitel', 'Untertitel ansehen', //
        ],
        'Ton und Klang': ['Nur Ton', 'Klang'],
      };
      for (final g in groups.entries) {
        await tester.tap(find.text(g.key));
        await tester.pumpAndSettle();
        for (final t in g.value) {
          expect(find.text(t), findsOneWidget, reason: '$world: $t');
        }
        await tester.tap(find.byTooltip('Zurück'));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
