// Chat 7.0 (points 84-103): world styles, personal theme, navigation,
// link previews via the worker, private rooms client, shared widgets.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/chat/chat_navigator.dart';
import 'package:weltenbibliothek/services/chat/chat_theme_service.dart';
import 'package:weltenbibliothek/services/chat/link_preview_service.dart';
import 'package:weltenbibliothek/services/chat/private_room_service.dart';
import 'package:weltenbibliothek/theme/wb_cinematic_tokens.dart';
import 'package:weltenbibliothek/widgets/chat/chat_atmosphere_background.dart';
import 'package:weltenbibliothek/widgets/chat/chat_avatar.dart';
import 'package:weltenbibliothek/widgets/chat/chat_connection_line.dart';
import 'package:weltenbibliothek/widgets/chat/chat_jump_controller.dart';
import 'package:weltenbibliothek/widgets/chat/chat_link_preview_card.dart';
import 'package:weltenbibliothek/widgets/chat/chat_message_bubble.dart';
import 'package:weltenbibliothek/widgets/chat/chat_reactions_bar.dart';
import 'package:weltenbibliothek/widgets/chat/chat_reply_quote.dart';
import 'package:weltenbibliothek/widgets/chat/chat_world_style.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Color _on(Color fg, Color bg) => Color.alphaBlend(fg, bg);

const _styles = [
  ChatWorldStyle.materie,
  ChatWorldStyle.energie,
  ChatWorldStyle.vorhang,
  ChatWorldStyle.ursprung,
];

