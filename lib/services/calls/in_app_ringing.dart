// The ringing screen inside the app, for calls that come in while the app is
// open. The phone's own ringing (sound, lock screen) keeps running through
// CallRinger; this screen only gives bigger buttons and "Mit Nachricht
// ablehnen". Whatever is pressed first wins: the app screen or the phone's.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

import '../../core/app_navigator_key.dart';
import 'call_ringer.dart';

/// A call that rings on this phone right now.
class IncomingCall {
  const IncomingCall({
    required this.callId,
    required this.callerId,
    required this.callerName,
    this.callerAvatar,
    this.video = false,
    this.group = false,
    required this.ringUntil,
  });

  final String callId;
  final String callerId;
  final String callerName;
  final String? callerAvatar;
  final bool video;
  final bool group;
  final DateTime ringUntil;

  /// "Sprachanruf" / "Videoanruf" / "Gruppenanruf".
  String get kind => group
      ? (video ? 'Gruppen-Videoanruf' : 'Gruppenanruf')
      : (video ? 'Videoanruf' : 'Sprachanruf');

  /// From the push data of a ringing call; null when it is not one.
  static IncomingCall? fromPush(Map<String, dynamic> data, DateTime now) {
    final id = '${data['call_id'] ?? ''}';
    if (id.isEmpty || '${data['type'] ?? ''}' != 'call_incoming') return null;
    final sent = int.tryParse('${data['sent_at'] ?? ''}');
    final ring =
        int.tryParse('${data['ring_seconds'] ?? ''}') ?? CallRinger.ringSeconds;
    final start =
        sent == null ? now : DateTime.fromMillisecondsSinceEpoch(sent);
    final avatar = '${data['caller_avatar'] ?? ''}';
    final name = '${data['caller_name'] ?? ''}'.trim();
    return IncomingCall(
      callId: id,
      callerId: '${data['caller_id'] ?? ''}',
      callerName: name.isEmpty ? 'Mitglied' : name,
      callerAvatar: avatar.startsWith('http') ? avatar : null,
      video: '${data['video']}' == '1',
      group: '${data['group']}' == '1',
      ringUntil: start.add(Duration(seconds: ring)),
    );
  }
}

typedef IncomingCallBuilder = Widget Function(IncomingCall call);

class InAppRinging extends ChangeNotifier {
  InAppRinging._();
  static final InAppRinging instance = InAppRinging._();

  /// Builds the ringing screen; set once at start (keeps this file free of
  /// the screen).
  IncomingCallBuilder? builder;

  IncomingCall? _current;
  IncomingCall? get current => _current;
  Timer? _timeout;

  /// Shows the ringing screen for a push that rings while the app is open.
  Future<void> offer(Map<String, dynamic> data) async {
    final call = IncomingCall.fromPush(data, DateTime.now());
    final b = builder;
    if (call == null || b == null) return;
    if (!call.ringUntil.isAfter(DateTime.now())) return;
    if (_current?.callId == call.callId) return;
    _current = call;
    notifyListeners();
    _timeout?.cancel();
    _timeout = Timer(
        call.ringUntil.difference(DateTime.now()), () => dismiss(call.callId));
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    unawaited(nav.push(PageRouteBuilder<void>(
      opaque: true,
      settings: const RouteSettings(name: '/anruf/klingelt'),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) => b(call),
      transitionsBuilder: (_, a, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOutCubic),
        child: child,
      ),
    )));
  }

  /// The call stopped ringing (answered, declined, cancelled or over).
  void dismiss(String callId) {
    if (_current == null || (callId.isNotEmpty && _current!.callId != callId)) {
      return;
    }
    _timeout?.cancel();
    _current = null;
    notifyListeners();
  }

  /// Stops the phone's own ringing for this call (sound and notice).
  static Future<void> stopPhoneRinging(String callId) async {
    try {
      await FlutterCallkitIncoming.endCall(callId);
    } catch (_) {/* nothing rang */}
  }
}
