import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/core/constants/roles.dart';
import 'package:weltenbibliothek/services/moderation_actions.dart';
import 'package:weltenbibliothek/services/my_role.dart';
import 'package:weltenbibliothek/services/role_lookup_service.dart';
import 'package:weltenbibliothek/widgets/moderation/moderation_sheet.dart';

const _lena = '4f5a6b7c-8d9e-4f0a-9b2c-3d4e5f607182';
const _boss = '0b7e1c52-6a43-4d2e-9f11-3c5d8a7e2b01';

class _Fake extends ModerationActions {
  _Fake({this.problem, this.blocks = const []});

  final String? problem;
  List<ActiveBlock> blocks;
  final List<String> calls = [];

  @override
  Future<List<ActiveBlock>> blocksOf(String accountId,
          {bool isProfileId = false}) async =>
      blocks;

  @override
  Future<String?> block(String accountId, List<String> scopes,
      {required int hours, required String reason}) async {
    calls.add('block $accountId ${scopes.join('+')} $hours $reason');
    return problem;
  }

  @override
  Future<String?> unblock(String accountId, String scope,
      {bool isProfileId = false}) async {
    calls.add('unblock $accountId $scope');
    blocks = const [];
    return problem;
  }
}

Future<void> _open(WidgetTester t, Widget child) async {
  t.view.physicalSize = const Size(1080, 3000);
  t.view.devicePixelRatio = 2.75;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  await t.pump();
}

void main() {
  setUp(() =>
      RoleLookupService.instance.seed({_lena: 'user', _boss: 'root_admin'}));

  test('who may act on whom', () {
    expect(AppRoles.mayActOn('root_admin', 'admin'), isTrue);
    expect(AppRoles.mayActOn('admin', 'root_admin'), isFalse);
    expect(AppRoles.mayActOn('admin', 'moderator'), isTrue);
    expect(AppRoles.mayActOn('moderator', 'admin'), isFalse);
    expect(AppRoles.mayActOn('moderator', 'moderator'), isFalse);
    expect(AppRoles.mayActOn('moderator', 'user'), isTrue);
    expect(AppRoles.mayActOn(null, 'user'), isTrue);
    expect(AppRoles.mayActOn(null, 'moderator'), isFalse);
  });

  test('a team role stays when the network answers member', () async {
    var answer = 'root_admin';
    final role = MyRole(resolve: () async => answer);
    var rang = 0;
    role.addListener(() => rang++);
    expect(role.isTeam, isFalse);
    await role.refresh();
    expect(role.isRoot, isTrue);
    answer = 'user';
    await role.refresh();
    expect(role.isRoot, isTrue);
    expect(rang, 1);
  });

  test('account ids: live guests lead to their account', () {
    expect(moderationAccountId(_lena), _lena);
    expect(moderationAccountId('anon-$_lena'), _lena);
    expect(moderationAccountId('user_lena'), 'user_lena');
    expect(moderationAccountId('materie_Lena'), isNull);
    expect(moderationAccountId(null), isNull);
  });

  test('expired blocks do not show', () {
    final now = DateTime.utc(2026, 12, 20);
    final list = ActiveBlock.parse({
      'restrictions': [
        {'scope': 'chat', 'is_permanent': true},
        {'scope': 'all', 'expires_at': '2026-12-19T00:00:00Z'},
        {'scope': 'livestream', 'expires_at': '2026-12-21T00:00:00Z'},
        'kaputt',
      ],
    }, now);
    expect([for (final b in list) b.scope], ['chat', 'livestream']);
    expect(list.first.until, isNull);
  });

  testWidgets('closing an area from the card', (t) async {
    final fake = _Fake();
    await _open(
        t,
        PersonModeration(
          role: 'moderator',
          person: const ModerationPerson(identity: _lena, name: 'Lena'),
          service: fake,
        ));
    await t.tap(find.text('Livestream'));
    await t.tap(find.text('7 Tage'));
    await t.enterText(find.byType(TextField), 'Beleidigung');
    await t.tap(find.widgetWithText(FilledButton, 'Sperren'));
    await t.pump();
    await t.pump();
    expect(fake.calls, ['block $_lena chat+livestream 168 Beleidigung']);
    expect(find.text('Lena ist gesperrt: Chat, Livestream.'), findsOneWidget);
  });

  testWidgets('the whole app asks first and shows a refusal', (t) async {
    final fake = _Fake(problem: 'Das geht bei dieser Person nicht.');
    await _open(
        t,
        PersonModeration(
          role: 'admin',
          person: const ModerationPerson(identity: _lena, name: 'Lena'),
          service: fake,
        ));
    await t.tap(find.text('Ganze App'));
    await t.pump();
    await t.tap(find.widgetWithText(FilledButton, 'Sperren'));
    await t.pumpAndSettle();
    expect(fake.calls, isEmpty);
    await t.tap(find.widgetWithText(FilledButton, 'Sperren').last);
    await t.pumpAndSettle();
    expect(fake.calls.single, startsWith('block $_lena all 24'));
    expect(find.text('Das geht bei dieser Person nicht.'), findsOneWidget);
  });

  testWidgets('opening an area again', (t) async {
    final fake = _Fake(blocks: const [ActiveBlock('chat')]);
    await _open(
        t,
        PersonModeration(
          role: 'root_admin',
          person: const ModerationPerson(identity: _lena, name: 'Lena'),
          service: fake,
        ));
    expect(find.text('Chat, dauerhaft'), findsOneWidget);
    await t.tap(find.text('Aufheben'));
    await t.pump();
    await t.pump();
    expect(fake.calls, ['unblock $_lena chat']);
    expect(find.text('Aufheben'), findsNothing);
  });

  testWidgets('nothing to press for a higher rank', (t) async {
    await _open(
        t,
        PersonModeration(
          role: 'moderator',
          person:
              const ModerationPerson(identity: _boss, name: 'Weltenbibliothek'),
          actions: [
            ModerationAction(icon: Icons.flag, title: 'Entfernen', run: () {}),
          ],
          service: _Fake(),
        ));
    expect(find.text('Entfernen'), findsNothing);
    expect(find.text('Sperren'), findsNothing);
    expect(find.textContaining('höheren Rang'), findsOneWidget);
  });

  testWidgets('a guest without account is only muted or removed', (t) async {
    await _open(
        t,
        PersonModeration(
          role: 'root_admin',
          person: const ModerationPerson(identity: 'gast-7', name: 'Gast'),
          service: _Fake(),
        ));
    expect(find.text('Sperren'), findsNothing);
    expect(find.textContaining('Gast ohne Konto'), findsOneWidget);
  });
}
