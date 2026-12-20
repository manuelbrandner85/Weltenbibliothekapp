part of 'world_admin_service.dart';

/// Articles and the video archive.
extension AdminInhalteApi on WorldAdminService {
  // ── B3: KI-ARTIKEL-WERKSTATT ──────────────────────────────────────────────

  // Every call returns the answer of the server or {'error': reason}.

  /// New topics for a world; [known] are titles that must not come again.
  static Future<Map<String, dynamic>> articleTopics({
    required String world,
    List<String> known = const [],
  }) =>
      _articleWorkshop(
          'topics', {'world': world, 'known': known.take(200).toList()});

  /// Generiert einen kompletten Artikel-Entwurf aus einem Thema.
  static Future<Map<String, dynamic>> generateArticle({
    required String topic,
    required String world,
  }) async {
    return _articleWorkshop('generate', {'topic': topic, 'world': world});
  }

  /// Baut einen bestehenden Artikel-Entwurf per KI aus.
  static Future<Map<String, dynamic>> expandArticle({
    required String title,
    required String content,
    required String world,
  }) async {
    return _articleWorkshop(
        'expand', {'title': title, 'content': content, 'world': world});
  }

  /// Speichert/veroeffentlicht einen Artikel (neu oder Update via editId).
  static Future<Map<String, dynamic>> saveArticle({
    required String title,
    required String content,
    required String world,
    String? excerpt,
    String? category,
    List<String>? tags,
    bool isPublished = true,
    String? editId,
    bool wasPublished = false,
    String imageUrl = '',
    String imageCredit = '',
    DateTime? publishAt,
  }) async {
    return _articleWorkshop('save', {
      'title': title,
      'content': content,
      'world': world,
      if (excerpt != null) 'excerpt': excerpt,
      if (category != null) 'category': category,
      if (tags != null) 'tags': tags,
      'is_published': isPublished,
      'image_url': imageUrl,
      'image_credit': imageCredit,
      if (publishAt != null) 'publish_at': publishAt.toUtc().toIso8601String(),
      if (editId != null) 'edit_id': editId,
      if (editId != null) 'was_published': wasPublished,
    });
  }

  static Future<Map<String, dynamic>> _articleWorkshop(
      String action, Map<String, dynamic> body) async {
    try {
      final data = await AdminApiClient.instance.postJson(
          '/api/admin/article-workshop/$action',
          body: body,
          timeout: const Duration(seconds: 60));
      if (data['success'] == true) return data;
      return {'error': '${data['error'] ?? 'Das hat nicht geklappt.'}'};
    } on AdminApiException catch (e) {
      if (kDebugMode) debugPrint('articleWorkshop/$action: ${e.statusCode}');
      return {'error': e.grund};
    } catch (e) {
      if (kDebugMode) debugPrint('articleWorkshop/$action: $e');
      return {'error': 'Keine Verbindung. Bitte nochmal versuchen.'};
    }
  }

  // ── VIDEO-ARCHIV (Mediathek) ──────────────────────────────────────────────

  /// Laedt Videos fuer das Admin-Review (alle Status oder gefiltert).
  /// [status] in 'all'|'pending'|'confirmed'|'rejected'.
  static Future<List<Map<String, dynamic>>?> getArchiveVideos({
    String? world,
    String status = 'all',
    String query = '',
    int limit = 200,
  }) async {
    try {
      final qp = <String, String>{'status': status, 'limit': '$limit'};
      if (world != null) qp['world'] = world;
      if (query.isNotEmpty) qp['q'] = query;
      final data = await AdminApiClient.instance.getJson(
        '/api/admin/videos?${Uri(queryParameters: qp).query}',
      );
      final videos = data['videos'];
      if (videos is List) return videos.cast<Map<String, dynamic>>();
      return [];
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ getArchiveVideos: ${e.statusCode} ${e.bodySnippet}');
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ getArchiveVideos: $e');
      return null;
    }
  }

