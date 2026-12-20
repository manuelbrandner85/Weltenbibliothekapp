import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/screens/vorhang/symbol_ursprung_screen.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('web pages are tried without asking the phone first', () async {
    // No plugin is there, so asking would throw.
    expect(await kannOeffnen(Uri.parse('https://example.org')), isTrue);
    expect(await kannOeffnen(Uri.parse('http://example.org')), isTrue);
  });

  testWidgets('a symbol opens its origin page without an error',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
        const MaterialApp(home: SymbolUrsprungScreen(symbol: 'Ankh')));
    expect(tester.takeException(), isNull);
    expect(find.text('Ankh'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 40));
  });
}
