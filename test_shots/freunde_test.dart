// Previews of friends and direct chats with sample data: the list of chats,
// the friends, the search, a conversation, a group, a held recording, the
// QR code and "Wer darf mich erreichen?".
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/screens/calls/call_sheets.dart' show CallInk;
import 'package:weltenbibliothek/screens/freunde/direkt_chat_screen.dart';
import 'package:weltenbibliothek/screens/freunde/freunde_screen.dart';
import 'package:weltenbibliothek/screens/freunde/freunde_teile.dart';
import 'package:weltenbibliothek/services/chat/friend_service.dart';
import 'package:weltenbibliothek/widgets/chat/voice_hold.dart';

import 'werkstatt/inter_asset.dart';
import 'werkstatt/shot.dart';

final _now = DateTime(2026, 12, 21, 15, 10);
String _t(int day, int h, int m) =>
    DateTime(2026, 12, day, h, m).toUtc().toIso8601String();

Map<String, dynamic> _p(String id, String name, String state,
        {bool online = false, String? seen, String role = 'member'}) =>
    {
      'id': id,
      'name': name,
      'state': state,
      'online': online,
      'seen_at': seen,
      'role': role,
    };

final _mira = _p('a', 'Mira Sonnfeld', 'friend', online: true);
final _jonas = _p('j', 'Jonas Albrecht', 'friend', seen: _t(21, 11, 20));
final _elif = _p('e', 'Elif Demir', 'friend', seen: _t(20, 22, 5));
final _me = _p('me', 'Theo Kranz', 'none', role: 'owner');

Map<String, dynamic> _direct(Map<String, dynamic> p,
        {String text = '',
        String type = 'text',
        bool mine = false,
        int? seconds,
        String? at,
        int unread = 0,
        bool muted = false,
        bool vanish = false}) =>
    {
      'id': 'chat-${p['id']}',
      'kind': 'direct',
      'my_role': 'member',
      'muted': muted,
      'vanish': vanish,
      'other': p,
      'members': [_me, p],
      'receipts': [
        {'got_at': _t(21, 15, 5), 'read_at': _t(21, 14, 40)}
      ],
      'last': {
        'text': text,
        'type': type,
        'mine': mine,
        'seconds': seconds,
        'at': at,
      },
      'unread': unread,
    };

final _group = {
  'id': 'chat-g',
  'kind': 'group',
  'name': 'Freitagsrunde',
  'my_role': 'owner',
  'members': [_me, _mira, _jonas, _elif],
  'receipts': const <Object>[],
  'last': {
    'text': 'Ich bringe die Karten mit',
    'type': 'text',
    'name': 'Elif Demir',
    'at': _t(20, 21, 14),
  },
  'unread': 0,
};

Map<String, dynamic> _msg(String id, Map<String, dynamic> who, String at,
        {String text = '', String type = 'text', Map<String, Object?>? more}) =>
    {
      'id': id,
      'user_id': who['id'],
      'username': who['name'],
      'message': text,
      'message_type': type,
      'created_at': at,
      ...?more,
    };

FriendService _service() => FriendService(
      auth: () => const {},
      client: MockClient((req) async {
        final path = req.url.path.replaceFirst('/api/', '');
        final chat = req.url.queryParameters['chat'];
        final Object body = switch (path) {
          'friends' => {
              'me': 'me',
              'friends': [_mira, _jonas, _elif],
              'incoming': [_p('k', 'Karim Haddad', 'asks')],
              'outgoing': [_p('l', 'Lena Brandt', 'asked')],
              'settings': {'messages_from': 'all', 'calls_from': 'friends'},
            },
          'friends/find' => {
              'people': [
                _p('m1', 'Marie Vogt', 'none', online: true),
                _p('m2', 'Marius Keller', 'asked'),
                _p('m3', 'Marta Lindner', 'asks'),
                _p('m4', 'Mario Reuter', 'friend'),
              ]
            },
          'dm/chats' => {
              'requests': 1,
              'chats': [
                _direct(_mira,
                    type: 'voice', seconds: 23, at: _t(21, 14, 58), unread: 2),
                _direct(_jonas,
                    text: 'Alles klar, dann bis morgen um acht',
                    mine: true,
                    at: _t(21, 12, 41)),
                _group,
                _direct(_elif,
                    type: 'gif', at: _t(17, 9, 30), muted: true),
              ],
            },
          'dm/messages' when chat == 'chat-g' => {
              'me': 'me',
              'chat': _group,
              'messages': [
                _msg('g0', _me, _t(20, 20, 58),
                    text: 'Theo Kranz hat die Gruppe angelegt', type: 'info'),
                _msg('g1', _jonas, _t(20, 21, 2),
                    text: 'Wer kommt am Freitag?'),
                _msg('g2', _elif, _t(20, 21, 13), text: 'Ich bin dabei'),
                _msg('g3', _elif, _t(20, 21, 14),
                    text: 'Ich bringe die Karten mit',
                    more: {
                      'reactions': {
                        '👍': ['Theo Kranz', 'Jonas Albrecht'],
                      },
                    }),
              ],
              'calls': const <Object>[],
            },
          'dm/messages' => {
              'me': 'me',
              'more': true,
              'chat': _direct(_mira, vanish: true),
              'messages': [
                _msg('1', _mira, _t(20, 19, 2),
                    text: 'Hast du die Akte schon gelesen, die ich dir '
                        'gestern geschickt habe?'),
                _msg('2', _me, _t(20, 19, 6),
                    text: 'Ja, das zweite Dokument ist der Hammer.',
                    more: {
                      'edited_at': _t(20, 19, 7),
                      'reactions': {
                        '😮': ['Mira Sonnfeld'],
                      },
                    }),
                _msg('3', _mira, _t(21, 14, 31), more: {'deleted': true}),
                _msg('4', _mira, _t(21, 14, 58),
                    text: 'Sprachnachricht',
                    type: 'voice',
                    more: {
                      'seconds': 23,
                      'media_url': 'https://example.com/a.aac',
                      'wave':
                          '2358ac96432368bdeca85422469bdfc97532247acdb86432',
                      'transcript': 'Ich habe noch etwas gefunden. Schau dir '
                          'mal die Seite mit den Flugdaten an.',
                    }),
                _msg('5', _me, _t(21, 15, 3),
                    text: 'Mache ich heute Abend.',
                    more: {
                      'reply_to_id': '4',
                      'reply_to_sender_name': 'Mira Sonnfeld',
                      'reply_to_content': 'Sprachnachricht',
                    }),
                _msg('6', _me, _t(21, 15, 8),
                    text: 'Rufst du mich danach an?'),
              ],
              'calls': [
                {
                  'id': 'c1',
                  'video': false,
                  'outgoing': false,
                  'status': 'ended',
                  'state': 'missed',
                  'created_at': _t(20, 21, 30),
                },
                {
                  'id': 'c2',
                  'video': true,
                  'outgoing': true,
                  'status': 'ended',
                  'state': 'missed',
                  'created_at': _t(21, 10, 12),
                },
              ],
            },
          _ => const {'unread': 0, 'requests': 0},
        };
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200,
            headers: {'content-type': 'application/json'});
      }),
    );

