// Reminders for reality checks at chosen times. Off until switched on.

import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../push_notification_manager.dart';
import '../push_preferences_service.dart';

class KlartraumErinnerung {
  const KlartraumErinnerung._();

  static const _kAn = 'klartraum_erinnerung_an';
  static const _kZeiten = 'klartraum_erinnerung_zeiten';

  /// Fixed numbers, so that planning again replaces the old plan: up to four
  /// times a day for the next fourteen days.
  /// 778900..778999 belong to the planned calls.
  static const ersteId = 779100;
  static const hoechstens = 4;
  static const tage = 14;
  static const route = 'klartraum';

  /// Minutes after midnight.
  static const vorgabe = [11 * 60, 15 * 60, 19 * 60];

  static const saetze = [
    'Träumst du gerade? Schließ die Lippen und versuch, durch den Mund '
        'einzuatmen.',
    'Schau auf deine Hände. Wie viele Finger sind es?',
    'Wie bist du hierhergekommen? Geh die letzten zehn Minuten zurück.',
    'Was ist hier gerade seltsam? Schau dich einmal um.',
    'Halt kurz an. Was siehst, hörst und spürst du?',
  ];

  static Future<bool> an() async =>
      (await SharedPreferences.getInstance()).getBool(_kAn) ?? false;

  static Future<List<int>> zeiten() async {
    final roh = (await SharedPreferences.getInstance()).getStringList(_kZeiten);
    return ordne([
      for (final z in roh ?? const <String>[])
        if (int.tryParse(z) case final m?) m,
    ], wennLeer: vorgabe);
  }

  /// Sorted, without doubles, inside one day, at most [hoechstens].
  static List<int> ordne(Iterable<int> z, {List<int> wennLeer = const []}) {
    final liste = {
      for (final m in z)
        if (m >= 0 && m < 24 * 60) m,
    }.toList()
      ..sort();
    return liste.isEmpty ? [...wennLeer] : liste.take(hoechstens).toList();
  }

  /// All moments still to come within the next [tage] days.
  static List<DateTime> termine(List<int> zeiten, DateTime jetzt) => [
        for (var t = 0; t < tage; t++)
          for (final m in zeiten)
            if (DateTime(
                    jetzt.year, jetzt.month, jetzt.day + t, m ~/ 60, m % 60)
                case final w when w.isAfter(jetzt))
              w,
      ];

  /// Asks the phone for permission if needed. False if nothing can come.
  static Future<bool> setze(bool an) async {
    await (await SharedPreferences.getInstance()).setBool(_kAn, an);
    if (an) {
      try {
        if (!await Permission.notification.isGranted) {
          await Permission.notification.request();
        }
      } catch (_) {
        // plane() finds out whether it may show anything.
      }
    }
    return plane();
  }

  static Future<bool> setzeZeiten(Iterable<int> z) async {
    await (await SharedPreferences.getInstance())
        .setStringList(_kZeiten, [for (final m in ordne(z)) '$m']);
    return plane();
  }

  /// Plans the next fourteen days anew. Called when the page opens, after
  /// every change and at the start of the app.
  static Future<bool> plane({DateTime? jetzt}) {
    // One after the other: a plan that is still being made must not write
    // reminders after a later call has cancelled them.
    final lauf = _reihe.then((_) => _plane(jetzt ?? DateTime.now()));
    _reihe = lauf.then<void>((_) {}, onError: (Object _) {});
    return lauf;
  }

  static Future<void> _reihe = Future<void>.value();

  static Future<bool> _plane(DateTime jetzt) async {
    final p = await SharedPreferences.getInstance();
    // Never switched on: there is nothing to plan or to cancel.
    if (!p.containsKey(_kAn)) return true;
    final push = PushNotificationManager.instance;
    for (var i = 0; i < hoechstens * tage; i++) {
      await push.cancelPlanned(ersteId + i);
    }
    if (!await an()) return true;
    await PushPreferencesService.instance.init();
    if (!PushPreferencesService.instance.isMasterEnabled) return false;
    if (!await push.mayNotify()) return false;
    var ok = true;
    for (final (i, w) in termine(await zeiten(), jetzt).indexed) {
      ok = await push.scheduleOnce(
            id: ersteId + i,
            title: 'Wach oder Traum?',
            body: saetze[(w.day + i) % saetze.length],
            when: w,
            route: route,
          ) &&
          ok;
    }
    return ok;
  }
}
