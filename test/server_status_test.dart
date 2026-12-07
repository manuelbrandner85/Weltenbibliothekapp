import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weltenbibliothek/services/server_status.dart';
import 'package:weltenbibliothek/widgets/wb_empty_text.dart';

final _ours = Uri.parse('https://x.supabase.co/rest/v1/list');

Future<void> _get(Uri url, Future<http.Response> Function() answer) =>
    http.runWithClient(
      () async {
        try {
          await http.get(url);
        } catch (_) {}
      },
      () => ServerStatusClient(MockClient((_) => answer())),
    );

void main() {
  setUp(ServerStatus.reset);
  tearDown(ServerStatus.reset);

  test('server errors, quota and broken connections count', () async {
    for (final code in [500, 503, 429]) {
      ServerStatus.reset();
      await _get(_ours, () async => http.Response('', code));
      expect(ServerStatus.failing, isTrue, reason: '$code');
    }
    ServerStatus.reset();
    await _get(_ours, () async => throw http.ClientException('gone'));
    expect(ServerStatus.failing, isTrue);
  });

  test('normal answers and other servers do not count', () async {
    await _get(_ours, () async => http.Response('[]', 200));
    await _get(_ours, () async => http.Response('', 404));
    await _get(
        Uri.parse('https://example.org/'), () async => http.Response('', 500));
    expect(ServerStatus.failing, isFalse);
  });

  test('the wrapped default client does not call itself', () {
    http.runWithClient(
      () => http.Client().close(),
      () => ServerStatusClient(http.Client()),
    );
  });

  testWidgets('an empty list names the outage', (tester) async {
    ServerStatus.report(ok: false);
    await tester.pumpWidget(
        const MaterialApp(home: WBEmptyText('Noch keine Kristalle')));
    expect(find.text('Gerade nicht erreichbar'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    ServerStatus.reset();
    await tester.pumpWidget(
        const MaterialApp(home: WBEmptyText('Noch keine Kristalle')));
    expect(find.text('Noch keine Kristalle'), findsOneWidget);
  });
}
