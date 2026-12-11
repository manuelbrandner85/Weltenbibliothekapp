import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/live/wb_call_avatar.dart';

/// Gender from the profile, kept on this phone. It only picks the matching
/// statue figure in live rooms; others get the figure's number, never this.
class WbGenderStore {
  WbGenderStore._();

  static const _key = 'wb_gender_v1';

  static Future<WbGender> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      return WbGender.fromCode(p.getString(_key));
    } catch (_) {
      return WbGender.none;
    }
  }

  /// Removes the choice (profile deleted, logout).
  static Future<void> clear() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_key);
    } catch (_) {}
  }

  static Future<void> save(WbGender gender) async {
    final p = await SharedPreferences.getInstance();
    if (gender == WbGender.none) {
      await p.remove(_key);
    } else {
      await p.setString(_key, gender.code);
    }
  }
}
