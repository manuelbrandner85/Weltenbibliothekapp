import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/andere_videoquellen.dart';

void main() {
  test('three platforms, each search link is encoded', () {
    expect(andereVideoquellen.map((q) => q.name),
        ['Odysee', 'Rumble', 'BitChute']);
    for (final q in andereVideoquellen) {
      final url = q.sucheNach('Tesla & Wardenclyffe');
      expect(url, startsWith('https://'));
      expect(url, contains('Tesla+%26+Wardenclyffe'));
    }
  });

  test('the web archive lists every copy of a YouTube video', () {
    expect(webarchivFuerVideo('dQw4w9WgXcQ'),
        'https://web.archive.org/web/*/https://www.youtube.com/watch?v=dQw4w9WgXcQ');
  });

  test('searches that deny the Holocaust or spread terror are blocked', () {
    expect(sucheErlaubt('Mondlandung'), isTrue);
    expect(sucheErlaubt('Wardenclyffe Tower'), isTrue);
    expect(sucheErlaubt('a'), isFalse);
    expect(sucheErlaubt('  '), isFalse);
    expect(sucheErlaubt('Holocaust Lüge'), isFalse);
    expect(sucheErlaubt('HOLOHOAX'), isFalse);
    expect(sucheErlaubt('Leuchter-Report'), isFalse);
    expect(sucheErlaubt('dabiq magazin'), isFalse);
  });
}
