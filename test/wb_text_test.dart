import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/widgets/wb/wb_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  String shown(String s) => wbSpan(s).toPlainText();

  test('decoration at the start or end of a line is dropped', () {
    expect(shown('🔥 In Folge'), 'In Folge');
    expect(shown('Enthüllen ✨'), 'Enthüllen');
    expect(shown('🔥✨ Zwei'), 'Zwei');
    expect(shown('🔮 Eins\n🌿 Zwei'), 'Eins\nZwei');
  });

  test('symbols that carry meaning stay', () {
    expect(shown('Mond in Schütze ♐'), 'Mond in Schütze ♐');
    expect(shown('☀️ in ♈ · 🌙 in ♉'), '☉ in ♈ · ☽ in ♉');
    expect(shown('✅ Gespeichert'), '✓ Gespeichert');
    expect(shown('Tippe auf ❤️ zum Merken'), 'Tippe auf ❤ zum Merken');
    expect(shown('🔥 7'), '🔥 7');
    expect(shown('🟢 Online'), '● Online');
    expect(shown('ᚠ Fehu'), 'ᚠ Fehu');
    expect(shown('1️⃣ Atmen'), '1 Atmen');
  });

  test('ordinary text is untouched', () {
    for (final s in [
      '  Für „dich“ – 5 € • ok…',
      'ॐ',
      '🇩🇪 Deutsch',
      'a  b',
      ''
    ]) {
      expect(shown(s), s);
    }
  });
}
