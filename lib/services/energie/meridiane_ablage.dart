// Remembered points and the pregnancy switch. Both stay on this phone.

import 'package:shared_preferences/shared_preferences.dart';

class MeridianeAblage {
  const MeridianeAblage._();

  static const _kGemerkt = 'energie_meridiane_gemerkt';
  static const _kSchwanger = 'energie_meridiane_schwanger';

  static Future<Set<String>> gemerkt() async =>
      ((await SharedPreferences.getInstance()).getStringList(_kGemerkt) ?? [])
          .toSet();

  /// Returns false if the phone did not accept the change.
  static Future<bool> setGemerkt(Set<String> ids) async =>
      (await SharedPreferences.getInstance())
          .setStringList(_kGemerkt, ids.toList()..sort());

  static Future<bool> schwanger() async =>
      (await SharedPreferences.getInstance()).getBool(_kSchwanger) ?? false;

  static Future<bool> setSchwanger(bool wert) async =>
      (await SharedPreferences.getInstance()).setBool(_kSchwanger, wert);
}
