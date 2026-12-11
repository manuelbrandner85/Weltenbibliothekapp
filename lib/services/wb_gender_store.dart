import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/live/wb_call_avatar.dart';

/// Gender from the profile, kept on this phone. It only picks the matching
/// statue figure in live rooms; nothing else uses it.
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

  static Future<void> save(WbGender gender) async {
    final p = await SharedPreferences.getInstance();
    if (gender == WbGender.none) {
      await p.remove(_key);
    } else {
      await p.setString(_key, gender.code);
    }
  }
}
