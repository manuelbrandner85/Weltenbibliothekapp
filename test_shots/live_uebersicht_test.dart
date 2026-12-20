// The tidied live: five buttons, one hint, one sheet, slim line in the chat.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/livekit_group_call_screen.dart'
    show LiveControlBarPreview, LiveMorePreview, liveTopBarPreview;
import 'package:weltenbibliothek/widgets/live/live_more_sheet.dart';
import 'package:weltenbibliothek/widgets/live/live_stream_header.dart';

import 'werkstatt/shot.dart';

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('room with a hint', (tester) async {
    await werkstattShot(
        tester,
        'live_neu_raum',
        Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Column(children: [
              liveTopBarPreview('energie', onModeration: () {}),
              Expanded(
                child: Image.asset('assets/live/room_energie.webp',
                    fit: BoxFit.cover, width: double.infinity),
              ),
              LiveHintBar(
                hint: const LiveHint(LiveHintKind.raiseHand,
                    'Möchtest du etwas sagen?', 'Hand heben'),
                world: 'energie',
                onTap: () {},
                onPutAway: () {},
              ),
              const LiveControlBarPreview(),
            ]),
          ),
        ),
        folder: '');
  });

  testWidgets('sheet', (tester) async {
    await werkstattShot(tester, 'live_neu_mehr', const LiveMorePreview(),
        folder: '');
    await werkstattShot(
        tester, 'live_neu_gruppe', const LiveMorePreview(world: 'vorhang'),
        folder: '', open: () async {
      await tester.tap(find.text('Gemeinsam machen'));
    });
  });

  testWidgets('head of the chat while writing', (tester) async {
    Widget head(bool compact, List<String> present) => LiveStreamHeader(
          world: 'materie',
          accent: const Color(0xFF5BA8FF),
          present: present,
          next: null,
          now: DateTime(2026, 12, 20),
          compact: compact,
          onJoin: () {},
          onDates: () {},
        );
    await werkstattShot(
        tester,
        'live_neu_chatkopf',
        Scaffold(
          body: SafeArea(
            child: Column(children: [
              head(false, const []),
              const SizedBox(height: 24),
              head(true, const []),
              const SizedBox(height: 24),
              head(true, const ['Mara', 'Jonas']),
            ]),
          ),
        ),
        height: 1200,
        folder: '');
  });
}
