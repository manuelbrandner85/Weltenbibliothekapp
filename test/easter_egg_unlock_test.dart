import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/easter_egg/easter_egg_unlock.dart';

void main() {
  test('due only with enough points and only once', () async {
    expect(easterEggDue(easterEggPoints - 1, false), isFalse);
    expect(easterEggDue(easterEggPoints, false), isTrue);
    expect(easterEggDue(easterEggPoints + 900, true), isFalse);
    SharedPreferences.setMockInitialValues({});
    expect(await claimEasterEggReveal(100), isFalse);
    expect(await claimEasterEggReveal(easterEggPoints), isTrue);
    expect(await claimEasterEggReveal(easterEggPoints * 2), isFalse);
  });
}
