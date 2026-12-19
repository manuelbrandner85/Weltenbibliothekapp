import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/link_preview.dart';

/// Loads link previews (title, text, picture) for chat messages.
///
/// The worker fetches the page (`/api/chat/link-preview`), so the phone never
/// contacts the linked site itself and internal addresses can never be
/// reached. Results are cached in memory per session.
class LinkPreviewService {
  LinkPreviewService._({http.Client? client})
      : _client = client ?? http.Client();
  static final LinkPreviewService instance = LinkPreviewService._();

  /// For tests: a service with its own HTTP client.
  @visibleForTesting
  factory LinkPreviewService.withClient(http.Client client) =>
      LinkPreviewService._(client: client);

  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 8);

  final Map<String, LinkPreview?> _cache = <String, LinkPreview?>{};
  final Map<String, Future<LinkPreview?>> _inflight =
      <String, Future<LinkPreview?>>{};

  static final RegExp _urlRegex = RegExp(
    r'https?:\/\/[^\s<>()"]+',
    caseSensitive: false,
  );

  /// First http/https link in [text], or null.
  static String? firstUrl(String text) {
    final m = _urlRegex.firstMatch(text);
    if (m == null) return null;
    var u = m.group(0)!;
    // Strip trailing punctuation (common at the end of sentences).
    while (u.isNotEmpty && '.,;:!?)]}'.contains(u[u.length - 1])) {
      u = u.substring(0, u.length - 1);
    }
    return u;
  }

  /// All http/https links in [text], in order, without duplicates.
  static List<String> allUrls(String text) {
    final out = <String>[];
    for (final m in _urlRegex.allMatches(text)) {
      var u = m.group(0)!;
      while (u.isNotEmpty && '.,;:!?)]}'.contains(u[u.length - 1])) {
        u = u.substring(0, u.length - 1);
      }
      if (u.isNotEmpty && !out.contains(u)) out.add(u);
    }
    return out;
  }

  /// Synchronous cache hit, or null.
  LinkPreview? cached(String url) => _cache[url];

  Future<LinkPreview?> fetch(String url) {
    if (_cache.containsKey(url)) return Future.value(_cache[url]);
    final inflight = _inflight[url];
    if (inflight != null) return inflight;

    final fut = _doFetch(url).whenComplete(() {
      _inflight.remove(url);
    });
    _inflight[url] = fut;
    return fut;
  }

  Future<LinkPreview?> _doFetch(String url) async {
    final parsed = Uri.tryParse(url);
    if (parsed == null ||
        !parsed.hasAuthority ||
        (parsed.scheme != 'http' && parsed.scheme != 'https')) {
      _cache[url] = null;
      return null;
    }
    try {
      final uri = Uri.parse('${ApiConfig.workerUrl}/api/chat/link-preview')
          .replace(queryParameters: <String, String>{'url': url});
      final res = await _client.get(uri).timeout(_timeout);
      if (res.statusCode == 429) return null; // try again later, no cache
      if (res.statusCode != 200) {
        _cache[url] = null;
        return null;
      }
      final body = json.decode(res.body);
      final p = body is Map ? body['preview'] : null;
      final preview = p is Map
          ? LinkPreview.fromJson(Map<String, dynamic>.from(p))
          : null;
      final result = (preview != null && preview.hasContent) ? preview : null;
      _cache[url] = result;
      return result;
    } catch (e) {
      // Network trouble: no cache entry, the next build tries again.
      if (kDebugMode) debugPrint('[LinkPreview] fetch failed for $url: $e');
      return null;
    }
  }
}
