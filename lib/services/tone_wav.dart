import 'dart:math' as math;
import 'dart:typed_data';

/// Short signal as WAV (mono): the [tones] in Hz one after the other, each
/// [toneMs] long and fading out like a small bell.
Uint8List signalWav(List<double> tones, {int toneMs = 110, int rate = 22050}) {
  final each = rate * toneMs ~/ 1000;
  final size = each * tones.length * 2;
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
  b.setUint32(24, rate, Endian.little);
  b.setUint32(28, rate * 2, Endian.little);
  b.setUint16(32, 2, Endian.little);
  b.setUint16(34, 16, Endian.little);
  text(36, 'data');
  b.setUint32(40, size, Endian.little);
  for (var t = 0; t < tones.length; t++) {
    final step = 2 * math.pi * tones[t] / rate;
    for (var i = 0; i < each; i++) {
      final attack = math.min(1.0, i / (rate * 0.004));
      final fade = math.pow(1 - i / each, 2);
      final wave = math.sin(step * i) + 0.3 * math.sin(2 * step * i);
      b.setInt16(44 + (t * each + i) * 2,
          (wave * attack * fade * 15000).round(), Endian.little);
    }
  }
  return b.buffer.asUint8List();
}

/// Binaural tone as WAV: [base] Hz on the left, [base] + [beat] Hz on the
/// right. After 100 seconds both waves start anew, so it loops without a jump
/// for every beat with up to two decimals.
Uint8List binauralWav(
  double beat, {
  double base = 200,
  int seconds = 100,
  int rate = 8000,
}) {
  final frames = seconds * rate;
  final size = frames * 4;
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
  b.setUint16(22, 2, Endian.little);
  b.setUint32(24, rate, Endian.little);
  b.setUint32(28, rate * 4, Endian.little);
  b.setUint16(32, 4, Endian.little);
  b.setUint16(34, 16, Endian.little);
  text(36, 'data');
  b.setUint32(40, size, Endian.little);
  final left = 2 * math.pi * base / rate;
  final right = 2 * math.pi * (base + beat) / rate;
  for (var i = 0; i < frames; i++) {
    b.setInt16(44 + i * 4, (math.sin(left * i) * 12000).round(), Endian.little);
    b.setInt16(
        46 + i * 4, (math.sin(right * i) * 12000).round(), Endian.little);
  }
  return b.buffer.asUint8List();
}