  /// Pflegt ein YouTube-Video ein. [youtubeUrl] darf URL oder reine ID sein.
  /// Titel/Thumbnail werden serverseitig best-effort via oEmbed gefuellt.
  static Future<Map<String, dynamic>?> createArchiveVideo({
    required String youtubeUrl,
    required List<String> worlds,
    String? category,
    String? rawTitle,
    String status = 'confirmed',
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/videos',
        body: {
          'youtube_url': youtubeUrl,
          'worlds': worlds,
          if (category != null && category.isNotEmpty) 'category': category,
          if (rawTitle != null && rawTitle.isNotEmpty) 'raw_title': rawTitle,
          'status': status,
        },
      );
      if (data['success'] == true) {
        return (data['video'] as Map?)?.cast<String, dynamic>();
      }
      return null;
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ createArchiveVideo: ${e.statusCode} ${e.bodySnippet}');
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ createArchiveVideo: $e');
      return null;
    }
  }

  /// YouTube-Videosuche fuer den Admin-Einpflege-Dialog.
  /// Gibt leere Liste zurueck wenn YOUTUBE_API_KEY im Worker fehlt oder
  /// die Suche keine Treffer liefert.
  static Future<List<YoutubeSearchResult>> searchYoutubeVideos(
    String query,
  ) async {
    try {
      final data = await AdminApiClient.instance.getJson(
        '/api/admin/videos/search'
        '?q=${Uri.encodeQueryComponent(query)}&max_results=8',
      );
      final items = data['videos'] as List?;
      if (items == null) return const [];
      return items
          .map((e) => YoutubeSearchResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ searchYoutubeVideos: ${e.statusCode} ${e.bodySnippet}');
      }
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('❌ searchYoutubeVideos: $e');
      return const [];
    }
  }

  /// KI-Vorschlag: aus YouTube-URL/ID Welt(en) + Kategorie ableiten.
  /// Liefert {worlds:[...], category, title, thumbnail_url, source} oder null.
  static Future<Map<String, dynamic>?> suggestVideoClassification(
    String youtubeUrl,
  ) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/videos/suggest',
        body: {'youtube_url': youtubeUrl},
        timeout: const Duration(seconds: 20),
      );
      if (data['success'] == true) return data;
      return null;
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint(
            '❌ suggestVideoClassification: ${e.statusCode} ${e.bodySnippet}');
      }
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ suggestVideoClassification: $e');
      return null;
    }
  }

  /// Setzt status='confirmed' (sichtbar) fuer ein Video.
  static Future<bool> confirmArchiveVideo(String videoId) async {
    try {
      final data = await AdminApiClient.instance
          .postJson('/api/admin/videos/$videoId/confirm');
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ confirmArchiveVideo: $e');
      return false;
    }
  }

  /// Setzt status='rejected' (ausgeblendet, nicht geloescht).
  static Future<bool> rejectArchiveVideo(String videoId) async {
    try {
      final data = await AdminApiClient.instance
          .postJson('/api/admin/videos/$videoId/reject');
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ rejectArchiveVideo: $e');
      return false;
    }
  }

  /// Aendert Kategorie und/oder Welten eines bereits eingepflegten Videos.
  /// [worlds] null laesst die Welten unveraendert; sonst muss mind. eine
  /// gueltige Welt enthalten sein.
  static Future<bool> updateArchiveVideo({
    required String videoId,
    String? category,
    List<String>? worlds,
    String? moduleCode, // C3: '' loest die Bindung
    String? moduleWorld,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (category != null) body['category'] = category;
      if (worlds != null) body['worlds'] = worlds;
      if (moduleCode != null) {
        body['module_code'] = moduleCode;
        if (moduleWorld != null) body['module_world'] = moduleWorld;
      }
      if (body.isEmpty) return false;
      final data = await AdminApiClient.instance
          .patchJson('/api/admin/videos/$videoId', body: body);
      return data['success'] as bool? ?? false;
    } on AdminApiException catch (e) {
      if (kDebugMode) {
        debugPrint('❌ updateArchiveVideo: ${e.statusCode} ${e.bodySnippet}');
      }
      return false;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ updateArchiveVideo: $e');
      return false;
    }
  }

  /// C1: KI-Video-Vorschlaege fuer eine Welt (sucht passende YouTube-Videos).
  static Future<List<Map<String, dynamic>>> aiSuggestVideos(
      {required String world}) async {
    lastVideoSuggestNote = null;
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/videos/ai-suggest',
        body: {'world': world},
        timeout: const Duration(seconds: 60),
      );
      final note = data['note'];
      if (note is String && note.trim().isNotEmpty) {
        lastVideoSuggestNote = note.trim();
      }
      final list = (data['candidates'] as List?) ?? const [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } on AdminApiException catch (e) {
      lastVideoSuggestNote =
          'Der Server hat nicht geantwortet (${e.statusCode}). Bitte gleich noch einmal versuchen.';
      return const [];
    } catch (e) {
      if (kDebugMode) debugPrint('❌ aiSuggestVideos: $e');
      lastVideoSuggestNote =
          'Keine Verbindung zum Server. Bitte Internet prüfen und noch einmal versuchen.';
      return const [];
    }
  }

  /// Why the last [aiSuggestVideos] found nothing, in plain words.
  static String? lastVideoSuggestNote;

  /// C2: Batch-Aktion fuer mehrere Videos. action = confirm|reject|delete.
  static Future<int> batchVideos({
    required String action,
    List<String>? ids,
    bool allPending = false,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/videos/batch',
        body: {
          'action': action,
          if (ids != null) 'ids': ids,
          if (allPending) 'all_pending': true,
        },
      );
      return (data['count'] as num?)?.toInt() ?? 0;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ batchVideos: $e');
      return 0;
    }
  }

  /// C4: KI-Qualitaetscheck fuer ein Video. {score, verdict, clickbait, reasons}.
  static Future<Map<String, dynamic>?> checkVideoQuality({
    required String title,
    String? channel,
  }) async {
    try {
      final data = await AdminApiClient.instance.postJson(
        '/api/admin/videos/quality',
        body: {'title': title, if (channel != null) 'channel': channel},
      );
      if (data['success'] == true) return data;
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ checkVideoQuality: $e');
      return null;
    }
  }

  /// Entfernt ein Video endgueltig.
  static Future<bool> deleteArchiveVideo(String videoId) async {
    try {
      final data = await AdminApiClient.instance
          .deleteJson('/api/admin/videos/$videoId');
      return data['success'] as bool? ?? false;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ deleteArchiveVideo: $e');
      return false;
    }
  }

  /// Laedt Zustellstatistiken der notification_queue (letzte 7 Tage).
  static Future<Map<String, dynamic>?> getPushStats() async {
    try {
      final data =
          await AdminApiClient.instance.getJson('/api/admin/push/stats');
      return data;
    } on AdminApiException catch (e) {
      if (kDebugMode)
        debugPrint('❌ getPushStats: ${e.statusCode} ${e.bodySnippet}');
      return null;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ getPushStats: $e');
      return null;
    }
  }
}
