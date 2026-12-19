// Password leak check: only the 5-character hash prefix may leave the phone
// (Weltenbibliothek 7.0, item 20).

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/services/frei/passwort_check.dart';

void main() {
  test('sha1Hex matches the known value', () {
    expect(sha1Hex('password'), '5BAA61E4C9B93F3F0682250B6CF8331B7EE68FD8');
  });

  test('zaehleInBereich finds the suffix and ignores padding', () {
    const antwort = '0018A45C4D1DEF81644B54AB7F969B88D65:10\r\n'
        '1E4C9B93F3F0682250B6CF8331B7EE68FD8:3861493\r\n'
        'FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF:0';
    expect(zaehleInBereich(antwort, '1E4C9B93F3F0682250B6CF8331B7EE68FD8'),
        3861493);
    expect(zaehleInBereich(antwort, 'FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF'), 0);
    expect(zaehleInBereich(antwort, 'ABCDEF'), 0);
  });

  test('only the prefix is sent, never the password or the full hash',
      () async {
    const pw = 'Mondlicht-Kater-77';
    const hash = 'EE0EFFC2DBAC3A93B77438E06CAFF3A8D388EB88';
    final gesendet = <http.Request>[];
    final client = MockClient((r) async {
      gesendet.add(r);
      return http.Response(
          '${hash.substring(5)}:42\r\n'
          '0000000000000000000000000000000000A:0',
          200);
    });
    expect(sha1Hex(pw), hash);
    final n = await PasswortCheck(client: client).pruefen(pw);
    expect(n, 42);
    expect(gesendet, hasLength(1));
    final r = gesendet.single;
    expect(r.method, 'GET');
    expect(r.url.host, 'api.pwnedpasswords.com');
    expect(r.url.path, '/range/EE0EF');
    expect(r.url.query, isEmpty);
    expect(r.body, isEmpty);
    final alles = '${r.url} ${r.headers}';
    expect(alles.contains(pw), isFalse);
    expect(alles.contains(hash.substring(5)), isFalse);
    expect(alles.contains(hash), isFalse);
    expect(r.headers['Add-Padding'], 'true');
  });

  test('a password not in the list gives 0', () async {
    final client = MockClient((_) async =>
        http.Response('0018A45C4D1DEF81644B54AB7F969B88D65:10', 200));
    expect(await PasswortCheck(client: client).pruefen('x9!Lq#2vTz'), 0);
  });

  test('a failing server is an error, not a false "safe"', () async {
    final client = MockClient((_) async => http.Response('', 503));
    expect(PasswortCheck(client: client).pruefen('password'),
        throwsA(isA<PasswortFehler>()));
  });

  test('strength hint', () {
    expect(passwortStaerke(''), 0);
    expect(passwortStaerke('aaaaaaaaaa'), 0);
    expect(passwortStaerke('abc'), 0);
    expect(passwortStaerke('Sonne-Mond-Sterne-2026'), 4);
  });
}
