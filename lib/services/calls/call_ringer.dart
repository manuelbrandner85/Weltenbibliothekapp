import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

/// The ringing screen of the phone (also on the lock screen and when the app
/// is closed). Works in the push isolate too, so it needs nothing of the
/// running app.
class CallRinger {
  CallRinger._();

  /// How long a phone rings, as the server counts it.
  static const int ringSeconds = 45;

  /// A ringing push that arrives later than this rings no more; it only
  /// shows up as missed.
  static bool isStale(Map<String, dynamic> data, DateTime now) {
    final sent = int.tryParse('${data['sent_at'] ?? ''}');
    final ring = int.tryParse('${data['ring_seconds'] ?? ''}') ?? ringSeconds;
    if (sent == null) return false;
    return now.millisecondsSinceEpoch - sent > (ring - 3) * 1000;
  }

  /// "Sprachanruf" / "Videoanruf" / "Gruppenanruf".
  static String kindOf(Map<String, dynamic> data) {
    final video = '${data['video']}' == '1';
    final group = '${data['group']}' == '1';
    if (group) return video ? 'Gruppen-Videoanruf' : 'Gruppenanruf';
    return video ? 'Videoanruf' : 'Sprachanruf';
  }

  static CallKitParams paramsFor(Map<String, dynamic> data,
      {int? ringMillis}) {
    final callId = '${data['call_id'] ?? ''}';
    final name = '${data['caller_name'] ?? 'Mitglied'}';
    final avatar = '${data['caller_avatar'] ?? ''}';
    return CallKitParams(
      id: callId,
      nameCaller: name,
      appName: 'Weltenbibliothek',
      avatar: avatar.startsWith('http') ? avatar : null,
      handle: '${kindOf(data)} · Weltenbibliothek',
      type: '${data['video']}' == '1' ? 1 : 0,
      duration: ringMillis ?? ringSeconds * 1000,
      textAccept: 'Annehmen',
      textDecline: 'Ablehnen',
      missedCallNotification: const NotificationParams(
        showNotification: true,
        isShowCallback: true,
        subtitle: 'Verpasster Anruf',
        callbackText: 'Zurückrufen',
      ),
      callingNotification: const NotificationParams(
        showNotification: true,
        isShowCallback: true,
        subtitle: 'Anruf läuft',
        callbackText: 'Auflegen',
      ),
      extra: Map<String, dynamic>.from(data),
      android: const AndroidParams(
        isCustomNotification: true,
        isShowLogo: false,
        ringtonePath: 'system_ringtone_default',
        backgroundColor: '#0E0B16',
        actionColor: '#3DDC84',
        textColor: '#FFFFFF',
        incomingCallNotificationChannelName: 'Anrufe',
        missedCallNotificationChannelName: 'Verpasste Anrufe',
        isShowFullLockedScreen: true,
        isImportant: true,
      ),
    );
  }

  /// Rings for an incoming call, or shows it as missed when the push came
  /// too late.
  static Future<void> ring(Map<String, dynamic> data) async {
    final id = '${data['call_id'] ?? ''}';
    if (id.isEmpty) return;
    try {
      if (isStale(data, DateTime.now())) {
        await FlutterCallkitIncoming.showMissCallNotification(paramsFor(data));
        return;
      }
      final sent = int.tryParse('${data['sent_at'] ?? ''}');
      final left = sent == null
          ? ringSeconds * 1000
          : (ringSeconds * 1000 -
                  (DateTime.now().millisecondsSinceEpoch - sent))
              .clamp(5000, ringSeconds * 1000);
      await FlutterCallkitIncoming.showCallkitIncoming(
          paramsFor(data, ringMillis: left));
    } catch (e) {
      if (kDebugMode) debugPrint('call ring failed: $e');
    }
  }

  /// Stops the ringing (the caller hung up, or I answered on another phone).
  /// A call that was already taken on this phone keeps going.
  static Future<void> stop(Map<String, dynamic> data) async {
    final id = '${data['call_id'] ?? ''}';
    if (id.isEmpty) return;
    try {
      if (await isAcceptedHere(id)) return;
      await FlutterCallkitIncoming.endCall(id);
      if ('${data['reason']}' == 'missed') {
        await FlutterCallkitIncoming.showMissCallNotification(paramsFor(data));
      }
    } catch (e) {
      if (kDebugMode) debugPrint('call stop failed: $e');
    }
  }

  /// True when this phone has taken the call already.
  static Future<bool> isAcceptedHere(String callId) async {
    for (final c in await activeCalls()) {
      if (c.id == callId && c.isAccepted) return true;
    }
    return false;
  }

  /// The call this phone has taken (from the ringing screen), if any.
  static Future<CallKitParams?> acceptedCall() async {
    for (final c in await activeCalls()) {
      if (c.isAccepted && c.id.isNotEmpty) return c;
    }
    return null;
  }

  static Future<List<CallKitParams>> activeCalls() async {
    try {
      return await FlutterCallkitIncoming.activeCalls();
    } catch (_) {
      return const [];
    }
  }

  /// The ongoing call notification goes away when the call ends.
  static Future<void> ended(String callId) async {
    try {
      await FlutterCallkitIncoming.endCall(callId);
    } catch (_) {/* nothing rang on this phone */}
  }

  static Future<void> connected(String callId) async {
    try {
      await FlutterCallkitIncoming.setCallConnected(callId);
    } catch (_) {/* nothing rang on this phone */}
  }
}
