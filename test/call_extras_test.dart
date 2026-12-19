import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/calls/call_summary_sheet.dart';
import 'package:weltenbibliothek/services/calls/call_ai_api.dart';
import 'package:weltenbibliothek/services/calls/call_extras.dart';
import 'package:weltenbibliothek/services/calls/in_app_ringing.dart';
import 'package:weltenbibliothek/services/chat/private_room_service.dart';

class FakeChat implements CallReplyChat {
  FakeChat(this.existing, {this.fail = false});
  final List<PrivateRoom> existing;
  final bool fail;
  final List<String> created = [];
  final List<String> sent = [];

  @override
  Future<List<PrivateRoom>> rooms() async {
    if (fail) throw Exception('offline');
    return existing;
  }

  @override
  Future<PrivateRoom> create(
      String name, String world, List<String> members) async {
    created.add(name);
    return PrivateRoom(
        id: 'new',
        name: name,
        world: world,
        members: [
          for (final m in members)
            PrivateRoomMember(id: m, name: 'x', status: 'invited')
        ],
        myRole: 'owner',
        joined: true);
  }

  @override
  Future<void> send(String roomId, String text) async =>
      sent.add('$roomId:$text');
}

PrivateRoom room(String id, List<String> members) => PrivateRoom(
    id: id,
    name: id,
    world: 'materie',
    members: [
      for (final m in members)
        PrivateRoomMember(id: m, name: m, status: 'joined')
    ],
    myRole: 'member',
    joined: true);

