import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/services/calls/call_ai_api.dart';
import 'package:weltenbibliothek/services/calls/call_api.dart';
import 'package:weltenbibliothek/services/calls/call_extras.dart';
import 'package:weltenbibliothek/services/calls/call_extras_controller.dart';
import 'package:weltenbibliothek/services/calls/call_mic_pieces.dart';
import 'package:weltenbibliothek/services/calls/call_session.dart';

const me = '11111111-1111-4111-8111-111111111111';
const ben = '22222222-2222-4222-8222-222222222222';
const eve = '44444444-4444-4444-8444-444444444444';
const callId = '33333333-3333-4333-8333-333333333333';

Map<String, dynamic> view(String benState, {String status = 'active'}) => {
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

class FakeLink implements CallLink {
  final StreamController<Map<String, dynamic>> incoming =
      StreamController<Map<String, dynamic>>.broadcast();
  final List<String> sentTo = [];
  final List<Map<String, Object>> sent = [];
  List<String> identities = [ben];

  void from(String who, CallSignalKind kind, {String text = '', int at = 0}) =>
      incoming.add({
        ...CallSignal(kind, text: text, atMs: at).toJson(),
        'from': who,
      });

  @override
  Stream<Map<String, dynamic>> get signals => incoming.stream;
  @override
  Future<bool> send(Map<String, Object> data, {required String to}) async {
    sent.add(data);
    sentTo.add(to);
    return true;
  }

  @override
  List<String> get remoteIdentities => identities;
  @override
  Future<bool> setHold(bool on) async => true;
  @override
  bool get peerHolds => false;
  @override
  CallNetQuality get quality => CallNetQuality.good;
  @override
  Future<double?> micLevel() async => null;
  @override
  Future<bool> headset() async => false;
  @override
  Stream<Object?> get deviceChanges => const Stream.empty();
  @override
  Future<void> silenceOthers(bool silent) async {}
}

class FakePieces implements CallMicPieces {
  CallPieceSink? sink;
  bool _running = false;
  @override
  bool get running => _running;
  @override
  Future<bool> start(CallPieceSink s) async {
    sink = s;
    _running = true;
    return true;
  }

  @override
  Future<void> stop() async => _running = false;

  void say() => sink?.call(Uint8List.fromList(List.filled(3000, 1)), 0);
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 80));

class Setup {
  Setup._(this.session, this.extras, this.link, this.pieces, this.media,
      this.summarized);
  final CallSession session;
  final CallExtras extras;
  final FakeLink link;
  final FakePieces pieces;
  final FakeMedia media;
  final List<String> summarized;

  /// While set, the AI answers only once it completes.
  Completer<void>? slowAi;
  bool ended = false;

  static Future<Setup> talking() async {
    var state = view('ringing', status: 'ringing');
    final api = CallApi(client: MockClient((req) async {
      final body = req.url.path.endsWith('/start')
          ? {'call': state, 'rang': 1, 'reached': 1}
          : {'call': state};
      return http.Response(json.encode(body), 200,
          headers: {'content-type': 'application/json; charset=utf-8'});
    }));
    late Setup setup;
    final summarized = <String>[];
    final ai = CallAiApi(
      auth: () => const {},
      client: MockClient((req) async {
        await setup.slowAi?.future;
        final body = json.decode(req.body) as Map<String, dynamic>;
        if (req.url.path.endsWith('/transcribe')) {
          return http.Response(
              json.encode({'text': 'Ich bringe Kuchen.'}), 200);
        }
        summarized.add('${body['transcript']}');
        return http.Response(
            json.encode({'summary': 'Worum ging es?\n- Kuchen'}), 200);
      }),
    );
    final media = FakeMedia();
    final s = CallSession(
      api: api,
      media: media,
      me: me,
      myName: 'Anna',
      pollEvery: const Duration(milliseconds: 20),
      giveUpAfter: const Duration(seconds: 5),
    );
    await s.startOutgoing([
      const CallMember(id: ben, name: 'Ben', avatar: null, state: 'ringing')
    ], video: false);
    state = view('accepted');
    media.someoneJoins();
    await settle();
    expect(s.phase, CallPhase.talking);
    final link = FakeLink();
    final pieces = FakePieces();
    final x = CallExtras(
      session: s,
      link: link,
      ai: ai,
      pieces: pieces,
      onEnded: (_) => setup.ended = true,
    )..start();
    setup = Setup._(s, x, link, pieces, media, summarized);
    return setup;
  }

  Future<void> bothAgree() async {
    await extras.toggleSummary();
    link.from(ben, CallSignalKind.summaryYes);
    await settle();
    expect(extras.consent.active, isTrue);
  }

  Future<void> hangUp() async {
    await session.hangUp();
    await settle();
    expect(ended, isTrue);
  }

  void dispose() {
    extras.dispose();
    session.dispose();
  }
}

