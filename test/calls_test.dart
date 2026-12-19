import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/screens/calls/anrufe_screen.dart';
import 'package:weltenbibliothek/screens/calls/call_screen.dart';
import 'package:weltenbibliothek/services/calls/call_api.dart';
import 'package:weltenbibliothek/services/calls/call_ringer.dart';
import 'package:weltenbibliothek/services/calls/call_session.dart';

const me = '11111111-1111-4111-8111-111111111111';
const ben = '22222222-2222-4222-8222-222222222222';
const callId = '33333333-3333-4333-8333-333333333333';

Map<String, dynamic> view(String benState, {String status = 'ringing'}) => {
      'id': callId,
      'room_name': 'call_${'a' * 32}',
      'video': false,
      'status': status,
      'created_by': me,
      'members': [
        {'id': me, 'state': 'calling', 'name': 'Anna'},
        {'id': ben, 'state': benState, 'name': 'Ben'},
      ],
    };

class FakeMedia extends ChangeNotifier implements CallMedia {
  bool joined = false;
  bool left = false;
  int remote = 0;
  bool mic = true;
  bool cam = false;
  bool speaker = false;

  @override
  Future<void> join(
      {required String room,
      required bool video,
      required String name,
      String? avatar}) async {
    joined = true;
    notifyListeners();
  }

  @override
  Future<void> leave() async => left = true;
  @override
  bool get connected => joined && !left;
  @override
  int get remoteCount => remote;
  @override
  bool get micOn => mic;
  @override
  bool get cameraOn => cam;
  @override
  bool get speakerOn => speaker;
  @override
  Future<void> toggleMic() async => mic = !mic;
  @override
  Future<void> toggleCamera() async => cam = !cam;
  @override
  Future<void> setSpeaker(bool on) async => speaker = on;
  @override
  Future<void> flipCamera() async {}

  void someoneJoins() {
    remote = 1;
    notifyListeners();
  }
}

/// A server that answers like the worker, with a state the test can change.
class FakeServer {
  Map<String, dynamic> state = view('ringing');
  int reached = 1;
  final List<String> paths = [];
  int? failWith;
  String error = 'Diese Person kann nicht angerufen werden.';

  CallApi api() => CallApi(client: MockClient((req) async {
        paths.add(req.url.path);
        if (failWith != null) {
          return http.Response(json.encode({'error': error}), failWith!);
        }
        final body = req.url.path.endsWith('/start')
            ? {'call': state, 'rang': 1, 'reached': reached}
            : {'call': state};
        return http.Response(json.encode(body), 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }));
}

CallSession session(FakeServer s, FakeMedia m) => CallSession(
      api: s.api(),
      media: m,
      me: me,
      myName: 'Anna',
      pollEvery: const Duration(milliseconds: 20),
      giveUpAfter: const Duration(seconds: 5),
    );

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 80));

final ben0 = [
  const CallMember(id: ben, name: 'Ben', avatar: null, state: 'ringing')
];

