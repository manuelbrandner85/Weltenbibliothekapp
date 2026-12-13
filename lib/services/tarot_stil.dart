// Which pictures the tarot cards show: our own or the originals of 1910.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// True for the original cards of Pamela Colman Smith.
final tarotOriginal = ValueNotifier<bool>(false);

const _key = 'tarot_original_v1';
bool _geladen = false;

Future<void> ladeTarotStil() async {
  if (_geladen) return;
  _geladen = true;
  try {
    final prefs = await SharedPreferences.getInstance();
    tarotOriginal.value = prefs.getBool(_key) ?? tarotOriginal.value;
  } catch (_) {
    // Then our own cards stay.
  }
}

Future<void> setzeTarotStil(bool original) async {
  _geladen = true;
  tarotOriginal.value = original;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_key, original);
}
