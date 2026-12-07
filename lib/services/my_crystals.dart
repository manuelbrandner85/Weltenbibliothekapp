// The user's own stones: marked in the collection or kept from a ritual.

import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/crystal_library.dart';
import '../models/app_data.dart';
import 'crystal_match.dart';
import 'storage_service.dart';

const _key = 'my_crystals_v1';

List<String> _saved(SharedPreferences prefs) {
  try {
    return (jsonDecode(prefs.getString(_key) ?? '[]') as List).cast<String>();
  } catch (_) {
    return [];
  }
}

List<String> _starred() {
  try {
    return [
      for (final c in StorageService().getMyCrystalCollection()) c.crystalName,
    ];
  } catch (e) {
    debugPrint('Kristall-Sammlung: $e');
    return [];
  }
}

Future<List<CrystalEntry>> loadMyCrystals() async {
  final prefs = await SharedPreferences.getInstance();
  final mine = {
    for (final n in [..._saved(prefs), ..._starred()]) findCrystal(n)?.name,
  };
  return [
    for (final c in crystals)
      if (mine.contains(c.name)) c,
  ];
}

Future<void> setMyCrystal(CrystalEntry c, bool mine) async {
  bool other(String n) => findCrystal(n)?.name != c.name;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    _key,
    jsonEncode([..._saved(prefs).where(other), if (mine) c.name]),
  );
  if (mine) {
    await StorageService().addCrystalToCollection(
        CrystalCollection(crystalName: c.name, addedDate: DateTime.now()));
    return;
  }
  for (final n in _starred()) {
    if (!other(n)) await StorageService().removeCrystalFromCollection(n);
  }
}