void main() {
  test('outgoing call: rings, gets answered, talks, hangs up', () async {
    final server = FakeServer();
    final media = FakeMedia();
    final s = session(server, media);
    await s.startOutgoing(ben0, video: false);
    expect(s.phase, CallPhase.ringing);
    expect(media.joined, isTrue);
    expect(s.title, 'Ben');

    server.state = view('accepted', status: 'active');
    await settle();
    expect(s.phase, CallPhase.connecting);

    media.someoneJoins();
    expect(s.phase, CallPhase.talking);
    expect(s.talkingSince, isNotNull);

    await s.hangUp();
    expect(s.phase, CallPhase.ended);
    expect(s.endText, 'Anruf beendet');
    expect(media.left, isTrue);
    expect(server.paths.last, endsWith('/leave'));
    s.dispose();
  });

  test('busy person: the caller hears it at once', () async {
    final server = FakeServer()..state = view('busy', status: 'ended');
    final media = FakeMedia();
    final s = session(server, media);
    await s.startOutgoing(ben0, video: false);
    await settle();
    expect(s.phase, CallPhase.ended);
    expect(s.endText, 'Besetzt – Ben telefoniert gerade.');
    expect(media.joined, isFalse);
    s.dispose();
  });

  test('declined while ringing', () async {
    final server = FakeServer();
    final media = FakeMedia();
    final s = session(server, media);
    await s.startOutgoing(ben0, video: false);
    server.state = view('declined', status: 'ended');
    await settle();
    expect(s.phase, CallPhase.ended);
    expect(s.endText, 'Ben hat abgelehnt.');
    expect(media.left, isTrue);
    s.dispose();
  });

  test('nobody reachable: no pretend ringing', () async {
    final server = FakeServer()..reached = 0;
    final media = FakeMedia();
    final s = session(server, media);
    await s.startOutgoing(ben0, video: false);
    expect(s.phase, CallPhase.ended);
    expect(s.endText, 'Ben ist gerade nicht erreichbar.');
    s.dispose();
  });

  test('a refused call shows the server message', () async {
    final server = FakeServer()..failWith = 409;
    final s = session(server, FakeMedia());
    await s.startOutgoing(ben0, video: false);
    expect(s.phase, CallPhase.ended);
    expect(s.endText, server.error);
    expect(server.paths.where((p) => p.endsWith('/leave')), isEmpty);
    s.dispose();
  });

  test('incoming call: answer joins and talks with the caller', () async {
    final server = FakeServer()..state = view('accepted', status: 'active');
    final media = FakeMedia()..remote = 1;
    final s = CallSession(
        api: server.api(),
        media: media,
        me: ben,
        myName: 'Ben',
        pollEvery: const Duration(milliseconds: 20));
    await s.answerIncoming(callId, video: false, peerName: 'Anna');
    expect(server.paths.first, endsWith('/answer'));
    expect(media.joined, isTrue);
    expect(s.phase, CallPhase.talking);
    expect(s.title, 'Anna');
    await s.hangUp();
    s.dispose();
  });

  test('the other person hangs up: the call ends here too', () async {
    final server = FakeServer()..state = view('accepted', status: 'active');
    final media = FakeMedia();
    final s = session(server, media);
    await s.startOutgoing(ben0, video: false);
    media.someoneJoins();
    expect(s.phase, CallPhase.talking);
    media.remote = 0;
    server.state = view('left', status: 'ended');
    await settle();
    expect(s.phase, CallPhase.ended);
    expect(s.endText, 'Anruf beendet');
    s.dispose();
  });

  test('ringing pushes that come too late only count as missed', () {
    final now = DateTime(2026, 12, 19, 12);
    final fresh = {
      'sent_at':
          '${now.subtract(const Duration(seconds: 5)).millisecondsSinceEpoch}',
      'ring_seconds': '45',
    };
    final late = {
      'sent_at':
          '${now.subtract(const Duration(seconds: 60)).millisecondsSinceEpoch}',
      'ring_seconds': '45',
    };
    expect(CallRinger.isStale(fresh, now), isFalse);
    expect(CallRinger.isStale(late, now), isTrue);
    expect(CallRinger.kindOf({'video': '1'}), 'Videoanruf');
    expect(CallRinger.kindOf({'video': '0', 'group': '1'}), 'Gruppenanruf');
  });

  test('call log lines read like a phone', () {
    final now = DateTime(2026, 12, 19, 15);
    CallLogEntry e(bool out, String my, int sec,
            {String other = 'left', bool video = false}) =>
        CallLogEntry(
            id: 'x',
            video: video,
            outgoing: out,
            myState: my,
            seconds: sec,
            when: now,
            others: [
              CallMember(id: ben, name: 'Ben', avatar: null, state: other)
            ]);
    expect(callLine(e(false, 'missed', 0)), 'Verpasst');
    expect(callLine(e(true, 'left', 0, other: 'busy')), 'Besetzt');
    expect(callLine(e(true, 'left', 0, other: 'declined')), 'Abgelehnt');
    expect(callLine(e(true, 'left', 192)), 'Ausgehend · 03:12');
    expect(callLine(e(false, 'left', 3725, video: true)),
        'Video · Eingehend · 1:02:05');
    expect(callWhen(DateTime(2026, 12, 19, 9, 5), now), 'Heute, 09:05');
    expect(callWhen(DateTime(2026, 12, 18, 21, 40), now), 'Gestern, 21:40');
    expect(callWhen(DateTime(2026, 11, 2, 8, 0), now), '2.11., 08:00');
  });

  test('server errors become readable messages', () async {
    final api =
        CallApi(client: MockClient((_) async => http.Response('kaputt', 500)));
    await expectLater(
        api.history(),
        throwsA(isA<CallError>()
            .having((e) => e.message, 'message', contains('nicht geklappt'))));
  });
}
