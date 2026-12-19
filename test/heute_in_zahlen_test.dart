import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/heute_in_zahlen.dart';

void main() {
  test('reduce keeps master numbers', () {
    expect(reduceNumber(23), 5);
    expect(reduceNumber(29), 11);
    expect(reduceNumber(11), 11);
    expect(reduceNumber(44), 8);
    expect(reduceNumber(55), 1);
    expect(reduceNumber(7), 7);
  });

  test('day number sums all date digits', () {
    final t = DateTime(2026, 12, 19, 14, 37);
    expect(dayNumber(t), 5); // 1+9+1+2+2+0+2+6 = 23 -> 5
    expect(dayPath(t), '1+9+1+2+2+0+2+6 = 23 → 2+3 = 5');
  });

  test('old year+month+day shortcut gave a false master number', () {
    // 09.01.2026: digits 0+9+0+1+2+0+2+6 = 20 -> 2.
    // 2026+1+9 = 2036 -> 11 was shown before.
    expect(dayNumber(DateTime(2026, 1, 9)), 2);
  });

  test('hour and minute with the zero rule', () {
    final midnight = DateTime(2026, 12, 19, 0, 0);
    expect(hourNumber(midnight), 6); // 24
    expect(minuteNumber(midnight), 6); // 60
    expect(hourPath(midnight), 'Mitternacht zählt als 24: 2+4 = 6');
    expect(minutePath(midnight), 'Volle Stunde zählt als 60: 6+0 = 6');
    final t = DateTime(2026, 12, 19, 11, 33);
    expect(hourNumber(t), 11);
    expect(minuteNumber(t), 33);
    expect(hourPath(t), '11 ist eine Meisterzahl und bleibt stehen');
    expect(minutePath(DateTime(2026, 1, 1, 7, 5)), '5 ist schon einstellig');
  });

  test('now number adds the three parts', () {
    final t = DateTime(2026, 12, 19, 14, 37);
    // day 5, hour 14 -> 5, minute 37 -> 10 -> 1; 5+5+1 = 11 (master)
    expect(minuteNumber(t), 1);
    expect(nowNumber(t), 11);
    expect(nowPath(t),
        'Tag 5 + Stunde 5 + Minute 1 = 11 (Meisterzahl, bleibt stehen)');
  });

  test('every possible number has a meaning', () {
    for (var d = 0; d < 400; d += 3) {
      final day = DateTime(2026, 1, 1).add(Duration(days: d));
      for (var h = 0; h < 24; h++) {
        for (var m = 0; m < 60; m += 7) {
          final t = DateTime(day.year, day.month, day.day, h, m);
          for (final n in [
            dayNumber(t),
            hourNumber(t),
            minuteNumber(t),
            nowNumber(t),
          ]) {
            expect(numberMeanings.containsKey(n), isTrue, reason: '$n at $t');
          }
        }
      }
    }
  });
}
