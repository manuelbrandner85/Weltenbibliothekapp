// Preview of the show tools: banners on stage, questions and quiz panels.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/live_show_service.dart';
import 'package:weltenbibliothek/widgets/live/live_show_panels.dart';
import 'package:weltenbibliothek/widgets/live/live_tools_panels.dart';

import 'werkstatt/shot.dart';

LiveShowService _demo({required bool lead}) {
  final s = LiveShowService.detached()..leaderOf = () => lead ? 'me' : 'lea';
  s.previewAs('me', 'vorhang');
  s.applyForTest({'kind': 'q_ask', 'id': 'a', 'text': 'Gibt es Belege für die Geister von Poveglia?'},
      'anna', 'Anna', nowMs: 1);
  s.applyForTest({'kind': 'q_ask', 'id': 'b', 'text': 'Warum ist die Insel heute gesperrt?'},
      'ben', 'Ben', nowMs: 2);
  s.applyForTest({'kind': 'q_show', 'text': 'Gibt es Belege für die Geister von Poveglia?', 'name': 'Anna', 'key': 'anna|a'},
      lead ? 'me' : 'lea', 'Lea');
  s.applyForTest({'kind': 'pin', 'text': 'Thema heute: Spukorte Europas'}, lead ? 'me' : 'lea', 'Lea');
  return s;
}

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('live show questions', (tester) async {
    final s = _demo(lead: true);
    await werkstattShot(
        tester,
        'live_fragerunde',
        Scaffold(
          backgroundColor: const Color(0xFF0D0B0A),
          body: SafeArea(
            child: Column(children: [
              LiveShowOverlay(show: s, world: 'vorhang', onOpenQuiz: () {}),
              Expanded(
                child: LivePanelFrame(
                  world: 'vorhang',
                  icon: Icons.forum_rounded,
                  title: 'Fragerunde',
                  child: LiveQuestionsPanel(show: s, world: 'vorhang'),
                ),
              ),
            ]),
          ),
        ),
        folder: 'live');
  });

  testWidgets('live show quiz', (tester) async {
    final s = _demo(lead: false);
    s.applyForTest({
      'kind': 'quiz',
      'id': 'z',
      'q': 'In welcher Stadt liegt die Insel Poveglia?',
      'options': ['Venedig', 'Neapel', 'Triest'],
      'ends': DateTime.now().millisecondsSinceEpoch + 60000,
    }, 'lea', 'Lea');
    s.applyForTest({'kind': 'quiz_ans', 'id': 'z', 'option': 0}, 'me', 'Du');
    s.applyForTest({'kind': 'quiz_ans', 'id': 'z', 'option': 1}, 'ben', 'Ben');
    s.applyForTest({'kind': 'quiz_reveal', 'id': 'z', 'correct': 0}, 'lea', 'Lea');
    await werkstattShot(
        tester,
        'live_quiz',
        Scaffold(
          backgroundColor: const Color(0xFF0D0B0A),
          body: SafeArea(
            child: LivePanelFrame(
              world: 'vorhang',
              icon: Icons.emoji_events_rounded,
              title: 'Live-Quiz',
              child: LiveQuizPanel(show: s, world: 'vorhang'),
            ),
          ),
        ),
        folder: 'live');
  });
}
