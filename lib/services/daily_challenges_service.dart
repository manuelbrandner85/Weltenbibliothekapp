// =====================================================================
// DAILY CHALLENGES SERVICE v1.0
// =====================================================================
// Verwaltet tägliche Herausforderungen mit Kategorien und Belohnungen
// Features:
// - Tägliche Challenge-Generierung (4 Kategorien)
// - Fortschritt-Tracking
// - Bonus-XP & Belohnungen
// - Automatisches Zurücksetzen um Mitternacht
// =====================================================================

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'points_service.dart';

// =====================================================================
// CHALLENGE MODEL
// =====================================================================

enum ChallengeCategory {
  search,
  read,
  community,
  streak,
}

extension ChallengeCategoryExtension on ChallengeCategory {
  String get label {
    switch (this) {
      case ChallengeCategory.search:
        return 'Suchen';
      case ChallengeCategory.read:
        return 'Lesen';
      case ChallengeCategory.community:
        return 'Gemeinschaft';
      case ChallengeCategory.streak:
        return 'Dranbleiben';
    }
  }

  String get icon {
    switch (this) {
      case ChallengeCategory.search:
        return '🔍';
      case ChallengeCategory.read:
        return '📖';
      case ChallengeCategory.community:
        return '👥';
      case ChallengeCategory.streak:
        return '🔥';
    }
  }
}

class DailyChallenge {
  final String id;
  final ChallengeCategory category;
  final String title;
  final String description;
  final int targetValue;
  final int currentProgress;
  final int bonusXp;
  final DateTime date;

  DailyChallenge({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.targetValue,
    this.currentProgress = 0,
    required this.bonusXp,
    required this.date,
  });

  bool get isCompleted => currentProgress >= targetValue;

  double get progressPercent =>
      targetValue > 0 ? (currentProgress / targetValue * 100).clamp(0, 100) : 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category.toString(),
        'title': title,
        'description': description,
        'targetValue': targetValue,
        'currentProgress': currentProgress,
        'bonusXp': bonusXp,
        'date': date.toIso8601String(),
      };

  factory DailyChallenge.fromJson(Map<String, dynamic> json) => DailyChallenge(
        id: json['id'] as String,
        category: ChallengeCategory.values.firstWhere(
          (e) => e.toString() == json['category'],
        ),
        title: json['title'] as String,
        description: json['description'] as String,
        targetValue: json['targetValue'] as int,
        currentProgress: json['currentProgress'] as int? ?? 0,
        bonusXp: json['bonusXp'] as int,
        date: DateTime.parse(json['date'] as String),
      );

  DailyChallenge copyWith({int? currentProgress}) => DailyChallenge(
        id: id,
        category: category,
        title: title,
        description: description,
        targetValue: targetValue,
        currentProgress: currentProgress ?? this.currentProgress,
        bonusXp: bonusXp,
        date: date,
      );
}

// =====================================================================
// DAILY CHALLENGES SERVICE
// =====================================================================

class DailyChallengesService {
  static final DailyChallengesService _instance =
      DailyChallengesService._internal();
  factory DailyChallengesService() => _instance;
  DailyChallengesService._internal();

  static const String _challengesKey = 'daily_challenges';
  static const String _lastResetKey = 'daily_challenges_last_reset';
  static const String _completedTodayKey = 'daily_challenges_completed_today';
  static const String _seenKey = 'daily_challenges_seen_today';

  /// Clock of the service; tests set their own.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  SharedPreferences? _prefs;
  List<DailyChallenge> _todaysChallenges = [];
  int _completedToday = 0;
  bool _loaded = false;

  /// Goes up with every change, so screens can listen and redraw.
  final ValueNotifier<int> changes = ValueNotifier(0);

  /// One step after the other, so two quick events never lose progress.
  Future<void> _work = Future.value();

  Future<void> _serial(Future<void> Function() step) {
    final next = _work.then((_) => step());
    _work = next.catchError((Object e) {
      if (kDebugMode) debugPrint('❌ DailyChallengesService: $e');
    });
    return _work;
  }

  // =====================================================================
  // INITIALIZATION
  // =====================================================================

  /// Loads today's challenges and counts the app start for "Jeden Tag da"
  /// (once per day: the challenge needs one visit and stays done).
  Future<void> init() async {
    await ready();
    await incrementProgress(ChallengeCategory.streak);
    if (kDebugMode) {
      debugPrint('✅ DailyChallengesService initialized');
      debugPrint('   📋 Challenges today: ${_todaysChallenges.length}');
      debugPrint('   ✓ Completed: $_completedToday');
    }
  }

  /// Makes sure the challenges of today are loaded (new ones after
  /// midnight), without counting anything.
  Future<void> ready() => _serial(_ensureToday);

  Future<void> _ensureToday() async {
    _prefs ??= await SharedPreferences.getInstance();
    final today = _getTodayString();
    if (_prefs!.getString(_lastResetKey) != today) {
      // New day: fresh challenges, nothing counted yet.
      await _generateDailyChallenges();
      await _prefs!.setString(_lastResetKey, today);
      await _prefs!.setInt(_completedTodayKey, 0);
      await _prefs!.remove(_seenKey);
      _completedToday = 0;
      _loaded = true;
      changes.value++;
      if (kDebugMode) debugPrint('🔄 Daily challenges reset for $today');
      return;
    }
    if (!_loaded) {
      await _loadChallenges();
      _loaded = true;
      changes.value++;
    }
  }

