import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../door_service.dart';
import 'call_tones.dart';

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

  /// When this phone began to ring, kept with the call.
  static const _shownAt = 'shown_at';

  /// Android needs a moment to register a call. Ended before that, the
  /// registration would stay for good and block the phone's sound.
  static Duration settle = const Duration(milliseconds: 1500);

  static final Map<String, DateTime> _rung = {};

  static const _ownToneKey = 'call_own_ringtone';

  /// Our ringtone lies in res/raw since version 5.82.0. The push isolate
  /// cannot ask the native side, so the running app leaves a note for it.
  static Future<void> noteOwnTone() async {
    try {
      final has = await DoorService.available();
      await (await SharedPreferences.getInstance()).setBool(_ownToneKey, has);
    } catch (_) {/* then the phone's own tone rings */}
  }

  static Future<bool> _hasOwnTone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      return prefs.getBool(_ownToneKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// [tone]: the res/raw name of the chosen ringtone; without it our own
  /// tone rings where the app carries it ([ownTone]).
  static CallKitParams paramsFor(Map<String, dynamic> data,
      {int? ringMillis, bool ownTone = false, String? tone}) {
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
      extra: {
        ...data,
        _shownAt: '${DateTime.now().millisecondsSinceEpoch}',
      },
      android: AndroidParams(
        textAccept: 'Annehmen',
        textDecline: 'Ablehnen',
        isCustomNotification: true,
        isShowLogo: false,
        ringtonePath:
            tone ?? (ownTone ? 'weltenbibliothek_anruf' : CallTones.systemRaw),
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
      // The same push twice would register the call twice, and only one of
      // the two could be ended again.
      final now = DateTime.now();
      final before = _rung[id];
      if (before != null && now.difference(before).inSeconds < ringSeconds) {
        return;
      }
      _rung[id] = now;
      if ((await activeCalls()).any((c) => c.id == id)) return;
      final own = await _hasOwnTone();
      await FlutterCallkitIncoming.showCallkitIncoming(paramsFor(data,
          ringMillis: left,
          ownTone: own,
          tone: CallTones.rawFor(await CallTones.chosen(), ownTones: own)));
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
      await _release(id, unlessAccepted: true);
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

  /// The call this phone has just taken (from the ringing screen), if any.
  /// The newest one: a leftover of an earlier call must not get in its way.
  static Future<CallKitParams?> acceptedCall() async {
    final now = DateTime.now();
    CallKitParams? newest;
    for (final c in await activeCalls()) {
      if (!c.isAccepted || c.id.isEmpty || age(c, now) > _longOver) continue;
      if (newest == null || age(c, now) < age(newest, now)) newest = c;
    }
    return newest;
  }

  /// After this a call that nobody talks in is a leftover.
  static const _longOver = Duration(seconds: ringSeconds * 2);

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
      await _release(callId);
    } catch (_) {/* nothing rang on this phone */}
  }

  /// Takes the call off this phone: the sound at once, the registration with
  /// Android as soon as it is safe to end it.
  static Future<void> _release(String id, {bool unlessAccepted = false}) async {
    CallKitParams? find(List<CallKitParams> all) {
      for (final c in all) {
        if (c.id == id) return c;
      }
      return null;
    }

    _rung.remove(id); // invited again later: rings again
    final c = find(await activeCalls());
    if (c == null) return;
    if (!c.isAccepted) await FlutterCallkitIncoming.hideCallkitIncoming(c);
    final wait = settle - age(c, DateTime.now());
    if (wait > Duration.zero) {
      await Future<void>.delayed(wait > settle ? settle : wait);
      if (unlessAccepted && await isAcceptedHere(id)) return;
    }
    await FlutterCallkitIncoming.endCall(id);
  }

  /// How long ago this phone began to ring for [c].
  static Duration age(CallKitParams c, DateTime now) {
    final at = int.tryParse('${c.extra?[_shownAt] ?? c.extra?['sent_at']}');
    if (at == null) return const Duration(days: 1);
    return Duration(milliseconds: now.millisecondsSinceEpoch - at);
  }

  /// Calls Android still holds although they are long over, for example
  /// because the app was closed during a call. Only for a phone that is in
  /// no call right now.
  static Future<void> releaseLeftovers() async {
    for (final c in await activeCalls()) {
      if (age(c, DateTime.now()) > _longOver) {
        await ended(c.id);
      }
    }
  }

  static Future<void> connected(String callId) async {
    try {
      await FlutterCallkitIncoming.setCallConnected(callId);
    } catch (_) {/* nothing rang on this phone */}
  }
}
