// The sound of the whole phone: call mode, loudspeaker and microphone switch.
//
// Android keeps these once for the whole phone. A call or a livestream that
// ended at the wrong moment can leave them behind: then sound plays so quietly
// at the ear that nobody hears it, or the microphone records silence. So they
// are set again whenever the app needs them, not only once.

import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'live_audio_state.dart';

class PhoneSound {
  PhoneSound._();

  /// Channel of flutter_webrtc. Its Dart call needs a running track, but the
  /// switch belongs to the phone and not to a track.
  static const _rtc = MethodChannel('FlutterWebRTC.Method');

  static bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> openMicrophone() async {
    if (!_android) return;
    try {
      await _rtc.invokeMethod<void>('setMicrophoneMute', {'mute': false});
    } catch (e) {
      if (kDebugMode) debugPrint('open microphone: $e');
    }
  }

  /// While people talk live.
  static Future<void> talk({required bool speaker}) => _apply(
        mode: ap.AndroidAudioMode.inCommunication,
        speaker: speaker,
      );

  /// Nobody talks any more: other apps get sound and microphone back.
  static Future<void> normal() =>
      _apply(mode: ap.AndroidAudioMode.normal, speaker: false);

  static Future<void> _apply({
    required ap.AndroidAudioMode mode,
    required bool speaker,
  }) async {
    if (!_android) return;
    final context = ap.AudioContext(
      android: ap.AudioContextAndroid(
        isSpeakerphoneOn: speaker,
        stayAwake: false,
        audioFocus: ap.AndroidAudioFocus.none,
        audioMode: mode,
      ),
    );
    try {
      // audioplayers applies the stored settings on the next call, so the
      // second call brings the wanted ones.
      await ap.AudioPlayer.global.setAudioContext(context);
      await ap.AudioPlayer.global.setAudioContext(context);
    } catch (e) {
      if (kDebugMode) debugPrint('phone sound: $e');
    }
  }

  /// Settings for a voice message: loud through the normal media volume. In a
  /// livestream it repeats the settings of the livestream. Never equal to the
  /// player's defaults, otherwise Android would not be told at all.
  static ap.AudioContext voiceMessage({bool? live, bool? speaker}) {
    final inLive = live ?? LiveAudioState.active;
    return ap.AudioContext(
      android: ap.AudioContextAndroid(
        stayAwake: true,
        contentType: ap.AndroidContentType.speech,
        usageType: ap.AndroidUsageType.media,
        audioFocus: inLive
            ? ap.AndroidAudioFocus.none
            : ap.AndroidAudioFocus.gainTransient,
        audioMode: inLive
            ? ap.AndroidAudioMode.inCommunication
            : ap.AndroidAudioMode.normal,
        isSpeakerphoneOn: inLive && (speaker ?? LiveAudioState.speaker),
      ),
    );
  }
}

/// Notices a microphone that delivers nothing at all although it is on.
/// A quiet room still gives small values; exact zero for long is a fault.
class DeadMicWatch {
  static const ticks = 10;
  static const tries = 2;
  int _zero = 0;
  int _tried = 0;

  /// [level] once a second, null when unknown. True: start it again now.
  bool tick({required bool on, required double? level}) {
    if (!on || level == null || level > 0) {
      _zero = 0;
      if (level != null && level > 0) _tried = 0;
      return false;
    }
    _zero++;
    if (_zero < ticks || _tried >= tries) return false;
    _zero = 0;
    _tried++;
    return true;
  }

  void reset() {
    _zero = 0;
    _tried = 0;
  }
}
