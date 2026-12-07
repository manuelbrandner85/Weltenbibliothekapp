// Sound for practice: gong, spoken text, and a phone that does not fall
// asleep while a timer runs.

import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import '../widgets/wb/wb_ambient.dart';

class SpiritSound {
  final AudioPlayer _bell = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  ap.AudioPlayer? _awake;

  /// Strikes once. False if the recording cannot be loaded.
  Future<bool> strike([WBSound sound = WBSound.gong]) async {
    try {
      await wbSetAudio(_bell, sound.asset);
      await _bell.setLoopMode(LoopMode.off);
      await _bell.setVolume(0.8);
      _bell.play().ignore();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Reads [text] aloud with the voice of the device. False without a voice.
  Future<bool> speak(String text, {double rate = 0.42}) async {
    try {
      await _tts.stop();
      await _tts.setLanguage('de-DE');
      await _tts.setSpeechRate(rate);
      return await _tts.speak(text) == 1;
    } catch (_) {
      return false;
    }
  }

  /// Timers go on when the screen turns dark, until [sleep].
  // ponytail: holds the processor awake through a silent loop. Keeping the
  // screen lit needs native code, so it has to wait for the next APK.
  Future<void> stayAwake() async {
    if (_awake != null) return;
    final player = _awake = ap.AudioPlayer();
    try {
      await player.setAudioContext(ap.AudioContext(
        android: const ap.AudioContextAndroid(
          stayAwake: true,
          audioFocus: ap.AndroidAudioFocus.none,
        ),
      ));
      await player.setReleaseMode(ap.ReleaseMode.loop);
      await player.play(ap.BytesSource(_silence(), mimeType: 'audio/wav'));
    } catch (_) {
      // The timer still runs while the screen is on.
    }
  }

  Future<void> sleep() async {
    final player = _awake;
    _awake = null;
    await player?.dispose();
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
      await _bell.stop();
    } catch (_) {
      // Nothing was playing.
    }
  }

  void dispose() {
    sleep().ignore();
    _tts.stop().ignore();
    _bell.dispose().ignore();
  }

  /// Two silent seconds, 8 kHz, 16 bit, mono.
  static Uint8List _silence() {
    const size = 32000;
    final b = ByteData(44 + size);
    void text(int at, String s) {
      for (var i = 0; i < s.length; i++) {
        b.setUint8(at + i, s.codeUnitAt(i));
      }
    }

    text(0, 'RIFF');
    b.setUint32(4, 36 + size, Endian.little);
    text(8, 'WAVEfmt ');
    b.setUint32(16, 16, Endian.little);
    b.setUint16(20, 1, Endian.little);
    b.setUint16(22, 1, Endian.little);
    b.setUint32(24, 8000, Endian.little);
    b.setUint32(28, 16000, Endian.little);
    b.setUint16(32, 2, Endian.little);
    b.setUint16(34, 16, Endian.little);
    text(36, 'data');
    b.setUint32(40, size, Endian.little);
    return b.buffer.asUint8List();
  }
}
