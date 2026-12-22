// Previews of the friends area with sample data: the four tabs (chats with
// a missed call, calls, friends, requests), the search over everything, the
// introduction, the plus button, finding friends, a conversation, a group, a
// held recording, the QR code, "Wer darf mich erreichen?" and the contact
// card.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/screens/calls/call_sheets.dart' show CallInk;
import 'package:weltenbibliothek/screens/calls/klingelton_sheet.dart';
import 'package:weltenbibliothek/screens/freunde/freunde_scanner.dart';
import 'package:weltenbibliothek/services/calls/call_tones.dart';
import 'package:weltenbibliothek/screens/freunde/direkt_chat_screen.dart';
import 'package:weltenbibliothek/screens/freunde/freunde_screen.dart';
import 'package:weltenbibliothek/screens/freunde/freunde_teile.dart';
import 'package:weltenbibliothek/services/calls/call_api.dart';
import 'package:weltenbibliothek/services/calls/call_favourites.dart';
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

class _NoServer implements FavouriteStore {
  @override
  Future<void> add(FavouritePerson p) async {}
  @override
  Future<List<FavouritePerson>?> fetch() async => null;
  @override
  Future<void> remove(String personId) async {}
}

CallFavourites _favs() => CallFavourites(store: _NoServer())
  ..seed(const [
    FavouritePerson(id: 'a', name: 'Mira Sonnfeld'),
    FavouritePerson(id: 'j', name: 'Jonas Albrecht'),
    FavouritePerson(id: 'e', name: 'Elif Demir'),
  ]);

CallMember _cm(String id, String name) =>
    CallMember(id: id, name: name, avatar: null, state: 'left');

final _calls = [
  CallLogEntry(
      id: 'm1',
      video: false,
      outgoing: false,
      myState: 'missed',
      seconds: 0,
      when: DateTime(2026, 12, 21, 13, 2),
      others: [_cm('o', 'Oma Ruth')]),
  CallLogEntry(
      id: 'c1',
      video: true,
      outgoing: true,
      myState: 'left',
      seconds: 754,
      when: DateTime(2026, 12, 21, 10, 5),
      others: [_cm('j', 'Jonas Albrecht')]),
  CallLogEntry(
      id: 'c2',
      video: false,
      outgoing: false,
      myState: 'left',
      seconds: 1932,
      when: DateTime(2026, 12, 20, 20, 15),
      others: [_cm('a', 'Mira Sonnfeld')]),
];

