// Where somebody stopped reading, and the size of the letters. Kept on the
// phone only.
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Lesestelle {
  Lesestelle._();

  static const _key = 'lesestellen_v1';
  static const _groesse = 'lese_schriftgroesse';
  static const _art = 'lese_schriftart';
  static const _hoechstens = 150;

  static Map<String, dynamic> _alle(SharedPreferences p) {
    try {
      final v = jsonDecode(p.getString(_key) ?? '{}');
      return v is Map<String, dynamic> ? v : {};
    } catch (_) {
      return {};
    }
  }

  /// Share of the text that was read, or null when there is nothing worth
  /// going back to (just begun or finished).
  static Future<double?> von(String id) async {
    final v = _alle(await SharedPreferences.getInstance())[id];
    return v is num && v > 0.05 && v < 0.95 ? v.toDouble() : null;
  }

  static Future<void> merke(String id, double anteil) async {
    final p = await SharedPreferences.getInstance();
    final alle = _alle(p)..remove(id);
    if (anteil > 0.05 && anteil < 0.95) {
      alle[id] = double.parse(anteil.toStringAsFixed(3));
    }
    while (alle.length > _hoechstens) {
      alle.remove(alle.keys.first);
    }
    await p.setString(_key, jsonEncode(alle));
  }

  static Future<double> schriftgroesse() async =>
      ((await SharedPreferences.getInstance()).getDouble(_groesse) ?? 16)
          .clamp(12.0, 28.0);

  static Future<String> schriftart() async {
    final a = (await SharedPreferences.getInstance()).getString(_art);
    return const ['Sans', 'Serif', 'Mono'].contains(a) ? a! : 'Sans';
  }

  static Future<void> schrift(double groesse, String art) async {
    final p = await SharedPreferences.getInstance();
    await p.setDouble(_groesse, groesse);
    await p.setString(_art, art);
  }
}
