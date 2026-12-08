import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/data/hebrew_letters.dart';
import 'package:weltenbibliothek/services/spirit_calculations/gematria_engine.dart';

void main() {
  test('a name is read letter by letter', () {
    final saga = nameSaga('Maria');
    expect(saga.map((s) => s.$1), [
      'M wird zu Mem, Wert 40',
      'A wird zu Alef, Wert 1',
      'R wird zu Resch, Wert 200',
      'I wird zu Jod, Wert 10',
      'Zusammen gelesen',
    ]);
    expect(saga.last.$2, contains('Alef'));
  });

  test('every Latin letter leads to a letter we can explain', () {
    final all =
        GematriaEngine.hebrewLetters('ABCDEFGHIJKLMNOPQRSTUVWXYZ Sascha');
    expect(all.length, greaterThan(26));
    expect(all.every((l) => hebrewLetterTexts.containsKey(l.$2)), isTrue);
    expect(hebrewLetterTexts, hasLength(22));
  });

  test('Hebrew names work with final letters, other scripts give nothing', () {
    expect(nameSaga('מרים').first.$1, 'Mem, Wert 40');
    expect(GematriaEngine.hebrewLetters('ם').single.$2, 'מ');
    expect(nameSaga('Иван'), isEmpty);
  });
}
