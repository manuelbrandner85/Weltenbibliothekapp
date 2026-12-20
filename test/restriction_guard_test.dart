import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/restriction_guard.dart';
import 'package:weltenbibliothek/utils/wb_error_text.dart';
import 'package:weltenbibliothek/widgets/restriction_gate.dart';

void _set(Map<String, dynamic> data) =>
    RestrictionGuard.instance.apply(parseRestrictions(data));

Map<String, dynamic> _row(String scope,
        {String reason = 'Beleidigung', DateTime? until}) =>
    {
      'scope': scope,
      'reason': reason,
      'is_permanent': until == null,
      'expires_at': until?.toUtc().toIso8601String(),
    };

void main() {
  tearDown(() => RestrictionGuard.instance.apply(const {}));

  test('an area with end date opens again on its own', () {
    final guard = RestrictionGuard.instance;
    _set({
      'scopes': ['chat', 'comment'],
      'restrictions': [
        _row('chat', until: DateTime.now().add(const Duration(hours: 1))),
        _row('comment',
            until: DateTime.now().subtract(const Duration(hours: 1))),
      ],
    });
    expect(guard.isRestricted('chat'), isTrue);
    expect(guard.isRestricted('comment'), isFalse);
    expect(guard.isRestricted('livestream'), isFalse);
    expect(guard.scopes, {'chat'});
  });

  test('a full block closes every area, also without details', () {
    _set({
      'scopes': ['all']
    });
    for (final s in ['chat', 'livestream', 'spirit_tools', 'create_pins']) {
      expect(RestrictionGuard.instance.isRestricted(s), isTrue, reason: s);
    }
  });

  test('broken answers close nothing', () {
    expect(parseRestrictions(const {}), isEmpty);
    expect(
        parseRestrictions(const {'scopes': 'x', 'restrictions': 4}), isEmpty);
  });

  test('private calls belong to the direct messages', () {
    expect(liveArea('call_abc'), 'direct_messages');
    expect(liveArea('wb-energie-live'), 'livestream');
    expect(liveArea(null), 'livestream');
  });

  test('the refusal of the database becomes a clear sentence', () {
    expect(
        wbErrorText(Exception('Dieser Bereich ist gerade für dich gesperrt.')),
        contains('gesperrt'));
  });

  testWidgets('an open page closes as soon as the block arrives',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: RestrictionGate(scope: 'chat', page: true, child: Text('Inhalt')),
    ));
    expect(find.text('Inhalt'), findsOneWidget);
    _set({
      'restrictions': [_row('chat')]
    });
    await tester.pump();
    expect(find.text('Inhalt'), findsNothing);
    expect(find.text('Chat gesperrt'), findsOneWidget);
    expect(find.text('Grund: Beleidigung'), findsOneWidget);
    RestrictionGuard.instance.apply(const {});
    await tester.pump();
    expect(find.text('Inhalt'), findsOneWidget);
  });

  testWidgets('a full block covers the app and lets write an objection',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      builder: (_, child) => AccountBlockCover(child: child!),
      home: Scaffold(
          body:
              TextButton(onPressed: () => taps++, child: const Text('Weiter'))),
    ));
    await tester.tap(find.text('Weiter'));
    expect(taps, 1);
    _set({
      'restrictions': [_row('all')]
    });
    await tester.pumpAndSettle();
    expect(find.text('Dein Konto ist gesperrt'), findsOneWidget);
    await tester.tap(find.text('Weiter'), warnIfMissed: false);
    expect(taps, 1);
    await tester.tap(find.text('Einspruch schreiben'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Bitte prüfen');
    expect(find.text('Einspruch senden'), findsOneWidget);
  });
}
