// Pictures of reporting, blocking and removing: comments with their menu, the
// team's question for a reason, the short profile with calls, the list of
// blocked people and the tabs of the community page.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/models/community_post.dart';
import 'package:weltenbibliothek/screens/shared/blocked_people_screen.dart';
import 'package:weltenbibliothek/screens/shared/private_rooms_screen.dart';
import 'package:weltenbibliothek/screens/shared/world_posts_screen.dart';
import 'package:weltenbibliothek/services/chat/private_room_service.dart';
import 'package:weltenbibliothek/services/chat/user_block_service.dart';
import 'package:weltenbibliothek/services/my_role.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/community_actions_bar.dart';
import 'package:weltenbibliothek/widgets/community_safety.dart';
import 'package:weltenbibliothek/widgets/user_quick_profile_sheet.dart';
import 'package:weltenbibliothek/widgets/wb/wb_tabs.dart';

import 'werkstatt/shot.dart';

http.Response _json(http.BaseRequest r, Object body) => http.Response.bytes(
    utf8.encode(jsonEncode(body)), 200,
    request: r, headers: {'content-type': 'application/json; charset=utf-8'});

final _db = MockClient((r) async {
  final table = r.url.path.split('/').last;
  return _json(
      r,
      switch (table) {
        'community_posts' => [
            {
              'id': 'p1',
              'user_id': 'u1',
              'username': 'Lena',
              'content': 'Welche Quellen nutzt ihr für alte Landkarten?',
              'created_at': '2026-12-20T09:00:00Z',
              'likes_count': 4,
              'comments_count': 2,
              'tags': ['Karten'],
            },
          ],
        'community_post_comments' => [
            {
              'id': 'c1',
              'user_id': 'u2',
              'username': 'Ben',
              'content': 'Die Sammlung der Staatsbibliothek ist frei zugänglich.',
            },
            {
              'id': 'c2',
              'user_id': 'u3',
              'username': 'Clara',
              'content': 'Danke, genau das habe ich gesucht!',
            },
          ],
        'profiles' => {
            'id': '00000000-0000-4000-8000-000000000002',
            'display_name': 'Ben',
            'role': 'user',
            'bio': 'Sammelt alte Karten und wandert gern.',
            'xp': 900,
            'world': 'materie',
            'last_seen_at': null,
          },
        _ => const <Object>[],
      });
});

/// Runs [open] once the page stands.
class _After extends StatefulWidget {
  const _After(this.open);
  final void Function(BuildContext) open;
  @override
  State<_After> createState() => _AfterState();
}

class _AfterState extends State<_After> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => widget.open(context));
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(backgroundColor: Color(0xFF0D0B0A));
}

void main() {
  setUpAll(() async {
    await werkstattSetUp();
    await Supabase.initialize(
      url: 'https://example.invalid',
      anonKey: 'test',
      httpClient: _db,
      authOptions: const FlutterAuthClientOptions(
        localStorage: EmptyLocalStorage(),
        detectSessionInUri: false,
      ),
    );
  });

  final post = CommunityPost(
    id: 'p1',
    authorId: 'u1',
    authorUsername: 'Lena',
    content: 'Welche Quellen nutzt ihr für alte Landkarten?',
    createdAt: DateTime(2026, 12, 20),
    likes: 4,
    comments: 2,
    tags: const ['Karten'],
    worldType: WorldType.materie,
  );

  testWidgets('comments and their menu', (tester) async {
    final bar = Scaffold(
      backgroundColor: const Color(0xFF0D0B0A),
      body: SafeArea(
          child: CommunityActionsBar(
              post: post, accent: const Color(0xFF6FB7E9))),
    );
    Future<void> openComments() async {
      await tester.tap(find.byIcon(Icons.mode_comment_outlined));
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await werkstattShot(tester, 'v36_kommentare', bar,
        folder: 'v36',
        open: openComments,
        check: () => expect(find.byTooltip('Mehr'), findsNWidgets(2)));
    await werkstattShot(tester, 'v36_kommentar_menue', bar, folder: 'v36',
        open: () async {
      await openComments();
      await tester.tap(find.byTooltip('Mehr').first);
    }, check: () {
      expect(find.text('Ben blockieren'), findsOneWidget);
      // Members do not see what only the team may do.
      expect(find.text('Als Team entfernen'), findsNothing);
      expect(MyRole.instance.isTeam, isFalse);
    });
  });

  testWidgets('the team gives a reason', (tester) async {
    await werkstattShot(tester, 'v36_entfernen_grund',
        _After((c) => askRemoveReason(c, 'Kommentar')),
        folder: 'v36', open: () async {
      await tester.tap(find.text('Werbung oder Spam'));
    });
  });

  testWidgets('short profile with calls and blocking', (tester) async {
    await werkstattShot(
        tester,
        'v36_kurzprofil',
        _After((c) => UserQuickProfileSheet.show(c,
            username: 'Ben', privateWorld: 'materie', onMention: (_) {})),
        around: (app) => ProviderScope(child: app),
        folder: 'v36', check: () {
      expect(find.text('Anrufen'), findsOneWidget);
      expect(find.text('Blockieren'), findsOneWidget);
    });
  });

  testWidgets('blocked people', (tester) async {
    final service = UserBlockService(
      auth: () async => const {},
      account: () => 'me',
      client: MockClient((r) async => _json(r, {
            'blocks': [
              {'id': '1', 'name': 'Ben'},
              {'id': '2', 'name': 'Clara'},
            ],
          })),
    );
    await werkstattShot(
        tester, 'v36_blockierte', BlockedPeopleScreen(service: service),
        folder: 'v36',
        check: () => expect(find.text('Aufheben'), findsNWidgets(2)));
  });

  testWidgets('private rooms as a tab', (tester) async {
    final rooms = PrivateRoomService(
      auth: () => const {},
      client: MockClient((r) async => _json(
          r,
          r.url.path.endsWith('rooms')
              ? {
                  'me': 'me',
                  'rooms': [
                    {
                      'id': '1',
                      'name': 'Lesekreis',
                      'world': 'materie',
                      'my_role': 'owner',
                      'my_level': 'owner',
                      'is_member': true,
                      'active': true,
                      'last': {
                        'text': 'Bis heute Abend',
                        'type': 'text',
                        'at': '2026-12-20T10:00:00Z'
                      },
                      'members': [
                        {'id': 'me', 'name': 'Ich', 'role': 'owner'},
                        {'id': 'b', 'name': 'Ben', 'role': 'member'},
                      ],
                    },
                  ],
                }
              : {'invitations': <Object>[]})),
    );
    await werkstattShot(
      tester,
      'v36_reiter_privat',
      Scaffold(
        backgroundColor: const Color(0xFF0D0B0A),
        body: SafeArea(
          child: WBTabbedView(
            world: WBWorld.materie,
            labels: const ['Chat', 'Beiträge', 'Privat'],
            pages: [
              const WorldPostsScreen(world: WBWorld.materie),
              const WorldPostsScreen(world: WBWorld.materie),
              PrivateRoomsScreen(
                  world: 'materie', embedded: true, service: rooms),
            ],
          ),
        ),
      ),
      folder: 'v36',
      open: () async {
        await tester.tap(find.text('Privat'));
        for (var i = 0; i < 4; i++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 100)));
          await tester.pump(const Duration(milliseconds: 300));
        }
      },
      check: () => expect(find.text('Lesekreis'), findsOneWidget),
    );
  });
}
