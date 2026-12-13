// Diary and settings for the Raunächte. Everything stays in the local
// preferences of this phone, nothing is sent anywhere.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/raunaechte.dart';
import 'jahreslauf.dart';
import 'push_notification_manager.dart';
import 'push_preferences_service.dart';

class RaunachtEintrag {
  const RaunachtEintrag({this.traum = '', this.wichtig = ''});
  final String traum;
  final String wichtig;

  bool get leer => traum.trim().isEmpty && wichtig.trim().isEmpty;
}

class RaunachtTagebuch {
  const RaunachtTagebuch._();

  static const _kZaehlung = 'raunacht_zaehlung';
  static final _muster = RegExp(r'^raunacht_(\d{4})_\d{1,2}-\d{1,2}$');

  /// The night keeps its entry when another way of counting is chosen, because
  /// the key holds the calendar date and not the number of the night.
  static String _key(int jahr, Kalendernacht n) => 'raunacht_${jahr}_${n.id}';

  static Future<RaunachtZaehlung> zaehlung() async {
    final name = (await SharedPreferences.getInstance()).getString(_kZaehlung);
    return RaunachtZaehlung.values.firstWhere(
      (z) => z.name == name,
      orElse: () => RaunachtZaehlung.heiligabend,
    );
  }

  static Future<void> setZaehlung(RaunachtZaehlung z) async =>
      (await SharedPreferences.getInstance()).setString(_kZaehlung, z.name);

  static Future<RaunachtEintrag> lies(int jahr, Kalendernacht n) async =>
      _lies(await SharedPreferences.getInstance(), _key(jahr, n));

  static RaunachtEintrag _lies(SharedPreferences p, String key) {
    final raw = p.getString(key);
    if (raw == null) return const RaunachtEintrag();
    try {
      final m = jsonDecode(raw) as Map;
      return RaunachtEintrag(
        traum: '${m['traum'] ?? ''}',
        wichtig: '${m['wichtig'] ?? ''}',
      );
    } catch (_) {
      // Keep the words even if the format is damaged.
      return RaunachtEintrag(wichtig: raw);
    }
  }

  /// Returns false if the phone did not accept the entry.
  static Future<bool> schreibe(
      int jahr, Kalendernacht n, RaunachtEintrag e) async {
    final p = await SharedPreferences.getInstance();
    if (e.leer) return p.remove(_key(jahr, n));
    return p.setString(
        _key(jahr, n), jsonEncode({'traum': e.traum, 'wichtig': e.wichtig}));
  }

  /// Seasons with at least one entry, the newest first.
  static Future<List<int>> jahre() async {
    final p = await SharedPreferences.getInstance();
    return {
      for (final k in p.getKeys())
        if (_muster.firstMatch(k) case final m?) int.parse(m.group(1)!),
    }.toList()
      ..sort((a, b) => b.compareTo(a));
  }

  /// All written entries of a season in calendar order.
  static Future<List<(Kalendernacht, RaunachtEintrag)>> saison(int jahr) async {
    final p = await SharedPreferences.getInstance();
    return [
      for (final n in kalendernaechte)
        if (_lies(p, _key(jahr, n)) case final e when !e.leer) (n, e),
    ];
  }
}

/// One local notification on each of the twelve evenings.
class RaunachtErinnerung {
  const RaunachtErinnerung._();

  static const _kAn = 'raunacht_erinnerung_an';
  static const _kMinute = 'raunacht_erinnerung_minute';

  /// Twelve fixed numbers, so that planning again replaces the old plan.
  static const ersteId = 778810;

  static Future<bool> an() async =>
      (await SharedPreferences.getInstance()).getBool(_kAn) ?? false;

  /// Minutes after midnight, six in the evening unless changed.
  static Future<int> minute() async =>
      (await SharedPreferences.getInstance()).getInt(_kMinute) ?? 18 * 60;

  /// Returns false if the phone or the settings do not allow notifications.
  static Future<bool> setze({bool? an, int? minute}) async {
    final p = await SharedPreferences.getInstance();
    if (an != null) await p.setBool(_kAn, an);
    if (minute != null) await p.setInt(_kMinute, minute);
    return plane();
  }

  /// The evenings still to come with their times.
  static List<(Raunacht, DateTime)> termine(
      RaunachtZaehlung z, int minute, DateTime jetzt) {
    List<(Raunacht, DateTime)> ab(int jahr) => [
          for (final n in raunaechte(z, jahr))
            if (DateTime(n.abend.year, n.abend.month, n.abend.day, minute ~/ 60,
                    minute % 60)
                case final t when t.isAfter(jetzt))
              (n, t),
        ];
    final jahr = raunachtJahr(jetzt);
    final liste = ab(jahr);
    return liste.isEmpty ? ab(jahr + 1) : liste;
  }

  /// Plans everything anew. Also called at the start of the app and when the
  /// main switch or the way of counting changes.
  static Future<bool> plane({DateTime? jetzt}) async {
    final push = PushNotificationManager.instance;
    for (var i = 0; i < 12; i++) {
      await push.cancelPlanned(ersteId + i);
    }
    if (!await an()) return true;
    await PushPreferencesService.instance.init();
    if (!PushPreferencesService.instance.isMasterEnabled) return false;
    if (!await push.mayNotify()) return false;
    var ok = true;
    final liste = termine(await RaunachtTagebuch.zaehlung(), await minute(),
        jetzt ?? DateTime.now());
    for (final (n, t) in liste) {
      ok = await push.scheduleOnce(
            id: ersteId + n.nummer - 1,
            title: 'Heute ist die ${n.nummer}. Raunacht',
            body: '${n.nacht.name}. Sie steht für den Monat ${n.monat.monat}.',
            when: t,
            route: 'raunaechte',
          ) &&
          ok;
    }
    return ok;
  }
}
