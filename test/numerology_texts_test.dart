import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/numerology_texts.dart';
import 'package:weltenbibliothek/services/spirit_calculations/numerology_engine.dart';

const _numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 22, 33];

void main() {
  test('every core number has its sections, 0 has none', () {
    for (final f in [
      lifePathSections,
      soulSections,
      expressionSections,
      personalitySections,
    ]) {
      for (final n in _numbers) {
        expect(f(n), isNotEmpty, reason: '$n');
      }
      expect(f(0), isEmpty);
    }
  });

  test('every pair of life path and soul number has a text', () {
    for (final a in _numbers) {
      for (final b in _numbers) {
        expect(togetherSections(a, b, 3, 4), hasLength(4), reason: '$a $b');
      }
    }
    expect(togetherSections(5, 0, 3, 4), isEmpty);
  });

  test('a phase of life knows where you stand', () {
    expect(cycleSections(4, 28, 56, 20).first.$1, 'Kommt noch');
    expect(cycleSections(4, 28, 56, 28).first.$1, 'Hier stehst du gerade');
    expect(cycleSections(4, 28, 56, 56).first.$1, 'Liegt hinter dir');
    expect(pinnacleSections(9, 50, null, 99).first.$1, 'Hier stehst du gerade');
  });

  test('bridge numbers count master numbers as their base number', () {
    final b = NumerologyEngine.calculateBridgeNumbers(33, 1, 11, 9);
    expect(b.map((e) => e['bridge']), [5, 7, 4, 8]);
    expect(b.every((e) => (e['interpretation'] as String).isNotEmpty), isTrue);
  });

  test('the Chaldean way explains its own letter values', () {
    final s = NumerologyEngine.explainNameNumber('Anna', 'Schmidt',
        vowelsOnly: true, label: 'Seelenzahl', chaldean: true);
    expect(s, contains('A=1 + A=1 + I=1'));
    expect(s, contains('Seelenzahl = 3'));
  });
}
