import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/services/letzter_stand.dart';
import 'package:weltenbibliothek/services/server_status.dart';

final _oeffentlich =
    Uri.parse('https://x.supabase.co/rest/v1/articles?select=id');
final _privat = Uri.parse('https://x.supabase.co/rest/v1/chat_messages');

void main() {
  late Directory d;
  setUp(() async {
    ServerStatus.reset();
    d = await Directory.systemTemp.createTemp('stand');
    LetzterStand.ordner = d;
  });
  tearDown(() async {
    LetzterStand.ordner = null;
    await d.delete(recursive: true);
  });

  ServerStatusClient client(Future<http.Response> Function() a) =>
      ServerStatusClient(MockClient((_) => a()));

  Future<void> gemerkt() async {
    // Finished files have no dot in their name, half written ones do.
    bool fertig() => d
        .listSync()
        .any((f) => !f.path.split(Platform.pathSeparator).last.contains('.'));
    for (var i = 0; i < 100 && !fertig(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }

  test('the last answer is there without internet', () async {
    final r = await client(() async => http.Response('[{"id":1}]', 200))
        .get(_oeffentlich);
    expect(r.body, '[{"id":1}]');
    await gemerkt();
    final weg = client(() async => throw http.ClientException('weg'));
    expect((await weg.get(_oeffentlich)).body, '[{"id":1}]');
    expect(ServerStatus.failing, isTrue);
    final kaputt = client(() async => http.Response('', 503));
    expect((await kaputt.get(_oeffentlich)).body, '[{"id":1}]');
  });

  test('nothing personal is kept', () async {
    await client(() async => http.Response('[{"message":"hallo"}]', 200))
        .get(_privat);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(d.listSync(), isEmpty);
    final weg = client(() async => throw http.ClientException('weg'));
    await expectLater(weg.get(_privat), throwsA(isA<http.ClientException>()));
  });

  test('a page can ask for the kept answer only', () async {
    var gefragt = 0;
    final c = client(() async {
      gefragt++;
      return http.Response('[2]', 200);
    });
    expect(await LetzterStand.sofort(() => c.get(_oeffentlich)), isNull);
    expect(gefragt, 0);
    await c.get(_oeffentlich);
    await gemerkt();
    final r = await LetzterStand.sofort(() => c.get(_oeffentlich));
    expect(r?.body, '[2]');
    expect(gefragt, 1);
  });
}
