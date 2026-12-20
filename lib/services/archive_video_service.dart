// Archive video service — reads from archive_videos Supabase table.
// Only status='confirmed' rows are visible (enforced by RLS + explicit filter).

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ArchiveVideo {
  final String id;
  final String youtubeVideoId;
  final String title;
  final String rawTitle;
  final String? thumbnailUrl;
  final String? category;
  final List<String> worlds;
  final DateTime createdAt;

  const ArchiveVideo({
    required this.id,
    required this.youtubeVideoId,
    required this.title,
    required this.rawTitle,
    this.thumbnailUrl,
    this.category,
    required this.worlds,
    required this.createdAt,
  });

  String get effectiveThumbnail => thumbnailUrl?.isNotEmpty == true
      ? thumbnailUrl!
      : 'https://img.youtube.com/vi/$youtubeVideoId/mqdefault.jpg';

  factory ArchiveVideo.fromJson(Map<String, dynamic> j) {
    final rawWorlds = j['worlds'];
    final List<String> worlds = rawWorlds is List
        ? rawWorlds.map((e) => e.toString()).toList()
        : <String>[];
    return ArchiveVideo(
      id: j['id']?.toString() ?? '',
      youtubeVideoId: j['youtube_video_id']?.toString() ?? '',
      title: j['youtube_title']?.toString() ?? j['raw_title']?.toString() ?? '',
      rawTitle: j['raw_title']?.toString() ?? '',
      thumbnailUrl: j['thumbnail_url']?.toString(),
      category: j['category']?.toString(),
      worlds: worlds,
      createdAt: j['created_at'] != null
          ? DateTime.tryParse(j['created_at'].toString()) ?? DateTime(2024)
          : DateTime(2024),
    );
  }
}

class ArchiveVideoService {
  ArchiveVideoService._();
  static final ArchiveVideoService instance = ArchiveVideoService._();

  SupabaseClient get _db => Supabase.instance.client;

  Future<List<ArchiveVideo>> fetchLatest({
    required String world,
    int limit = 8,
  }) async {
    try {
      final res = await _db
          .from('archive_videos')
          .select()
          .eq('status', 'confirmed')
          .contains('worlds', [world])
          .order('created_at', ascending: false)
          .limit(limit);
      return (res as List)
          .map(
              (e) => ArchiveVideo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('ArchiveVideoService.fetchLatest: $e');
      return [];
    }
  }

  /// Every confirmed video of [world], newest first, page by page.
  Future<List<ArchiveVideo>> fetchAll({required String world}) async {
    try {
      return await allPages((from, to) async {
        final res = await _db
            .from('archive_videos')
            .select()
            .eq('status', 'confirmed')
            .contains('worlds', [world])
            .order('created_at', ascending: false)
            // Same time for a whole import: the id keeps the pages apart.
            .order('id')
            .range(from, to);
        return (res as List)
            .map((e) =>
                ArchiveVideo.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      });
    } catch (e) {
      if (kDebugMode) debugPrint('ArchiveVideoService.fetchAll: $e');
      return [];
    }
  }

  /// Loads pages of [size] until one is not full. A later page that fails
  /// keeps what is already there.
  @visibleForTesting
  static Future<List<T>> allPages<T>(
    Future<List<T>> Function(int from, int to) page, {
    int size = 500,
  }) async {
    final all = <T>[];
    while (true) {
      final List<T> part;
      try {
        part = await page(all.length, all.length + size - 1);
      } catch (_) {
        if (all.isEmpty) rethrow;
        return all;
      }
      all.addAll(part);
      if (part.length < size) return all;
    }
  }

  /// C3: Videos, die einem konkreten Lern-Modul zugeordnet sind.
  Future<List<ArchiveVideo>> fetchByModule({
    required String world,
    required String moduleCode,
  }) async {
    try {
      final res = await _db
          .from('archive_videos')
          .select()
          .eq('status', 'confirmed')
          .eq('module_world', world)
          .eq('module_code', moduleCode.toUpperCase())
          .order('created_at', ascending: false);
      return (res as List)
          .map(
              (e) => ArchiveVideo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('ArchiveVideoService.fetchByModule: $e');
      return [];
    }
  }

  /// Videos linked to one page of the app ("Videos dazu"), by exact code.
  Future<List<ArchiveVideo>> fetchForPage(String code) async {
    try {
      final res = await _db
          .from('archive_videos')
          .select()
          .eq('status', 'confirmed')
          .eq('module_code', code)
          .order('created_at', ascending: true)
          .limit(6);
      return (res as List)
          .map(
              (e) => ArchiveVideo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('ArchiveVideoService.fetchForPage: $e');
      return [];
    }
  }

  Future<List<ArchiveVideo>> fetchByCategory({
    required String world,
    required String category,
  }) async {
    try {
      final res = await _db
          .from('archive_videos')
          .select()
          .eq('status', 'confirmed')
          .contains('worlds', [world])
          .eq('category', category)
          .order('created_at', ascending: false);
      return (res as List)
          .map(
              (e) => ArchiveVideo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('ArchiveVideoService.fetchByCategory: $e');
      return [];
    }
  }

  /// Videos of any world whose title contains [title].
  Future<List<ArchiveVideo>> fetchByTitle(String title) async {
    try {
      final res = await _db
          .from('archive_videos')
          .select()
          .eq('status', 'confirmed')
          .ilike('youtube_title', '%$title%')
          .limit(3);
      return (res as List)
          .map(
              (e) => ArchiveVideo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('ArchiveVideoService.fetchByTitle: $e');
      return [];
    }
  }

  Future<List<ArchiveVideo>> search({
    required String world,
    required String query,
  }) async {
    if (query.trim().isEmpty) return fetchAll(world: world);
    try {
      final q = query.trim().toLowerCase();
      final res = await _db
          .from('archive_videos')
          .select()
          .eq('status', 'confirmed')
          .contains('worlds', [world])
          .or('youtube_title.ilike.%$q%,raw_title.ilike.%$q%')
          .order('created_at', ascending: false);
      return (res as List)
          .map(
              (e) => ArchiveVideo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('ArchiveVideoService.search: $e');
      return [];
    }
  }

  Future<List<String>> fetchCategories(String world) async {
    try {
      final res = await _db
          .from('archive_videos')
          .select('category')
          .eq('status', 'confirmed')
          .contains('worlds', [world]).not('category', 'is', null);
      final cats = (res as List)
          .map((e) => e['category']?.toString() ?? '')
          .where((c) => c.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
      return cats;
    } catch (e) {
      if (kDebugMode) debugPrint('ArchiveVideoService.fetchCategories: $e');
      return [];
    }
  }
}
