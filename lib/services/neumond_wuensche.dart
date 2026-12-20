// Wishes for the new moon: written down, looked at again at full moon.
// Everything stays in the local preferences of this phone.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../utils/saved_entries.dart';
import 'moon_calculator.dart';
import 'push_notification_manager.dart';
import 'push_preferences_service.dart';

/// What became of a wish. While it is under way it comes back at every full
/// moon.
enum WunschStand {
  offen('Noch offen'),
  unterwegs('Ist unterwegs'),
  erfuellt('Hat sich erfüllt'),
  losgelassen('Losgelassen');

  const WunschStand(this.titel);

  /// Shown to the user.
  final String titel;

  bool get laeuft => this == offen || this == unterwegs;
}

class Wunsch {
  const Wunsch({
    required this.id,
    required this.text,
    required this.am,
    this.stand = WunschStand.offen,
    this.gedanke = '',
    this.zuletzt,
  });

  final String id;
  final String text;

  /// When it was written.
  final DateTime am;
  final WunschStand stand;

  /// What the user wrote when looking back.
  final String gedanke;

  /// Last look back, null if there was none.
  final DateTime? zuletzt;

  /// The full moon at which it is looked at next. A wish written on the day
  /// of a full moon waits for the following one.
  DateTime get vollmond => nextMoonPhase(
      (zuletzt ?? am).toUtc().add(const Duration(days: 2)), 180);

  /// True from the day of that full moon on.
  bool faellig(DateTime jetzt) =>
      stand.laeuft && !_tag(vollmond.toLocal()).isAfter(_tag(jetzt));

  Wunsch mit({
    String? text,
    WunschStand? stand,
    String? gedanke,
    DateTime? zuletzt,
  }) =>
      Wunsch(
        id: id,
        text: text ?? this.text,
        am: am,
        stand: stand ?? this.stand,
        gedanke: gedanke ?? this.gedanke,
        zuletzt: zuletzt ?? this.zuletzt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'am': am.toUtc().toIso8601String(),
        'stand': stand.name,
        'gedanke': gedanke,
        if (zuletzt != null) 'zuletzt': zuletzt!.toUtc().toIso8601String(),
      };

  /// Throws if the entry is damaged.
  factory Wunsch.fromJson(Map<String, dynamic> m) => Wunsch(
        id: m['id'] as String,
        text: m['text'] as String,
        am: DateTime.parse(m['am'] as String).toLocal(),
        stand: WunschStand.values.firstWhere(
          (s) => s.name == m['stand'],
          orElse: () => WunschStand.offen,
        ),
        gedanke: '${m['gedanke'] ?? ''}',
        zuletzt: DateTime.tryParse('${m['zuletzt']}')?.toLocal(),
      );
}

DateTime _tag(DateTime d) => DateTime(d.year, d.month, d.day);

class NeumondWuensche {
  const NeumondWuensche._();

  static const schluessel = 'neumond_wuensche_v1';

  /// All wishes, the newest first.
  static Future<List<Wunsch>> alle() async => savedEntries(
      await SharedPreferences.getInstance(), schluessel, Wunsch.fromJson)
    ..sort((a, b) => b.am.compareTo(a.am));

  /// Returns false if the phone did not accept it.
  static Future<bool> _speichere(List<Wunsch> liste) async {
    final p = await SharedPreferences.getInstance();
    final ok = await p.setString(
        schluessel, jsonEncode([for (final w in liste) w.toJson()]));
    try {
      // With or without open wishes there are other reminders.
      await NeumondErinnerung.plane();
    } catch (_) {
      // The wish itself is safe, the plan is made again at the next start.
    }
    return ok;
  }

  static Future<bool> neu(String text, {DateTime? jetzt}) async {
    final am = jetzt ?? DateTime.now();
    final liste = await alle();
    return _speichere([
      Wunsch(
          id: 'w${DateTime.now().microsecondsSinceEpoch}',
          text: text.trim(),
          am: am),
      ...liste,
    ]);
  }

  static Future<bool> aendere(Wunsch w) async => _speichere([
        for (final alt in await alle()) alt.id == w.id ? w : alt,
      ]);

  static Future<bool> loesche(String id) async => _speichere(
      (await alle()).where((w) => w.id != id).toList(growable: false));
}

/// One notification at new moon and, with open wishes, one at full moon.
/// Off until the user switches it on.
class NeumondErinnerung {
  const NeumondErinnerung._();

  static const _kAn = 'neumond_erinnerung_an';

  /// Six fixed numbers, so that planning again replaces the old plan.
  static const ersteId = 778830;
  static const stunde = 18;
  static const route = 'neumond_wuensche';

  static Future<bool> an() async =>
      (await SharedPreferences.getInstance()).getBool(_kAn) ?? false;

  /// Returns false if the phone or the settings do not allow notifications.
  static Future<bool> setze(bool an) async {
    await (await SharedPreferences.getInstance()).setBool(_kAn, an);
    return plane();
  }

  /// Evenings of the next three moons of one kind (0 new, 180 full) that are
  /// still to come.
  static List<DateTime> termine(double phase, DateTime jetzt) {
    final liste = <DateTime>[];
    // The moon of today may be over while the evening is still to come.
    var ab = _tag(jetzt);
    while (liste.length < 3) {
      final mond = nextMoonPhase(ab.toUtc(), phase).toLocal();
      final abend = DateTime(mond.year, mond.month, mond.day, stunde);
      if (abend.isAfter(jetzt)) liste.add(abend);
      ab = mond.add(const Duration(days: 20));
    }
    return liste;
  }

  /// Plans everything anew. Also called at the start of the app, after every
  /// change of a wish and when the main switch changes.
  static Future<bool> plane({DateTime? jetzt}) async {
    final p = await SharedPreferences.getInstance();
    // Never switched on: there is nothing to plan or to cancel.
    if (!p.containsKey(_kAn)) return true;
    final push = PushNotificationManager.instance;
    for (var i = 0; i < 6; i++) {
      await push.cancelPlanned(ersteId + i);
    }
    if (!await an()) return true;
    await PushPreferencesService.instance.init();
    if (!PushPreferencesService.instance.isMasterEnabled) return false;
    if (!await push.mayNotify()) return false;
    final now = jetzt ?? DateTime.now();
    final offen = (await NeumondWuensche.alle()).any((w) => w.stand.laeuft);
    var ok = true;
    for (final (i, t) in termine(0, now).indexed) {
      ok = await push.scheduleOnce(
            id: ersteId + i,
            title: 'Heute ist Neumond',
            body: 'Ein guter Abend, um deine Wünsche aufzuschreiben.',
            when: t,
            route: route,
          ) &&
          ok;
    }
    if (!offen) return ok;
    for (final (i, t) in termine(180, now).indexed) {
      ok = await push.scheduleOnce(
            id: ersteId + 3 + i,
            title: 'Heute ist Vollmond',
            body: 'Schau nach, was aus deinen Wünschen geworden ist.',
            when: t,
            route: route,
          ) &&
          ok;
    }
    return ok;
  }
}
