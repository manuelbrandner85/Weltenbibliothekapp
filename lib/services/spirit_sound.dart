// Sound for practice: gong, spoken text, and a phone that does not fall
// asleep while a timer runs.

import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import '../data/voice_lines.dart';
import 'live_audio_state.dart';
import '../widgets/wb/wb_ambient.dart';

class SpiritSound {
  final AudioPlayer _bell = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  AudioPlayer? _reader;
  int _turn = 0;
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

  /// Plays the recording of [text]. False if there is none or it cannot be
  /// loaded. [onDone] is called when it has been spoken to the end.
  Future<bool> recorded(String text, {void Function()? onDone}) async {
    if (!hasVoice(text)) return false;
    final turn = ++_turn;
    final player = _reader ??= AudioPlayer();
    try {
      await player.stop();
      await wbSetAudio(player, voiceFile(text))
          .timeout(const Duration(seconds: 6));
      if (turn != _turn) return true;
      player.play().then((_) {
        if (turn == _turn) onDone?.call();
      }).ignore();
      return true;
    } catch (_) {
      return turn != _turn;
    }
  }

  /// Reads [text] aloud: the recording if there is one, otherwise the voice of
  /// the device. False without a voice.
  Future<bool> speak(String text, {double rate = 0.42}) async {
    try {
      await _tts.stop();
      if (await recorded(text)) return true;
      await _reader?.stop();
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
      await player.setAudioContext(stayAwakeContext(
          liveCall: LiveAudioState.active, speaker: LiveAudioState.speaker));
      await player.setReleaseMode(ap.ReleaseMode.loop);
      await player.play(ap.BytesSource(_silence(), mimeType: 'audio/wav'));
    } catch (_) {
      // The timer still runs while the screen is on.
    }
  }

  /// The silent loop's settings. Android applies the mode and the speaker
  /// switch to the whole phone, so during a live call they repeat the
  /// call's own: otherwise the call drops to the quiet earpiece.
  static ap.AudioContext stayAwakeContext(
          {required bool liveCall, required bool speaker}) =>
      ap.AudioContext(
        android: ap.AudioContextAndroid(
          stayAwake: true,
          audioFocus: ap.AndroidAudioFocus.none,
          audioMode: liveCall
              ? ap.AndroidAudioMode.inCommunication
              : ap.AndroidAudioMode.normal,
          isSpeakerphoneOn: liveCall && speaker,
        ),
      );

  Future<void> sleep() async {
    final player = _awake;
    _awake = null;
    await player?.dispose();
  }

  Future<void> stop() async {
    _turn++;
    try {
      await _reader?.stop();
      await _tts.stop();
      await _bell.stop();
    } catch (_) {
      // Nothing was playing.
    }
  }

  void dispose() {
    _turn++;
    _reader?.dispose().ignore();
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
