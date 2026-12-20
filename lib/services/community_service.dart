import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/community_post.dart';
import 'daily_challenges_service.dart';

/// Posts, likes and comments of the four worlds.
class CommunityService {
  static const Duration _timeout = Duration(seconds: 10);

  SupabaseClient get _db => Supabase.instance.client;

  /// Id of the signed-in person, null for guests.
  String? get userId => _db.auth.currentUser?.id;

  /// Newest posts of a world.
  Future<List<CommunityPost>> fetchPosts({required WorldType worldType}) async {
    final rows = await _db
        .from('community_posts')
        .select()
        .eq('world', worldType.name)
        .order('created_at', ascending: false)
        .limit(100)
        .timeout(_timeout);
    return [for (final r in rows) _post(r, worldType)];
  }

  /// The posts with these [ids], however old, newest first.
  Future<List<CommunityPost>> fetchPostsByIds(
    List<String> ids, {
    required WorldType worldType,
  }) async {
    final posts = <CommunityPost>[];
    // In portions, so the address does not get too long.
    for (var i = 0; i < ids.length; i += 50) {
      final rows = await _db
          .from('community_posts')
          .select()
          .eq('world', worldType.name)
          .inFilter('id', ids.skip(i).take(50).toList())
          .timeout(_timeout);
      posts.addAll([for (final r in rows) _post(r, worldType)]);
    }
    return posts..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  CommunityPost _post(Map<String, dynamic> r, WorldType worldType) =>
      CommunityPost(
        id: r['id'].toString(),
        authorId: r['user_id']?.toString(),
        authorUsername: (r['author'] ?? r['username'] ?? 'Anonym').toString(),
        authorAvatar: r['author_avatar']?.toString(),
        content: r['content']?.toString() ?? '',
        createdAt:
            DateTime.tryParse(r['created_at']?.toString() ?? '')?.toLocal() ??
                DateTime.now(),
        likes: (r['likes_count'] as num?)?.toInt() ?? 0,
        comments: (r['comments_count'] as num?)?.toInt() ?? 0,
        shares: (r['shares_count'] as num?)?.toInt() ?? 0,
        tags: [
          if (r['tags'] is List)
            for (final t in r['tags'] as List) t.toString(),
        ],
        mediaUrl: r['media_url']?.toString(),
        mediaType: r['media_type']?.toString(),
        worldType: worldType,
      );

  /// Which of [ids] the signed-in person likes.
  Future<Set<String>> likedPosts(List<String> ids) async {
    final user = userId;
    if (user == null || ids.isEmpty) return {};
    final rows = await _db
        .from('community_post_likes')
        .select('post_id')
        .eq('user_id', user)
        .inFilter('post_id', ids)
        .timeout(_timeout);
    return {for (final r in rows) r['post_id'].toString()};
  }

  /// Create a new post — direkt via Supabase (Auth + RLS automatisch)
  Future<void> createPost({
    required String username,
    required String content,
    required List<String> tags,
    required WorldType worldType,
    String? authorAvatar,
    String? mediaUrl,
    String? mediaType,
  }) async {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw Exception('Nicht eingeloggt');
    await client.from('community_posts').insert({
      'user_id': userId,
      'world': worldType.name,
      'content': content,
      'author': username,
      'username': username,
      'author_avatar': authorAvatar ?? '👤',
      'tags': tags,
      'media_url': mediaUrl,
      'media_type': mediaType,
      'likes_count': 0,
      'comments_count': 0,
      'shares_count': 0,
    });
    DailyChallengesService()
        .incrementProgress(ChallengeCategory.community)
        .ignore();
    if (kDebugMode) debugPrint('✅ Post erstellt');
  }

  Future<void> setLiked(String postId, {required bool liked}) async {
    final user = userId;
    if (user == null) throw Exception('Nicht eingeloggt');
    final likes = _db.from('community_post_likes');
    if (liked) {
      await likes.upsert(
        {'post_id': postId, 'user_id': user},
        onConflict: 'post_id,user_id',
        ignoreDuplicates: true,
      ).timeout(_timeout);
      // One like per post and day counts for the daily challenge.
      DailyChallengesService()
          .incrementProgress(ChallengeCategory.community,
              distinctKey: 'like:$postId')
          .ignore();
    } else {
      await likes
          .delete()
          .eq('post_id', postId)
          .eq('user_id', user)
          .timeout(_timeout);
    }
  }

  Future<void> commentOnPost(
    String postId,
    String comment,
  ) async {
    final user = userId;
    if (user == null) throw Exception('Nicht eingeloggt');
    await _db.from('community_post_comments').insert({
      'post_id': postId,
      'user_id': user,
      'content': comment,
    }).timeout(_timeout);
    DailyChallengesService()
        .incrementProgress(ChallengeCategory.community)
        .ignore();
  }

  /// Own comments only (RLS of v142).
  Future<void> deleteComment(String commentId) async {
    final user = userId;
    if (user == null) throw Exception('Nicht eingeloggt');
    await _db
        .from('community_post_comments')
        .delete()
        .eq('id', commentId)
        .eq('user_id', user)
        .timeout(_timeout);
  }

  /// Delete a post — nur eigene (RLS stellt das sicher)
  Future<void> deletePost(String postId, String username) async {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw Exception('Nicht eingeloggt');
    await client
        .from('community_posts')
        .delete()
        .eq('id', postId)
        .eq('user_id', userId);
    if (kDebugMode) debugPrint('✅ Post gelöscht: $postId');
  }

  /// Edit a post — nur eigene (RLS stellt das sicher)
  Future<void> editPost(
    String postId, {
    required String content,
    required List<String> tags,
  }) async {
    final client = Supabase.instance.client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) throw Exception('Nicht eingeloggt');
    await client
        .from('community_posts')
        .update({
          'content': content,
          'tags': tags,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', postId)
        .eq('user_id', userId);
    if (kDebugMode) debugPrint('✅ Post bearbeitet: $postId');
  }

  Future<List<Map<String, dynamic>>> getComments(String postId) => _db
      .from('community_post_comments')
      .select()
      .eq('post_id', postId)
      .order('created_at', ascending: true)
      .timeout(_timeout);
}
