import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/services/spurensuche_service.dart';

import '../test_shots/spur_fixture.dart';

void main() {
  test('dates read in German', () {
    expect(spurDate('2007-11-21'), '21. Nov. 2007');
    expect(spurDate('1847-10'), 'Okt. 1847');
    expect(spurDate('1990'), '1990');
    expect(spurDate(null), '');
  });

  test('a span shows its end', () {
    final e = SpurEvent.fromJson({
      'id': '1',
      'date': '2007-11-21',
      'end': '2009-10-28',
      'kind': 'amt',
      'title': 'Minister',
      'detail': '',
      'source': {'name': 'x', 'url': 'u'},
    });
    expect(spurSpan(e), '21. Nov. 2007 – 28. Okt. 2009');
    expect(e.kind, SpurKind.amt);
  });

  test('unknown kinds become events, points without year are dropped', () {
    final r = SpurResult.fromJson({
      'topic': 'X',
      'events': [
        {'date': '2001', 'kind': 'neu', 'title': 'A'},
        {'date': null, 'kind': 'amt', 'title': 'B'},
      ],
      'sources': [
        {'name': 'Wikidata', 'ok': true, 'count': 2},
      ],
    });
    expect(r.events.single.kind, SpurKind.ereignis);
    expect(r.sources.single.ok, isTrue);
    expect(r.entity, isNull);
  });

  test('years group in the given order', () {
    final events = [
      for (final d in ['1990', '1990-05', '2001', '2001-01-02', '2002'])
        SpurEvent.fromJson({'date': d, 'kind': 'amt', 'title': d}),
    ];
    final g = spurByYear(events);
    expect(g.map((e) => e.key), [1990, 2001, 2002]);
    expect(g[1].value.length, 2);
  });

  test('the survey fixture is a real answer with proof for every point', () {
    final r = SpurResult.fromJson(
        jsonDecode(spurFixtureJson) as Map<String, dynamic>);
    expect(r.entity?.name, 'Olaf Scholz');
    expect(r.events, isNotEmpty);
    for (final e in r.events) {
      expect(e.source.url, startsWith('http'));
    }
  });

  test('server errors reach the reader in plain words', () async {
    final svc = SpurensucheService(
      client: MockClient((req) async {
        expect(req.url.path, '/api/spurensuche');
        expect(req.url.queryParameters['topic'], 'ab');
        return http.Response(
            jsonEncode({
              'error': 'Bitte einen Namen mit mindestens drei Zeichen eingeben.'
            }),
            400);
      }),
    );
    await expectLater(
      svc.load(' ab '),
      throwsA(isA<SpurNetError>()
          .having((e) => e.message, 'message', contains('drei Zeichen'))),
    );
  });

  test('all sources down is said so', () async {
    final svc = SpurensucheService(
      client: MockClient((_) async => http.Response(
          jsonEncode({'topic': 'X', 'events': [], 'unavailable': true}), 200)),
    );
    await expectLater(svc.load('Xyz'), throwsA(isA<SpurNetError>()));
  });

  test('a good answer is read', () async {
    final svc = SpurensucheService(
      client: MockClient(
          (_) async => http.Response.bytes(utf8.encode(spurFixtureJson), 200)),
    );
    final r = await svc.load('Olaf Scholz');
    expect(r.events.length, greaterThan(10));
  });
}
