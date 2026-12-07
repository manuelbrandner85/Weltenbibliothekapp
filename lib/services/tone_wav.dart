import 'dart:math' as math;
import 'dart:typed_data';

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