void main() {
  test('both agree until the end: a summary of both sides', () async {
    final t = await Setup.talking();
    await t.bothAgree();
    expect(t.pieces.running, isTrue);
    t.pieces.say();
    t.link.from(ben, CallSignalKind.summaryText,
        text: 'Dann bis Samstag.', at: 999999);
    await settle();
    // My piece went only to Ben, never to the room.
    expect(t.link.sentTo.toSet(), {ben});
    expect(t.link.sent.last['k'], 'sum_text');
    await t.hangUp();
    expect(t.extras.summaryWanted, isTrue);
    final sum = await t.extras.finish(myName: 'Anna', peerName: 'Ben');
    expect(sum, contains('Kuchen'));
    expect(t.summarized.single,
        'Anna: Ich bringe Kuchen.\nBen: Dann bis Samstag.');
    expect(t.extras.transcript.isEmpty, isTrue);
    t.dispose();
  });

  test('the other person takes it back: no summary, transcript gone', () async {
    final t = await Setup.talking();
    await t.bothAgree();
    t.pieces.say();
    await settle();
    expect(t.extras.transcript.isEmpty, isFalse);
    t.link.from(ben, CallSignalKind.summaryStop);
    await settle();
    expect(t.extras.consent.active, isFalse);
    expect(t.extras.transcript.isEmpty, isTrue);
    expect(t.pieces.running, isFalse);
    await t.hangUp();
    expect(t.extras.summaryWanted, isFalse);
    expect(await t.extras.finish(myName: 'Anna', peerName: 'Ben'), isNull);
    expect(t.summarized, isEmpty);
    t.dispose();
  });

  test('asked but never answered: the call ends without a summary', () async {
    final t = await Setup.talking();
    await t.extras.toggleSummary();
    expect(t.extras.consent.state, SummaryConsentState.waitingForPeer);
    expect(t.pieces.running, isFalse);
    await t.hangUp();
    expect(await t.extras.finish(myName: 'Anna', peerName: 'Ben'), isNull);
    expect(t.summarized, isEmpty);
    t.dispose();
  });

  test('signals from anybody but the other person are ignored', () async {
    final t = await Setup.talking();
    t.link.from(eve, CallSignalKind.summaryAsk);
    await settle();
    expect(t.extras.consent.state, SummaryConsentState.off);
    await t.extras.toggleSummary();
    t.link.from(eve, CallSignalKind.summaryYes);
    await settle();
    expect(t.extras.consent.active, isFalse);
    t.dispose();
  });

  test('an answer that arrives after closing the page changes nothing',
      () async {
    final slow = Completer<void>();
    var asked = 0;
    final s = CallSession(
      api: CallApi(client: MockClient((req) async {
        if (!req.url.path.endsWith('/start') && asked++ == 0) {
          await slow.future;
        }
        return http.Response(
            json.encode({
              'call': view('ringing', status: 'ringing'),
              'rang': 1,
              'reached': 1
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      })),
      media: FakeMedia(),
      me: me,
      myName: 'Anna',
      pollEvery: const Duration(milliseconds: 20),
      giveUpAfter: const Duration(seconds: 5),
    );
    await s.startOutgoing([
      const CallMember(id: ben, name: 'Ben', avatar: null, state: 'ringing')
    ], video: false);
    await settle();
    expect(asked, greaterThan(0));
    s.dispose();
    slow.complete();
    await settle(); // used to throw "used after being disposed"
  });

  test('a third person in the room ends the summary and drops the text',
      () async {
    final t = await Setup.talking();
    await t.bothAgree();
    t.pieces.say();
    await settle();
    t.link.identities = [ben, eve];
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    expect(t.extras.consent.state, SummaryConsentState.off);
    expect(t.extras.transcript.isEmpty, isTrue);
    expect(t.pieces.running, isFalse);
    // Nothing more is sent into a room with three people.
    final before = t.link.sent.length;
    await t.extras.toggleSummary();
    expect(t.link.sent.length, before);
    t.dispose();
  });

  test('the other person hangs up: the agreed summary stays possible',
      () async {
    final t = await Setup.talking();
    await t.bothAgree();
    t.pieces.say();
    await settle();
    // The room is empty a moment before the server ends the call.
    t.link.identities = [];
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    expect(t.pieces.running, isFalse);
    await t.hangUp();
    expect(t.extras.summaryWanted, isTrue);
    expect(await t.extras.finish(myName: 'Anna', peerName: 'Ben'), isNotNull);
    t.dispose();
  });

  test('the other person leaves and the call goes on: text gone, no summary',
      () async {
    final t = await Setup.talking();
    await t.bothAgree();
    t.pieces.say();
    await settle();
    t.link.identities = [];
    await Future<void>.delayed(
        CallExtras.peerGoneLimit + const Duration(milliseconds: 2300));
    expect(t.extras.consent.state, SummaryConsentState.off);
    expect(t.extras.transcript.isEmpty, isTrue);
    await t.hangUp();
    expect(await t.extras.finish(myName: 'Anna', peerName: 'Ben'), isNull);
    expect(t.summarized, isEmpty);
    t.dispose();
  });

  test('the other person comes back: both have to agree again', () async {
    final t = await Setup.talking();
    await t.bothAgree();
    t.pieces.say();
    await settle();
    t.link.identities = [];
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    t.link.identities = [ben];
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    expect(t.extras.consent.state, SummaryConsentState.off);
    expect(t.extras.transcript.isEmpty, isTrue);
    expect(t.pieces.running, isFalse);
    expect(t.link.sent.last['k'],
        const CallSignal(CallSignalKind.summaryStop).toJson()['k']);
    t.dispose();
  });

  test('the other person leaves without having agreed: no summary', () async {
    final t = await Setup.talking();
    await t.extras.toggleSummary();
    t.link.identities = [];
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    expect(t.extras.consent.state, SummaryConsentState.off);
    await t.hangUp();
    expect(await t.extras.finish(myName: 'Anna', peerName: 'Ben'), isNull);
    expect(t.summarized, isEmpty);
    t.dispose();
  });

  test('a piece from before a revoke never lands in a new agreement', () async {
    final t = await Setup.talking();
    await t.bothAgree();
    final ai = t.slowAi = Completer<void>();
    t.pieces.say();
    await settle();
    t.link.from(ben, CallSignalKind.summaryStop);
    await settle();
    await t.bothAgree();
    ai.complete();
    await settle();
    expect(t.extras.consent.active, isTrue);
    expect(t.extras.transcript.isEmpty, isTrue);
    t.dispose();
  });
}
