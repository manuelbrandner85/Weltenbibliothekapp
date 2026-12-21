// Quiet sounds of the Tresor: the wheel, the heavy door, paper. All of them
// are calculated here, no foreign recording. They can be switched off.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'live_audio_state.dart';

enum TresorTon { rad, tuer, papier }

/// Off in tests: there is no player.
bool tresorTonErlaubt = true;

class TresorTonService {
  TresorTonService._();
  static final instance = TresorTonService._();

  static const _key = 'tresor_toene_aus';
  final an = ValueNotifier<bool>(true);
  final Map<TresorTon, Uint8List> _wav = {};
  ap.AudioPlayer? _player;
  bool _geladen = false;

  Future<void> laden() async {
    if (_geladen) return;
    final p = await SharedPreferences.getInstance();
    _geladen = true;
    an.value = !(p.getBool(_key) ?? false);
  }

  Future<void> schalten(bool wert) async {
    _geladen = true;
    an.value = wert;
    if (!wert) await stopp();
    final p = await SharedPreferences.getInstance();
    await p.setBool(_key, !wert);
  }

  /// Plays once. Stays silent during a call, when switched off and when the
  /// phone has no player for it.
  Future<void> spiele(TresorTon ton) async {
    if (!tresorTonErlaubt || LiveAudioState.active) return;
    try {
      await laden();
      if (!an.value) return;
      final wav = _wav[ton] ??= tresorTonWav(ton);
      final p = _player ??= ap.AudioPlayer();
      await p.stop();
      // Leaves music of other apps alone.
      await p.setAudioContext(ap.AudioContext(
        android: const ap.AudioContextAndroid(
          audioFocus: ap.AndroidAudioFocus.none,
          usageType: ap.AndroidUsageType.assistanceSonification,
          contentType: ap.AndroidContentType.sonification,
        ),
      ));
      await p.play(ap.BytesSource(wav, mimeType: 'audio/wav'), volume: 0.5);
    } catch (e) {
      debugPrint('Tresor-Ton: $e');
    }
  }

  Future<void> stopp() async {
    try {
      await _player?.stop();
    } catch (_) {
      // Nothing was playing.
    }
  }
}

const _rate = 22050;

/// The sound as a WAV file, mono, 16 bit.
Uint8List tresorTonWav(TresorTon ton) {
  final zufall = math.Random(7);
  double rauschen() => zufall.nextDouble() * 2 - 1;
  final sekunden = switch (ton) {
    TresorTon.rad => 1.5,
    TresorTon.tuer => 1.9,
    TresorTon.papier => 0.42,
  };
  final n = (sekunden * _rate).round();
  final x = Float64List(n);
  var tief = 0.0, tief2 = 0.0;
  for (var i = 0; i < n; i++) {
    final t = i / _rate;
    switch (ton) {
      case TresorTon.rad:
        // A ratchet that slows down: short metallic clicks.
        final weg = 14 * (1 - math.pow(1 - t / sekunden, 2));
        final seit = (weg - weg.floorToDouble()) * 0.11;
        final klick = math.exp(-seit * 260);
        x[i] = klick *
                (0.5 * rauschen() +
                    0.35 * math.sin(2 * math.pi * 1900 * seit) +
                    0.3 * math.sin(2 * math.pi * 3150 * seit)) *
                0.6 +
            0.05 * rauschen();
      case TresorTon.tuer:
        // Low rolling, at the end the soft stop of a heavy mass.
        tief += (rauschen() - tief) * 0.03;
        final huelle = math.sin(math.pi * math.min(1, t / 1.6));
        final schlag = t < 1.55 ? 0.0 : math.exp(-(t - 1.55) * 14);
        x[i] = 2.6 * tief * huelle +
            0.12 * huelle * math.sin(2 * math.pi * (52 + 6 * t) * t) +
            0.7 * schlag * math.sin(2 * math.pi * 62 * (t - 1.55));
      case TresorTon.papier:
        // Air and fibre: noise without its low part, swelling and falling.
        final r = rauschen();
        tief += (r - tief) * 0.32;
        tief2 += (tief - tief2) * 0.6;
        final h = math.pow(math.sin(math.pi * t / sekunden), 1.6);
        x[i] = (r - tief2) * 0.34 * h * (0.75 + 0.25 * math.sin(90 * t));
    }
  }
  final b = ByteData(44 + n * 2);
  void text(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      b.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  b.setUint32(4, 36 + n * 2, Endian.little);
  text(8, 'WAVEfmt ');
  b.setUint32(16, 16, Endian.little);
  b.setUint16(20, 1, Endian.little);
  b.setUint16(22, 1, Endian.little);
  b.setUint32(24, _rate, Endian.little);
  b.setUint32(28, _rate * 2, Endian.little);
  b.setUint16(32, 2, Endian.little);
  b.setUint16(34, 16, Endian.little);
  text(36, 'data');
  b.setUint32(40, n * 2, Endian.little);
  // Soft start and end, so nothing cracks.
  final rand = _rate ~/ 200;
  for (var i = 0; i < n; i++) {
    final weich = math.min(1.0, math.min(i, n - 1 - i) / rand);
    b.setInt16(44 + i * 2, (x[i] * weich).clamp(-1.0, 1.0) * 14000 ~/ 1,
        Endian.little);
  }
  return b.buffer.asUint8List();
}
