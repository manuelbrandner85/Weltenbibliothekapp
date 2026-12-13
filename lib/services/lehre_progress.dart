// Remembers which lessons of the library someone has done, on the device.

import 'package:shared_preferences/shared_preferences.dart';

import 'achievement_service.dart';

class LehreProgress {
  LehreProgress._();

  static const _key = 'lehre_done_v1';

  /// Keys look like '<lehreId>#<lessonIndex>'.
  static Future<Set<String>> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      return (p.getStringList(_key) ?? const <String>[]).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  static String keyOf(String lehreId, int lesson) => '$lehreId#$lesson';

  /// Marks a lesson as done or not done. Returns the new set.
  static Future<Set<String>> set(String lehreId, int lesson, bool done) async {
    final p = await SharedPreferences.getInstance();
    final all = (p.getStringList(_key) ?? const <String>[]).toSet();
    final k = keyOf(lehreId, lesson);
    done ? all.add(k) : all.remove(k);
    await p.setStringList(_key, all.toList()..sort());
    for (final e in const ['lektionen_10', 'lektionen_50']) {
      AchievementService().setProgress(e, all.length).ignore();
    }
    return all;
  }

  /// How many lessons of one teaching are done.
  static int doneIn(Set<String> all, String lehreId) =>
      all.where((k) => k.startsWith('$lehreId#')).length;
}
