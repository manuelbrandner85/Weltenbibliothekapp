// Two accounts become one: who stays, what is offered, nothing by accident.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart';
import 'package:weltenbibliothek/services/admin_api_client.dart';
import 'package:weltenbibliothek/services/world_admin_service.dart';

WorldUser _u(String id, String name, {String created = '', String? seen}) =>
    WorldUser(
        profileId: id,
        userId: id,
        username: 'u$id',
        role: 'user',
        displayName: name,
        createdAt: created,
        lastSeenAt: seen);

void main() {
  test('the account used last stays, else the newer one', () {
    final a = _u('1', 'A', created: '2026-01-01', seen: '2026-12-01');
    final b = _u('2', 'A', created: '2026-11-01', seen: '2026-11-02');
    expect(staysOver(a, b), isTrue);
    expect(staysOver(b, a), isFalse);
    expect(
        staysOver(_u('3', 'A', created: '2026-12-01'),
            _u('4', 'A', created: '2026-01-01')),
        isTrue);
  });

  test('offers the same name first, a search finds others, never itself', () {
    final me = _u('1', 'Lena');
    final all = [me, _u('2', ' lena '), _u('3', 'Tom')];
    expect(mergeChoices(me, all, '').map((u) => u.profileId), ['2']);
    expect(mergeChoices(me, all, 'tom').map((u) => u.profileId), ['3']);
    expect(mergeChoices(me, all, 'u1'), isEmpty);
  });

  testWidgets('preview first, merging only after the tick', (tester) async {
    tester.view.physicalSize = const Size(1080, 2800);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final calls = <(String, String, bool)>[];
    await tester.pumpWidget(MaterialApp(home: adminMergePreview((
        {required oldId, required newId, required commit}) async {
      calls.add((oldId, newId, commit));
      if (oldId == '2') {
        throw AdminApiException(
            statusCode: 409,
            bodySnippet: '{"error":"Eines der beiden Konten ist gesperrt."}',
            path: '',
            method: 'POST');
      }
      return {
        'old': {'points': 500},
        'new': {'points': 80},
        'points_total': 540,
        'groups': [
          {'label': 'Chat-Nachrichten', 'count': 3}
        ],
      };
    })));
    await tester.tap(find.text('Lena'));
    await tester.pumpAndSettle();
    expect(calls, [('1', '2', false)]);
    expect(find.text('540'), findsOneWidget);

    // Not ticked: the button does nothing.
    await tester.tap(find.text('Zusammenführen'));
    await tester.pumpAndSettle();
    expect(calls.length, 1);

    // Swapped: refused by the server, the reason is shown, no tick possible.
    await tester.tap(find.text('Tauschen'));
    await tester.pumpAndSettle();
    expect(calls.last, ('2', '1', false));
    expect(find.text('Eines der beiden Konten ist gesperrt.'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);

    await tester.tap(find.text('Tauschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zusammenführen'));
    await tester.pump();
    expect(calls.last, ('1', '2', true));
  });
}
