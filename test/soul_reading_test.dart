import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/long_texts.dart';
import 'package:weltenbibliothek/data/soul_reading.dart';

void main() {
  test('every date of birth gets a full reading', () {
    final today = DateTime(2026, 12, 8);
    for (var d = DateTime(1930);
        d.isBefore(today);
        d = d.add(const Duration(days: 17))) {
      final parts = soulReading(
          firstName: 'Anna', lastName: 'Berg', birthDate: d, today: today);
      expect(parts, hasLength(6));
      expect(parts.map((p) => p.$2).join().length, greaterThan(1200));
    }
  });

  test('without a usable name the name parts are left out', () {
    final parts = soulReading(
        firstName: '', lastName: '', birthDate: DateTime(1990, 5, 4));
    expect(parts.first.$1, 'Deine Vergangenheit');
  });

  test('long texts are complete', () {
    expect(chakraStories, hasLength(7));
    expect(sephiraStories, hasLength(10));
    expect(lifePathStory('Anna', 7), startsWith('Anna'));
  });
}
