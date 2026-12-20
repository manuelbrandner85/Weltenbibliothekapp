import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reads the entries a journal keeps on the device, as a list of texts or as
/// one text. A damaged entry is left out, the others stay. Before anything is
/// left out, the stored text is copied to `<key>_sicherung`: the next save
/// would otherwise erase it for good.
List<T> savedEntries<T>(SharedPreferences prefs, String key,
    T Function(Map<String, dynamic>) fromJson) {
  final stored = prefs.get(key);
  if (stored == null) return [];
  final out = <T>[];
  var damaged = false;
  Iterable<dynamic> items = const [];
  try {
    items = stored is String ? jsonDecode(stored) as List : stored as List;
  } catch (_) {
    damaged = true;
  }
  for (final item in items) {
    try {
      final map = item is String ? jsonDecode(item) : item;
      out.add(fromJson(Map<String, dynamic>.from(map as Map)));
    } catch (_) {
      damaged = true;
    }
  }
  if (damaged) {
    debugPrint('saved entries: damaged data in $key');
    prefs.setString(
        '${key}_sicherung', stored is String ? stored : jsonEncode(stored));
  }
  return out;
}
