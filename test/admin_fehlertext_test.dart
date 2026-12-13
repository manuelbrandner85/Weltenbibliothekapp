import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/admin_api_client.dart';

String grund(int status, String body) => AdminApiException(
        statusCode: status, bodySnippet: body, path: '/x', method: 'POST')
    .grund;

void main() {
  test('der Grund vom Server kommt an, auch wenn die Antwort abgeschnitten ist',
      () {
    expect(grund(422, '{"error":"Es fehlt eine Quelle.","status":422}'),
        'Es fehlt eine Quelle.');
    expect(grund(422, r'{"success":false,"error":"Lektion \"A\" fehlt no'),
        'Lektion "A" fehlt no');
  });

  test('nie eine nackte Nummer', () {
    for (final s in [0, 200, 401, 403, 404, 500, 502]) {
      final t = grund(s, s == 0 ? 'Timeout nach 20s' : '<html>');
      expect(t.length, greaterThan(20));
      expect(t, isNot(contains('$s')));
    }
  });
}
