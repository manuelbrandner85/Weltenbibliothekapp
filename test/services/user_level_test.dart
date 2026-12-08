import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/achievement_service.dart';

void main() {
  test('level follows the points total', () {
    for (final (total, level, left) in [
      (0, 1, 0),
      (99, 1, 99),
      (100, 2, 0),
      (299, 2, 199),
      (300, 3, 0),
    ]) {
      final l = UserLevel.of(total);
      expect((l.level, l.currentXP), (level, left), reason: '$total');
    }
  });
}
