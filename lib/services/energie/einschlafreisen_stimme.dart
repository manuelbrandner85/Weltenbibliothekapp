// Reads one text after the other and tells when each one is over, with a
// nature sound below it. Shared by the bedtime stories and the guided
// journeys.

import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/voice_lines.dart';
import '../../widgets/wb/wb_ambient.dart';
import '../spirit_sound.dart';

/// How the reading of one text ended.
enum LeseEnde { fertig, abgebrochen, keineStimme }

/// Seconds a calm reader needs for [text]. Used when the phone has no voice,
/// so that the page still turns by itself.
int leseSekunden(String text) => (text.length / 13).ceil() + 1;

class RuheStimme {
  RuheStimme({this.tempo = 0.4});

  /// Speed of the device voice; 0.5 is normal speech.
  double tempo;

  FlutterTts? _tts;
  AudioPlayer? _leser;
  AudioPlayer? _klang;
  SpiritSound? _gong;
  Completer<LeseEnde>? _offen;
  WBSound _laeuft = WBSound.stille;
  double _klangLaut = 0.4;
  double _anteil = 1;

  /// The voice only gets softer, never silent: nobody should strain to hear.
  double get _stimmeLaut => _anteil < 0.35 ? 0.35 : _anteil;
  int _runde = 0;
  int _klangRunde = 0;
  bool _zu = false;

  SpiritSound get _s => _gong ??= SpiritSound();

  /// Reads [text]. Ends when it has been spoken, when [schweig] is called or
  /// when the phone has no voice.
  Future<LeseEnde> lies(String text) async {
    schweig();
    if (_zu) return LeseEnde.abgebrochen;
    final runde = ++_runde;
    final offen = _offen = Completer<LeseEnde>();
    // Some voices never report their end: then the story goes on anyway.
    final wache = Timer(Duration(seconds: text.length ~/ 6 + 15),
        () => _ende(runde, LeseEnde.fertig));
    unawaited(_beginne(text, runde));
    final ende = await offen.future;
    wache.cancel();
    return ende;
  }

  void _ende(int runde, LeseEnde ende) {
    final offen = _offen;
    if (runde != _runde || offen == null || offen.isCompleted) return;
    _offen = null;
    offen.complete(ende);
  }

  Future<void> _beginne(String text, int runde) async {
    if (hasVoice(text)) {
      try {
        final leser = _leser ??= AudioPlayer();
        await leser.stop();
        await wbSetAudio(leser, voiceFile(text))
            .timeout(const Duration(seconds: 6));
        await leser.setVolume(_stimmeLaut);
        if (runde != _runde) return;
        leser.play().then((_) => _ende(runde, LeseEnde.fertig)).ignore();
        return;
      } catch (_) {
        // No internet at the first use: the voice of the phone takes over.
      }
    }
    if (runde != _runde) return;
    try {
      await _tts?.stop();
      if (runde != _runde) return;
      // Events go to the instance created last, and other pages create some.
      final tts = _tts = FlutterTts();
      tts.setCompletionHandler(() => _ende(runde, LeseEnde.fertig));
      tts.setErrorHandler((_) => _ende(runde, LeseEnde.keineStimme));
      await tts.setLanguage('de-DE');
      await tts.setSpeechRate(tempo);
      await tts.setVolume(_stimmeLaut);
      if (runde != _runde) return;
      if (await tts.speak(text) != 1) _ende(runde, LeseEnde.keineStimme);
    } catch (_) {
      _ende(runde, LeseEnde.keineStimme);
    }
  }

  /// Stops reading. A running [lies] ends with [LeseEnde.abgebrochen].
  void schweig() {
    _runde++;
    final offen = _offen;
    _offen = null;
    if (offen != null && !offen.isCompleted) {
      offen.complete(LeseEnde.abgebrochen);
    }
    _leser?.stop().ignore();
    _tts?.stop().ignore();
  }

  /// Loops [sound]. False if it could not be loaded.
  Future<bool> klang(WBSound sound, {double laut = 0.4}) async {
    final runde = ++_klangRunde;
    _laeuft = sound;
    _klangLaut = laut;
    if (_zu) return true;
    try {
      if (sound == WBSound.stille) {
        await _klang?.stop();
        return true;
      }
      final p = _klang ??= AudioPlayer();
      await p.stop();
      await wbSetAudio(p, sound.asset);
      if (_zu || runde != _klangRunde) return true;
      await p.setLoopMode(LoopMode.one);
      await p.setVolume(_klangLaut * _anteil);
      if (_zu || runde != _klangRunde) return true;
      p.play().ignore();
      return true;
    } catch (_) {
      return _zu || runde != _klangRunde;
    }
  }

  /// Volume of everything, 0 to 1. The device voice follows from its next
  /// sentence on, a recording and the background at once.
  void anteil(double wert) {
    final neu = wert.clamp(0.0, 1.0);
    if (neu == _anteil) return;
    _anteil = neu;
    if (_laeuft != WBSound.stille) {
      _klang?.setVolume(_klangLaut * neu).ignore();
    }
    _leser?.setVolume(_stimmeLaut).ignore();
  }

  /// Strikes the gong once.
  Future<bool> gong() => _zu ? Future.value(true) : _s.strike();

  /// Goes on when the screen turns dark, until [ruhe].
  void wach() {
    if (!_zu) _s.stayAwake().ignore();
  }

  /// Voice and background stop, the phone may sleep.
  void ruhe() {
    schweig();
    _klangRunde++;
    _laeuft = WBSound.stille;
    _klang?.stop().ignore();
    _gong?.sleep().ignore();
  }

  void dispose() {
    ruhe();
    _zu = true;
    _leser?.dispose().ignore();
    _klang?.dispose().ignore();
    _gong?.dispose();
  }
}
