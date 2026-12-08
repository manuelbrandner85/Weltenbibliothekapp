import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'gamification_service.dart';

/// The one points total behind progress, achievements and the ranking.
///
/// The server decides what counts and counts everything only once, so events
/// can wait on the phone and be sent again without harm.
class PointsService {
  PointsService._();
  static final PointsService instance = PointsService._();

  static const _kTotal = 'points_total';
  static const _kQueue = 'points_queue';
  static const _kCarriedOver = 'points_carried_over';

  final ValueNotifier<int> total = ValueNotifier(0);
  Future<void> _work = Future.value();

  /// One after the other, so that no event is lost or sent in parallel.
  Future<void> _next(Future<void> Function() step) =>
      _work = _work.then((_) => step()).catchError((Object e) {
        if (kDebugMode) debugPrint('points: $e');
      });

  /// Loads the total. The first time, [before] brings along the points people
  /// collected on this phone so far.
  Future<void> init(Map<String, int> before) async {
    final prefs = await SharedPreferences.getInstance();
    total.value = prefs.getInt(_kTotal) ?? 0;
    if (prefs.getBool(_kCarriedOver) ?? false) return;
    for (final e in before.entries) {
      if (e.value > 0) await _enqueue('start', e.key, e.value, '');
    }
    await prefs.setBool(_kCarriedOver, true);
  }

  Future<void> add(String kind, String ref, int points, {String world = ''}) {
    // Not awaited by callers on purpose: the network may take its time.
    return _enqueue(kind, ref, points, world).then((_) => flush());
  }

  Future<void> _enqueue(String kind, String ref, int points, String world) =>
      _next(() async {
        final prefs = await SharedPreferences.getInstance();
        final queue = prefs.getStringList(_kQueue) ?? [];
        final event = jsonEncode([
          kind,
          ref,
          points,
          DateTime.now().toIso8601String().substring(0, 10),
          world,
        ]);
        if (queue.contains(event)) return;
        await prefs.setStringList(_kQueue, [...queue, event]);
      });

  Future<void> flush() => _next(() async {
        final db = Supabase.instance.client;
        if (db.auth.currentUser == null) return;
        final prefs = await SharedPreferences.getInstance();
        final queue = [...?prefs.getStringList(_kQueue)];
        while (queue.isNotEmpty) {
          final event = jsonDecode(queue.first) as List;
          final result = await db.rpc('add_points', params: {
            'p_kind': event[0],
            'p_ref': event[1],
            'p_points': event[2],
            'p_day': event[3],
          }).timeout(const Duration(seconds: 10));
          if (result is! Map) return; // no profile yet, try again later
          queue.removeAt(0);
          await prefs.setStringList(_kQueue, queue);
          await _setTotal(result['total'] as int);
          final added = result['added'] as int;
          final world = event[4] as String;
          if (added > 0 && GamificationService.allWorlds.contains(world)) {
            await GamificationService().addXp(world, added, syncServer: false);
          }
        }
      });

  /// Total and unlocked achievements as the server knows them, or null.
  Future<List<String>?> restore() async {
    final db = Supabase.instance.client;
    if (db.auth.currentUser == null) return null;
    final mine = await db.rpc('my_points').timeout(const Duration(seconds: 10));
    if (mine is! Map) return null;
    await _setTotal(mine['total'] as int);
    return List<String>.from(mine['achievements'] as List);
  }

  Future<void> _setTotal(int value) async {
    total.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTotal, value);
  }
}
