// "Heute für dich": short lines from the moon, the planets and the profile.

import 'dart:math' as math;

import '../models/energie_profile.dart';
import 'moon_calculator.dart';
import 'natal_astrology_service.dart';
import 'spirit_calculations/numerology_engine.dart';

class SpiritTodayLine {
  const SpiritTodayLine(this.emoji, this.label, this.text, this.tool);

  final String emoji;
  final String label;
  final String text;

  /// Title of the Spirit tool that shows more.
  final String tool;
}

const _planets = {
  'sun': 'Die Sonne',
  'mercury': 'Merkur',
  'venus': 'Venus',
  'mars': 'Mars',
  'jupiter': 'Jupiter',
  'saturn': 'Saturn',
};

const _aspects = {
  0: 'steht auf deiner Geburtssonne',
  60: 'unterstützt deine Geburtssonne',
  90: 'steht in Spannung zu deiner Geburtssonne',
  120: 'harmoniert mit deiner Geburtssonne',
  180: 'steht deiner Geburtssonne gegenüber',
};

const _dayTexts = [
  'Guter Tag, um etwas zu beginnen.',
  'Guter Tag für Gespräche und Nähe.',
  'Guter Tag, um kreativ zu sein.',
  'Guter Tag zum Ordnen und Planen.',
  'Guter Tag für etwas Neues.',
  'Guter Tag für Familie und Zuhause.',
  'Guter Tag für Stille und Nachdenken.',
  'Guter Tag für Arbeit und Geld.',
  'Guter Tag, um etwas abzuschließen.',
];

/// Difference of two angles, -180 to 180 degrees.
double _turn(double from, double to) => (to - from + 540) % 360 - 180;

int _daysSinceBirth(DateTime birth, DateTime now) =>
    DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(birth.year, birth.month, birth.day))
        .inDays;

String _sky(DateTime now, EnergieProfile? profile) {
  final jd = julianDayFromUtc(now.toUtc());
  final today = NatalAstrology.longitudesAtJd(jd);
  final tomorrow = NatalAstrology.longitudesAtJd(jd + 1);
  final parts = <String>[];
  if (profile != null) {
    final b = profile.birthDate;
    // The sun moves 1 degree a day, so the birth time changes little here.
    final birthSun = NatalAstrology.longitudesAtJd(
        julianDayFromUtc(DateTime.utc(b.year, b.month, b.day, 12)))['sun']!;
    var best = 2.0;
    String? line;
    _planets.forEach((key, name) {
      final angle = _turn(birthSun, today[key]!).abs();
      _aspects.forEach((degrees, text) {
        final off = (angle - degrees).abs();
        if (off < best) {
          best = off;
          line = '$name $text.';
        }
      });
    });
    if (line != null) parts.add(line!);
  }
  if (parts.isEmpty) {
    String sign(String key) => zodiacNames[(today[key]! ~/ 30) % 12];
    parts.add('Sonne im Zeichen ${sign('sun')}, Venus im Zeichen '
        '${sign('venus')}.');
  }
  if (_turn(today['mercury']!, tomorrow['mercury']!) < 0) {
    parts.add('Merkur ist rückläufig.');
  }
  return parts.join(' ');
}

String _wave(int days, int period) {
  final now = math.sin(2 * math.pi * days / period);
  if (now.abs() < 0.2) return 'im Wechsel';
  return now > 0 ? 'stark' : 'ruhig';
}

/// [card] is the card of the day, if it has been drawn.
List<SpiritTodayLine> spiritToday(
  DateTime now, {
  EnergieProfile? profile,
  String? card,
}) {
  final moon = calculateMoonSnapshot(now.toUtc());
  final p = profile?.forCalculation;
  final days = p == null ? 0 : _daysSinceBirth(p.birthDate, now);
  final number =
      p == null ? 0 : NumerologyEngine.calculatePersonalDay(p.birthDate, now);
  return [
    SpiritTodayLine(
      moon.phaseEmoji,
      'Mond',
      '${moon.phaseLabel} im Zeichen ${moon.moonSignName}, '
          'zu ${(moon.illumination * 100).round()} % beleuchtet.',
      'Mondkalender',
    ),
    SpiritTodayLine('🪐', 'Himmel', _sky(now, p), 'Planeten & Transite'),
    if (p != null) ...[
      SpiritTodayLine(
        '💗',
        'Biorhythmus',
        'Körper ${_wave(days, 23)}, Gefühl ${_wave(days, 28)}, '
            'Geist ${_wave(days, 33)}.',
        'Biorhythmus',
      ),
      if (number >= 1 && number <= 9)
        SpiritTodayLine(
          '🔢',
          'Tageszahl $number',
          _dayTexts[number - 1],
          'Numerologie',
        ),
    ],
    SpiritTodayLine(
      '🃏',
      'Tageskarte',
      card ?? 'Noch nicht gezogen. Tippe, um deine Karte zu ziehen.',
      'Tarot',
    ),
  ];
}