FreundeScreen _area(FreundeTab tab, {bool intro = false}) => FreundeScreen(
      service: _service(),
      now: _now,
      tab: tab,
      calls: _calls,
      favourites: _favs(),
      intro: intro,
    );

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await werkstattSetUp(prefs: {
      'freunde_intro_v1': true,
      'friend_accept_log_v1_gast': jsonEncode([
        {
          'id': 'e',
          'name': 'Elif Demir',
          'at': DateTime(2026, 12, 20, 18, 4).millisecondsSinceEpoch,
          'me': true,
        },
        {
          'id': 'j',
          'name': 'Jonas Albrecht',
          'at': DateTime(2026, 12, 18, 9, 30).millisecondsSinceEpoch,
          'me': false,
        },
      ]),
    });
    await interAlsAsset();
    _quietAudio();
  });

  testWidgets('chats', (tester) async {
    await werkstattShot(tester, 'freunde_chats', _area(FreundeTab.chats),
        folder: 'freunde', check: () {
      expect(find.text('Sprachnachricht, 23 Sek.'), findsOneWidget);
      expect(find.textContaining('Verpasster Anruf'), findsOneWidget);
      expect(find.text('Favoriten'), findsOneWidget);
      expect(find.text('Jetzt online (1)'), findsOneWidget);
      expect(find.text('1 Person möchte dein Freund sein'), findsOneWidget);
      expect(find.text('Anfragen'), findsOneWidget);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('friends', (tester) async {
    await werkstattShot(tester, 'freunde_liste', _area(FreundeTab.freunde),
        folder: 'freunde', check: () {
      expect(find.text('Freunde (3)'), findsOneWidget);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('requests', (tester) async {
    await werkstattShot(tester, 'freunde_anfragen', _area(FreundeTab.anfragen),
        folder: 'freunde', check: () {
      expect(find.text('Möchten deine Freunde sein'), findsOneWidget);
      expect(find.text('Von dir angefragt'), findsOneWidget);
      expect(find.text('Zuletzt dazugekommen'), findsOneWidget);
      expect(find.text('Annehmen'), findsOneWidget);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('calls tab', (tester) async {
    await werkstattShot(tester, 'freunde_anrufe', _area(FreundeTab.anrufe),
        folder: 'freunde', check: () {
      expect(find.text('Anrufe'), findsWidgets);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('search over everything', (tester) async {
    await werkstattShot(tester, 'freunde_suche_alles', _area(FreundeTab.chats),
        folder: 'freunde', open: () async {
      await tester.enterText(find.byType(TextField).first, 'Mar');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump(const Duration(milliseconds: 400));
    }, check: () {
      expect(find.text('Weitere Personen'), findsOneWidget);
      expect(find.text('Anfrage senden'), findsOneWidget);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('introduction', (tester) async {
    await werkstattShot(
        tester, 'freunde_einfuehrung', _area(FreundeTab.chats, intro: true),
        folder: 'freunde', check: () {
      expect(find.text('Alles an einem Ort'), findsOneWidget);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('plus button', (tester) async {
    await werkstattShot(tester, 'freunde_plus', _area(FreundeTab.chats),
        folder: 'freunde', open: () async {
      await tester.tap(find.byType(FloatingActionButton));
    }, check: () {
      expect(find.text('Neuer Chat'), findsOneWidget);
      expect(find.text('Freund hinzufügen'), findsOneWidget);
    });
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('finding friends', (tester) async {
    await werkstattShot(
        tester,
        'freunde_finden',
        FreundeSuchenScreen(
          service: _service(),
          me: 'me',
          suggestions: [
            FriendPerson.fromJson(_p('o', 'Oma Ruth', 'none')),
            FriendPerson.fromJson(_p('r', 'Rafael Brunner', 'none')),
          ],
        ),
        folder: 'freunde', check: () {
      expect(find.text('Code scannen'), findsOneWidget);
      expect(find.text('Vorschläge'), findsOneWidget);
    });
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
            now: _now,
            chat: _chat(_direct(_jonas,
                text: 'Alles klar, dann bis morgen um acht',
                mine: true,
                at: _t(21, 12, 41))),
            calls: _calls,
            favourites: _favs())),
        folder: 'freunde', check: () {
      expect(find.text('Zuletzt zwischen euch'), findsOneWidget);
      expect(find.text('Aus den Favoriten nehmen'), findsOneWidget);
      expect(find.text('Stummschalten'), findsOneWidget);
    });
  });

  testWidgets('ringtone and scanner', (tester) async {
    await werkstattShot(
        tester,
        'freunde_klingelton',
        _overPage(KlingeltonSheet(
            player: _NoTone(), initial: CallTones.byId('harfe'))),
        folder: 'freunde', check: () {
      expect(find.text('Klingelton'), findsOneWidget);
      expect(find.text('Glocke'), findsOneWidget);
      expect(find.text('Klingelton des Handys'), findsOneWidget);
      expect(find.byTooltip('Harfe anhören'), findsOneWidget);
    });
    await werkstattShot(
        tester,
        'freunde_scanner',
        Scaffold(
          backgroundColor: Colors.black,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            title: const Text('Code scannen'),
            actions: [
              IconButton(
                  onPressed: () {}, icon: const Icon(Icons.flash_off)),
            ],
          ),
          body: Stack(fit: StackFit.expand, children: [
            // Stands in for the camera picture.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(colors: [
                  Color(0xFF4A4236),
                  Color(0xFF231E19),
                  Color(0xFF0E0B0A),
                ], stops: [0, 0.55, 1]),
              ),
            ),
            const IgnorePointer(child: ScannerFrame()),
            const Positioned(
              left: 24,
              right: 24,
              bottom: 40,
              child: ScannerHint(),
            ),
          ]),
        ),
        folder: 'freunde', check: () {
      expect(find.textContaining('Freunde-Code der anderen Person'),
          findsOneWidget);
    });
    await werkstattShot(tester, 'freunde_scanner_kamera',
        const Scaffold(body: ScannerProblem(noPermission: true)),
        folder: 'freunde', check: () {
      expect(find.text('Einstellungen öffnen'), findsOneWidget);
    });
  });
}

class _NoTone implements TonePlayer {
  @override
  Future<void> play(String asset) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}
