// Preview of the role badges: crown for the owner (root admin), shield for
// admins, scales for moderators, quill for the editorial team, nothing for
// members. In the shared world chat, on the live stage, in the people and
// control-room lists and in a call. Roles are seeded into the lookup cache,
// no backend. Writes build/shots/rollen/*.png.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/screens/calls/call_screen.dart';
import 'package:weltenbibliothek/screens/shared/welt_live_chat_screen.dart';
import 'package:weltenbibliothek/services/calls/call_session.dart';
import 'package:weltenbibliothek/services/live_stage_service.dart';
import 'package:weltenbibliothek/services/live_tools.dart' show LivePerson;
import 'package:weltenbibliothek/services/live_tools_service.dart';
import 'package:weltenbibliothek/services/role_lookup_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/live/live_circle_stage.dart';
import 'package:weltenbibliothek/widgets/live/live_stage_panels.dart';
import 'package:weltenbibliothek/widgets/live/live_tools_panels.dart';
import 'package:weltenbibliothek/widgets/live/wb_call_avatar.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

const _root = '0b7e1c52-6a43-4d2e-9f11-3c5d8a7e2b01';
const _admin = '1c2d3e4f-5a6b-4c7d-8e9f-0a1b2c3d4e5f';
const _mod = '2d3e4f5a-6b7c-4d8e-9f0a-1b2c3d4e5f60';
const _editor = '3e4f5a6b-7c8d-4e9f-8a1b-2c3d4e5f6071';
const _member = '4f5a6b7c-8d9e-4f0a-9b2c-3d4e5f607182';

const _people = [
  ['Weltenbibliothek', _root],
  ['Sarah Admin', _admin],
  ['Jonas', _mod],
  ['Elif Redaktion', _editor],
  ['Lena', _member],
];

List<Map<String, dynamic>> _messages() {
  final start = DateTime.now().subtract(const Duration(minutes: 12));
  String t(int m) => start.add(Duration(minutes: m)).toIso8601String();
  const texts = [
    'Willkommen im Chat! Heute Abend gibt es ein Live zum Thema Bibliothek.',
    'Bitte bleibt freundlich, dann macht es allen Spaß.',
    'Ich passe heute auf den Raum auf. Fragen gern an mich.',
    'Der neue Artikel zur Quelle ist jetzt online.',
    'Danke, ich bin dabei!',
  ];
  return [
    for (var i = 0; i < _people.length; i++)
      {
        'id': 'r$i',
        'username': _people[i][0],
        'user_id': _people[i][1],
        'message': texts[i],
        'created_at': t(i * 2),
      },
    {
      'id': 'r9',
      'username': 'Ich',
      'user_id': 'me',
      'message': 'Super, bis gleich.',
      'created_at': t(11),
    },
  ];
}

void _seed() => RoleLookupService.instance.seed({
      _root: 'root_admin',
      _admin: 'admin',
      _mod: 'moderator',
      _editor: 'content_editor',
      _member: 'user',
    });

Widget _room(String world, Widget child) => Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        Image.asset('assets/live/room_$world.webp', fit: BoxFit.cover),
        ColoredBox(color: Colors.black.withValues(alpha: 0.5)),
        SafeArea(child: child),
      ]),
    );

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  setUp(_seed);

  for (final world in const [WBWorld.materie, WBWorld.vorhang]) {
    testWidgets('chat with role badges in ${world.name}', (tester) async {
      await werkstattShot(
        tester,
        'rollen_chat_${world.name}',
        WeltLiveChatScreen(
          world: world,
          preview: WeltLiveChatPreview(
            messages: _messages(),
            username: 'Ich',
            userId: 'me',
          ),
        ),
        folder: 'rollen',
      );
    });
  }

  testWidgets('live stage with role badges', (tester) async {
    const world = 'energie';
    final seats = [
      for (var i = 0; i < _people.length; i++)
        StageSeat(
          identity: _people[i][1],
          name: _people[i][0],
          face: Image.asset(wbCallFigureAsset(world, (i * 3 % 16) + 1),
              fit: BoxFit.cover),
          onStage: i <= 2,
          isLeader: i == 0,
          speaking: i == 0,
          level: 0.7,
          micOn: i <= 2,
        ),
      // A guest: never a badge, whatever the name says.
      StageSeat(
        identity: 'guest-5f2a9c',
        name: 'Admin (Gast)',
        face: Image.asset(wbCallFigureAsset(world, 13), fit: BoxFit.cover),
      ),
    ];
    await werkstattShot(
      tester,
      'rollen_live_buehne',
      _room(world,
          LiveCircleStage(seats: seats, world: world, focus: _people[0][1])),
      folder: 'rollen',
    );
  });

  testWidgets('people list and control room with role badges',
      (tester) async {
    final people = [
      for (var i = 0; i < _people.length; i++)
        LivePerson(
          identity: _people[i][1],
          name: _people[i][0],
          joinedAtMs: i,
          handUp: i == 3 || i == 4,
          handAtMs: i == 3 ? 10 : (i == 4 ? 20 : null),
        ),
    ];
    final tools = LiveToolsService.detached()
      ..preview(people: people, me: _member);
    await werkstattShot(
      tester,
      'rollen_live_leute',
      Scaffold(
        backgroundColor: const Color(0xFF0D0B0A),
        body: SafeArea(
          child: LivePanelFrame(
            world: 'materie',
            icon: Icons.people_rounded,
            title: 'Leute und Handzeichen',
            child: LivePeopleList(
              tools: tools,
              world: 'materie',
              volumeOf: (_) => 1.0,
              onVolume: (_, __) {},
            ),
          ),
        ),
      ),
      folder: 'rollen',
    );

    final stage = LiveStageService.detached()
      ..leaderOf = (() => _root)
      ..nameOf = ((id) => _people
          .firstWhere((p) => p[1] == id, orElse: () => const ['Mitglied', ''])[0]);
    stage.previewAs(_root, 'materie',
        metadata: jsonEncode({
          'mode': 'talk',
          'topic': 'Fragen an das Team',
          'guests': [_admin],
        }));
    await werkstattShot(
      tester,
      'rollen_live_regieraum',
      Scaffold(
        backgroundColor: const Color(0xFF0D0B0A),
        body: SafeArea(
          child: LivePanelFrame(
            world: 'materie',
            icon: Icons.tune_rounded,
            title: 'Regieraum',
            child: LiveControlRoom(
              stage: stage,
              world: 'materie',
              people: people,
              health: const LiveHealth(
                  ownGrade: 'gut',
                  weakCount: 0,
                  people: 5,
                  audioOnly: false,
                  reconnects: 0),
            ),
          ),
        ),
      ),
      folder: 'rollen',
    );
  });

  testWidgets('call with the owner and a group call', (tester) async {
    await werkstattShot(
      tester,
      'rollen_anruf',
      const CallStageView(
        data: CallStageData(
          title: 'Weltenbibliothek',
          peerId: _root,
          status: '02:14',
          phase: CallPhase.talking,
        ),
      ),
      folder: 'rollen',
    );
    await werkstattShot(
      tester,
      'rollen_anruf_gruppe',
      const CallStageView(
        data: CallStageData(
          title: 'Team-Runde',
          status: '08:40',
          phase: CallPhase.talking,
          tiles: [
            CallTileData(name: 'Sarah Admin', userId: _admin, speaking: true),
            CallTileData(name: 'Jonas', userId: _mod),
            CallTileData(name: 'Lena', userId: _member),
          ],
        ),
      ),
      folder: 'rollen',
    );
  });
}
