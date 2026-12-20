// The list of blocked people: taken over from older versions, kept per
// account, and filtering messages.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/services/chat/user_block_service.dart';

const _ben = {
  'id': '00000000-0000-4000-8000-000000000002',
  'name': 'Ben',
  'uid': '00000000-0000-4000-8000-000000000009',
};

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status,
        headers: {'content-type': 'application/json; charset=utf-8'});

UserBlockService _service(
        Future<http.Response> Function(http.Request) answer,
        {String account = 'me'}) =>
    UserBlockService(
      client: MockClient(answer),
      auth: () async => const {},
      account: () => account,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('old lists of the phone move into the account once', () async {
    SharedPreferences.setMockInitialValues({
      'chat_blocked_users': ['ben'],
      'community_blocked_authors': ['Ben', 'Weg'],
    });
    final sent = <String>[];
    final s = _service((r) async {
      if (r.method == 'GET') {
        return _json({
          'blocks': [_ben]
        });
      }
      final name = (jsonDecode(r.body) as Map)['name'] as String;
      sent.add(name);
      return name == 'weg'
          ? _json({'error': 'Diese Person gibt es nicht mehr.'}, 409)
          : _json({
              'blocks': [_ben]
            });
    });
    await s.load();
    expect(sent.toSet(), {'ben', 'weg'});
    expect(s.people.single.name, 'Ben');
    expect(s.isBlockedSync('weg'), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('chat_blocked_users'), isNull);
    expect(prefs.getStringList('community_blocked_authors'), isNull);
  });

  test('without a connection the old list still filters and stays', () async {
    SharedPreferences.setMockInitialValues({
      'chat_blocked_users': ['ben'],
    });
    final s = _service((_) async => throw http.ClientException('offline'));
    await s.load();
    expect(s.isBlockedSync('Ben'), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('chat_blocked_users'), ['ben']);
    expect(await s.block(name: 'Clara'), contains('Verbindung'));
    expect(s.isBlockedSync('Clara'), isFalse);
  });

  test('messages are filtered by name, profile and sign-in', () async {
    SharedPreferences.setMockInitialValues({});
    final s = _service((_) async => _json({
          'blocks': [
            _ben,
            {'id': 'x', 'name': 'Mitglied'}
          ]
        }));
    expect(await s.block(id: _ben['id'], name: 'Ben'), isNull);
    final left = s.filterMessages([
      {'username': 'BEN', 'user_id': 'a'},
      {'username': 'Neuer Name', 'user_id': _ben['uid']},
      {'username': 'Mitglied', 'user_id': 'b'},
      {'username': 'Anna', 'user_id': 'c'},
    ]);
    expect([for (final m in left) m['username']], ['Mitglied', 'Anna']);
  });

  test('the copy on the phone belongs to one account', () async {
    SharedPreferences.setMockInitialValues({});
    final first = _service((_) async => _json({
          'blocks': [_ben]
        }));
    await first.load();
    final other = _service((_) async => throw http.ClientException('offline'),
        account: 'other');
    await other.load();
    expect(other.people, isEmpty);
    final again = _service((_) async => throw http.ClientException('offline'));
    await again.load();
    expect(again.people.single.name, 'Ben');
  });

  test('a refusal comes back in words', () async {
    SharedPreferences.setMockInitialValues({});
    final s = _service((_) async =>
        _json({'error': 'Dich selbst kannst du nicht blockieren.'}, 409));
    expect(await s.block(name: 'Ich'), contains('Dich selbst'));
  });
}
