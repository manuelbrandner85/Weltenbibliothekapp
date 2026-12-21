// Planned notifications must not overwrite or cancel each other.
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/calls/call_reminders.dart';
import 'package:weltenbibliothek/services/energie/klartraum_erinnerung.dart';
import 'package:weltenbibliothek/services/neumond_wuensche.dart';
import 'package:weltenbibliothek/services/raunacht_tagebuch.dart';
import 'package:weltenbibliothek/services/sperrfrist_erinnerung.dart';

void main() {
  test('lucid dream reminders have numbers of their own', () {
    const erste = KlartraumErinnerung.ersteId;
    // Planned calls own the hundred numbers from their first one.
    for (final id in [
      CallReminders.firstId + 99,
      NeumondErinnerung.ersteId,
      RaunachtErinnerung.ersteId,
      SperrfristErinnerung.ersteId,
    ]) {
      expect(id, lessThan(erste));
    }
  });
}
