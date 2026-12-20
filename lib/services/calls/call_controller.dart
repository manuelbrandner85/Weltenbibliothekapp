import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/api_config.dart';
import '../../core/app_navigator_key.dart';
import 'call_api.dart';
import 'call_reminders.dart';
import 'call_ringer.dart';
import 'call_session.dart';
import 'in_app_ringing.dart';

/// Who rang lately, so "Zurückrufen" in a missed-call notice knows whom.
class RecentCallers {
  RecentCallers._();
  static const _key = 'call_recent_callers_v1';
  static const _keep = 20;

  static Future<void> remember(Map<String, dynamic> data) async {
    final id = '${data['call_id'] ?? ''}';
    final caller = '${data['caller_id'] ?? ''}';
    if (id.isEmpty || caller.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final all = _read(prefs);
      all[id] = {
        'caller_id': caller,
        'caller_name': '${data['caller_name'] ?? 'Mitglied'}',
        'caller_avatar': '${data['caller_avatar'] ?? ''}',
        'video': '${data['video'] ?? '0'}',
        'at': DateTime.now().millisecondsSinceEpoch,
      };
      if (all.length > _keep) {
        final ids = all.keys.toList()
          ..sort((a, b) => ((all[a]?['at'] as num?) ?? 0)
              .compareTo((all[b]?['at'] as num?) ?? 0));
        for (final old in ids.take(all.length - _keep)) {
          all.remove(old);
        }
      }
      await prefs.setString(_key, json.encode(all));
    } catch (_) {/* only a convenience */}
  }

  static Future<Map<String, dynamic>?> of(String callId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final e = _read(prefs)[callId];
      return e == null ? null : Map<String, dynamic>.from(e);
    } catch (_) {
      return null;
    }
  }

  static Map<String, Map<String, dynamic>> _read(SharedPreferences prefs) {
    try {
      final raw = json.decode(prefs.getString(_key) ?? '{}');
      if (raw is! Map) return {};
      return raw.map((k, v) => MapEntry(
          '$k', v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{}));
    } catch (_) {
      return {};
    }
  }
}

/// Pushes about calls, from the app in front or from the push isolate.
/// Returns true when the push was about a call.
Future<bool> handleCallPush(Map<String, dynamic> data,
    {required bool foreground}) async {
  final type = '${data['type'] ?? ''}';
  if (type == 'call_incoming') {
    await RecentCallers.remember(data);
    if (foreground && CallController.instance.busy) {
      // Already talking: the caller hears "busy", like on a phone.
      unawaited(
          CallController.instance.answerQuietly('${data['call_id']}', 'busy'));
      await FlutterCallkitIncoming.showMissCallNotification(
          CallRinger.paramsFor(data));
      return true;
    }
    await CallRinger.ring(data);
    // App open: also the big ringing screen of the app.
    if (foreground) unawaited(InAppRinging.instance.offer(data));
    return true;
  }
  if (type == 'call_cancel') {
    InAppRinging.instance.dismiss('${data['call_id'] ?? ''}');
    if (foreground &&
        CallController.instance.activeCallId == '${data['call_id']}') {
      return true;
    }
    await CallRinger.stop(data);
    return true;
  }
  return false;
}

/// Ringing-screen buttons pressed while the app was closed.
@pragma('vm:entry-point')
Future<void> callkitBackgroundHandler(CallEvent event) async {
  if (event is CallEventActionCallDecline) {
    final id = event.callKitParams.id;
    if (id.isEmpty) return;
    try {
      await _ensureSupabase();
      await CallApi().answer(id, 'decline');
    } catch (e) {
      // The server counts it as missed after the ringing time.
      if (kDebugMode) debugPrint('call decline in background failed: $e');
    }
  }
}

Future<void> _ensureSupabase() async {
  try {
    Supabase.instance.client;
    return;
  } catch (_) {/* not started in this isolate */}
  await Supabase.initialize(
    url: ApiConfig.supabaseUrl,
    anonKey: ApiConfig.supabaseAnonKey,
  );
}

/// What a call screen is asked to do.
class CallRequest {
  /// People to call (outgoing).
  final List<CallMember> targets;

  /// A call to answer (incoming).
  final String? incomingCallId;
  final bool video;

  /// Shown while connecting an incoming call.
  final String? peerName;
  final String? peerAvatar;

  /// Reopen the call that is running.
  final bool resume;

  const CallRequest.outgoing(this.targets, {required this.video})
      : incomingCallId = null,
        peerName = null,
        peerAvatar = null,
        resume = false;

  const CallRequest.incoming(String callId,
      {required this.video, this.peerName, this.peerAvatar})
      : incomingCallId = callId,
        targets = const [],
        resume = false;

  const CallRequest.resume()
      : targets = const [],
        incomingCallId = null,
        video = false,
        peerName = null,
        peerAvatar = null,
        resume = true;
}

typedef CallScreenBuilder = Widget Function(CallRequest request);

/// Calls in the running app: answers from the ringing screen, opens the
/// call screen, knows whether this phone is in a call.
class CallController {
  CallController._();
  static final CallController instance = CallController._();

  final CallApi api = CallApi();

  /// The call of this phone that is not over yet (its screen may be closed).
  CallSession? current;

  /// The call this phone takes part in right now.
  String? get activeCallId {
    final c = current;
    if (c == null || c.phase == CallPhase.ended) return null;
    return c.call?.id ?? '';
  }

  /// True while a live room (not a call) uses the sound.
  bool Function()? isTalking;

  /// Builds the call screen; set once at start (keeps this file free of UI).
  CallScreenBuilder? screenBuilder;

