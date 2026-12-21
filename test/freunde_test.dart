// Friends and direct chats: models, ticks, the order of messages and calls,
// the wave of a voice message, holding the microphone, what is sent.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/freunde/direkt_chat_screen.dart';
import 'package:weltenbibliothek/screens/freunde/freunde_screen.dart';
import 'package:weltenbibliothek/services/chat/friend_service.dart';
import 'package:weltenbibliothek/services/chat/voice_wave.dart';
import 'package:weltenbibliothek/services/voice_message_sender.dart';
import 'package:weltenbibliothek/widgets/chat/chat_world_style.dart';
import 'package:weltenbibliothek/widgets/chat/voice_hold.dart';

class _Mic implements VoiceMic {
  bool allow = true;
  int stops = 0;
  double loud = 60;
  @override
  Future<bool> allowed() async => allow;
  @override
  Future<String> start(void Function(double decibels) level) async {
    for (var i = 0; i < 20; i++) {
      level(loud == 0 ? 0 : loud - i % 5 * 4);
    }
    return 'not_there.aac';
  }

  @override
  Future<void> stop() async => stops++;
  @override
  Future<void> close() async {}
}

const _chat = {
  'id': 'c',
  'kind': 'direct',
  'other': {'id': 'a', 'name': 'Anna', 'state': 'friend'},
  'members': [
    {'id': 'me', 'name': 'Ich'},
    {'id': 'a', 'name': 'Anna'},
  ],
};

