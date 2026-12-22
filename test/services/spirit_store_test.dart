import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/services/spirit_store.dart';

class _Server implements SpiritRemote {
  @override
  String? userId;
  bool online = true;
  String? refuse;
  final rows = <String, Map<String, dynamic>>{};

  void _check() {
    if (!online) throw Exception('offline');
  }

  @override
  Future<List<Map<String, dynamic>>> fetch(String table, String userId) async {
    _check();
    return [
      for (final r in rows.values)
        if (r['user_id'] == userId) {...r},
    ];
  }

  @override
  Future<void> insert(String table, Map<String, dynamic> row) async {
    _check();
    if (row['name'] == refuse) {
      throw const PostgrestException(message: 'refused');
    }
    rows.putIfAbsent(row['id'] as String, () => {...row});
  }

  @override
  Future<void> update(String table, Map<String, dynamic> row) async {
    _check();
    rows[row['id'] as String] = {...row};
  }

  @override
  Future<void> delete(String table, String id) async {
    _check();
    if (rows[id]?['user_id'] == userId) rows.remove(id);
  }
}

/// Keeps JSON, like the real box after a restart.
class _Box implements SpiritBox {
  final _data = <String, String>{};

  @override
  dynamic read(String table) =>
      _data[table] == null ? null : jsonDecode(_data[table]!);

  @override
  Future<void> write(String table, dynamic value) async =>
      _data[table] = jsonEncode(value);
}

void main() {
  late _Server server;
  late _Box box;
  SpiritStore open() => SpiritStore('ancestors', remote: server, box: box);
  Future<List<Object?>> names(SpiritStore s) async =>
      [for (final r in await s.rows()) r['name']];

  setUp(() {
    server = _Server();
    box = _Box();
  });

  test('without login entries stay on the device and go up after login',
      () async {
    await open().insert({'name': 'Oma'});
    final again = open();
    expect(await names(again), ['Oma']);
    expect(server.rows, isEmpty);

    server.userId = 'a';
    expect(await names(again), ['Oma']);
    expect(server.rows.values.single['user_id'], 'a');
  });

  test('offline edit and delete reach the server later', () async {
    server.userId = 'a';
    final s = open();
    final one = await s.insert({'name': 'eins'});
    final two = await s.insert({'name': 'zwei'});
    await s.sync();
    await s.rows();

    server.online = false;
    await s.update(one['id'] as String, {'name': 'neu'});
    await s.delete(two['id'] as String);
    expect(await names(s), ['neu']);

    server.online = true;
    final again = open();
    expect(await names(again), ['neu']);
    expect([for (final r in server.rows.values) r['name']], ['neu']);
  });

  test('another account does not see the entries', () async {
    server.userId = 'a';
    final s = open();
    await s.insert({'name': 'privat'});
    await s.rows();
    server.userId = 'b';
    expect(await names(s), isEmpty);
    server.userId = null;
    expect(await names(s), isEmpty);
    server.userId = 'a';
    expect(await names(s), ['privat']);
  });

  test('an entry for this device only is never uploaded', () async {
    server.userId = 'a';
    final s = open();
    await s.insert({'name': 'Freund'}, onlyHere: true);
    await s.rows();
    expect(await names(s), ['Freund']);
    expect(server.rows, isEmpty);
    // The diary reads this mark, so a note to the entry stays here too.
    final rows = await s.rows();
    expect(SpiritStore.nurHier(rows.single), isTrue);
    await s.insert({'name': 'Konto'});
    expect(
        (await s.rows()).where(SpiritStore.nurHier).map((r) => r['name']),
        ['Freund']);
  });

  test('a refused entry stays and does not hold up the others', () async {
    server
      ..userId = 'a'
      ..refuse = 'kaputt';
    final s = open();
    await s.insert({'name': 'kaputt'});
    await s.insert({'name': 'gut'});
    await s.rows();
    expect(await names(s), unorderedEquals(['kaputt', 'gut']));
    expect([for (final r in server.rows.values) r['name']], ['gut']);
  });
}
