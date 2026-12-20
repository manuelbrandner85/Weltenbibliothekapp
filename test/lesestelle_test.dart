import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/lesestelle.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the place is kept until the text is finished', () async {
    expect(await Lesestelle.von('a'), isNull);
    await Lesestelle.merke('a', 0.4);
    expect(await Lesestelle.von('a'), 0.4);
    await Lesestelle.merke('a', 1);
    expect(await Lesestelle.von('a'), isNull);
    await Lesestelle.merke('b', 0.01);
    expect(await Lesestelle.von('b'), isNull);
  });

  test('old places make room, damaged data does not stop reading', () async {
    for (var i = 0; i < 160; i++) {
      await Lesestelle.merke('$i', 0.5);
    }
    expect(await Lesestelle.von('0'), isNull);
    expect(await Lesestelle.von('159'), 0.5);
    SharedPreferences.setMockInitialValues({'lesestellen_v1': '{kaputt'});
    expect(await Lesestelle.von('1'), isNull);
    await Lesestelle.merke('1', 0.5);
    expect(await Lesestelle.von('1'), 0.5);
  });

  test('the size of the letters stays for the next article', () async {
    expect(await Lesestelle.schriftgroesse(), 16);
    await Lesestelle.schrift(20, 'Serif');
    expect(await Lesestelle.schriftgroesse(), 20);
    expect(await Lesestelle.schriftart(), 'Serif');
  });
}