  /// Forgets what is in memory (tests start from the saved state).
  @visibleForTesting
  void resetForTest() {
    _prefs = null;
    _todaysChallenges = [];
    _completedToday = 0;
    _loaded = false;
    _work = Future.value();
  }

  // =====================================================================
  // CHALLENGE GENERATION
  // =====================================================================

  Future<void> _generateDailyChallenges() async {
    final now = clock();
    final stamp = now.millisecondsSinceEpoch;
    _todaysChallenges = [
      // SEARCH CHALLENGE
      DailyChallenge(
        id: 'search_$stamp',
        category: ChallengeCategory.search,
        title: 'Wissensdurst',
        description: 'Führe 5 Recherchen durch',
        targetValue: 5,
        bonusXp: 50,
        date: now,
      ),

      // READ CHALLENGE
      DailyChallenge(
        id: 'read_$stamp',
        category: ChallengeCategory.read,
        title: 'Vielleser',
        description: 'Lies 3 verschiedene Artikel zu Ende',
        targetValue: 3,
        bonusXp: 40,
        date: now,
      ),

      // COMMUNITY CHALLENGE
      DailyChallenge(
        id: 'community_$stamp',
        category: ChallengeCategory.community,
        title: 'Aktiv dabei',
        description: 'Like, kommentiere oder schreib 10-mal etwas',
        targetValue: 10,
        bonusXp: 60,
        date: now,
      ),

      // STREAK CHALLENGE
      DailyChallenge(
        id: 'streak_$stamp',
        category: ChallengeCategory.streak,
        title: 'Jeden Tag da',
        description: 'Schau heute vorbei, dann zählen deine Tage weiter',
        targetValue: 1,
        bonusXp: 30,
        date: now,
      ),
    ];

    await _saveChallenges();
  }

  // =====================================================================
  // DATA PERSISTENCE
  // =====================================================================

  Future<void> _loadChallenges() async {
    try {
      final challengesJson = _prefs?.getString(_challengesKey);
      if (challengesJson != null) {
        final List<dynamic> decoded = json.decode(challengesJson);
        _todaysChallenges = decoded
            .map((j) => DailyChallenge.fromJson(j as Map<String, dynamic>))
            .toList();
      } else {
        // Keine Challenges vorhanden - generieren
        await _generateDailyChallenges();
      }

      _completedToday = _prefs?.getInt(_completedTodayKey) ?? 0;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error loading challenges: $e');
      }
      await _generateDailyChallenges();
    }
  }

  Future<void> _saveChallenges() async {
    try {
      final challengesJson = json.encode(
        _todaysChallenges.map((c) => c.toJson()).toList(),
      );
      await _prefs?.setString(_challengesKey, challengesJson);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error saving challenges: $e');
      }
    }
  }

  // =====================================================================
  // PROGRESS TRACKING
  // =====================================================================

  /// Counts [amount] for the open challenge of [category] and saves at once,
  /// so partial progress survives a restart. With [distinctKey] the same
  /// thing (one article, one post) counts only once per day.
  Future<void> incrementProgress(ChallengeCategory category,
      {int amount = 1, String? distinctKey}) {
    return _serial(() async {
      await _ensureToday();
      if (distinctKey != null) {
        final seenKey = '${category.name}:$distinctKey';
        final seen = _prefs!.getStringList(_seenKey) ?? const <String>[];
        if (seen.contains(seenKey)) return;
        await _prefs!.setStringList(_seenKey, [...seen, seenKey]);
      }

      var changed = false;
      for (int i = 0; i < _todaysChallenges.length; i++) {
        final challenge = _todaysChallenges[i];
        if (challenge.category != category || challenge.isCompleted) {
          continue;
        }
        final newProgress = (challenge.currentProgress + amount)
            .clamp(0, challenge.targetValue)
            .toInt();
        _todaysChallenges[i] = challenge.copyWith(currentProgress: newProgress);
        changed = true;

        // Challenge gerade abgeschlossen?
        if (_todaysChallenges[i].isCompleted) {
          _completedToday++;
          await _prefs!.setInt(_completedTodayKey, _completedToday);

          // Bonus points through the one points path (server counts once).
          PointsService.instance
              .add('activity', 'challenge_${_todaysChallenges[i].id}',
                  _todaysChallenges[i].bonusXp)
              .ignore();

          if (kDebugMode) {
            debugPrint('🎉 Challenge completed: ${_todaysChallenges[i].title}');
            debugPrint('   🎁 Bonus XP: +${_todaysChallenges[i].bonusXp}');
          }
        }
      }

      if (changed) {
        await _saveChallenges();
        changes.value++;
      }
    });
  }

  // =====================================================================
  // GETTERS
  // =====================================================================

  List<DailyChallenge> get todaysChallenges => _todaysChallenges;

  int get completedToday => _completedToday;

  int get totalChallenges => _todaysChallenges.length;

  double get completionPercent =>
      totalChallenges > 0 ? (_completedToday / totalChallenges * 100) : 0;

  DailyChallenge? getChallengeByCategory(ChallengeCategory category) {
    for (final c in _todaysChallenges) {
      if (c.category == category) return c;
    }
    return null;
  }

  // =====================================================================
  // HELPERS
  // =====================================================================

  String _getTodayString() {
    final now = clock();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
