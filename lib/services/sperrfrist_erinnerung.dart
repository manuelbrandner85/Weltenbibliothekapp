/// A notification on the day a file opens. Off for every file until the user
/// asks for it.
library;

import 'package:shared_preferences/shared_preferences.dart';

import '../data/verborgen/sperrfristen.dart';
import 'push_notification_manager.dart';
import 'push_preferences_service.dart';

class SperrfristErinnerung {
  const SperrfristErinnerung._();

  static const schluessel = 'sperrfrist_erinnerungen_v1';
  static const route = 'sperrfristen';

  /// One fixed number per entry of [sperrfristen], so that planning again
  /// replaces the old plan.
  static const ersteId = 778840;
  static const stunde = 10;

  /// Further away the app plans at a later start.
  static const _weit = Duration(days: 400);

  static Future<Set<String>> gemerkte() async =>
      ((await SharedPreferences.getInstance()).getStringList(schluessel) ??
              const [])
          .toSet();

  /// Returns false if the phone or the settings do not allow notifications.
  static Future<bool> setze(String id, bool an) async {
    final p = await SharedPreferences.getInstance();
    final ids = await gemerkte();
    an ? ids.add(id) : ids.remove(id);
    await p.setStringList(schluessel, ids.toList()..sort());
    return plane();
  }

  /// When the phone should ring for [f], null if not now.
  static DateTime? klingeltAm(Sperrfrist f, DateTime jetzt) {
    var t = f.termin(jetzt);
    if (t == null || !f.erinnerbar) return null;
    var wann = DateTime(t.year, t.month, t.day, stunde);
    if (!wann.isAfter(jetzt)) {
      // Today's hour is over: take the next time, if there is one.
      t = f.termin(DateTime(jetzt.year, jetzt.month, jetzt.day + 1));
      if (t == null) return null;
      wann = DateTime(t.year, t.month, t.day, stunde);
      if (!wann.isAfter(jetzt)) return null;
    }
    return wann.difference(jetzt) > _weit ? null : wann;
  }

  /// Plans everything anew. Also called at the start of the app and when the
  /// main switch changes.
  static Future<bool> plane({DateTime? jetzt}) async {
    final p = await SharedPreferences.getInstance();
    // Never used: there is nothing to plan or to cancel.
    if (!p.containsKey(schluessel)) return true;
    final push = PushNotificationManager.instance;
    for (var i = 0; i < sperrfristen.length; i++) {
      await push.cancelPlanned(ersteId + i);
    }
    final ids = await gemerkte();
    if (ids.isEmpty) return true;
    await PushPreferencesService.instance.init();
    if (!PushPreferencesService.instance.isMasterEnabled) return false;
    if (!await push.mayNotify()) return false;
    final now = jetzt ?? DateTime.now();
    var ok = true;
    for (final (i, f) in sperrfristen.indexed) {
      if (!ids.contains(f.id)) continue;
      final wann = klingeltAm(f, now);
      if (wann == null) continue;
      ok = await push.scheduleOnce(
            id: ersteId + i,
            title: 'Heute läuft eine Sperre ab',
            body: f.titelFuer(wann),
            when: wann,
            route: route,
          ) &&
          ok;
    }
    return ok;
  }
}
