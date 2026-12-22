// The 21-day mantra journey: the day it began, so the app knows which day
// is today and reminders can follow it. Kept on the phone only.

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/spirit_practice.dart' show dayKey, daysBetween;
import 'spirit_erinnerung_plan.dart' show ErinnerungsArt, SpiritErinnerungPlan;

class MantraSerie {
  MantraSerie._();

  /// SharedPreferences key with the first day as "2026-12-22".
  /// Never rename it: reminders read it too.
  static const startSchluessel = 'mantra_serie_start_v1';

  /// Days marked as done; the older key of the journey.
  static const tageSchluessel = 'mantra_journey_v1';

  static const laenge = 21;

  static Future<DateTime?> start() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return startAusText(prefs.getString(startSchluessel));
    } catch (_) {
      return null;
    }
  }

  /// Saves [heute] as the first day, unless the journey has begun already.
  static Future<DateTime> beginnen([DateTime? heute]) async {
    final prefs = await SharedPreferences.getInstance();
    final alt = startAusText(prefs.getString(startSchluessel));
    if (alt != null) return alt;
    final tag = heute ?? DateTime.now();
    await prefs.setString(startSchluessel, dayKey(tag));
    // The reminder "21 Tage Mantra" follows the new first day.
    unawaited(SpiritErinnerungPlan.neuPlanen(ErinnerungsArt.mantra));
    return DateTime(tag.year, tag.month, tag.day);
  }

  /// Starts again: no first day and no day marked.
  static Future<void> neuBeginnen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(startSchluessel);
    await prefs.remove(tageSchluessel);
    unawaited(SpiritErinnerungPlan.neuPlanen(ErinnerungsArt.mantra));
  }
}

/// "2026-12-22" as a date, null for anything else.
DateTime? startAusText(String? text) {
  if (text == null) return null;
  final teile = text.split('-').map(int.tryParse).toList();
  if (teile.length != 3 || teile.any((t) => t == null)) return null;
  final d = DateTime(teile[0]!, teile[1]!, teile[2]!);
  return dayKey(d) == text ? d : null;
}

/// Day of the journey that [heute] is, counted from 1. Past day 21 it keeps
/// counting, so the page can say the journey is over.
int serienTag(DateTime start, DateTime heute) =>
    daysBetween(start, heute) + 1;
