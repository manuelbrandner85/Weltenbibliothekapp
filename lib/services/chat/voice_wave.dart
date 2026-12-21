// The loudness of a voice message as a short text: one hex digit per bar.
// It travels with the message, so every phone draws the real wave.

import 'dart:math' as math;

/// [decibels] as the recorder reports them, about ten a second. Null when
/// the phone reported nothing useful; the player then draws its own bars.
String? waveOf(List<double> decibels, {int bars = 48}) {
  final v = decibels.where((d) => d.isFinite && d > 0).toList();
  if (v.length < 4) return null;
  final hi = v.reduce(math.max);
  // Quiet rooms still report some noise: that is the floor of the wave.
  final lo = math.min(v.reduce(math.min), hi - 12);
  final n = math.min(bars, v.length);
  final out = StringBuffer();
  for (var i = 0; i < n; i++) {
    final from = i * v.length ~/ n;
    final to = math.max(from + 1, (i + 1) * v.length ~/ n);
    final peak = v.sublist(from, to).reduce(math.max);
    final level = ((peak - lo) / (hi - lo)).clamp(0.0, 1.0);
    out.write((1 + level * 14).round().toRadixString(16));
  }
  return out.toString();
}

/// At most [most] bars; neighbours become one bar with the louder value.
List<double> fitBars(List<double> bars, int most) {
  if (most < 1 || bars.length <= most) return bars;
  return [
    for (var i = 0; i < most; i++)
      bars
          .sublist(i * bars.length ~/ most, (i + 1) * bars.length ~/ most)
          .reduce(math.max)
  ];
}

/// Bars from 0 to 1, null when [wave] is not one.
List<double>? barsOf(String? wave) {
  if (wave == null || !RegExp(r'^[0-9a-f]{4,64}$').hasMatch(wave)) return null;
  return [for (final c in wave.split('')) int.parse(c, radix: 16) / 15];
}