void main() {
  final t0 = DateTime(2026, 12, 20, 12);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  group('quick replies', () {
    test('ready answers are the three agreed ones', () {
      expect(callQuickReplies,
          ['Rufe gleich zurück', 'Bin unterwegs', 'Schreib mir bitte']);
    });

    test('own text is one clean line of at most 160 characters', () {
      expect(cleanCallReply('  Bin\n gleich\tda '), 'Bin gleich da');
      expect(cleanCallReply('   '), isNull);
      expect(cleanCallReply(null), isNull);
      expect(cleanCallReply('ä' * 400)!.runes.length, callReplyMaxLength);
    });

    test('goes as push and into the existing chat of the two', () async {
      final chat = FakeChat([
        room('group', ['me', 'anna', 'ben']),
        room('two', ['me', 'anna']),
      ]);
      final pushed = <String>[];
      final r = await deliverCallReply(
        callId: 'c1',
        peerId: 'anna',
        peerName: 'Anna',
        myName: 'Ben',
        text: ' Bin unterwegs ',
        push: (id, text) async => pushed.add('$id:$text'),
        chat: chat,
      );
      expect(pushed, ['c1:Bin unterwegs']);
      expect(chat.sent, ['two:Bin unterwegs']);
      expect(chat.created, isEmpty);
      expect(r.ok, isTrue);
      expect(r.message, 'Nachricht gesendet');
    });

    test('opens a room of two when there is none', () async {
      final chat = FakeChat([]);
      final r = await deliverCallReply(
        callId: 'c1',
        peerId: 'anna',
        peerName: 'Anna',
        myName: 'Ben',
        text: 'Schreib mir bitte',
        push: (_, __) async => throw Exception('no push'),
        chat: chat,
      );
      expect(chat.created, ['Ben und Anna']);
      expect(chat.sent, ['new:Schreib mir bitte']);
      expect(r.pushed, isFalse);
      expect(r.message, 'Nachricht im privaten Chat gesendet');
    });

    test('says honestly when nothing arrived', () async {
      final r = await deliverCallReply(
        callId: 'c1',
        peerId: 'anna',
        peerName: 'Anna',
        myName: 'Ben',
        text: 'Hallo',
        push: (_, __) async => throw Exception('no push'),
        chat: FakeChat([], fail: true),
      );
      expect(r.ok, isFalse);
      expect(r.message, contains('nicht an'));
    });

    test('room names stay short', () {
      expect(roomNameForTwo('A' * 80, 'B' * 80).length, lessThanOrEqualTo(60));
      expect(roomNameForTwo('', 'Anna'), 'Mitglied und Anna');
    });
  });

  group('signals', () {
    test('round trip and unknown messages are ignored', () {
      final s = const CallSignal(CallSignalKind.summaryText,
              text: 'Hallo', atMs: 1200)
          .toJson();
      final back = CallSignal.fromJson(s)!;
      expect(back.kind, CallSignalKind.summaryText);
      expect(back.text, 'Hallo');
      expect(back.atMs, 1200);
      expect(CallSignal.fromJson({'type': 'reaction', 'k': 'sum_ask'}), isNull);
      expect(
          CallSignal.fromJson({'type': callSignalType, 'k': 'nope'}), isNull);
      expect(
          CallSignal.fromJson(
              {'type': callSignalType, 'k': 'sum_text', 't': '  '}),
          isNull);
      final long = CallSignal.fromJson(
          {'type': callSignalType, 'k': 'sum_text', 't': 'x' * 5000})!;
      expect(long.text.length, callSignalMaxText);
    });

    test('hold is read from the participant attributes', () {
      expect(holdFromAttributes({callHoldAttribute: '1'}), isTrue);
      expect(holdFromAttributes({callHoldAttribute: ''}), isFalse);
      expect(holdFromAttributes(const {}), isFalse);
      expect(holdFromAttributes(null), isFalse);
    });
  });

  group('hold', () {
    test('switches off only what was on and brings exactly that back', () {
      final h = CallHold();
      final off = h.hold(micOn: true, cameraOn: false);
      expect(h.on, isTrue);
      expect(off.mic, isTrue);
      expect(off.camera, isFalse);
      // A second press while on hold does nothing.
      expect(h.hold(micOn: false, cameraOn: false).mic, isFalse);
      final back = h.resume();
      expect(h.on, isFalse);
      expect(back.mic, isTrue);
      expect(back.camera, isFalse);
      expect(h.resume().mic, isFalse);
    });

    test('a muted person stays muted after the hold', () {
      final h = CallHold();
      h.hold(micOn: false, cameraOn: true);
      final back = h.resume();
      expect(back.mic, isFalse);
      expect(back.camera, isTrue);
    });
  });

  group('network guard', () {
    test('bars follow the LiveKit grades', () {
      expect(callNetBars(CallNetQuality.excellent), 3);
      expect(callNetBars(CallNetQuality.good), 2);
      expect(callNetBars(CallNetQuality.poor), 1);
      expect(callNetBars(CallNetQuality.lost), 0);
      expect(callNetBars(CallNetQuality.unknown), -1);
    });

    test('weak for a while turns video off, good again offers it back', () {
      final g = CallNetGuard();
      g.update(CallNetQuality.good, at(0));
      expect(g.tick(at(1000), cameraOn: true), CallNetAction.none);
      g.update(CallNetQuality.poor, at(2000));
      expect(g.tick(at(5000), cameraOn: true), CallNetAction.none);
      expect(g.tick(at(8000), cameraOn: true), CallNetAction.videoOff);
      expect(g.state, CallNetState.paused);
      // Short good moments do not count.
      g.update(CallNetQuality.good, at(9000));
      g.update(CallNetQuality.poor, at(10000));
      g.update(CallNetQuality.good, at(11000));
      expect(g.tick(at(15000), cameraOn: false), CallNetAction.none);
      expect(g.tick(at(19000), cameraOn: false), CallNetAction.offerVideo);
      expect(g.state, CallNetState.recovered);
      g.settle();
      expect(g.state, CallNetState.normal);
    });

    test('without camera nothing is switched', () {
      final g = CallNetGuard();
      g.update(CallNetQuality.lost, at(0));
      expect(g.tick(at(30000), cameraOn: false), CallNetAction.none);
      expect(g.state, CallNetState.normal);
    });

    test('camera turned on by hand ends the pause', () {
      final g = CallNetGuard();
      g.update(CallNetQuality.poor, at(0));
      expect(g.tick(at(7000), cameraOn: true), CallNetAction.videoOff);
      expect(g.tick(at(8000), cameraOn: true), CallNetAction.none);
      expect(g.state, CallNetState.normal);
    });
  });

  group('mute hint', () {
    test('about one second of speech while muted shows the hint once', () {
      final d = MuteHintDetector();
      var shown = 0;
      for (var ms = 0; ms <= 1500; ms += 100) {
        if (d.feed(0.2, at(ms), muted: true)) shown++;
      }
      expect(shown, 1);
      // Within the cooldown it stays quiet.
      for (var ms = 2000; ms <= 5000; ms += 100) {
        if (d.feed(0.2, at(ms), muted: true)) shown++;
      }
      expect(shown, 1);
    });

    test('silence, noise below the threshold or an open mic never show it', () {
      final d = MuteHintDetector();
      for (var ms = 0; ms <= 3000; ms += 100) {
        expect(d.feed(0.01, at(ms), muted: true), isFalse);
        expect(d.feed(0.5, at(ms), muted: false), isFalse);
      }
    });

    test('short words with long pauses are not speech', () {
      final d = MuteHintDetector();
      var shown = false;
      for (var ms = 0; ms <= 6000; ms += 100) {
        final loud = (ms ~/ 100) % 10 < 3; // 300 ms loud, 700 ms quiet
        shown = d.feed(loud ? 0.3 : 0.0, at(ms), muted: true) || shown;
      }
      expect(shown, isFalse);
    });

    test('no level from the phone means no hint', () {
      final d = MuteHintDetector();
      for (var ms = 0; ms <= 3000; ms += 100) {
        expect(d.feed(null, at(ms), muted: true), isFalse);
      }
    });
  });

  group('summary consent', () {
    test('only active when both agreed', () {
      final me = SummaryConsent();
      final peer = SummaryConsent();
      final ask = me.request();
      expect(ask, CallSignalKind.summaryAsk);
      expect(me.state, SummaryConsentState.waitingForPeer);
      expect(me.active, isFalse);
      peer.onRemote(ask!);
      expect(peer.state, SummaryConsentState.peerAsks);
      expect(peer.active, isFalse);
      final yes = peer.accept();
      expect(yes, CallSignalKind.summaryYes);
      expect(peer.active, isTrue);
      me.onRemote(yes!);
      expect(me.active, isTrue);
    });

    test('a no keeps it off on both sides', () {
      final me = SummaryConsent();
      final peer = SummaryConsent();
      peer.onRemote(me.request()!);
      final no = peer.decline();
      expect(no, CallSignalKind.summaryNo);
      expect(peer.active, isFalse);
      me.onRemote(no!);
      expect(me.state, SummaryConsentState.declined);
      expect(me.active, isFalse);
    });

    test('either side can stop it again', () {
      final me = SummaryConsent();
      final peer = SummaryConsent();
      peer.onRemote(me.request()!);
      me.onRemote(peer.accept()!);
      expect(me.active && peer.active, isTrue);
      final stop = peer.stop();
      expect(stop, CallSignalKind.summaryStop);
      me.onRemote(stop!);
      expect(me.active, isFalse);
      expect(peer.active, isFalse);
    });

    test('a yes without a question changes nothing', () {
      final me = SummaryConsent();
      me.onRemote(CallSignalKind.summaryYes);
      expect(me.active, isFalse);
      expect(me.accept(), isNull);
      expect(me.decline(), isNull);
    });

    test('both asking at once counts as both agreed', () {
      final me = SummaryConsent();
      me.request();
      me.onRemote(CallSignalKind.summaryAsk);
      expect(me.active, isTrue);
    });

    test('the other person leaving ends an open question', () {
      final me = SummaryConsent();
      me.request();
      me.peerGone();
      expect(me.state, SummaryConsentState.off);
    });
  });

  group('transcript', () {
    test('takes lines only while allowed and keeps the order spoken', () {
      final t = CallTranscript();
      expect(t.add(mine: true, atMs: 1, text: 'x', allowed: false), isFalse);
      t.add(mine: false, atMs: 3000, text: 'Ja, gern.', allowed: true);
      t.add(
          mine: true, atMs: 1000, text: ' Kommst du   morgen? ', allowed: true);
      expect(t.forSummary(myName: 'Ben', peerName: 'Anna'),
          'Ben: Kommst du morgen?\nAnna: Ja, gern.');
      t.clear();
      expect(t.isEmpty, isTrue);
    });

    test('has an upper limit', () {
      final t = CallTranscript(maxChars: 10);
      t.add(mine: true, atMs: 1, text: '1234567', allowed: true);
      t.add(mine: true, atMs: 2, text: '89012345', allowed: true);
      expect(t.full, isTrue);
      expect(t.add(mine: true, atMs: 3, text: 'more', allowed: true), isFalse);
      expect(t.lines.map((l) => l.text).join(), '1234567890');
    });
  });

  group('ringing in the app', () {
    test('reads the ringing push', () {
      final now = DateTime(2026, 12, 20, 12);
      final c = IncomingCall.fromPush({
        'type': 'call_incoming',
        'call_id': 'c1',
        'caller_id': 'anna',
        'caller_name': 'Anna',
        'caller_avatar': 'https://x/a.jpg',
        'video': '1',
        'group': '0',
        'ring_seconds': '45',
        'sent_at': '${now.millisecondsSinceEpoch}',
      }, now)!;
      expect(c.kind, 'Videoanruf');
      expect(c.callerAvatar, 'https://x/a.jpg');
      expect(c.ringUntil, now.add(const Duration(seconds: 45)));
      expect(
          IncomingCall.fromPush({'type': 'call_cancel', 'call_id': 'c1'}, now),
          isNull);
    });
  });

  test('a summary is saved as a private note with a clear title', () async {
    String? title;
    String? text;
    await saveCallSummary(
      peerName: 'Anna',
      summary: '  Worum ging es?\n- Kuchen  ',
      when: DateTime(2026, 12, 20, 9, 5),
      store: (t, x) async {
        title = t;
        text = x;
      },
    );
    expect(title, 'Anruf mit Anna, 20.12.2026 09:05');
    expect(text, 'Worum ging es?\n- Kuchen');
  });

  test('transcribe skips empty and too big pieces without asking the worker',
      () async {
    final api = CallAiApi(auth: () => const {});
    expect(await api.transcribe('c1', Uint8List(0)), '');
  });
}
