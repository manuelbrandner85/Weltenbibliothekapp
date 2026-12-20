import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How long the app needs from its first line of code to the first picture.
/// The last ten starts of this phone, shown in the admin area under System.
class StartDauer {
  StartDauer._();

  static const _key = 'start_dauer_ms';

  static Future<void> merke(Stopwatch uhr) async {
    uhr.stop();
    try {
      final p = await SharedPreferences.getInstance();
      final alle = [
        ...?p.getStringList(_key),
        '${uhr.elapsedMilliseconds}',
      ];
      await p.setStringList(
          _key, alle.sublist(alle.length > 10 ? alle.length - 10 : 0));
    } catch (e) {
      debugPrint('start time: $e');
    }
  }

  static Future<List<int>> alle() async => [
        for (final s
            in (await SharedPreferences.getInstance()).getStringList(_key) ??
                const <String>[])
          if (int.tryParse(s) != null) int.parse(s),
      ];

  /// "Letzter Start 1,2 Sekunden, im Schnitt 1,4."
  static String satz(List<int> ms) {
    if (ms.isEmpty) return '';
    String s(num v) => (v / 1000).toStringAsFixed(1).replaceAll('.', ',');
    final mittel = ms.reduce((a, b) => a + b) / ms.length;
    return 'App-Start auf diesem Handy: zuletzt ${s(ms.last)} Sekunden'
        '${ms.length > 1 ? ', im Schnitt ${s(mittel)}' : ''}.';
  }
}
