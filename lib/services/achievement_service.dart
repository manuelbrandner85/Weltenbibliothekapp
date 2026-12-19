/// Achievement System Service
/// Version: 2.1.0 (SharedPreferences + Supabase sync + FCM push)
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'gamification_service.dart';
import 'points_service.dart';
import 'storage_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import 'dart:convert';

/// Achievement Category Types
enum AchievementCategory {
  researcher, // Research & Search related
  explorer, // Content discovery
  community, // Social interactions
  knowledge, // Learning & Reading
  streak, // Daily usage
  collector, // Content saving
  creator, // Content creation
  master, // Special achievements
}

/// Achievement Rarity
enum AchievementRarity {
  common, // Easy to get
  uncommon, // Medium difficulty
  rare, // Hard to get
  epic, // Very hard
  legendary, // Extremely rare
}

/// Single Achievement Definition
class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon;
  final AchievementCategory category;
  final AchievementRarity rarity;
  final int xpReward;
  final int maxProgress;
  final String? secretHint;

  Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.rarity,
    required this.xpReward,
    this.maxProgress = 1,
    this.secretHint,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'icon': icon,
        'category': category.name,
        'rarity': rarity.name,
        'xpReward': xpReward,
        'maxProgress': maxProgress,
        'secretHint': secretHint,
      };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        icon: json['icon'] as String,
        category: AchievementCategory.values.firstWhere(
          (e) => e.name == json['category'],
        ),
        rarity: AchievementRarity.values.firstWhere(
          (e) => e.name == json['rarity'],
        ),
        xpReward: json['xpReward'] as int,
        maxProgress: json['maxProgress'] as int? ?? 1,
        secretHint: json['secretHint'] as String?,
      );
}

/// Achievement Progress
class AchievementProgress {
  final String achievementId;
  int currentProgress;
  bool isUnlocked;
  bool isViewed;
  DateTime? unlockedAt;

  AchievementProgress({
    required this.achievementId,
    this.currentProgress = 0,
    this.isUnlocked = false,
    this.isViewed = false,
    this.unlockedAt,
  });

  Map<String, dynamic> toJson() => {
        'achievementId': achievementId,
        'currentProgress': currentProgress,
        'isUnlocked': isUnlocked,
        'isViewed': isViewed,
        'unlockedAt': unlockedAt?.toIso8601String(),
      };

  factory AchievementProgress.fromJson(Map<String, dynamic> json) =>
      AchievementProgress(
        achievementId: json['achievementId'] as String,
        currentProgress: json['currentProgress'] as int? ?? 0,
        isUnlocked: json['isUnlocked'] as bool? ?? false,
        isViewed: json['isViewed'] as bool? ?? false,
        unlockedAt: json['unlockedAt'] != null
            ? DateTime.tryParse(json['unlockedAt'] as String)
            : null,
      );
}

/// User Level Model
class UserLevel {
  int level;
  int currentXP;
  int totalXP;

  UserLevel({
    this.level = 1,
    this.currentXP = 0,
    this.totalXP = 0,
  });

  /// Level 1 to 2 takes 100 points, 2 to 3 takes 200, and so on.
  factory UserLevel.of(int total) {
    var level = 1;
    var left = total < 0 ? 0 : total;
    while (left >= level * 100) {
      left -= level * 100;
      level++;
    }
    return UserLevel(level: level, currentXP: left, totalXP: total);
  }

  int get xpForNextLevel => level * 100;

  /// Fortschritt 0.0–1.0 bis zum nächsten Level
  double get progressToNextLevel {
    final needed = xpForNextLevel;
    if (needed <= 0) return 0.0;
    final v = currentXP / needed;
    return v.clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
        'level': level,
        'currentXP': currentXP,
        'totalXP': totalXP,
      };

  factory UserLevel.fromJson(Map<String, dynamic> json) => UserLevel(
        level: json['level'] as int? ?? 1,
        currentXP: json['currentXP'] as int? ?? 0,
        totalXP: json['totalXP'] as int? ?? 0,
      );
}

