// Preview pictures for order 470: the live head in two worlds and the new
// panels of the live room (votes, fact check, breathing, subtitles).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/config/wb_design.dart';
import 'package:weltenbibliothek/services/live_schedule_service.dart';
import 'package:weltenbibliothek/services/live_tools_service.dart';
import 'package:weltenbibliothek/services/live_transcript.dart';
import 'package:weltenbibliothek/widgets/live/live_stream_header.dart';
import 'package:weltenbibliothek/widgets/live/live_tools_panels.dart';
import 'package:weltenbibliothek/widgets/live/live_world_panels.dart';

import 'shot.dart';

Widget _page(String world, Widget child) => Scaffold(
      backgroundColor: WbDesign.surface(world),
      body: SafeArea(child: child),
    );

Widget _panel(String world, IconData icon, String title, Widget child) => _page(
      world,
      Padding(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          height: 640,
          child: LivePanelFrame(
            world: world,
            icon: icon,
            title: title,
            onClose: () {},
            child: child,
          ),
        ),
      ),
    );

Widget _head(String world, List<String> present, DateTime when) {
  final now = DateTime.now();
  return LiveStreamHeader(
    world: world,
    accent: WbDesign.accent(world),
    present: present,
    next: LiveSchedule(
      id: '1',
      when: when,
      topic: 'Gespräch am Abend',
      by: 'Anna',
      mine: false,
    ),
    now: now,
    onJoin: () {},
    onDates: () {},
    onReplays: () {},
  );
}

void main() {
  setUpAll(() => werkstattSetUp());

  testWidgets('live head in all four worlds', (tester) async {
    final now = DateTime.now();
    await werkstattShot(
      tester,
      'auftrag_470_live_kopf',
      _page(
        'materie',
        ListView(
          children: [
            _head('materie', const [],
                now.add(const Duration(hours: 2, minutes: 15))),
            const SizedBox(height: 12),
            _head('energie', const ['Anna', 'Ben', 'Clara', 'David'],
                now.add(const Duration(minutes: 30))),
            const SizedBox(height: 12),
            _head('vorhang', const [], now.add(const Duration(minutes: 45))),
            const SizedBox(height: 12),
            _head('ursprung', const ['Mira'], now.add(const Duration(days: 2))),
          ],
        ),
      ),
    );
  });

  testWidgets('votes in every world', (tester) async {
    final tools = LiveToolsService.detached();
    await werkstattShot(
      tester,
      'auftrag_470_umfrage',
      _panel('vorhang', Icons.how_to_vote_outlined, 'Umfragen',
          LiveBoardPanel(tools: tools, world: 'vorhang', sources: false)),
    );
  });

  testWidgets('fact check in Materie', (tester) async {
    await werkstattShot(
      tester,
      'auftrag_470_faktencheck',
      _panel('materie', Icons.fact_check_rounded, 'Faktencheck',
          const LiveFactPanel()),
    );
  });

  testWidgets('breathing together in Energie', (tester) async {
    await werkstattShot(
      tester,
      'auftrag_470_atmen',
      _panel(
        'energie',
        Icons.self_improvement_rounded,
        'Gemeinsam atmen',
        LiveBreathPanel(
          world: 'energie',
          heilOn: true,
          heilHz: 432,
          onSelectHz: (_) async {},
          onStopHz: () async {},
        ),
      ),
    );
  });

  testWidgets('subtitles of the talk', (tester) async {
    final now = DateTime.now();
    final t = LiveTranscript()
      ..add('me', 'Anna', 'Guten Abend, schön dass ihr da seid.', now)
      ..add('ben', 'Ben', 'Heute reden wir über alte Karten.', now)
      ..add('me', 'Anna', 'Wer hat eine Quelle dazu mitgebracht?', now);
    await werkstattShot(
      tester,
      'auftrag_470_untertitel',
      _panel(
        'ursprung',
        Icons.closed_caption_rounded,
        'Untertitel',
        LiveTranscriptPanel(
          world: 'ursprung',
          transcript: t,
          localIdentity: 'me',
          canLead: true,
          share: (_, __) async {},
        ),
      ),
    );
  });
}
