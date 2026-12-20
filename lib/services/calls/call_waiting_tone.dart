// The tone the caller hears until somebody answers.

import 'dart:async';

import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../widgets/cinematic/wb_remote_asset.dart';
import 'call_session.dart';

/// Plays one sound in a loop.
abstract class WaitingTonePlayer {
  /// Fetches the sound, so it starts without a gap.
  Future<void> prepare();
  Future<void> play({required bool speaker});
  Future<void> stop();
}

/// Follows an outgoing call: sounds while the other phone rings, silent as
/// soon as somebody answers or the call is over. Tied to the call and not to
/// its page, because the page can be made small while it rings.
class CallWaitingTone {
  CallWaitingTone(this.session, {WaitingTonePlayer? player})
      : _player = player ?? _RemoteTonePlayer() {
    unawaited(_player.prepare());
    session.addListener(_follow);
    _follow();
  }

  final CallSession session;
  final WaitingTonePlayer _player;
  bool _on = false;

  void _follow() {
    final phase = session.phase;
    // Only once the line stands: it picks ear or loudspeaker first, and the
    // tone has to repeat that choice.
    if (!_on && phase == CallPhase.ringing && session.media.connected) {
      _on = true;
      unawaited(_player.play(speaker: session.media.speakerOn));
      return;
    }
    if (phase.index > CallPhase.ringing.index) {
      session.removeListener(_follow);
      unawaited(_player.stop());
    }
  }
}

class _RemoteTonePlayer implements WaitingTonePlayer {
  static const _url = '${WBRemoteAsset.pagesBase}/toene/anruf_warteton.mp3';

  ap.AudioPlayer? _player;
  bool _stopped = false;

  @override
  Future<void> prepare() async {
    try {
      await DefaultCacheManager().getSingleFile(_url);
    } catch (_) {/* the call works without the tone */}
  }

  @override
  Future<void> play({required bool speaker}) async {
    if (kIsWeb) return;
    try {
      final file = await DefaultCacheManager().getSingleFile(_url);
      if (_stopped) return;
      final player = _player = ap.AudioPlayer();
      // Android applies mode and speaker to the whole phone, so they repeat
      // what the call has chosen.
      await player.setAudioContext(ap.AudioContext(
        android: ap.AudioContextAndroid(
          usageType: ap.AndroidUsageType.voiceCommunication,
          contentType: ap.AndroidContentType.music,
          audioFocus: ap.AndroidAudioFocus.none,
          audioMode: ap.AndroidAudioMode.inCommunication,
          isSpeakerphoneOn: speaker,
          stayAwake: false,
        ),
      ));
      await player.setReleaseMode(ap.ReleaseMode.loop);
      if (_stopped) return;
      await player.play(ap.DeviceFileSource(file.path));
      // Answered while it was starting.
      if (_stopped) await player.stop();
    } catch (e) {
      if (kDebugMode) debugPrint('waiting tone: $e');
    }
  }

  @override
  Future<void> stop() async {
    _stopped = true;
    final player = _player;
    _player = null;
    try {
      await player?.dispose();
    } catch (_) {/* already gone */}
  }
}
