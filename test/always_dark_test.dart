import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Every screen is drawn for a dark background. With the phone in light mode
  // texts became white on white.
  test('the app never follows the light mode of the phone', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('themeMode: ThemeMode.dark'));
    expect(main, isNot(contains('lightTheme')));
  });
}
