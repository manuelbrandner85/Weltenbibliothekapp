// Which module intros were seen, and which photos are on the device.
//
// The photos are not bundled with the app (Shorebird patches cannot add
// assets). They are loaded from Cloudflare Pages into an own disk cache. An
// intro is only shown when its photo is already on the device; otherwise it
// is skipped without being marked as seen, and the photo is fetched for the
// next time.

import 'dart:async';
import 'dart:io' show File, Platform;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/modul_intros.dart';
import '../widgets/cinematic/wb_remote_asset.dart';

/// Address of the photo of [intro].
String modulIntroUrl(ModulIntro intro) =>
    '${WBRemoteAsset.pagesBase}/intros/${intro.image}';

/// Where the photos are kept. Replaced by a fake in tests.
abstract class ModulIntroStore {
  /// Local path of [url] if it is on the device, else null.
  Future<String?> cached(String url);

  /// Loads [url] onto the device; returns the local path or null.
  Future<String?> download(String url);

  /// True on Wi-Fi or cable, where loading a whole world is fine.
  Future<bool> onWifi();
}

/// Disk cache of its own, so other pictures cannot push the intros out.
class _CacheStore implements ModulIntroStore {
  static final _cache = CacheManager(
    Config(
      'wb_modul_intros',
      stalePeriod: const Duration(days: 365),
      maxNrOfCacheObjects: 400,
    ),
  );

  @override
  Future<String?> cached(String url) async {
    final hit = await _cache.getFileFromCache(url);
    if (hit == null) return null;
    if (await _isWebp(hit.file)) return hit.file.path;
    await _cache.removeFile(url);
    return null;
  }

  @override
  Future<String?> download(String url) async {
    final file = await _cache.getSingleFile(url);
    if (await _isWebp(file)) return file.path;
    // Pages answers unknown paths with its HTML page and status 200, for
    // example while the photos are not deployed yet.
    await _cache.removeFile(url);
    return null;
  }

  static Future<bool> _isWebp(File file) async {
    try {
      final head = await file
          .openRead(0, 12)
          .fold<List<int>>(<int>[], (all, part) => all..addAll(part));
      return isWebpHeader(head);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> onWifi() async {
    try {
      final r = await Connectivity().checkConnectivity();
      return r.contains(ConnectivityResult.wifi) ||
          r.contains(ConnectivityResult.ethernet);
    } catch (_) {
      return false;
    }
  }
}

/// A WebP file starts with "RIFF" and has "WEBP" at byte 8.
bool isWebpHeader(List<int> b) =>
    b.length >= 12 &&
    b[0] == 0x52 &&
    b[1] == 0x49 &&
    b[2] == 0x46 &&
    b[3] == 0x46 &&
    b[8] == 0x57 &&
    b[9] == 0x45 &&
    b[10] == 0x42 &&
    b[11] == 0x50;

class ModulIntroService {
  ModulIntroService({ModulIntroStore? store, bool? enabled})
      : _store = store ?? _CacheStore(),
        enabled = enabled ?? (!kIsWeb && !_underTest);

  /// Widget tests of other screens must not touch the disk cache.
  static bool get _underTest =>
      Platform.environment.containsKey('FLUTTER_TEST');

  static ModulIntroService instance = ModulIntroService();

  static const prefsKey = 'modul_intros_gesehen';

  /// Set when the user switched the intros off in the settings.
  static const offKey = 'modul_intros_aus';

  final ModulIntroStore _store;

  /// Off on the web (there is no web app any more and no file cache) and
  /// in widget tests of other screens.
  final bool enabled;

  Set<String>? _seen;
  bool _off = false;
  Future<void>? _loading;
  final Map<String, String> _ready = {};
  final Set<String> _fetching = {};

  bool get loaded => _seen != null;

  Future<void> load() => _loading ??= () async {
        try {
          final p = await SharedPreferences.getInstance();
          _seen = (p.getStringList(prefsKey) ?? const <String>[]).toSet();
          _off = p.getBool(offKey) ?? false;
        } catch (_) {
          _seen = <String>{};
        }
      }();

  bool isSeen(String id) => _seen?.contains(id) ?? false;

  /// Whether the intros show at all (on unless switched off in the settings).
  bool get showIntros => !_off;

  /// Switches the intros on or off and remembers it.
  Future<void> setShowIntros(bool on) async {
    await load();
    _off = !on;
    final p = await SharedPreferences.getInstance();
    if (on) {
      await p.remove(offKey);
    } else {
      await p.setBool(offKey, true);
    }
  }

  /// Local photo to show now for [id], or null when the intro must be
  /// skipped: unknown module, not loaded yet, switched off or photo missing.
  /// The intro shows on every opening of a module, not only the first.
  /// Synchronous, so the intro can open in the same frame as the module.
  String? pathToShow(String id) {
    if (!enabled || modulIntroById(id) == null) return null;
    if (_seen == null || _off) return null;
    return _ready[id];
  }

  /// Gets [id] ready for the next opening: reads the seen list and looks for
  /// the photo on the device; loads it if it is missing.
  Future<void> prepare(String id) async {
    final intro = modulIntroById(id);
    if (!enabled || intro == null) return;
    await load();
    if (_ready.containsKey(id) || !_fetching.add(id)) return;
    try {
      final url = modulIntroUrl(intro);
      final path = await _store.cached(url) ?? await _store.download(url);
      if (path != null) _ready[id] = path;
    } catch (e) {
      debugPrint('Modul-Intro $id: $e');
    } finally {
      _fetching.remove(id);
    }
  }

  /// Looks up the photos of a world that are already on the device and, on
  /// Wi-Fi, loads the missing ones one after another in the background.
  Future<void> precacheWorld(String world) async {
    if (!enabled) return;
    await load();
    final open = [
      for (final m in kModulIntros)
        if (m.world == world && !_ready.containsKey(m.id)) m,
    ];
    final missing = <ModulIntro>[];
    for (final m in open) {
      try {
        final path = await _store.cached(modulIntroUrl(m));
        if (path == null) {
          missing.add(m);
        } else {
          _ready[m.id] = path;
        }
      } catch (_) {
        missing.add(m);
      }
    }
    if (missing.isEmpty || !await _store.onWifi()) return;
    for (final m in missing) {
      await prepare(m.id);
    }
  }

  /// Called once the photo of [id] is on screen (kept as a count only).
  Future<void> markSeen(String id) async {
    await load();
    final seen = _seen!..add(id);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(prefsKey, seen.toList()..sort());
    } catch (e) {
      debugPrint('Modul-Intro merken: $e');
    }
  }

  /// "Modul-Intros erneut zeigen": every intro counts as unseen again. The
  /// photos stay on the device, so the intros show again right away.
  Future<void> reset() async {
    await load();
    _seen!.clear();
    final p = await SharedPreferences.getInstance();
    await p.remove(prefsKey);
  }

  /// Number of intros already seen.
  int get seenCount => _seen?.length ?? 0;
}
