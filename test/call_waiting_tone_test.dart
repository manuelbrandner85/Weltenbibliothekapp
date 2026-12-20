// The caller hears a tone until somebody answers, and never longer.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/calls/call_session.dart';
import 'package:weltenbibliothek/services/calls/call_waiting_tone.dart';

class _Media extends ChangeNotifier implements CallMedia {
  @override
  bool connected = false;
  @override
  bool speakerOn = false;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Session extends ChangeNotifier implements CallSession {
  @override
  CallPhase phase = CallPhase.starting;
  @override
  final _Media media = _Media();

  void go(CallPhase p, {bool? connected}) {
    phase = p;
    if (connected != null) media.connected = connected;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Player implements WaitingTonePlayer {
  final log = <String>[];
  @override
  Future<void> prepare() async => log.add('prepare');
  @override
  Future<void> play({required bool speaker}) async =>
      log.add(speaker ? 'play loud' : 'play');
  @override
  Future<void> stop() async => log.add('stop');
}

void main() {
  test('sounds once the line stands, ends with the answer', () {
    final s = _Session();
    final p = _Player();
    CallWaitingTone(s, player: p);
    expect(p.log, ['prepare']);
    s.go(CallPhase.ringing);
    expect(p.log, ['prepare']);
    s.go(CallPhase.ringing, connected: true);
    s.go(CallPhase.ringing);
    expect(p.log, ['prepare', 'play']);
    s.go(CallPhase.connecting);
    s.go(CallPhase.talking);
    s.go(CallPhase.ended);
    expect(p.log, ['prepare', 'play', 'stop']);
  });

  test('video calls: on the loudspeaker, ends when nobody answers', () {
    final s = _Session()..media.speakerOn = true;
    final p = _Player();
    CallWaitingTone(s, player: p);
    s.go(CallPhase.ringing, connected: true);
    s.go(CallPhase.ended);
    expect(p.log, ['prepare', 'play loud', 'stop']);
  });

  test('nobody reachable: no tone at all', () {
    final s = _Session();
    final p = _Player();
    CallWaitingTone(s, player: p);
    s.go(CallPhase.ended);
    expect(p.log, ['prepare', 'stop']);
  });
}
