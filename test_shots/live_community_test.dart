// Preview of the community panel: goal, loyalty and leaderboard.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/live_community_service.dart';
import 'package:weltenbibliothek/widgets/live/live_community_panels.dart';
import 'package:weltenbibliothek/widgets/live/live_tools_panels.dart';

import 'werkstatt/shot.dart';

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('live community', (tester) async {
    final c = LiveCommunityService.detached()..leaderOf = () => 'me';
    c.previewAs('me', 'energie', minutes: 85);
    c.applyForTest(
        {'kind': 'goal', 'target': 100, 'text': 'Gemeinsam 100 Herzen für die Meditation'},
        'me');
    for (var i = 0; i < 64; i++) {
      c.noteReaction(i.isEven ? 'anna' : 'ben');
    }
    c.noteQuestion('me');
    c.noteQuizAnswer('me', right: true);
    c.applyForTest({'kind': 'level', 'rank': 3}, 'anna');
    await werkstattShot(
        tester,
        'live_mitmachen',
        Scaffold(
          backgroundColor: const Color(0xFF0D0B0A),
          body: SafeArea(
            child: LivePanelFrame(
              world: 'energie',
              icon: Icons.leaderboard_rounded,
              title: 'Mitmachen',
              child: LiveCommunityPanel(community: c, world: 'energie'),
            ),
          ),
        ),
        folder: 'live');
  });
}
