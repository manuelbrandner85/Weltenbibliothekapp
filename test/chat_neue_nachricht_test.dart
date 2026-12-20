// A sent message is on screen at once, also with the keyboard open, and a
// page loaded in between never takes it away again.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/shared/private_rooms_screen.dart';
import 'package:weltenbibliothek/services/chat/chat_merge.dart';
import 'package:weltenbibliothek/services/chat/private_room_service.dart';
import 'package:weltenbibliothek/widgets/chat/chat_scroll.dart';

Map<String, dynamic> _m(String id, String at, [String text = 'x']) =>
    {'id': id, 'message': text, 'created_at': at};

const _room = {
  'id': 'r',
  'name': 'Lesekreis',
  'world': 'vorhang',
  'my_role': 'owner',
  'my_level': 'owner',
  'is_member': true,
  'active': true,
  'members': [
    {'id': 'me', 'name': 'Anna', 'role': 'owner', 'level': 'owner'},
  ],
};

Map<String, dynamic> _msg(String id, String text) => {
      'id': id,
      'user_id': 'me',
      'username': 'Anna',
      'content': text,
      'message': text,
      'message_type': 'text',
      'created_at': '2026-12-20T10:00:00Z',
    };

void main() {
  final now = DateTime.utc(2026, 12, 20, 12);

  group('mergeChatMessages', () {
    test('keeps a message sent while the page was loading', () {
      final r = mergeChatMessages(
        [
          _m('1', '2026-12-20T11:00:00Z'),
          _m('2', '2026-12-20T11:59:55Z'),
        ],
        [_m('1', '2026-12-20T11:00:00Z')],
        limit: 50,
        now: now,
      );
      expect(r.map((m) => m['id']), ['1', '2']);
    });

    test('adds missed messages, drops deleted ones, keeps reactions', () {
      final r = mergeChatMessages(
        [
          {
            ..._m('1', '2026-12-20T11:00:00Z'),
            'reactions': {
              'a': ['b']
            }
          },
          _m('2', '2026-12-20T11:10:00Z'),
        ],
        [
          _m('1', '2026-12-20T11:00:00Z', 'neu'),
          _m('3', '2026-12-20T11:20:00Z'),
        ],
        limit: 50,
        now: now,
      );
      expect(r.map((m) => m['id']), ['1', '3']);
      expect(r.first['reactions'], isNotNull);
      expect(r.first['message'], 'neu');
    });

    test('keeps older pages and waiting messages', () {
      final r = mergeChatMessages(
        [
          _m('0', '2026-12-20T09:00:00Z'),
          _m('1', '2026-12-20T11:00:00Z'),
          {..._m('pending_7', '2026-12-20T11:30:00Z'), 'is_pending': true},
        ],
        [_m('1', '2026-12-20T11:00:00Z'), _m('2', '2026-12-20T11:40:00Z')],
        limit: 2,
        now: now,
      );
      expect(r.map((m) => m['id']), ['0', '1', '2', 'pending_7']);
    });

    test('sameChatMessages sees an edit', () {
      final a = [_m('1', '', 'a')];
      expect(sameChatMessages(a, [_m('1', '', 'a')]), isTrue);
      expect(sameChatMessages(a, [_m('1', '', 'b')]), isFalse);
    });
  });

  testWidgets('the end stays in sight when the list gets shorter',
      (tester) async {
    final c = ScrollController();
    addTearDown(c.dispose);
    Widget page(double height, int n) => MaterialApp(
          home: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: height,
              child: ChatStayAtEnd(
                controller: c,
                child: ListView.builder(
                  controller: c,
                  itemCount: n,
                  // Very different heights: the first estimate is wrong.
                  itemBuilder: (_, i) =>
                      SizedBox(height: i > 30 ? 260 : 40, child: Text('n$i')),
                ),
              ),
            ),
          ),
        );
    await tester.pumpWidget(page(500, 50));
    scrollChatToEnd(c);
    await tester.pumpAndSettle();
    expect(c.position.extentAfter, lessThan(1));

    await tester.pumpWidget(page(220, 50));
    await tester.pumpAndSettle();
    expect(c.position.extentAfter, lessThan(1));

    // Reading further up: the list must not jump away.
    c.jumpTo(300);
    await tester.pumpAndSettle();
    await tester.pumpWidget(page(400, 50));
    await tester.pumpAndSettle();
    expect(c.offset, 300);
  });

  testWidgets('private room: own message is visible with the keyboard open',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final stored = [
      for (var i = 0; i < 30; i++) _msg('$i', 'Nachricht $i'),
    ];
    final service = PrivateRoomService(
      auth: () => const {},
      client: MockClient((req) async {
        final Object body;
        if (req.method == 'POST') {
          final text = (jsonDecode(req.body) as Map)['text'] as String;
          final m = _msg('${stored.length}', text);
          stored.add(m);
          body = {'message': m};
        } else {
          body = {'me': 'me', 'live': 0, 'room': _room, 'messages': stored};
        }
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }),
    );
    await tester.pumpWidget(MaterialApp(
      home: PrivateRoomChatScreen(
          room: PrivateRoom.fromJson(_room), service: service),
    ));
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await settle();
    await tester.enterText(find.byType(TextField), 'Ganz neue Nachricht');
    await tester.pump();
    await tester.tap(find.byTooltip('Senden'));
    await settle();
    final found =
        find.textContaining('Ganz neue Nachricht', findRichText: true);
    expect(found.hitTestable(), findsWidgets);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
