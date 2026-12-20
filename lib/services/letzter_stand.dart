import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Keeps the last good answer for content everybody may read (articles,
/// videos, posts, lessons, places, podcast). It is used when the server
/// cannot be reached, and on request to show something at once while the new
/// answer is on its way. Nothing personal is kept: no chats, no profiles.
class LetzterStand {
  LetzterStand._();

  static const _tabellen = {
    'articles',
    'archive_videos',
    'community_posts',
    'vorhang_modules',
    'ursprung_modules',
    'ursprung_topics',
    'ursprung_timeline',
    'ursprung_patterns',
    'unseen_stories',
    'karten_orte',
    'podcast_episodes',
  };

  static const _hoechstensBytes = 1500000;
  static const _hoechstensDateien = 150;
  static const _hoechstensAlt = Duration(days: 30);

  /// Folder of the answers; set in tests.
  @visibleForTesting
  static Directory? ordner;

  static Future<Directory?> _ordner() async {
    if (ordner != null) return ordner;
    if (kIsWeb) return null;
    final d = Directory(
        '${(await getApplicationCacheDirectory()).path}/letzter_stand');
    await d.create(recursive: true);
    return ordner = d;
  }

  /// Only complete, plain lists of public tables.
  static bool passt(http.BaseRequest r) {
    final teile = r.url.pathSegments;
    return r.method == 'GET' &&
        r.url.host.endsWith('.supabase.co') &&
        teile.length == 3 &&
        teile[0] == 'rest' &&
        _tabellen.contains(teile[2]) &&
        !r.headers.keys.any((k) => k.toLowerCase() == 'range');
  }

  static String _name(http.BaseRequest r) {
    // A single row and a list have the same address but not the same shape.
    final art = r.headers.entries
        .where((e) => e.key.toLowerCase() == 'accept')
        .map((e) => e.value)
        .join();
    return sha1.convert(utf8.encode('$art ${r.url}')).toString();
  }

  static Future<http.StreamedResponse?> lies(http.BaseRequest r) async {
    try {
      final d = await _ordner();
      if (d == null) return null;
      final f = File('${d.path}/${_name(r)}');
      if (!await f.exists()) return null;
      if (DateTime.now().difference(await f.lastModified()) > _hoechstensAlt) {
        return null;
      }
      final bytes = await f.readAsBytes();
      return http.StreamedResponse(Stream.value(bytes), 200,
          contentLength: bytes.length,
          request: r,
          headers: {
            'content-type': 'application/json; charset=utf-8',
            'x-letzter-stand': '1',
          });
    } catch (e) {
      debugPrint('letzter Stand: $e');
      return null;
    }
  }

  static Future<void> merke(http.BaseRequest r, List<int> bytes) async {
    if (bytes.isEmpty || bytes.length > _hoechstensBytes) return;
    try {
      final d = await _ordner();
      if (d == null) return;
      // Written beside and then renamed, so a half file is never read.
      final ziel = '${d.path}/${_name(r)}';
      final neu = File('$ziel.${DateTime.now().microsecondsSinceEpoch}');
      await neu.writeAsBytes(bytes, flush: true);
      await neu.rename(ziel);
      await _aufraeumen(d);
    } catch (e) {
      debugPrint('letzter Stand: $e');
    }
  }

  static Future<void> _aufraeumen(Directory d) async {
    final alle = await d.list().where((e) => e is File).cast<File>().toList();
    if (alle.length <= _hoechstensDateien) return;
    final zeiten = {for (final f in alle) f: (await f.stat()).modified};
    alle.sort((a, b) => zeiten[a]!.compareTo(zeiten[b]!));
    for (final f in alle.take(alle.length - _hoechstensDateien + 20)) {
      await f.delete();
    }
  }

  static const _nurHier = #letzterStandNurHier;

  static bool get nurGespeichert => Zone.current[_nurHier] == true;

  /// Runs [frage] against the kept answers only. Null when there is none, so
  /// the page keeps its placeholder until the real answer is there.
  static Future<T?> sofort<T>(Future<T> Function() frage) async {
    try {
      return await runZoned(frage, zoneValues: {_nurHier: true});
    } catch (_) {
      return null;
    }
  }
}
