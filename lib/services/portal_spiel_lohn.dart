// Points for a finished round of the portal game ("Portal verteidigen").
//
// Goes through the one points path (PointsService -> add_points on the
// server). The server counts each event key once per day and caps activity
// points per event and per day; on top of that this file pays at most
// [PortalSpielLohn.rundenProTag] rounds a day, so playing for hours cannot
// farm points.

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import 'points_service.dart';

class PortalSpielLohn {
  PortalSpielLohn._();

  /// Rounds per day that earn points.
  static const rundenProTag = 3;

  /// Most points for one round.
  static const maxProRunde = 10;

  /// Score a round needs before it earns anything.
  static const mindestScore = 50;

  static const _kTag = 'portal_spiel_lohn_tag';
  static const _kRunden = 'portal_spiel_lohn_runden';

  /// Sends the points; tests put their own function here.
  static Future<void> Function(String ref, int points) senden =
      (ref, points) => PointsService.instance.add('activity', ref, points);

  /// Points for a round with [score] that ended in [wave]: 2 per wave
  /// reached, at most [maxProRunde]; nothing below [mindestScore].
  static int punkteFuer({required int score, required int wave}) {
    if (score < mindestScore || wave < 1) return 0;
    final p = wave * 2;
    return p > maxProRunde ? maxProRunde : p;
  }

  /// Rounds already paid today.
  static Future<int> rundenHeute({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_kTag) != _tag(now ?? DateTime.now())) return 0;
    return prefs.getInt(_kRunden) ?? 0;
  }

  /// Pays a finished round if today's limit allows it. Returns the points
  /// sent (0 = nothing, because the round was too short or the limit of
  /// the day is reached).
  static Future<int> belohne(
      {required int score, required int wave, DateTime? now}) async {
    final punkte = punkteFuer(score: score, wave: wave);
    if (punkte == 0) return 0;
    final t = now ?? DateTime.now();
    final tag = _tag(t);
    final prefs = await SharedPreferences.getInstance();
    final runden =
        prefs.getString(_kTag) == tag ? (prefs.getInt(_kRunden) ?? 0) : 0;
    if (runden >= rundenProTag) return 0;
    await prefs.setString(_kTag, tag);
    await prefs.setInt(_kRunden, runden + 1);
    // One key per paid round, so the server counts each of them once. Not
    // awaited: the event waits on the phone until the network is there.
    unawaited(
        senden('portal_spiel_${runden + 1}', punkte).catchError((Object _) {}));
    return punkte;
  }

  static String _tag(DateTime t) =>
      '${t.year}-${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';
}