/// Achievement Service - Singleton
class AchievementService {
  static final AchievementService _instance = AchievementService._internal();
  factory AchievementService() => _instance;
  AchievementService._internal();

  static const String _kProgress = 'ach_progress';

  final Map<String, Achievement> _achievements = {};
  final Map<String, AchievementProgress> _progress = {};
  UserLevel _userLevel = UserLevel();

  final List<Function(Achievement, AchievementProgress)> _unlockListeners = [];
  final List<Function(UserLevel)> _levelUpListeners = [];

  /// Initialize Service
  Future<void> init() async {
    try {
      _defineAchievements();
      await _loadProgress();
      await _startPoints();

      if (kDebugMode) {
        debugPrint('✅ AchievementService initialized');
        debugPrint('📊 Total Achievements: ${_achievements.length}');
        debugPrint(
            '🏆 Unlocked: ${_progress.values.where((p) => p.isUnlocked).length}');
        debugPrint(
            '⭐ User Level: ${_userLevel.level} (${_userLevel.currentXP}/${_userLevel.xpForNextLevel} XP)');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ AchievementService init error: $e');
    }
  }

  /// Define all achievements
  /// Connects to the shared points total and brings back achievements that
  /// were unlocked on another phone.
  Future<void> _startPoints() async {
    final points = PointsService.instance;
    await points.init({
      'app': StorageService().getSpiritProgress().totalPoints,
      'materie': GamificationService().getProgress('materie').totalXp,
      'energie': GamificationService().getProgress('energie').totalXp,
      'vorhang': GamificationService().getProgress('vorhang').totalXp,
      'ursprung': GamificationService().getProgress('ursprung').totalXp,
    });
    _userLevel = UserLevel.of(points.total.value);
    points.total.addListener(_onPoints);
    _syncPoints().ignore();
  }

  Future<void> _syncPoints() async {
    final points = PointsService.instance;
    final snap = await points.restore();
    if (snap == null) return;
    final known = snap.achievements;
    // Progress from another phone: the higher value wins.
    snap.progress.forEach((id, value) {
      final a = _achievements[id];
      final p = _progress[id];
      if (a == null || p == null || p.isUnlocked) return;
      if (value > p.currentProgress) {
        p.currentProgress = value.clamp(0, a.maxProgress).toInt();
      }
    });
    for (final a in unlockedAchievements) {
      if (!known.contains(a.id)) {
        await points.add('achievement', a.id, a.xpReward);
      }
    }
    for (final id in known) {
      final a = _achievements[id];
      final p = _progress[id];
      if (a == null || p == null || p.isUnlocked) continue;
      p.isUnlocked = true;
      p.isViewed = true;
      p.currentProgress = a.maxProgress;
    }
    await _saveProgress();
    await points.flush();
  }

  Timer? _uploadTimer;

  /// Progress goes to the server a few seconds after it changed.
  void _scheduleUpload() {
    _uploadTimer?.cancel();
    _uploadTimer = Timer(const Duration(seconds: 5), () {
      final map = <String, int>{
        for (final e in _progress.entries)
          if (e.value.currentProgress > 0) e.key: e.value.currentProgress
      };
      PointsService.instance.saveProgress(map).ignore();
    });
  }

  void _onPoints() {
    final before = _userLevel;
    _userLevel = UserLevel.of(PointsService.instance.total.value);
    // From 0 the total is only being loaded, that is no new level.
    if (before.totalXP == 0 || _userLevel.level <= before.level) return;
    for (final listener in _levelUpListeners) {
      listener(_userLevel);
    }
  }

  void _defineAchievements() {
    final achievements = [
      // 🔍 RESEARCHER ACHIEVEMENTS
      Achievement(
        id: 'first_search',
        name: 'Erster Schritt',
        description: 'Führe deine erste Recherche durch',
        icon: '🔍',
        category: AchievementCategory.researcher,
        rarity: AchievementRarity.common,
        xpReward: 10,
      ),
      Achievement(
        id: 'researcher_10',
        name: 'Wissensdurstig',
        description: 'Führe 10 Recherchen durch',
        icon: '📚',
        category: AchievementCategory.researcher,
        rarity: AchievementRarity.common,
        xpReward: 25,
        maxProgress: 10,
      ),
      Achievement(
        id: 'researcher_50',
        name: 'Recherche-Experte',
        description: 'Führe 50 Recherchen durch',
        icon: '🎓',
        category: AchievementCategory.researcher,
        rarity: AchievementRarity.uncommon,
        xpReward: 100,
        maxProgress: 50,
      ),
      Achievement(
        id: 'researcher_100',
        name: 'Meister-Rechercheur',
        description: 'Führe 100 Recherchen durch',
        icon: '🧠',
        category: AchievementCategory.researcher,
        rarity: AchievementRarity.rare,
        xpReward: 250,
        maxProgress: 100,
      ),
      // 📖 KNOWLEDGE ACHIEVEMENTS
      Achievement(
        id: 'first_read',
        name: 'Neugierig',
        description: 'Lese deinen ersten Artikel',
        icon: '📄',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.common,
        xpReward: 10,
      ),
      Achievement(
        id: 'reader_25',
        name: 'Vielleser',
        description: 'Lese 25 Artikel',
        icon: '📰',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.common,
        xpReward: 50,
        maxProgress: 25,
      ),
      Achievement(
        id: 'reader_100',
        name: 'Bibliophiler',
        description: 'Lese 100 Artikel',
        icon: '📚',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.uncommon,
        xpReward: 150,
        maxProgress: 100,
      ),
      // 🔖 COLLECTOR ACHIEVEMENTS
      Achievement(
        id: 'first_bookmark',
        name: 'Merkzettel',
        description: 'Speichere deinen ersten Inhalt',
        icon: '🔖',
        category: AchievementCategory.collector,
        rarity: AchievementRarity.common,
        xpReward: 10,
      ),
      Achievement(
        id: 'curator',
        name: 'Kurator',
        description: 'Speichere 25 Inhalte',
        icon: '🗂️',
        category: AchievementCategory.collector,
        rarity: AchievementRarity.uncommon,
        xpReward: 75,
        maxProgress: 25,
      ),
      Achievement(
        id: 'knowledge_seeker',
        name: 'Wissenssammler',
        description: 'Speichere 50 Inhalte',
        icon: '💎',
        category: AchievementCategory.collector,
        rarity: AchievementRarity.rare,
        xpReward: 200,
        maxProgress: 50,
      ),
      // 🌐 COMMUNITY ACHIEVEMENTS
      Achievement(
        id: 'first_post',
        name: 'Stimme der Gemeinschaft',
        description: 'Schreibe deine erste Nachricht im Chat',
        icon: '✍️',
        category: AchievementCategory.community,
        rarity: AchievementRarity.common,
        xpReward: 20,
      ),
      Achievement(
        id: 'social_butterfly',
        name: 'Schmetterling',
        description: 'Like 50 Beiträge',
        icon: '🦋',
        category: AchievementCategory.community,
        rarity: AchievementRarity.common,
        xpReward: 50,
        maxProgress: 50,
      ),
      Achievement(
        id: 'commenter',
        name: 'Diskutant',
        description: 'Schreibe 20 Nachrichten im Chat',
        icon: '💬',
        category: AchievementCategory.community,
        rarity: AchievementRarity.uncommon,
        xpReward: 75,
        maxProgress: 20,
      ),
      // 🔥 STREAK ACHIEVEMENTS
      Achievement(
        id: 'streak_7',
        name: 'Beständig',
        description: '7 Tage in Folge aktiv',
        icon: '🔥',
        category: AchievementCategory.streak,
        rarity: AchievementRarity.uncommon,
        xpReward: 100,
        maxProgress: 7,
      ),
      Achievement(
        id: 'streak_30',
        name: 'Unaufhaltsam',
        description: '30 Tage in Folge aktiv',
        icon: '⚡',
        category: AchievementCategory.streak,
        rarity: AchievementRarity.rare,
        xpReward: 300,
        maxProgress: 30,
      ),
      // 🗺️ EXPLORER ACHIEVEMENTS
      Achievement(
        id: 'world_explorer',
        name: 'Weltenwanderer',
        description: 'Besuche alle vier Welten',
        icon: '🌍',
        category: AchievementCategory.explorer,
        rarity: AchievementRarity.common,
        xpReward: 30,
        maxProgress: 4,
      ),
      Achievement(
        id: 'tool_master',
        name: 'Werkzeugmeister',
        description: 'Benutze 5 verschiedene Tools',
        icon: '🛠️',
        category: AchievementCategory.explorer,
        rarity: AchievementRarity.uncommon,
        xpReward: 100,
        maxProgress: 5,
      ),
      // ⭐ SPECIAL ACHIEVEMENTS
      Achievement(
        id: 'profile_complete',
        name: 'Das bin ich',
        description: 'Bearbeite dein Profil',
        icon: '👤',
        category: AchievementCategory.community,
        rarity: AchievementRarity.common,
        xpReward: 20,
      ),

      Achievement(
        id: 'early_bird',
        name: 'Frühaufsteher',
        description: 'Öffne die App vor 6 Uhr',
        icon: '🌅',
        category: AchievementCategory.streak,
        rarity: AchievementRarity.uncommon,
        xpReward: 20,
      ),

      Achievement(
        id: 'night_owl',
        name: 'Nachteule',
        description: 'Öffne die App nach 23 Uhr',
        icon: '🦉',
        category: AchievementCategory.streak,
        rarity: AchievementRarity.uncommon,
        xpReward: 20,
      ),

      Achievement(
        id: 'portal_entdecker',
        name: 'Portal-Entdecker',
        description: 'Tippe zehnmal auf das Portal',
        icon: '🌀',
        category: AchievementCategory.master,
        rarity: AchievementRarity.common,
        xpReward: 10,
      ),

      Achievement(
        id: 'farb_meister',
        name: 'Farb-Meister',
        description: 'Probiere alle Portalfarben aus',
        icon: '🎨',
        category: AchievementCategory.master,
        rarity: AchievementRarity.uncommon,
        xpReward: 25,
      ),

      Achievement(
        id: 'welten_reisender',
        name: 'Welten-Reisender',
        description: 'Wechsle zehnmal die Welt',
        icon: '🌍',
        category: AchievementCategory.master,
        rarity: AchievementRarity.common,
        xpReward: 15,
      ),

      Achievement(
        id: 'golden_portal',
        name: 'Goldenes Portal',
        description: 'Tippe fünfzigmal auf das Portal',
        icon: '👑',
        category: AchievementCategory.master,
        rarity: AchievementRarity.rare,
        xpReward: 50,
      ),

      Achievement(
        id: 'mini_game_champion',
        name: 'Portal verteidigt',
        description: 'Erreiche 100 Punkte im Spiel „Portal verteidigen“',
        icon: '🎮',
        category: AchievementCategory.master,
        rarity: AchievementRarity.uncommon,
        xpReward: 30,
      ),

      Achievement(
        id: 'hidden_facts_scholar',
        name: 'Fakten-Gelehrter',
        description: 'Lies alle versteckten Fakten',
        icon: '📚',
        category: AchievementCategory.master,
        rarity: AchievementRarity.uncommon,
        xpReward: 20,
      ),

      Achievement(
        id: 'perfectionist',
        name: 'Perfektionist',
        description: 'Schalte alle anderen Erfolge frei',
        icon: '🏆',
        category: AchievementCategory.master,
        rarity: AchievementRarity.legendary,
        xpReward: 1000,
        secretHint: 'Dafür brauchst du alle anderen Erfolge',
      ),

      // Teachings, whole books, files and symbols.
      Achievement(
        id: 'lektionen_10',
        name: 'Lernanfang',
        description: 'Schließe 10 Lektionen ab',
        icon: '📝',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.common,
        xpReward: 30,
        maxProgress: 10,
      ),
      Achievement(
        id: 'lektionen_50',
        name: 'Fleißig gelernt',
        description: 'Schließe 50 Lektionen ab',
        icon: '🎓',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.rare,
        xpReward: 150,
        maxProgress: 50,
      ),
      Achievement(
        id: 'lehre_ganz',
        name: 'Eine ganze Lehre',
        description: 'Schließe alle Lektionen einer Lehre ab',
        icon: '📜',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.uncommon,
        xpReward: 50,
      ),
      Achievement(
        id: 'lehren_5',
        name: 'Fünf Lehren',
        description: 'Schließe fünf ganze Lehren ab',
        icon: '🏛️',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.epic,
        xpReward: 250,
        maxProgress: 5,
      ),
      Achievement(
        id: 'buch_ganz',
        name: 'Bis zur letzten Seite',
        description: 'Lies ein ganzes Buch im Regal',
        icon: '📕',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.rare,
        xpReward: 150,
      ),
      Achievement(
        id: 'buecher_5',
        name: 'Bücherwurm',
        description: 'Lies fünf ganze Bücher im Regal',
        icon: '📚',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.legendary,
        xpReward: 500,
        maxProgress: 5,
      ),
      Achievement(
        id: 'akten_10',
        name: 'Aktenkundig',
        description: 'Öffne 10 verschiedene Akten',
        icon: '🗂️',
        category: AchievementCategory.explorer,
        rarity: AchievementRarity.uncommon,
        xpReward: 50,
        maxProgress: 10,
      ),
      Achievement(
        id: 'symbole_25',
        name: 'Zeichenleser',
        description: 'Sieh dir 25 verschiedene Symbole an',
        icon: '🔣',
        category: AchievementCategory.explorer,
        rarity: AchievementRarity.uncommon,
        xpReward: 50,
        maxProgress: 25,
      ),

      // ✨ v5.44.4 SPIRIT-TOOL ACHIEVEMENTS
      // Triggern bei SpiritReadingService.save() (siehe _awardXp Pfad).
      Achievement(
        id: 'spirit_first',
        name: 'Spirituelles Erwachen',
        description: 'Nutze dein erstes Spirit-Tool',
        icon: '✨',
        category: AchievementCategory.explorer,
        rarity: AchievementRarity.common,
        xpReward: 15,
      ),
      Achievement(
        id: 'spirit_10',
        name: 'Spirit-Lernender',
        description: 'Speichere 10 Spirit-Readings',
        icon: '🕯️',
        category: AchievementCategory.explorer,
        rarity: AchievementRarity.common,
        xpReward: 50,
        maxProgress: 10,
      ),
      Achievement(
        id: 'spirit_50',
        name: 'Spirit-Erfahrener',
        description: 'Speichere 50 Spirit-Readings',
        icon: '🔮',
        category: AchievementCategory.explorer,
        rarity: AchievementRarity.uncommon,
        xpReward: 150,
        maxProgress: 50,
      ),
      Achievement(
        id: 'spirit_100',
        name: 'Spirit-Meister',
        description: 'Speichere 100 Spirit-Readings',
        icon: '🌟',
        category: AchievementCategory.explorer,
        rarity: AchievementRarity.rare,
        xpReward: 400,
        maxProgress: 100,
      ),
      Achievement(
        id: 'spirit_seven_tools',
        name: 'Sieben-Welten-Wanderer',
        description: 'Nutze 7 verschiedene Spirit-Tools',
        icon: '🧙',
        category: AchievementCategory.explorer,
        rarity: AchievementRarity.rare,
        xpReward: 250,
        maxProgress: 7,
      ),
      Achievement(
        id: 'spirit_streak_7',
        name: 'Spirit-Routine',
        description: 'Spirit-Tools an 7 aufeinanderfolgenden Tagen',
        icon: '🔥',
        category: AchievementCategory.streak,
        rarity: AchievementRarity.uncommon,
        xpReward: 100,
        maxProgress: 7,
      ),
      Achievement(
        id: 'spirit_master_diviner',
        name: 'Wahrsager-Meister',
        description: 'Vollende eine Sitzung mit jedem der 14 Spirit-Tools',
        icon: '👑',
        category: AchievementCategory.master,
        rarity: AchievementRarity.epic,
        xpReward: 500,
        maxProgress: 14,
      ),
      // ── Numerologie-Achievements (Verbesserung 7 + 10) ───────────────
      Achievement(
        id: 'numerology_pdf_first',
        name: 'Seelenporträt',
        description: 'Erstelle dein erstes numerologisches PDF',
        icon: '📜',
        category: AchievementCategory.creator,
        rarity: AchievementRarity.common,
        xpReward: 10,
      ),
      Achievement(
        id: 'numerology_pdf_share_5',
        name: 'Wissensverbreiter',
        description: 'Teile 5 Seelenporträts',
        icon: '🔗',
        category: AchievementCategory.creator,
        rarity: AchievementRarity.uncommon,
        xpReward: 50,
        maxProgress: 5,
      ),
      Achievement(
        id: 'numerology_quiz_lehrling',
        name: 'Numerologie-Lehrling',
        description: 'Bestehe das Grundlagen-Quiz (7 von 10)',
        icon: '🥉',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.common,
        xpReward: 30,
      ),
      Achievement(
        id: 'numerology_quiz_geselle',
        name: 'Numerologie-Geselle',
        description: 'Bestehe das Fortgeschrittenen-Quiz (7 von 10)',
        icon: '🥈',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.uncommon,
        xpReward: 60,
      ),
      Achievement(
        id: 'numerology_quiz_meister',
        name: 'Numerologie-Meister',
        description: 'Bestehe das Experten-Quiz (7 von 10)',
        icon: '🥇',
        category: AchievementCategory.knowledge,
        rarity: AchievementRarity.rare,
        xpReward: 120,
      ),
      Achievement(
        id: 'numerology_quiz_guru',
        name: 'Zahlen-Guru',
        description: 'Beantworte alle 10 Experten-Fragen korrekt',
        icon: '💎',
        category: AchievementCategory.master,
        rarity: AchievementRarity.legendary,
        xpReward: 250,
      ),
    ];

    for (final achievement in achievements) {
      _achievements[achievement.id] = achievement;
    }
  }

  /// Load user progress from storage
  Future<void> _loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final progressData = prefs.getString(_kProgress);
      if (progressData != null) {
        final List<dynamic> progressList = jsonDecode(progressData);
        for (final json in progressList) {
          final progress =
              AchievementProgress.fromJson(json as Map<String, dynamic>);
          _progress[progress.achievementId] = progress;
        }
      }

      for (final achievementId in _achievements.keys) {
        if (!_progress.containsKey(achievementId)) {
          _progress[achievementId] =
              AchievementProgress(achievementId: achievementId);
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error loading progress: $e');
    }
  }

  /// Save progress to storage
  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final progressList = _progress.values.map((p) => p.toJson()).toList();
      await prefs.setString(_kProgress, jsonEncode(progressList));
      _scheduleUpload();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error saving progress: $e');
    }
  }

  /// Increment achievement progress
  Future<bool> incrementProgress(String achievementId, {int amount = 1}) async {
    final achievement = _achievements[achievementId];
    if (achievement == null) return false;

    final progress = _progress[achievementId] ??
        AchievementProgress(achievementId: achievementId);

    if (progress.isUnlocked) return false;

    progress.currentProgress += amount;

    if (progress.currentProgress >= achievement.maxProgress) {
      return await _unlockAchievement(achievementId);
    } else {
      _progress[achievementId] = progress;
      await _saveProgress();
      return false;
    }
  }

  /// For achievements that count different things, such as four worlds: the
  /// same [item] counts only once.
  Future<void> countDifferent(String achievementId, String item) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'ach_seen_$achievementId';
    final seen = prefs.getStringList(key) ?? [];
    if (seen.contains(item)) return;
    await prefs.setStringList(key, [...seen, item]);
    await setProgress(achievementId, seen.length + 1);
  }

  /// For achievements that follow a number counted elsewhere.
  Future<void> setProgress(String achievementId, int value) async {
    final have = _progress[achievementId]?.currentProgress ?? 0;
    if (value > have) {
      await incrementProgress(achievementId, amount: value - have);
    }
  }

  /// Unlock achievement (local + Supabase sync + FCM push)
  Future<bool> _unlockAchievement(String achievementId) async {
    final achievement = _achievements[achievementId];
    if (achievement == null) return false;

    final progress = _progress[achievementId] ??
        AchievementProgress(achievementId: achievementId);

    if (progress.isUnlocked) return false;

    progress.isUnlocked = true;
    progress.currentProgress = achievement.maxProgress;
    progress.unlockedAt = DateTime.now();
    _progress[achievementId] = progress;

    await _saveProgress();
    PointsService.instance
        .add('achievement', achievement.id, achievement.xpReward)
        .ignore();

    // Sync to Supabase — fires DB notification + FCM push via fn_unlock_achievement RPC
    _syncUnlockToSupabase(achievement).ignore();

    for (final listener in _unlockListeners) {
      listener(achievement, progress);
    }

    if (kDebugMode) {
      debugPrint(
          '🏆 Achievement Unlocked: ${achievement.name} (+${achievement.xpReward} XP)');
    }

    _checkPerfectionist();

    return true;
  }

  /// Calls fn_unlock_achievement RPC on Supabase so the achievement is
  /// persisted server-side and the user gets a FCM push notification.
  Future<void> _syncUnlockToSupabase(Achievement achievement) async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return;
      await Supabase.instance.client.rpc('fn_unlock_achievement', params: {
        'p_user_id': userId,
        'p_achievement_id': achievement.id,
        'p_title': achievement.name,
        'p_icon': achievement.icon,
      });
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Achievement sync to Supabase failed: $e');
    }
  }

  void _checkPerfectionist() {
    final unlockedCount = _progress.values.where((p) => p.isUnlocked).length;
    final totalCount = _achievements.length;
    if (unlockedCount >= totalCount - 1) {
      incrementProgress('perfectionist');
    }
  }

  // =====================================================================
  // PUBLIC GETTERS
  // =====================================================================

  UserLevel get currentLevel => _userLevel;

  List<Achievement> get unlockedAchievements {
    return _achievements.values.where((achievement) {
      final progress = _progress[achievement.id];
      return progress != null && progress.isUnlocked;
    }).toList();
  }

  List<Achievement> get allAchievements => _achievements.values.toList();

  // =====================================================================
  // LISTENERS
  // =====================================================================

  void addUnlockListener(Function(Achievement, AchievementProgress) listener) {
    _unlockListeners.add(listener);
  }

  void addLevelUpListener(Function(UserLevel) listener) {
    _levelUpListeners.add(listener);
  }

  List<Achievement> getAllAchievements() => _achievements.values.toList();

  List<Achievement> getAchievementsByCategory(AchievementCategory category) {
    return _achievements.values.where((a) => a.category == category).toList();
  }

  AchievementProgress? getProgress(String achievementId) =>
      _progress[achievementId];

  UserLevel getUserLevel() => _userLevel;

  int getUnlockedCount() => _progress.values.where((p) => p.isUnlocked).length;

  int getTotalCount() => _achievements.length;

  List<Achievement> getUnviewedAchievements() {
    return _achievements.values.where((achievement) {
      final progress = _progress[achievement.id];
      return progress != null && progress.isUnlocked && !progress.isViewed;
    }).toList();
  }

  Future<void> markAsViewed(String achievementId) async {
    final progress = _progress[achievementId];
    if (progress != null) {
      progress.isViewed = true;
      await _saveProgress();
    }
  }
}
