import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/utils/entwurf.dart';
import 'package:weltenbibliothek/widgets/loeschen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('typed text comes back after leaving', () async {
    EntwurfController('a')
      ..text = 'Halb fertig'
      ..dispose();
    await Future<void>.delayed(Duration.zero);
    final b = EntwurfController('a');
    expect(await b.laden(), isTrue);
    expect(b.text, 'Halb fertig');
    // Sent: the field is emptied and nothing is left.
    b.clear();
    await Future<void>.delayed(Duration.zero);
    b.dispose();
    final c = EntwurfController('a');
    expect(await c.laden(), isFalse);
    c.dispose();
  });

  test('after saving elsewhere only newer text is kept', () async {
    final a = EntwurfController('n')..text = 'Auf dem Server';
    await a.gesichert();
    final b = EntwurfController('n');
    expect(await b.laden(), isFalse);
    b.dispose();
    a
      ..text = 'Weiter getippt'
      ..dispose();
    await Future<void>.delayed(Duration.zero);
    final c = EntwurfController('n');
    expect(await c.laden(), isTrue);
    expect(c.text, 'Weiter getippt');
    c.dispose();
  });

  test('a saved text is not brought back, a filled field stays', () async {
    final a = EntwurfController('b')..text = 'Gespeichert';
    await a.fertig();
    a.dispose();
    final b = EntwurfController('b');
    expect(await b.laden(), isFalse);
    b.dispose();
    SharedPreferences.setMockInitialValues({'entwurf_c': 'alt'});
    final c = EntwurfController('c', text: 'neu');
    expect(await c.laden(), isFalse);
    expect(c.text, 'neu');
    c.dispose();
  });

  testWidgets('asks before deleting and can undo', (tester) async {
    bool? ja;
    var zurueck = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Column(children: [
            TextButton(
              onPressed: () async => ja = await fragLoeschen(context,
                  titel: 'Foto löschen?', text: 'Es ist dann weg.'),
              child: const Text('A'),
            ),
            TextButton(
              onPressed: () => zeigeRueckgaengig(ScaffoldMessenger.of(context),
                  'Gelöscht.', () => zurueck = true),
              child: const Text('B'),
            ),
          ]),
        ),
      ),
    ));
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(ja, isFalse);
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    expect(ja, isTrue);
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rückgängig'));
    expect(zurueck, isTrue);
  });
}
