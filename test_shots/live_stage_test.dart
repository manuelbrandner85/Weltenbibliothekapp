// Preview of the stage tools: circle stage in a talk show, control room,
// on-stage cards, guided tour, shared board and AI helper.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/live_stage.dart';
import 'package:weltenbibliothek/services/live_stage_service.dart';
import 'package:weltenbibliothek/services/live_tools.dart' show LivePerson;
import 'package:weltenbibliothek/services/live_transcript.dart';
import 'package:weltenbibliothek/widgets/live/live_assist_panel.dart';
import 'package:weltenbibliothek/widgets/live/live_circle_stage.dart';
import 'package:weltenbibliothek/widgets/live/live_stage_panels.dart';
import 'package:weltenbibliothek/widgets/live/live_tools_panels.dart';
import 'package:weltenbibliothek/widgets/live/live_whiteboard.dart';
import 'package:weltenbibliothek/widgets/live/wb_call_avatar.dart';

import 'seiten_bilder.dart';
import 'werkstatt/shot.dart';

const _names = [
  'Leitung Mara', 'Jonas', 'Elif', 'Theo', 'Lena', 'Ben', 'Sofia', 'Karl',
  'Ida', 'Noah', 'Emma', 'Paul', 'Mia', 'Finn',
];

LiveStageService _stage(String world, {bool lead = true}) {
  final s = LiveStageService.detached()
    ..leaderOf = (() => 'p0')
    ..nameOf = ((id) => _names[int.parse(id.substring(1))]);
  s.previewAs(lead ? 'p0' : 'p5', world,
      metadata: jsonEncode({
        'mode': 'talk',
        'topic': 'Spukorte in Europa',
        'guests': ['p1', 'p2', 'p3'],
      }));
  s.previewEgress(true);
  return s;
}

Widget _room(String world, Widget child) => Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/live/room_$world.webp', fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.35),
                Colors.black.withValues(alpha: 0.72),
              ],
            ),
          ),
        ),
        SafeArea(child: child),
      ]),
    );

Widget _panel(String world, IconData icon, String title, Widget child) =>
    Scaffold(
      backgroundColor: const Color(0xFF0D0B0A),
      body: SafeArea(
        child: LivePanelFrame(
            world: world, icon: icon, title: title, child: child),
      ),
    );

void main() {
  setUpAll(() async {
    await werkstattSetUp();
    bilderOrdner();
    seitenBilderHin(const ['energie/lichtkreis/erde_nacht.webp']);
  });

  testWidgets('live circle stage', (tester) async {
    for (final world in ['vorhang', 'energie']) {
      final s = _stage(world);
      s.applyForTest({'kind': 'thanks', 'to': 'p1', 'gesture': 'licht'}, 'p6');
      final seats = [
        for (var i = 0; i < _names.length; i++)
          StageSeat(
            identity: 'p$i',
            name: _names[i],
            face: Image.asset(
                wbCallFigureAsset(world, (i % 16) + 1),
                fit: BoxFit.cover),
            onStage: i <= 3,
            isLeader: i == 0,
            isLocal: i == 5,
            speaking: i == 0 || i == 2,
            level: i == 0 ? 0.8 : 0.4,
            micOn: i <= 3,
            hand: i == 7,
            weak: i == 9,
            thanks: s.thanksFor('p$i'),
          ),
      ];
      await werkstattShot(
          tester,
          'live_buehne_$world',
          _room(
              world,
              Column(children: [
                LiveStageStrip(stage: s, world: world),
                LiveStageCards(stage: s, world: world, onFollow: (_) {}),
                Expanded(
                  child: LiveCircleStage(
                      seats: seats, world: world, focus: 'p0'),
                ),
              ])),
          folder: 'live');
    }
  });

  testWidgets('live control room and cards', (tester) async {
    final s = _stage('materie');
    s.applyForTest({
      'kind': 'fact',
      'claim': 'Freimaurer steuern die Weltpolitik',
      'summary': '3 Prüfungen widersprechen, 0 stützen die Aussage',
      'publisher': 'Correctiv',
      'verdict': 'Falsch',
      'url': 'https://correctiv.org/faktencheck/',
    }, 'p0');
    s.applyForTest({'kind': 'forward', 'world': 'ursprung'}, 'p0');
    await werkstattShot(
        tester,
        'live_regieraum',
        _panel(
            'materie',
            Icons.tune_rounded,
            'Regieraum',
            LiveControlRoom(
              stage: s,
              world: 'materie',
              people: [
                for (var i = 1; i < 8; i++)
                  LivePerson(
                      identity: 'p$i',
                      name: _names[i],
                      joinedAtMs: i,
                      handUp: i == 6),
              ],
              health: const LiveHealth(
                  ownGrade: 'gut',
                  weakCount: 1,
                  people: 14,
                  audioOnly: false,
                  reconnects: 0),
            )),
        folder: 'live');
    await werkstattShot(
        tester,
        'live_einblendungen',
        _room('materie',
            LiveStageCards(stage: s, world: 'materie', onFollow: (_) {})),
        folder: 'live');
  });

  testWidgets('live tour, board and AI helper', (tester) async {
    final s = _stage('ursprung');
    final tour = liveTours.firstWhere((t) => t.id == 'mythen');
    s.applyForTest({'kind': 'tour', 'tour': tour.id, 'index': 0}, 'p0');
    await werkstattShot(
        tester,
        'live_rundgang',
        _panel('ursprung', Icons.map_rounded, 'Rundgang',
            LiveTourPanel(stage: s, world: 'ursprung')),
        folder: 'live');

    final b = _stage('energie');
    var n = 0;
    void line(String by, int color, List<double> pts) => b.applyForTest(
        BoardStroke(id: 'l${n++}', by: by, color: color, width: 5, points: pts)
            .toWire(),
        by);
    line('p0', 0, [0.1, 0.5, 0.3, 0.2, 0.5, 0.5, 0.7, 0.2, 0.9, 0.5]);
    line('p1', 1, [0.2, 0.8, 0.5, 0.65, 0.8, 0.8]);
    line('p2', 2, [0.5, 0.1, 0.5, 0.9]);
    await werkstattShot(
        tester,
        'live_tafel',
        _panel('energie', Icons.draw, 'Gemeinsame Tafel',
            LiveWhiteboard(stage: b, world: 'energie')),
        folder: 'live');

    final t = LiveTranscript();
    t.add('p0', 'Mara', 'Heute geht es um alte Sagen aus dem Harz.',
        DateTime(2026, 12, 19, 20, 1));
    t.add('p1', 'Jonas', 'Die Teufelsmauer ist eigentlich harter Sandstein.',
        DateTime(2026, 12, 19, 20, 2));
    await werkstattShot(
        tester,
        'live_ki_hilfe',
        _panel('vorhang', Icons.smart_toy_rounded, 'KI-Hilfe',
            LiveAssistPanel(transcript: t, world: 'vorhang')),
        folder: 'live');
  });
}
