import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/widgets/telegram/wb_telegram_channels.dart';

http.Response _json(Object body) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), 200,
        headers: {'content-type': 'application/json'});

void main() {
  test('a word goes as q, a hashtag as topic', () async {
    final seen = <Uri>[];
    final c = MockClient((r) async {
      seen.add(r.url);
      return _json({'treffer': []});
    });
    await sucheInTelegram('Atlantis', client: c);
    await sucheInTelegram('#Hochkulturen', client: c);
    expect(seen[0].path, '/api/telegram/suche');
    expect(seen[0].queryParameters, {'q': 'Atlantis'});
    expect(seen[1].queryParameters, {'thema': '#Hochkulturen'});
  });

  test('hits keep only t.me links', () async {
    final c = MockClient((_) async => _json({
          'treffer': [
            {
              'titel': 'Atlantis bei Platon',
              'kanal_name': 'PDF-Bücher',
              'art': 'pdf',
              'link': 'https://t.me/weltenbibliothekpdf/42'
            },
            {'titel': 'Fremd', 'link': 'https://boese.example/x'},
          ]
        }));
    final e = await sucheInTelegram('Atlantis', client: c);
    expect(e.fehler, isNull);
    expect(e.treffer.map((t) => t.titel), ['Atlantis bei Platon']);
    expect(e.treffer.single.link.toString(),
        'https://t.me/weltenbibliothekpdf/42');
  });

  test('no hits, short words and network errors give a German message',
      () async {
    final leer = MockClient((_) async => _json({'treffer': []}));
    expect((await sucheInTelegram('xyz', client: leer)).fehler,
        contains('noch keinen Beitrag'));
    expect((await sucheInTelegram('a', client: leer)).fehler,
        contains('zwei Buchstaben'));
    final kaputt = MockClient((_) async => throw Exception('offline'));
    expect((await sucheInTelegram('Atlantis', client: kaputt)).fehler,
        contains('nicht erreichbar'));
  });

  test('every channel in the list has a distinct address, the dead one is gone',
      () {
    final handles = wbTelegramChannels.map((c) => c.handle.toLowerCase());
    expect(handles.toSet().length, wbTelegramChannels.length);
    expect(handles, contains('weltenbibliothekwachauf'));
    expect(handles, isNot(contains('pdfarchivweltenbibliothek')));
  });
}
