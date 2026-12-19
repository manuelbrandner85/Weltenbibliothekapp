// =====================================================================
// LEADERBOARD SERVICE v2.0 – Echte Supabase-Daten
// =====================================================================
// Features:
// - Global Leaderboard (Top Users nach XP aus profiles-Tabelle)
// - Weekly/Monthly Rankings
// - Caching für Performance
// =====================================================================

import 'package:flutter/foundation.dart';
import 'achievement_service.dart';
import 'supabase_service.dart';

// =====================================================================
// LEADERBOARD ENTRY MODEL
// =====================================================================

class LeaderboardEntry {
  final String userId;
  final String username;
  final int totalXp;
  final int level;
  final int achievementCount;
  final int rank;
  final String? avatarUrl;
  final bool isCurrentUser;

  /// All points ever, whatever period or world the list shows. The level
  /// comes from these.
  final int allTimeXp;

  /// Not placed yet: no points in this period or world.
  bool get unplaced => rank <= 0;

  LeaderboardEntry({
    required this.userId,
    required this.username,
    required this.totalXp,
    required this.level,
    required this.achievementCount,
    required this.rank,
    this.avatarUrl,
    this.isCurrentUser = false,
    int? allTimeXp,
  }) : allTimeXp = allTimeXp ?? totalXp;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'username': username,
        'totalXp': totalXp,
        'level': level,
        'achievementCount': achievementCount,
        'rank': rank,
        'avatarUrl': avatarUrl,
        'isCurrentUser': isCurrentUser,
      };

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        userId: json['userId'] as String? ?? '',
        username: json['username'] as String? ?? 'Anonym',
        totalXp: json['totalXp'] as int? ?? 0,
        level: json['level'] as int? ?? 1,
        achievementCount: json['achievementCount'] as int? ?? 0,
        rank: json['rank'] as int? ?? 0,
        avatarUrl: json['avatarUrl'] as String?,
        isCurrentUser: json['isCurrentUser'] as bool? ?? false,
      );

  factory LeaderboardEntry.fromRow(Map<String, dynamic> row) =>
      LeaderboardEntry(
        userId: row['id'] as String,
        username: row['name'] as String,
        totalXp: (row['points'] as num?)?.toInt() ?? 0,
        allTimeXp: (row['total'] as num?)?.toInt() ?? 0,
        level: UserLevel.of((row['total'] as num?)?.toInt() ?? 0).level,
        achievementCount: (row['achievements'] as num?)?.toInt() ?? 0,
        rank: (row['place'] as num?)?.toInt() ?? 0,
        avatarUrl: row['avatar_url'] as String?,
        isCurrentUser: row['me'] as bool? ?? false,
      );
}

// =====================================================================
// LEADERBOARD TYPE
// =====================================================================

enum LeaderboardType {
  allTime,
  weekly,
  monthly,
  friends,
}

extension LeaderboardTypeExtension on LeaderboardType {
  String get label {
    switch (this) {
      case LeaderboardType.allTime:
        return 'Gesamt';
      case LeaderboardType.weekly:
        return 'Woche';
      case LeaderboardType.monthly:
        return 'Monat';
      case LeaderboardType.friends:
        return 'Freunde';
    }
  }

  String get icon {
    switch (this) {
      case LeaderboardType.allTime:
        return '🏆';
      case LeaderboardType.weekly:
        return '📅';
      case LeaderboardType.monthly:
        return '📆';
      case LeaderboardType.friends:
        return '👥';
    }
  }
}

// =====================================================================
// LEADERBOARD SERVICE
// =====================================================================

class LeaderboardService {
  static final LeaderboardService _instance = LeaderboardService._internal();
  factory LeaderboardService() => _instance;
  LeaderboardService._internal();

  final Map<String, List<LeaderboardEntry>> _cachedLeaderboards = {};
  final Map<String, DateTime> _cacheTime = {};

  static String _key(LeaderboardType type, String? world) =>
      '${type.name}|${world ?? ''}';
  static const _cacheDuration = Duration(minutes: 1);

  // =====================================================================
  // INITIALIZATION
  // =====================================================================

  Future<void> init() async {
    try {
      // Pre-load leaderboards in background
      await getLeaderboard(LeaderboardType.allTime);
      if (kDebugMode) {
        debugPrint('✅ LeaderboardService initialized (Supabase)');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ LeaderboardService init error: $e');
      }
    }
  }

  // =====================================================================
  // REAL DATA FROM SUPABASE
  // =====================================================================

  /// Errors reach the screen, so that it can offer to try again.
  Future<List<LeaderboardEntry>> _fetchFromSupabase(
    LeaderboardType type,
    String? world,
  ) async {
    final rows = await supabase.rpc('points_board', params: {
      'p_days': switch (type) {
        LeaderboardType.weekly => 7,
        LeaderboardType.monthly => 30,
        _ => null,
      },
      'p_followed': type == LeaderboardType.friends,
      if (world != null) 'p_world': world,
    }).timeout(const Duration(seconds: 15));
    return [
      for (final row in rows as List)
        LeaderboardEntry.fromRow(Map<String, dynamic>.from(row as Map)),
    ];
  }

  bool _isCacheValid(String key) {
    final time = _cacheTime[key];
    if (time == null) return false;
    return DateTime.now().difference(time) < _cacheDuration;
  }

  // =====================================================================
  // PUBLIC API
  // =====================================================================

  /// [world] null = all worlds together.
  Future<List<LeaderboardEntry>> getLeaderboard(LeaderboardType type,
      {String? world}) async {
    final key = _key(type, world);
    if (_isCacheValid(key) && _cachedLeaderboards.containsKey(key)) {
      return _cachedLeaderboards[key]!;
    }

    final entries = await _fetchFromSupabase(type, world);
    if (entries.isNotEmpty) {
      _cachedLeaderboards[key] = entries;
      _cacheTime[key] = DateTime.now();
    }
    return entries;
  }

  Future<LeaderboardEntry?> getCurrentUserEntry(LeaderboardType type,
      {String? world}) async {
    final leaderboard = await getLeaderboard(type, world: world);
    try {
      return leaderboard.firstWhere((entry) => entry.isCurrentUser);
    } catch (e) {
      return null;
    }
  }

  Future<int> getCurrentUserRank(LeaderboardType type) async {
    final entry = await getCurrentUserEntry(type);
    return entry?.rank ?? 0;
  }

  Future<List<LeaderboardEntry>> getTopEntries(
    LeaderboardType type, {
    int limit = 10,
  }) async {
    final leaderboard = await getLeaderboard(type);
    return leaderboard.take(limit).toList();
  }

  @visibleForTesting
  void showForTest(LeaderboardType type, List<LeaderboardEntry> entries,
      {String? world}) {
    _cachedLeaderboards[_key(type, world)] = entries;
    _cacheTime[_key(type, world)] = DateTime.now();
  }

  /// Force refresh cache
  Future<void> refresh() async {
    _cachedLeaderboards.clear();
    _cacheTime.clear();
    await getLeaderboard(LeaderboardType.allTime);
  }
}
