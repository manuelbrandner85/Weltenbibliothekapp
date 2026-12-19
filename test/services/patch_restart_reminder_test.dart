import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/patch_restart_reminder.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('due times of the choices', () {
    final morning = DateTime(2026, 12, 19, 9, 30);
    expect(PatchRestartReminder.dueAt(PatchReminderChoice.inOneHour, morning),
        DateTime(2026, 12, 19, 10, 30));
    expect(PatchRestartReminder.dueAt(PatchReminderChoice.tonight, morning),
        DateTime(2026, 12, 19, 20));
    expect(
        PatchRestartReminder.dueAt(PatchReminderChoice.nextStart, morning),
        isNull);
    // Late in the evening "tonight" is not offered; if used, one hour later.
    final late = DateTime(2026, 12, 19, 21, 15);
    expect(PatchRestartReminder.eveningAvailable(late), isFalse);
    expect(PatchRestartReminder.eveningAvailable(morning), isTrue);
    expect(PatchRestartReminder.dueAt(PatchReminderChoice.tonight, late),
        DateTime(2026, 12, 19, 22, 15));
    for (final c in PatchReminderChoice.values) {
      expect(PatchRestartReminder.label(c), isNotEmpty);
    }
  });

  test('stored choice decides when the dialog may come back', () async {
    final r = PatchRestartReminder.instance;
    final now = DateTime(2026, 12, 19, 9);
    expect((await r.load()).mayShow(now), isTrue);

    await r.choose(PatchReminderChoice.inOneHour, now);
    final s = await r.load();
    expect(s.mayShow(now), isFalse);
    expect(s.waitFrom(now), const Duration(hours: 1));
    expect(s.mayShow(now.add(const Duration(minutes: 61))), isTrue);

    await r.choose(PatchReminderChoice.nextStart, now);
    final n = await r.load();
    expect(n.nextStart, isTrue);
    expect(n.mayShow(now.add(const Duration(days: 1))), isFalse);
    expect(n.waitFrom(now), isNull);

    // A new app start clears it.
    await r.clear();
    expect((await r.load()).mayShow(now), isTrue);
  });

  test('broken stored value never blocks the dialog', () async {
    SharedPreferences.setMockInitialValues({'patch_restart_reminder': 'kaputt'});
    expect((await PatchRestartReminder.instance.load()).mayShow(DateTime.now()),
        isTrue);
  });
}
