import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/archetype_texts.dart';
import 'package:weltenbibliothek/services/spirit_calculations/archetype_engine.dart';

void main() {
  test('every archetype has its texts', () {
    for (final a in ArchetypeEngine.getAllArchetypes().values) {
      expect(archetypeTexts[a['name']]?.chips, hasLength(3), reason: a['name']);
    }
  });
}
