// PATCH RESTART REMINDER (Weltenbibliothek 7.0, item 21).
//
// A Shorebird patch is loaded in the background and becomes active at the
// next app start. The user chooses when the app restarts: now, in an hour,
// this evening, or simply at the next start. The chosen time is stored on
// the device, so the reminder also comes after the app was in the
// background. Nothing is sent anywhere.

import 'package:shared_preferences/shared_preferences.dart';

enum PatchReminderChoice { inOneHour, tonight, nextStart }

class PatchRestartReminder {
  PatchRestartReminder._();
  static final instance = PatchRestartReminder._();

  static const _key = 'patch_restart_reminder';

  /// From this hour on "this evening" is not offered any more.
  static const eveningHour = 20;

  /// True when "this evening" still makes sense at [now].
  static bool eveningAvailable(DateTime now) => now.hour < eveningHour - 1;

  /// When to ask again; null means "not before the next start".
  static DateTime? dueAt(PatchReminderChoice c, DateTime now) {
    switch (c) {
      case PatchReminderChoice.inOneHour:
        return now.add(const Duration(hours: 1));
      case PatchReminderChoice.tonight:
        final evening = DateTime(now.year, now.month, now.day, eveningHour);
        return evening.isAfter(now)
            ? evening
            : now.add(const Duration(hours: 1));
      case PatchReminderChoice.nextStart:
        return null;
    }
  }

  /// Label for the buttons, simple German.
  static String label(PatchReminderChoice c) {
    switch (c) {
      case PatchReminderChoice.inOneHour:
        return 'In 1 Stunde erinnern';
      case PatchReminderChoice.tonight:
        return 'Heute um $eveningHour Uhr erinnern';
      case PatchReminderChoice.nextStart:
        return 'Beim nächsten Start (ohne Erinnerung)';
    }
  }

  /// Stores the choice. [nextStart] is stored as "never this session".
  Future<DateTime?> choose(PatchReminderChoice c, DateTime now) async {
    final due = dueAt(c, now);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          _key, due == null ? 'next_start' : due.toUtc().toIso8601String());
    } catch (_) {}
    return due;
  }

  /// Stored reminder time; null when none. [nextStart] is true when the
  /// user wants no reminder before the next start.
  Future<PatchReminderState> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_key);
      if (raw == null) return const PatchReminderState(null, false);
      if (raw == 'next_start') return const PatchReminderState(null, true);
      return PatchReminderState(DateTime.tryParse(raw)?.toLocal(), false);
    } catch (_) {
      return const PatchReminderState(null, false);
    }
  }

  /// Called at app start: a reminder of the last session is over, because
  /// the patch is active now or a new one will ask again.
  Future<void> clear() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_key);
    } catch (_) {}
  }
}

class PatchReminderState {
  final DateTime? due;
  final bool nextStart;
  const PatchReminderState(this.due, this.nextStart);

  /// True when the dialog may be shown at [now].
  bool mayShow(DateTime now) {
    if (nextStart) return false;
    final d = due;
    return d == null || !d.isAfter(now);
  }

  /// Time until the dialog may come back; null when not planned.
  Duration? waitFrom(DateTime now) {
    final d = due;
    if (nextStart || d == null || !d.isAfter(now)) return null;
    return d.difference(now);
  }
}