  StreamSubscription<CallEvent?>? _sub;
  AppLifecycleListener? _life;
  final Set<String> _opened = {};
  bool _started = false;

  /// True while this phone is in any call or live room.
  bool get busy => activeCallId != null || (isTalking?.call() ?? false);

  String? get me => Supabase.instance.client.auth.currentUser?.id;

  Future<void> init({required CallScreenBuilder builder}) async {
    screenBuilder = builder;
    if (_started) return;
    _started = true;
    try {
      _sub = FlutterCallkitIncoming.onEvent.listen(_onEvent);
      await FlutterCallkitIncoming.onBackgroundMessage(
          callkitBackgroundHandler);
    } catch (e) {
      if (kDebugMode) debugPrint('callkit listen failed: $e');
    }
    // A call taken on the ringing screen while the app was closed.
    Timer(const Duration(milliseconds: 600), resumeAccepted);
    unawaited(CallRinger.noteOwnTone());
    _life = AppLifecycleListener(onResume: () {
      // The press on "Annehmen" may have been missed while the app slept.
      unawaited(resumeAccepted());
      unawaited(releaseLeftovers());
    });
    Timer(const Duration(seconds: 8), releaseLeftovers);
  }

  /// Gives the phone back when a finished call still holds it.
  Future<void> releaseLeftovers() async {
    if (activeCallId != null) return;
    await CallRinger.releaseLeftovers();
  }

  Future<void> resumeAccepted() async {
    final c = await CallRinger.acceptedCall();
    if (c != null) await _accepted(c);
  }

  void _onEvent(CallEvent? event) {
    switch (event) {
      case CallEventActionCallAccept(:final callKitParams):
        InAppRinging.instance.dismiss(callKitParams.id);
        unawaited(_accepted(callKitParams));
      case CallEventActionCallDecline(:final callKitParams):
        InAppRinging.instance.dismiss(callKitParams.id);
        // Taken on the app's own screen: that only silences the phone's.
        if (_opened.contains(callKitParams.id)) break;
        unawaited(answerQuietly(callKitParams.id, 'decline'));
      case CallEventActionCallEnded(:final callKitParams):
        // "Auflegen" in the notice of the running call.
        if (callKitParams.id.isNotEmpty && activeCallId == callKitParams.id) {
          unawaited(current?.hangUp());
        }
      case CallEventActionCallCallback(:final id):
        unawaited(callBack(id));
      default:
        break;
    }
  }

  Future<void> answerQuietly(String callId, String action) async {
    if (callId.isEmpty) return;
    try {
      await api.answer(callId, action);
    } catch (e) {
      if (kDebugMode) debugPrint('call answer $action failed: $e');
    }
  }

  Future<void> _accepted(CallKitParams p) async {
    final id = p.id;
    if (id.isEmpty || !_opened.add(id)) return;
    final extra = p.extra ?? const {};
    await open(CallRequest.incoming(
      id,
      video: '${extra['video']}' == '1' || (p.type ?? 0) > 0,
      peerName: p.nameCaller,
      peerAvatar: p.avatar,
    ));
  }

  /// "Annehmen" on the ringing screen of the app.
  Future<void> acceptHere(String callId,
      {required bool video, String? peerName, String? peerAvatar}) async {
    if (callId.isEmpty || !_opened.add(callId)) return;
    await open(CallRequest.incoming(callId,
        video: video, peerName: peerName, peerAvatar: peerAvatar));
  }

  /// "Zurückrufen" in a missed-call notice.
  Future<void> callBack(String callId) async {
    final who = await RecentCallers.of(callId);
    if (who == null) return;
    await open(CallRequest.outgoing([
      CallMember(
        id: '${who['caller_id']}',
        name: '${who['caller_name']}',
        avatar: '${who['caller_avatar']}'.isEmpty
            ? null
            : '${who['caller_avatar']}',
        state: 'ringing',
      ),
    ], video: '${who['video']}' == '1'));
  }

  /// Opens the call screen as soon as the app can show it.
  Future<void> open(CallRequest request) async {
    final builder = screenBuilder;
    if (builder == null) return;
    if (request.targets.isNotEmpty) {
      // Called back: a planned reminder for these people is done.
      unawaited(CallReminders.instance
          .doneWith(request.targets.map((m) => m.id))
          .catchError((Object _) {}));
    }
    // A cold start on a slow phone takes a while until pages can open.
    for (var i = 0; i < 200; i++) {
      final nav = appNavigatorKey.currentState;
      if (nav != null) {
        await nav.push(MaterialPageRoute<void>(
          fullscreenDialog: true,
          settings: const RouteSettings(name: '/anruf'),
          builder: (_) => builder(request),
        ));
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }

  /// Start a call from anywhere in the app.
  Future<void> call(List<CallMember> people, {bool video = false}) =>
      open(CallRequest.outgoing(people, video: video));

  /// Android 14 asks once whether the app may show calls on the full
  /// screen; without that, the call only appears as a notice.
  static Future<void> askForRingingScreen() async {
    try {
      await FlutterCallkitIncoming.requestNotificationPermission({
        'title': 'Mitteilungen',
        'rationaleMessagePermission':
            'Damit dein Handy bei einem Anruf klingelt, braucht die App Mitteilungen.',
        'postNotificationMessageRequired':
            'Bitte erlaube Mitteilungen in den Einstellungen, sonst klingelt dein Handy bei Anrufen nicht.',
      });
      if (!await FlutterCallkitIncoming.canUseFullScreenIntent()) {
        await FlutterCallkitIncoming.requestFullIntentPermission();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('ringing permission failed: $e');
    }
  }
}
