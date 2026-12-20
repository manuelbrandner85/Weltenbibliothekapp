// After a call the phone must be free again: whatever way the call ended,
// its registration with Android has to be taken back.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/calls/call_api.dart';
import 'package:weltenbibliothek/services/calls/call_line.dart';
import 'package:weltenbibliothek/services/calls/call_ringer.dart';
import 'package:weltenbibliothek/services/calls/call_session.dart';

class _Session extends ChangeNotifier implements CallSession {
  @override
  CallPhase phase = CallPhase.connecting;
  @override
  CallInfo? call;

  void go(CallPhase p) {
    phase = p;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Behaves like the plugin: a list of calls the phone holds.
class _Phone {
  final held = <Map<String, dynamic>>[];
  final log = <String>[];

  Future<Object?> handle(MethodCall m) async {
    final args = m.arguments;
    final id = args is Map ? '${args['id']}' : '';
    switch (m.method) {
      case 'activeCalls':
        return held;
      case 'showCallkitIncoming':
        held.add({
          'id': id,
          'isAccepted': false,
          'extra': Map<String, dynamic>.from((args as Map)['extra'] as Map),
        });
      case 'endCall':
        held.removeWhere((c) => c['id'] == id);
    }
    if (m.method != 'activeCalls') log.add('${m.method} $id');
    return true;
  }

  void accept(String id) =>
      held.firstWhere((c) => c['id'] == id)['isAccepted'] = true;
}

Map<String, dynamic> push(String id, {int ago = 0}) => {
      'type': 'call_incoming',
      'call_id': id,
      'caller_name': 'Ben',
      'sent_at': '${DateTime.now().millisecondsSinceEpoch - ago}',
    };

Future<void> wait([int ms = 60]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Phone phone;

  setUp(() {
    phone = _Phone();
    CallRinger.settle = const Duration(milliseconds: 100);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('flutter_callkit_incoming'), phone.handle);
  });

  test('too late to answer: the phone is free again', () async {
    await CallRinger.ring(push('a'));
    phone.accept('a');
    // The server says the call is over, so the session never gets a call.
    final s = _Session();
    CallLine(s, incomingCallId: 'a');
    s.go(CallPhase.ended);
    await wait(250);
    expect(phone.held, isEmpty);
  });

  test('ends without any page open', () async {
    await CallRinger.ring(push('b'));
    phone.accept('b');
    final s = _Session();
    CallLine(s, incomingCallId: 'b');
    s.go(CallPhase.talking);
    s.go(CallPhase.talking);
    await wait();
    expect(phone.log.where((l) => l == 'callConnected b'), hasLength(1));
    s.go(CallPhase.ended);
    await wait(250);
    expect(phone.held, isEmpty);
  });

  test('cancelled right after it rang: silent at once, ended when safe',
      () async {
    await CallRinger.ring(push('c'));
    final stop = CallRinger.stop({'call_id': 'c', 'reason': 'ended'});
    await wait(20);
    expect(phone.log, ['showCallkitIncoming c', 'hideCallkitIncoming c']);
    expect(phone.held, hasLength(1));
    await stop;
    expect(phone.held, isEmpty);
  });

  test('the same push twice rings once', () async {
    await Future.wait([CallRinger.ring(push('d')), CallRinger.ring(push('d'))]);
    expect(phone.held, hasLength(1));
    await CallRinger.ended('d');
    expect(phone.held, isEmpty);
    // Invited again later.
    await CallRinger.ring(push('d'));
    expect(phone.held, hasLength(1));
  });

  test('the call just taken wins over a leftover of an earlier one', () async {
    phone.held.add(
        {'id': 'old', 'isAccepted': true, 'extra': push('old', ago: 600000)});
    phone.held.add(
        {'id': 'older', 'isAccepted': true, 'extra': push('x', ago: 60000)});
    await CallRinger.ring(push('new'));
    expect((await CallRinger.acceptedCall())?.id, 'older');
    phone.accept('new');
    expect((await CallRinger.acceptedCall())?.id, 'new');
    phone.held.removeWhere((c) => c['id'] != 'old');
    expect(await CallRinger.acceptedCall(), isNull);
  });

  test('leftovers go, a ringing call stays', () async {
    phone.held.add(
        {'id': 'old', 'isAccepted': true, 'extra': push('old', ago: 600000)});
    await CallRinger.ring(push('e'));
    await CallRinger.releaseLeftovers();
    expect(phone.held.map((c) => c['id']), ['e']);
  });
}
