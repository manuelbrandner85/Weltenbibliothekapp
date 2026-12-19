// Callback reminders: "In 10 Min erinnern" / "In 1 Std erinnern" on a missed
// call (or when the person cannot be reached). A local notification opens
// the call list, where the reminder waits on top with a call button. Kept in
// SharedPreferences, so the list survives a restart; calling the person back
// takes the reminder away.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../push_notification_manager.dart';
import 'call_api.dart';

/// Plans and cancels the notification of a reminder. Faked in tests.
abstract class ReminderScheduler {
  /// False when the phone does not allow notifications for the app.
  Future<bool> schedule(
      {required int id,
      required String title,
      required String body,
      required DateTime when});
  Future<void> cancel(int id);
}

/// The app's local notifications (push_notification_manager).
class LocalReminderScheduler implements ReminderScheduler {
  const LocalReminderScheduler();

  @override
  Future<bool> schedule(
      {required int id,
      required String title,
      required String body,
      required DateTime when}) async {
    final push = PushNotificationManager.instance;
    if (!await push.mayNotify()) return false;
    return push.scheduleOnce(
        id: id, title: title, body: body, when: when, route: '/anrufe');
  }

  @override
  Future<void> cancel(int id) =>
      PushNotificationManager.instance.cancelPlanned(id);
}

/// One planned callback.
class CallReminder {
  final int id;
  final String personId;
  final String name;
  final String? avatar;
  final bool video;
  final DateTime at;

  /// False when the phone blocks notifications: the reminder then only
  /// waits in the call list.
  final bool notifies;

  const CallReminder({
    required this.id,
    required this.personId,
    required this.name,
    required this.avatar,
    required this.video,
    required this.at,
    required this.notifies,
  });

  CallMember toMember() =>
      CallMember(id: personId, name: name, avatar: avatar, state: 'ringing');

  bool dueAt(DateTime now) => !at.isAfter(now);

  Map<String, dynamic> toJson() => {
        'id': id,
        'person_id': personId,
        'name': name,
        if (avatar != null) 'avatar': avatar,
        'video': video,
        'at': at.millisecondsSinceEpoch,
        'notifies': notifies,
      };

  static CallReminder? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final at = raw['at'];
    final person = '${raw['person_id'] ?? ''}';
    if (id is! int || at is! int || person.isEmpty) return null;
    final a = '${raw['avatar'] ?? ''}';
    return CallReminder(
      id: id,
      personId: person,
      name: '${raw['name'] ?? 'Mitglied'}',
      avatar: a.isEmpty ? null : a,
      video: raw['video'] == true,
      at: DateTime.fromMillisecondsSinceEpoch(at),
      notifies: raw['notifies'] != false,
    );
  }
}

/// The choices offered on a missed call.
class ReminderDelay {
  final String label;
  final Duration delay;
  const ReminderDelay(this.label, this.delay);

  static const tenMinutes =
      ReminderDelay('In 10 Min erinnern', Duration(minutes: 10));
  static const oneHour = ReminderDelay('In 1 Std erinnern', Duration(hours: 1));
  static const all = [tenMinutes, oneHour];
}

/// "14:32" for a reminder today, "morgen 08:10" otherwise.
String reminderTime(DateTime at, DateTime now) {
  final hm =
      '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
  final d = DateTime(at.year, at.month, at.day)
      .difference(DateTime(now.year, now.month, now.day))
      .inDays;
  if (d == 0) return hm;
  if (d == 1) return 'morgen $hm';
  return '${at.day}.${at.month}. $hm';
}

class CallReminders {
  CallReminders({ReminderScheduler? scheduler, DateTime Function()? clock})
      : _scheduler = scheduler ?? const LocalReminderScheduler(),
        _clock = clock ?? DateTime.now;

  static final CallReminders instance = CallReminders();

  static const _key = 'call_reminders_v1';

  /// Notification ids 778900..778999 (next to the Raunacht ones).
  static const firstId = 778900;
  static const slots = 100;

  /// A reminder that was due a day ago is no use any more.
  static const keepAfterDue = Duration(hours: 24);

  final ReminderScheduler _scheduler;
  final DateTime Function() _clock;

  final ValueNotifier<List<CallReminder>> list =
      ValueNotifier<List<CallReminder>>(const []);
  bool _loaded = false;

  Future<SharedPreferences?> _prefs() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final prefs = await _prefs();
    try {
      final raw = json.decode(prefs?.getString(_key) ?? '[]');
      final all = raw is List
          ? raw.map(CallReminder.fromJson).whereType<CallReminder>().toList()
          : <CallReminder>[];
      final now = _clock();
      list.value = all
          .where((r) => now.difference(r.at) < keepAfterDue)
          .toList()
        ..sort((a, b) => a.at.compareTo(b.at));
    } catch (e) {
      if (kDebugMode) debugPrint('call reminders read: $e');
    }
  }

  Future<void> _save() async {
    final prefs = await _prefs();
    try {
      await prefs?.setString(
          _key, json.encode(list.value.map((r) => r.toJson()).toList()));
    } catch (e) {
      if (kDebugMode) debugPrint('call reminders save: $e');
    }
  }

  int _freeId() {
    final used = list.value.map((r) => r.id).toSet();
    final start = _clock().millisecondsSinceEpoch ~/ 1000 % slots;
    for (var i = 0; i < slots; i++) {
      final id = firstId + (start + i) % slots;
      if (!used.contains(id)) return id;
    }
    return firstId + start;
  }

  /// Plans a reminder for [person]. One per person: a new one replaces
  /// the old one.
  Future<CallReminder> remind(CallMember person, ReminderDelay delay,
      {bool video = false}) async {
    await load();
    await doneWith([person.id]);
    final at = _clock().add(delay.delay);
    final id = _freeId();
    final first = person.name.split(' ').first;
    final notifies = await _scheduler.schedule(
      id: id,
      title: '${person.name} zurückrufen',
      body:
          'Du wolltest $first zurückrufen. Tippe, um die Anrufliste zu öffnen.',
      when: at,
    );
    final r = CallReminder(
      id: id,
      personId: person.id,
      name: person.name,
      avatar: person.avatar,
      video: video,
      at: at,
      notifies: notifies,
    );
    list.value = [...list.value, r]..sort((a, b) => a.at.compareTo(b.at));
    await _save();
    return r;
  }

  /// The person was called (back): their reminders go away.
  Future<void> doneWith(Iterable<String> personIds) async {
    await load();
    final ids = personIds.toSet();
    final gone = list.value.where((r) => ids.contains(r.personId)).toList();
    if (gone.isEmpty) return;
    for (final r in gone) {
      await _scheduler.cancel(r.id);
    }
    list.value = list.value.where((r) => !ids.contains(r.personId)).toList();
    await _save();
  }

  /// Removes one reminder without calling.
  Future<void> cancel(CallReminder r) async {
    await load();
    await _scheduler.cancel(r.id);
    list.value = list.value.where((x) => x.id != r.id).toList();
    await _save();
  }

  CallReminder? of(String personId) {
    for (final r in list.value) {
      if (r.personId == personId) return r;
    }
    return null;
  }

  /// For previews and tests: a fixed list without storage.
  void seed(List<CallReminder> reminders) {
    _loaded = true;
    list.value = reminders;
  }
}
