import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show updatePeoplePreview;

Map<String, dynamic> _p(String name, String state) => {
      'name': name,
      'state': state,
      'version': state == 'silent' ? null : '5.81.0',
      'since': '2026-12-20T10:00:00Z',
      'seenAt': '2026-12-20T10:00:00Z',
    };

Future<void> _show(
    WidgetTester tester, Future<Map<String, dynamic>> Function() loader) async {
  tester.view.physicalSize = const Size(1080, 4000);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
        body: SingleChildScrollView(child: updatePeoplePreview(loader))),
  ));
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('counts against the newest update and filters', (tester) async {
    await _show(
        tester,
        () async => {
              'newest': {'publishedAt': '2026-12-20T09:00:00Z'},
              'counts': {'updated': 1, 'received': 1, 'older': 0, 'silent': 1},
              'unnamed': {'updated': 1, 'received': 0, 'older': 0},
              'people': [
                _p('Anna', 'received'),
                _p('Ben', 'silent'),
                _p('Clara', 'updated'),
              ],
            });
    expect(find.text('1 von 3 haben es aktiv'), findsOneWidget);
    expect(find.text('Noch nicht erhalten'), findsNothing);
    expect(find.textContaining('App neu öffnen fehlt'), findsOneWidget);
    expect(find.textContaining('1 Gerät ohne Namen'), findsOneWidget);
    await tester.tap(find.text('Aktualisiert'));
    await tester.pump();
    expect(find.text('Clara'), findsOneWidget);
    expect(find.text('Anna'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an error is said, the list does not pretend', (tester) async {
    await _show(tester, () async => throw Exception('offline'));
    expect(find.textContaining('gerade nicht ladbar'), findsOneWidget);
    expect(find.textContaining('haben es aktiv'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