class _Mic implements VoiceMic {
  @override
  Future<bool> allowed() async => true;
  @override
  Future<String> start(void Function(double decibels) level) async {
    for (var i = 0; i < 60; i++) {
      level(38 + 30 * ((i * 7) % 11) / 11);
    }
    return 'nothing.aac';
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> close() async {}
}

/// The voice player talks to the audio plugin; here every call is answered.
void _quietAudio() {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  Future<Object?> ok(MethodCall _) async => null;
  m.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'),
      (call) async {
    final args = call.arguments;
    if (args is Map && args['playerId'] != null) {
      m.setMockMethodCallHandler(
          MethodChannel('xyz.luan/audioplayers/events/${args['playerId']}'),
          ok);
    }
    return null;
  });
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'), ok);
  m.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global/events'), ok);
}

Widget _overPage(Widget sheet) => Scaffold(
      backgroundColor: const Color(0xFF07050C),
      body: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: CallInk.sheet,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: SafeArea(top: false, child: sheet),
        ),
      ),
    );

DirectChat _chat(Map<String, dynamic> j) => DirectChat.fromJson(j);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp();
    await interAlsAsset();
    _quietAudio();
  });

  testWidgets('chats', (tester) async {
    await werkstattShot(tester, 'freunde_chats',
        FreundeScreen(service: _service(), now: _now),
        folder: 'freunde', check: () {
      expect(find.text('Chats (2 neu)'), findsOneWidget);
      expect(find.text('Sprachnachricht, 23 Sek.'), findsOneWidget);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('friends', (tester) async {
    await werkstattShot(
        tester,
        'freunde_liste',
        FreundeScreen(
            service: _service(), now: _now, startWithFriends: true),
        folder: 'freunde');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('search', (tester) async {
    await werkstattShot(tester, 'freunde_suche',
        FreundeSuchenScreen(service: _service(), query: 'Mar'),
        folder: 'freunde');
  });

  testWidgets('conversation', (tester) async {
    await werkstattShot(
        tester,
        'direkt_chat',
        DirektChatScreen(
            chat: _chat(_direct(_mira)), service: _service(), now: _now),
        height: 3000,
        folder: 'freunde', check: () {
      expect(find.text('Heute'), findsOneWidget);
      expect(find.textContaining('Anruf verpasst'), findsOneWidget);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('group', (tester) async {
    await werkstattShot(
        tester,
        'direkt_gruppe',
        DirektChatScreen(
            chat: _chat(_group), service: _service(), now: _now),
        folder: 'freunde');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('recording', (tester) async {
    TestGesture? finger;
    await werkstattShot(
        tester,
        'direkt_aufnahme',
        DirektChatScreen(
            chat: _chat(_group),
            service: _service(),
            now: _now,
            mic: _Mic()),
        folder: 'freunde', open: () async {
      finger = await tester
          .startGesture(tester.getCenter(find.byType(VoiceHoldButton)));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 300));
    }, check: () {
      expect(find.text('Wischen verwirft'), findsOneWidget);
      expect(find.text('Hochwischen: freihändig'), findsOneWidget);
    });
    await finger?.moveBy(const Offset(-160, 0));
    await finger?.up();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sheets', (tester) async {
    await werkstattShot(
        tester,
        'freunde_code',
        _overPage(const FriendQrSheet(
            me: '3f0c8a52-6d1b-4b7e-9a55-0c2f7d1e8b64', name: 'Theo Kranz')),
        folder: 'freunde');
    await werkstattShot(
        tester,
        'freunde_erreichen',
        _overPage(ReachSettingsSheet(
            settings: const ReachSettings(callsFrom: 'friends'),
            service: _service())),
        folder: 'freunde');
    await werkstattShot(
        tester,
        'freunde_person',
        _overPage(FriendPersonSheet(
            person: FriendPerson.fromJson(_jonas),
            service: _service(),
            now: _now)),
        folder: 'freunde');
  });
}
