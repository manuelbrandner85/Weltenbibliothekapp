import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'gamification_service.dart';

/// What the server knows about the caller's points.
class PointsSnapshot {
  const PointsSnapshot({
    required this.total,
    required this.achievements,
    required this.progress,
    required this.worlds,
  });

  final int total;
  final List<String> achievements;

  /// Progress towards achievements, as last saved from any phone.
  final Map<String, int> progress;

  /// Points per world.
  final Map<String, int> worlds;

  static Map<String, int> _ints(Object? raw) => raw is Map
      ? {
          for (final e in raw.entries)
            if (e.value is num) '${e.key}': (e.value as num).toInt()
        }
      : const {};

  static PointsSnapshot fromJson(Map raw) => PointsSnapshot(
        total: (raw['total'] as num?)?.toInt() ?? 0,
        achievements: [
          for (final a in (raw['achievements'] as List? ?? const []))
            if (a is String) a
        ],
        progress: _ints(raw['progress']),
        worlds: _ints(raw['worlds']),
      );
}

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

  /// Points per world as the server last told them (see [restore]).
  final ValueNotifier<Map<String, int>> worlds = ValueNotifier(const {});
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

  /// [alreadyLocal]: the caller has already added the points to the local
  /// world level, so the answer of the server must not add them again.
  Future<void> add(String kind, String ref, int points,
      {String world = '', bool alreadyLocal = false}) {
    // Not awaited by callers on purpose: the network may take its time.
    return _enqueue(kind, ref, points, world, alreadyLocal)
        .then((_) => flush());
  }

  Future<void> _enqueue(String kind, String ref, int points, String world,
          [bool alreadyLocal = false]) =>
      _next(() async {
        final prefs = await SharedPreferences.getInstance();
        final queue = prefs.getStringList(_kQueue) ?? [];
        final event = jsonEncode([
          kind,
          ref,
          points,
          DateTime.now().toIso8601String().substring(0, 10),
          world,
          alreadyLocal,
        ]);
        if (queue.contains(event)) {
          // The server would count this event 0 times again, but the caller
          // already added it to the local world level -> take it back.
          if (alreadyLocal && GamificationService.allWorlds.contains(world)) {
            await GamificationService()
                .addXp(world, -points, syncServer: false);
          }
          return;
        }
        await prefs.setStringList(_kQueue, [...queue, event]);
      });

  /// How much the local world level must change after the server answered
  /// an event that was already added locally: the server may count fewer
  /// points (once a day per reason, daily cap). Never positive.
  @visibleForTesting
  static int localCorrection({required int sent, required int added}) =>
      added < sent ? added - sent : 0;

  Future<void> flush() => _next(() async {
        final db = Supabase.instance.client;
        if (db.auth.currentUser == null) return;
        final prefs = await SharedPreferences.getInstance();
        final queue = [...?prefs.getStringList(_kQueue)];
        while (queue.isNotEmpty) {
          final event = jsonDecode(queue.first) as List;
          final world = event.length > 4 ? event[4] as String : '';
          final local = event.length > 5 && event[5] == true;
          final result = await db.rpc('add_points', params: {
            'p_kind': event[0],
            'p_ref': event[1],
            'p_points': event[2],
            'p_day': event[3],
            if (world.isNotEmpty) 'p_world': world,
          }).timeout(const Duration(seconds: 10));
          if (result is! Map) return; // no profile yet, try again later
          queue.removeAt(0);
          await prefs.setStringList(_kQueue, queue);
          await _setTotal(result['total'] as int);
          final added = (result['added'] as num?)?.toInt() ?? 0;
          final sent = (event[2] as num).toInt();
          if (GamificationService.allWorlds.contains(world)) {
            if (!local && added > 0) {
              await GamificationService()
                  .addXp(world, added, syncServer: false);
            } else if (local) {
              // Keep the local world level equal to what the server counted.
              final fix = localCorrection(sent: sent, added: added);
              if (fix != 0) {
                await GamificationService()
                    .addXp(world, fix, syncServer: false);
              }
            }
          }
        }
      });

  /// Total, achievements and points per world as the server knows them,
  /// or null. World points the server has counted are brought to this
  /// phone, so a new phone starts with the right levels.
  Future<PointsSnapshot?> restore() async {
    final db = Supabase.instance.client;
    if (db.auth.currentUser == null) return null;
    final mine = await db.rpc('my_points').timeout(const Duration(seconds: 10));
    if (mine is! Map) return null;
    final snap = PointsSnapshot.fromJson(mine);
    await _setTotal(snap.total);
    worlds.value = snap.worlds;
    for (final e in snap.worlds.entries) {
      if (GamificationService.allWorlds.contains(e.key)) {
        await GamificationService().raiseXpTo(e.key, e.value);
      }
    }
    return snap;
  }

  /// Saves achievement progress on the server (it keeps the higher value).
  Future<void> saveProgress(Map<String, int> progress) async {
    final db = Supabase.instance.client;
    if (db.auth.currentUser == null || progress.isEmpty) return;
    try {
      await db.rpc('save_achievement_progress', params: {
        'p_progress': progress
      }).timeout(const Duration(seconds: 10));
    } catch (e) {
      if (kDebugMode) debugPrint('points: progress not saved -> $e');
    }
  }

  Future<void> _setTotal(int value) async {
    total.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kTotal, value);
  }
}
