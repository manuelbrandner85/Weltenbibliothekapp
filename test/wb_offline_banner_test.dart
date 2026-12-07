import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/utils/wb_error_text.dart';
import 'package:weltenbibliothek/widgets/wb_empty_text.dart';
import 'package:weltenbibliothek/widgets/wb_offline_banner.dart';

void main() {
  testWidgets('banner follows the network and ignores short gaps',
      (tester) async {
    final net = StreamController<bool>();
    addTearDown(net.close);
    await tester.pumpWidget(MaterialApp(
      builder: (_, child) => WBOfflineBanner(online: net.stream, child: child!),
      home: const Column(children: [
        Text('Inhalt'),
        WBEmptyText('Noch keine Kristalle'),
      ]),
    ));
    final strip = find.textContaining('Kein Internet');

    net.add(false);
    await tester.pump(const Duration(seconds: 1));
    net.add(true);
    await tester.pump(const Duration(seconds: 3));
    expect(strip, findsNothing);
    expect(find.text('Noch keine Kristalle'), findsOneWidget);

    net.add(false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(strip, findsOneWidget);
    expect(find.text('Inhalt'), findsOneWidget);
    expect(find.text('Ohne Internet nicht verfügbar'), findsOneWidget);
    expect(find.text('Noch keine Kristalle'), findsNothing);

    net.add(true);
    await tester.pumpAndSettle();
    expect(strip, findsNothing);
    expect(find.textContaining('Bitte neu laden'), findsOneWidget);
  });

  test('error texts never show the raw exception', () {
    expect(wbErrorText(Exception('SocketException: errno = 7')),
        contains('Internet'));
    expect(wbErrorText(TimeoutException('x')), contains('antwortet'));
    expect(wbErrorText(Exception('PGRST 42P01')),
        'Bitte versuche es noch einmal.');
  });
}