FriendService _service(List<http.Request> seen,
        {Map<String, Object?> chat = _chat, int status = 200}) =>
    FriendService(
      auth: () => const {'Authorization': 'x'},
      client: MockClient((req) async {
        seen.add(req);
        final Object body = switch (req.url.path) {
          '/api/dm/messages' => {
              'me': 'me',
              'chat': chat,
              'messages': [
                {
                  'id': '1',
                  'user_id': 'a',
                  'username': 'Anna',
                  'message': 'Hallo',
                  'message_type': 'text',
                  'created_at': '2026-12-21T10:00:00Z',
                },
              ],
              'calls': const <Object>[],
            },
          '/api/dm/send' => {
              'message': {
                'id': '2',
                'user_id': 'me',
                'username': 'Ich',
                'message': jsonDecode(req.body)['text'],
                'message_type': 'text',
                'created_at': '2026-12-21T10:01:00Z',
              },
            },
          _ => const {'unread': 3, 'requests': 1},
        };
        return http.Response.bytes(
            utf8.encode(jsonEncode(
                status == 200 ? body : {'error': 'Anna nimmt nichts an.'})),
            status);
      }),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('last seen in plain words', () {
    final now = DateTime(2026, 12, 21, 15);
    String? s(DateTime? t, {bool online = false}) => seenText(
        FriendPerson(id: 'a', name: 'A', seenAt: t, online: online), now);
    expect(s(null), isNull);
    expect(s(null, online: true), 'online');
    expect(s(DateTime(2026, 12, 21, 9, 5)), 'zuletzt heute, 09:05');
    expect(s(DateTime(2026, 12, 20, 23, 59)), 'zuletzt gestern, 23:59');
    expect(s(DateTime(2026, 12, 18)), 'zuletzt vor 3 Tagen');
    expect(s(DateTime(2025, 12, 1)), 'zuletzt am 1.12.2025');
  });

  test('ticks: sent, got, read, and in a group only when all have it', () {
    final at = DateTime(2026, 12, 21, 12);
    final later = at.add(const Duration(minutes: 1));
    final before = at.subtract(const Duration(minutes: 1));
    DirectChat c(List<DmReceipt> r, {int people = 2}) => DirectChat(
        id: 'c',
        kind: people > 2 ? 'group' : 'direct',
        members: [
          for (var i = 0; i < people; i++) FriendPerson(id: '$i', name: '$i')
        ],
        receipts: r);
    expect(c(const []).tickOf(at), 'sent');
    expect(c([DmReceipt(before, before)]).tickOf(at), 'sent');
    expect(c([DmReceipt(later, before)]).tickOf(at), 'got');
    expect(c([DmReceipt(later, null)]).tickOf(at), 'got');
    expect(c([DmReceipt(later, at)]).tickOf(at), 'read');
    expect(c([DmReceipt(later, later)], people: 3).tickOf(at), 'sent');
    expect(
        c([DmReceipt(later, later), DmReceipt(later, null)], people: 3)
            .tickOf(at),
        'got');
  });

  test('messages, calls and days in one order', () {
    final now = DateTime(2026, 12, 21, 15);
    Map<String, dynamic> m(String id, DateTime t) =>
        {'id': id, 'created_at': t.toIso8601String()};
    final line = chatTimeline([
      m('1', DateTime(2026, 12, 20, 9)),
      m('2', DateTime(2026, 12, 21, 9))
    ], [
      DmCall(id: 'c', at: DateTime(2026, 12, 20, 10), outgoing: true),
    ], now);
    expect(line[0], 'Gestern');
    expect((line[1] as Map)['id'], '1');
    expect(line[2], isA<DmCall>());
    expect(line[3], 'Heute');
    expect((line[4] as Map)['id'], '2');
    expect(chatDay(DateTime(2026, 12, 14), now), 'Montag, 14. Dezember');
  });

  test('calls say what happened', () {
    DmCall c(Map<String, dynamic> j) => DmCall.fromJson({
          'id': 'x',
          'status': 'ended',
          'created_at': '2026-12-21T10:00:00Z',
          ...j,
        });
    expect(c({'outgoing': false, 'state': 'missed'}).label, 'Anruf verpasst');
    expect(c({'outgoing': false, 'state': 'missed'}).missedByMe, isTrue);
    expect(c({'outgoing': false, 'state': 'declined'}).missedByMe, isFalse);
    expect(c({'outgoing': true, 'state': 'busy', 'video': true}).label,
        'Videoanruf, war besetzt');
    expect(
        c({
          'outgoing': true,
          'answered_at': '2026-12-21T10:00:10Z',
          'ended_at': '2026-12-21T10:02:15Z',
        }).label,
        'Anruf, 2 Min. 5 Sek.');
  });

  test('wave: loud is high, quiet is low, nonsense is refused', () {
    expect(waveOf(const [0, 0, 0]), isNull);
    final w = waveOf([
      for (var i = 0; i < 100; i++) i < 50 ? 30.0 : 70.0,
    ])!;
    expect(w.length, 48);
    expect(w[0], '1');
    expect(w[47], 'f');
    expect(barsOf(w)!.last, 1);
    expect(barsOf('zz--'), isNull);
    expect(barsOf(null), isNull);
    expect(fitBars(const [0.1, 0.9, 0.3, 0.2, 0.5], 2), [0.9, 0.5]);
    expect(fitBars(const [0.1, 0.9], 30), [0.1, 0.9]);
  });

  group('holding the microphone', () {
    late _Mic mic;
    late List<VoiceRecording> sent;
    late List<String> hints;
    late VoiceHoldController c;
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      mic = _Mic();
      sent = [];
      hints = [];
      c = VoiceHoldController(
          onSend: (r) async => sent.add(r), onHint: hints.add, mic: mic);
    });
    Future<void> talk() =>
        Future<void>.delayed(const Duration(milliseconds: 1100));

    test('letting go sends, with the wave', () async {
      await c.press();
      expect(c.state, VoiceHoldState.holding);
      await talk();
      await c.release();
      expect(sent, hasLength(1));
      expect(sent.single.wave, isNotNull);
      expect(c.state, VoiceHoldState.idle);
      c.dispose();
    });

    test('too short is not sent and says why', () async {
      await c.press();
      await c.release();
      expect(sent, isEmpty);
      expect(hints.single, contains('Zu kurz'));
      c.dispose();
    });

    test('left throws away, letting go afterwards sends nothing', () async {
      await c.press();
      await talk();
      c.move(const Offset(-120, 0));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await c.release();
      expect(c.state, VoiceHoldState.idle);
      expect(sent, isEmpty);
      expect(mic.stops, 1);
      c.dispose();
    });

    test('up locks: letting go keeps recording, then listen and send',
        () async {
      await c.press();
      c.move(const Offset(0, -80));
      expect(c.state, VoiceHoldState.locked);
      await c.release();
      expect(c.state, VoiceHoldState.locked);
      await talk();
      await c.review();
      expect(c.state, VoiceHoldState.review);
      expect(sent, isEmpty);
      await c.send();
      expect(sent, hasLength(1));
      c.dispose();
    });

    test('no permission, no recording', () async {
      mic.allow = false;
      await c.press();
      expect(c.active, isFalse);
      expect(hints.single, contains('Mikrofon'));
      c.dispose();
    });
  });

  testWidgets('the button locks when the finger goes up', (tester) async {
    final c =
        VoiceHoldController(onSend: (_) async {}, onHint: (_) {}, mic: _Mic());
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomRight,
          child: ListenableBuilder(
            listenable: c,
            builder: (_, __) =>
                VoiceHoldButton(controller: c, style: ChatWorldStyle.direkt),
          ),
        ),
      ),
    ));
    final finger = await tester
        .startGesture(tester.getCenter(find.byType(VoiceHoldButton)));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(c.state, VoiceHoldState.holding);
    await finger.moveBy(const Offset(0, -90));
    await tester.pump();
    expect(c.state, VoiceHoldState.locked);
    await finger.up();
    await tester.pump();
    expect(c.state, VoiceHoldState.locked);
    // Deletes the file: that needs the real clock.
    await tester.runAsync(c.discard);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('writing in a chat', (tester) async {
    final seen = <http.Request>[];
    await tester.pumpWidget(MaterialApp(
      home: DirektChatScreen(
        chat: DirectChat.fromJson(_chat),
        service: _service(seen),
        now: DateTime(2026, 12, 21, 15),
        mic: _Mic(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(FriendService.openChat, 'c');
    expect(find.textContaining('Hallo'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Na du');
    await tester.pump();
    await tester.tap(find.byType(VoiceHoldButton));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    final body =
        jsonDecode(seen.firstWhere((r) => r.url.path == '/api/dm/send').body)
            as Map<String, dynamic>;
    expect(body['chat'], 'c');
    expect(body['text'], 'Na du');
    expect(find.textContaining('Na du'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(FriendService.openChat, isNull);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('somebody who takes no messages: no field, the reason instead',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: DirektChatScreen(
        chat: DirectChat.fromJson(
            {..._chat, 'refusal': 'Anna nimmt keine Nachrichten an.'}),
        service: _service([],
            chat: {..._chat, 'refusal': 'Anna nimmt keine Nachrichten an.'}),
        mic: _Mic(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Anna nimmt keine Nachrichten an.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  test('errors of the server are shown as they are', () async {
    await expectLater(
        _service([], status: 403).send('c', text: 'x'),
        throwsA(isA<FriendError>()
            .having((e) => e.message, 'message', 'Anna nimmt nichts an.')));
  });

  test('badge counts messages and requests', () async {
    await _service([]).refreshBadge();
    expect(FriendService.badge.value, 4);
    FriendService.badge.value = 0;
  });

  test('time in the list of chats', () {
    final now = DateTime(2026, 12, 21, 15);
    expect(chatWhen(DateTime(2026, 12, 21, 7, 3), now), '07:03');
    expect(chatWhen(DateTime(2026, 12, 20, 7), now), 'Gestern');
    expect(chatWhen(DateTime(2026, 12, 17), now), 'Do');
    expect(chatWhen(DateTime(2026, 12, 1), now), '1.12.');
  });
}