void main() {
  group('ChatWorldStyle', () {
    test('four distinct designs, one per world', () {
      final names = _styles.map((s) => s.designName).toSet();
      expect(names.length, 4);
      expect(_styles.map((s) => s.roomAsset).toSet().length, 4);
      expect(_styles.map((s) => s.motes).toSet().length, 4);
      expect(ChatWorldStyle.byName('vorhang'), same(ChatWorldStyle.vorhang));
      expect(ChatWorldStyle.byName('unbekannt'), same(ChatWorldStyle.materie));
      expect(ChatWorldStyle.of(WBWorld.ursprung).key, 'ursprung');
    });

    test('text on bubbles meets WCAG AA (4.5:1)', () {
      for (final s in _styles) {
        final other = _on(s.otherBubble, Colors.black);
        for (final own in s.ownBubble) {
          expect(_contrast(Colors.white, own), greaterThanOrEqualTo(4.5),
              reason: '${s.key} white on own');
          expect(_contrast(_on(const Color(0xE0FFFFFF), own), own),
              greaterThanOrEqualTo(4.5),
              reason: '${s.key} time on own');
        }
        expect(_contrast(s.nameColor, other), greaterThanOrEqualTo(4.5),
            reason: '${s.key} name on other');
        expect(_contrast(Colors.white, other), greaterThanOrEqualTo(4.5));
      }
    });

    test('bubble corners point to the sender', () {
      final s = ChatWorldStyle.materie;
      final own = s.bubbleRadius(own: true, grouped: false);
      final other = s.bubbleRadius(own: false, grouped: false);
      expect(own.bottomRight.x, lessThan(own.bottomLeft.x));
      expect(other.bottomLeft.x, lessThan(other.bottomRight.x));
    });
  });

  group('ChatPersonalTheme', () {
    test('json round trip and broken values fall back', () {
      const t = ChatPersonalTheme(
          backdrop: 'wald', textScale: 1.15, dim: 0.8, motion: false);
      expect(ChatPersonalTheme.fromJson(t.toJson()), t);
      final broken = ChatPersonalTheme.fromJson(
          {'backdrop': 'x', 'text_scale': 7, 'dim': 2, 'motion': 'ja'});
      expect(broken, const ChatPersonalTheme());
      expect(t.assetFor('room.webp'), isNot('room.webp'));
      expect(const ChatPersonalTheme().assetFor('room.webp'), 'room.webp');
    });

    test('service keeps one theme per world', () async {
      SharedPreferences.setMockInitialValues({});
      final svc = ChatThemeService.instance..resetForTest();
      await svc.save('energie', const ChatPersonalTheme(compact: true));
      expect(svc.of('energie').compact, isTrue);
      expect(svc.of('materie').compact, isFalse);
      svc.resetForTest();
      await svc.load('energie');
      expect(svc.of('energie').compact, isTrue);
    });
  });

  group('ChatNavigator', () {
    final now = DateTime.utc(2026, 12, 19, 12);
    final msgs = <Map<String, dynamic>>[
      {
        'id': '1',
        'username': 'anna',
        'message': 'Hallo',
        'created_at': now.subtract(const Duration(hours: 4)).toIso8601String()
      },
      {
        'id': '2',
        'username': 'ben',
        'message': 'Hi @Anna schau https://example.org/a',
        'created_at': now.subtract(const Duration(hours: 2)).toIso8601String()
      },
      {
        'id': '3',
        'username': 'ben',
        'message': 'Antwort',
        'reply_to_id': '1',
        'reply_to_sender_name': 'anna',
        'created_at': now.subtract(const Duration(hours: 1)).toIso8601String()
      },
      {
        'id': '4',
        'username': 'cara',
        'message': '📷 Bild',
        'message_type': 'image',
        'media_url': 'https://x/api/media/file/media/u/a.jpg',
        'created_at': now.toIso8601String()
      },
      {
        'id': '5',
        'username': 'cara',
        'message': '@annabell nicht gemeint',
        'created_at': now.toIso8601String()
      },
    ];

    test('mentions, answers, times, media and links', () {
      expect(ChatNavigator.mentionsOf(msgs, 'anna').map((m) => m['id']), ['2']);
      expect(ChatNavigator.repliesTo(msgs, 'anna').map((m) => m['id']), ['3']);
      expect(ChatNavigator.originalOf(msgs, msgs[2])?['id'], '1');
      expect(ChatNavigator.originalOf(msgs, msgs[0]), isNull);
      expect(
          ChatNavigator.firstAfter(
              msgs, now.subtract(const Duration(hours: 3)))?['id'],
          '2');
      expect(ChatNavigator.imagesOf(msgs).single['id'], '4');
      expect(ChatNavigator.linksOf(msgs).single.url, 'https://example.org/a');
    });
  });

  group('LinkPreviewService (worker)', () {
    test('asks the worker, not the linked site, and caches', () async {
      var calls = 0;
      final svc = LinkPreviewService.withClient(MockClient((req) async {
        calls++;
        expect(req.url.path, '/api/chat/link-preview');
        expect(req.url.queryParameters['url'], 'https://example.org/x');
        return http.Response(
            jsonEncode({
              'preview': {'url': 'https://example.org/x', 'title': 'Titel'}
            }),
            200);
      }));
      final p = await svc.fetch('https://example.org/x');
      expect(p?.title, 'Titel');
      await svc.fetch('https://example.org/x');
      expect(calls, 1);
      expect(svc.cached('https://example.org/x')?.title, 'Titel');
    });

    test('rate limit is not cached, non-http is refused locally', () async {
      var calls = 0;
      final svc = LinkPreviewService.withClient(MockClient((req) async {
        calls++;
        return http.Response('{}', 429);
      }));
      expect(await svc.fetch('https://example.org/y'), isNull);
      expect(await svc.fetch('https://example.org/y'), isNull);
      expect(calls, 2);
      expect(await svc.fetch('javascript:alert(1)'), isNull);
      expect(calls, 2);
    });

    test('kinds of links get a badge', () {
      expect(ChatLinkPreviewCard.kindOf('https://youtu.be/abc'), 'video');
      expect(ChatLinkPreviewCard.kindOf('https://www.youtube.com/watch?v=1'),
          'video');
      expect(ChatLinkPreviewCard.kindOf('https://x.org/a.pdf'), 'pdf');
      expect(ChatLinkPreviewCard.kindOf('https://de.wikipedia.org/wiki/X'),
          'lexikon');
      expect(ChatLinkPreviewCard.kindOf('https://example.org/'), 'seite');
    });
  });

  group('PrivateRoomService', () {
    const me = '11111111-1111-4111-8111-111111111111';
    const room = '33333333-3333-4333-8333-333333333333';
    Map<String, dynamic> roomJson() => {
          'id': room,
          'name': 'Lesekreis',
          'world': 'vorhang',
          'my_role': 'owner',
          'unread': 2,
          'last': {
            'text': 'Hallo',
            'type': 'text',
            'at': '2026-12-19T10:00:00Z'
          },
          'members': [
            {'id': me, 'name': 'Anna', 'role': 'owner', 'status': 'accepted'},
            {'id': 'b', 'name': 'Ben', 'role': 'member', 'status': 'invited'},
          ],
        };

    test('rooms, invitations and answers', () async {
      final seen = <String>[];
      final svc = PrivateRoomService(
        auth: () => {'X-Supabase-Token': 't'},
        client: MockClient((req) async {
          seen.add('${req.method} ${req.url.path}');
          expect(req.headers['X-Supabase-Token'], 't');
          switch (req.url.path) {
            case '/api/private/rooms':
              return http.Response(
                  jsonEncode({
                    'rooms': [roomJson()]
                  }),
                  200);
            case '/api/private/invitations':
              return http.Response(
                  jsonEncode({
                    'invitations': [
                      {
                        'room_id': room,
                        'name': 'Lesekreis',
                        'world': 'vorhang',
                        'invited_by': 'Anna',
                        'members': 1
                      }
                    ]
                  }),
                  200);
            case '/api/private/respond':
              final b = jsonDecode(req.body) as Map;
              return http.Response(
                  jsonEncode(b['accept'] == true
                      ? {'room': roomJson(), 'ok': true}
                      : {'room': null, 'ok': true}),
                  200);
          }
          return http.Response('{"error":"nein"}', 404);
        }),
      );
      final rooms = await svc.rooms();
      expect(rooms.single.name, 'Lesekreis');
      expect(rooms.single.iAmOwner, isTrue);
      expect(rooms.single.joined.length, 1);
      expect(rooms.single.members.last.isPending, isTrue);
      expect(rooms.single.preview, 'Hallo');
      final inv = await svc.invitations();
      expect(inv.single.invitedBy, 'Anna');
      expect((await svc.respond(room, accept: true))?.id, room);
      expect(await svc.respond(room, accept: false), isNull);
      expect(seen, contains('POST /api/private/respond'));
    });

    test('errors from the worker reach the user in plain words', () async {
      final svc = PrivateRoomService(
        auth: () => const {},
        client: MockClient((req) async => http.Response(
            jsonEncode(
                {'error': 'Nur wer den Raum angelegt hat, kann einladen.'}),
            409)),
      );
      expect(
        () => svc.invite(room, ['x']),
        throwsA(isA<PrivateRoomError>()
            .having((e) => e.message, 'message', contains('angelegt'))),
      );
    });

    test('no network gives a clear message', () async {
      final svc = PrivateRoomService(
        auth: () => const {},
        client: MockClient((req) async => throw http.ClientException('weg')),
      );
      expect(
        () => svc.rooms(),
        throwsA(isA<PrivateRoomError>()
            .having((e) => e.message, 'message', PrivateRoomService.offline)),
      );
    });
  });

  group('small helpers', () {
    test('atmosphere follows time of day and activity', () {
      expect(
          ChatAtmosphereBackground.timeShade(DateTime(2026, 1, 1, 2)),
          greaterThan(
              ChatAtmosphereBackground.timeShade(DateTime(2026, 1, 1, 9))));
      expect(ChatAtmosphereBackground.glowStrength(0),
          lessThan(ChatAtmosphereBackground.glowStrength(40)));
      expect(
          ChatAtmosphereBackground.glowStrength(1000), lessThanOrEqualTo(0.42));
    });

    test('avatar initials, quote snippets, bubble values', () {
      expect(ChatAvatar.initialsOf('anna_maria'), 'AM');
      expect(ChatAvatar.initialsOf(''), '?');
      expect(ChatReplyQuote.snippetOf('🎤 Sprachnachricht (12s)'),
          'Sprachnachricht');
      expect(ChatReplyQuote.snippetOf('📷 Bild'), 'Bild');
      expect(ChatReplyQuote.snippetOf('x' * 300).length, 140);
      expect(
          ChatMessageBubble.voiceSecondsOf(
              {'message': '🎤 Sprachnachricht (12s)'}),
          12);
      expect(
          ChatMessageBubble.readersOf({
            'read_by': ['me', 'du']
          }, 'me'),
          1);
      expect(ChatMessageBubble.readersOf({'read': true}, 'me'), 1);
      expect(ChatMessageBubble.maxBubbleWidth(400), 320);
      expect(ChatMessageBubble.maxBubbleWidth(2000), 560);
    });

    test('reactions sorted by count', () {
      final sorted = ChatReactionsBar.sortedOf({
        'reactions': {
          '👍': ['a'],
          '❤️': ['a', 'b', 'c'],
        }
      });
      expect(sorted.first.key, '❤️');
    });

    test('connection line words', () {
      expect(ChatConnectionLine.linkOf(reconnecting: true, offline: false),
          ChatLink.reconnecting);
      expect(ChatConnectionLine.linkOf(reconnecting: true, offline: true),
          ChatLink.offline);
      expect(ChatConnectionLine.textOf(ChatLink.live, 3), 'Live · 3 online');
    });

    test('jump estimate', () {
      expect(ChatJumpController.estimate(0, 10, 900), 0);
      expect(ChatJumpController.estimate(9, 10, 900), 900);
      expect(ChatJumpController.estimate(5, 1, 900), 0);
      expect(ChatJumpController.idOf({'id': 7}), '7');
    });
  });

  testWidgets('bubble shows name, quote, text and read state', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ChatMessageBubble(
          msg: const {
            'id': '9',
            'username': 'Ben',
            'message': 'Schön dich zu sehen',
            'reply_to_id': '1',
            'reply_to_sender_name': 'Anna',
            'reply_to_content': 'Guten Morgen',
            'created_at': '2026-12-19T10:05:00Z',
          },
          own: false,
          style: ChatWorldStyle.ursprung,
          ownUserId: 'me',
        ),
      ),
    ));
    expect(find.text('Ben'), findsOneWidget);
    expect(find.text('Guten Morgen'), findsOneWidget);
    expect(find.textContaining('Schön dich zu sehen', findRichText: true),
        findsWidgets);
  });
}
