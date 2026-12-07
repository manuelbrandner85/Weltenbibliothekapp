import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/services/kb_result.dart';
import 'package:weltenbibliothek/screens/materie/kaninchenbau/widgets/kb_result_list.dart';

String _name(Map<String, dynamic> m) => kbText(m['name']);

Widget _app(Widget child) =>
    MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child)));

void main() {
  group('parseKb', () {
    test('0 Treffer sind kein Ausfall', () {
      final r = parseKb({'items': <dynamic>[], 'total': 0}, _name);
      expect(r.failed, isFalse);
      expect(r, isEmpty);
    });

    test('ein Ausfall ist kein leeres Ergebnis', () {
      final r = parseKb({
        'items': <dynamic>[],
        'unavailable': true,
        'searchUrl': 'https://example.org',
      }, _name);
      expect(r.failed, isTrue);
      expect(r.links.single.url, 'https://example.org');
      expect(parseKb({'error': 'x'}, _name).failed, isTrue);
    });

    test('Quelle ohne offene Daten liefert nur Suchlinks', () {
      final r = parseKb({
        'kind': 'links',
        'links': [
          {'title': 'Suche', 'url': 'https://example.org'}
        ],
      }, _name);
      expect(r.linksOnly, isTrue);
      expect(r.links.single.title, 'Suche');
    });

    test('Gesamtzahl, weitere Seite und ausgefallene Teilquellen', () {
      final r = parseKb(
        {
          'items': [
            {'name': 'NASA'}
          ],
          'total': 40,
          'hasMore': true,
          'failedSources': ['EDGAR'],
        },
        _name,
        more: () async => KbResult<String>(const []),
      );
      expect(r.single, 'NASA');
      expect(kbCount(r), '40');
      expect(r.more, isNotNull);
      expect(r.note, contains('EDGAR'));
    });
  });

  test('loadKb macht aus einem Serverfehler einen Ausfall', () async {
    final r = await http.runWithClient(
      () => loadKb('relations', 'NASA', _name),
      () => MockClient((_) async => http.Response('kaputt', 500)),
    );
    expect(r.failed, isTrue);
    expect(r.reload, isNotNull);
  });

  test('loadKb liest eine Seite', () async {
    final r = await http.runWithClient(
      () => loadKb('relations', 'NASA', _name),
      () => MockClient((request) async {
        expect(request.url.queryParameters['topic'], 'NASA');
        return http.Response.bytes(
            utf8.encode(jsonEncode({
              'items': [
                {'name': 'Jäger'}
              ]
            })),
            200);
      }),
    );
    expect(r.single, 'Jäger');
  });

  test('guardKb lässt sich wiederholen', () async {
    var calls = 0;
    final first = await guardKb<int>(() async {
      if (calls++ == 0) throw const KbSourceException('HTTP 503', 503);
      return KbResult(const [1]);
    });
    expect(first.failed, isTrue);
    expect((await first.reload!()).single, 1);
  });

  test('Beträge, Anzahl und Daten', () {
    expect(kbMoney(1300000000, 'USD'), r'1,3 Mrd. $');
    expect(kbMoney(2000000, 'EUR'), '2 Mio. €');
    expect(kbMoney(450, 'CHF'), '450 CHF');
    expect(kbCount(KbResult<int>(const [1, 2])), '2');
    expect(kbFeedDate('Mon, 07 Dec 2026 15:05:01 +0100'),
        DateTime.utc(2026, 12, 7, 14, 5, 1));
    expect(kbFeedDate('kein Datum'), isNull);
    expect(kbDay(null), '');
  });

  testWidgets('Ausfall zeigt Wiederholung statt "keine Treffer"',
      (tester) async {
    await tester.pumpWidget(_app(KbResultList<String>(
      items: KbResult<String>.failed(
          reload: () async => KbResult<String>(const ['Siemens'])),
      builder: Text.new,
      empty: const Text('Keine Treffer'),
    )));
    expect(find.text('Keine Treffer'), findsNothing);
    await tester.tap(find.text('Erneut versuchen'));
    await tester.pumpAndSettle();
    expect(find.text('Siemens'), findsOneWidget);
  });

  testWidgets('Alle anzeigen öffnet den Rest', (tester) async {
    await tester.pumpWidget(_app(KbResultList<String>(
      items: [for (var i = 0; i < 12; i++) 'Treffer $i'],
      builder: Text.new,
      empty: const SizedBox(),
    )));
    expect(find.text('Treffer 11'), findsNothing);
    expect(find.text('8 von 12 Treffern'), findsOneWidget);
    await tester.ensureVisible(find.text('Alle anzeigen'));
    await tester.tap(find.text('Alle anzeigen'));
    await tester.pumpAndSettle();
    expect(find.text('Treffer 11'), findsOneWidget);
  });
}
