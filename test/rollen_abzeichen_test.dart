// Role badges in chat and live: mapping of profiles.role values, which
// identities can be looked up at all, and the batched lookup cache.
// No network: the fetcher is injected.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/role_lookup_service.dart';
import 'package:weltenbibliothek/widgets/wb/wb_role_badge.dart';

const owner = '11111111-2222-4333-8444-555555555555';
const admin = '22222222-3333-4444-8555-666666666666';
const member = '33333333-4444-4555-8666-777777777777';

void main() {
  group('wbRoleOf', () {
    test('maps every staff role, whatever the spelling', () {
      expect(wbRoleOf('root_admin'), WbRole.root);
      expect(wbRoleOf('root-admin'), WbRole.root);
      expect(wbRoleOf(' Root_Admin '), WbRole.root);
      expect(wbRoleOf('Root Admin'), WbRole.root);
      expect(wbRoleOf('root - admin'), WbRole.root);
      expect(wbRoleOf('Admin'), WbRole.admin);
      expect(wbRoleOf('moderator'), WbRole.moderator);
      expect(wbRoleOf('MODERATOR\n'), WbRole.moderator);
      expect(wbRoleOf('content_editor'), WbRole.editor);
      expect(wbRoleOf('content-editor'), WbRole.editor);
      expect(wbRoleOf('Content Editor'), WbRole.editor);
    });

    test('canonical spelling matches worker and database guard', () {
      expect(wbCanonicalRole(' Root-Admin '), 'root_admin');
      expect(wbCanonicalRole('content  editor'), 'content_editor');
      expect(wbCanonicalRole(null), '');
    });

    test('non-canonical aliases get no badge (server would still guard them)',
        () {
      for (final r in ['administrator', 'mod', 'editor', 'rootadmin', 'root']) {
        expect(wbRoleOf(r), isNull, reason: r);
      }
    });

    test('members, empty and unknown values get no badge', () {
      for (final r in [null, '', '   ', 'user', 'system', 'guest', 'owner']) {
        expect(wbRoleOf(r), isNull, reason: '$r');
        expect(wbRoleLookOf(r), isNull, reason: '$r');
      }
    });

    test('looks: crown gold for the owner, distinct for each role', () {
      final root = wbRoleLookOf('root_admin')!;
      expect(root.emoji, '👑');
      expect(root.label, 'Inhaber');
      expect(root.art, 'cab_crown');
      expect(wbRoleLookOf('admin')!.label, 'Admin');
      expect(wbRoleLookOf('moderator')!.label, 'Moderator');
      expect(wbRoleLookOf('content_editor')!.label, 'Redaktion');
      final colors = wbRoleLooks.values.map((l) => l.color).toSet();
      final arts = wbRoleLooks.values.map((l) => l.art).toSet();
      expect(colors.length, WbRole.values.length);
      expect(arts.length, WbRole.values.length);
    });
  });

  group('profileIdOf', () {
    test('accepts profile ids and signed-in LiveKit identities', () {
      expect(RoleLookupService.profileIdOf(owner), owner);
      expect(RoleLookupService.profileIdOf(owner.toUpperCase()), owner);
    });

    test('guests, anonymous accounts, legacy ids and names cannot be mapped',
        () {
      for (final id in [
        null,
        '',
        'guest-0123456789abcdef',
        'anon-$owner',
        'user_1712345678_abc',
        'Weltenbibliothek',
        'u1',
      ]) {
        expect(RoleLookupService.profileIdOf(id), isNull, reason: '$id');
      }
    });
  });

  group('RoleLookupService', () {
    test('batches ids of one frame into one query and caches them', () async {
      final calls = <List<String>>[];
      final svc = RoleLookupService(fetcher: (ids) async {
        calls.add(List.of(ids));
        return {owner: 'root_admin', admin: 'admin'};
      });
      expect(svc.roleOf(owner), isNull);
      expect(svc.roleOf(admin), isNull);
      expect(svc.roleOf(member), isNull);
      expect(svc.roleOf(owner), isNull); // asked twice, queued once
      await svc.flush();
      expect(calls, hasLength(1));
      expect(calls.single.toSet(), {owner, admin, member});
      expect(svc.roleOf(owner), 'root_admin');
      expect(svc.roleOf(admin), 'admin');
      expect(svc.roleOf(member), isNull);
      await svc.flush();
      expect(calls, hasLength(1), reason: 'members are cached as "no role"');
    });

    test('never asks for ids that are no profile id', () async {
      var asked = 0;
      final svc = RoleLookupService(fetcher: (ids) async {
        asked++;
        return {};
      });
      svc.roleOf('guest-abc');
      svc.roleOf('anon-$owner');
      svc.roleOf('Weltenbibliothek');
      await svc.flush();
      expect(asked, 0);
    });

    test('asks again after ten minutes', () async {
      var now = DateTime(2026, 12, 19, 12);
      var role = 'moderator';
      var asked = 0;
      final svc = RoleLookupService(
        clock: () => now,
        fetcher: (ids) async {
          asked++;
          return {owner: role};
        },
      );
      svc.roleOf(owner);
      await svc.flush();
      expect(svc.roleOf(owner), 'moderator');
      now = now.add(const Duration(minutes: 9));
      expect(svc.roleOf(owner), 'moderator');
      await svc.flush();
      expect(asked, 1);
      role = 'user';
      now = now.add(const Duration(minutes: 2));
      // Stale value until the new answer arrives, then the demotion shows.
      expect(svc.roleOf(owner), 'moderator');
      await svc.flush();
      expect(asked, 2);
      expect(svc.roleOf(owner), 'user');
      expect(wbRoleOf(svc.roleOf(owner)), isNull);
    });

    test('a failed lookup shows no badge and waits before retrying', () async {
      var now = DateTime(2026, 12, 19, 12);
      var fail = true;
      var asked = 0;
      final svc = RoleLookupService(
        clock: () => now,
        fetcher: (ids) async {
          asked++;
          if (fail) throw Exception('offline');
          return {owner: 'root_admin'};
        },
      );
      svc.roleOf(owner);
      await svc.flush();
      expect(svc.roleOf(owner), isNull);
      await svc.flush();
      expect(asked, 1, reason: 'no retry within a minute');
      fail = false;
      now = now.add(const Duration(minutes: 2));
      svc.roleOf(owner);
      await svc.flush();
      expect(asked, 2);
      expect(svc.roleOf(owner), 'root_admin');
    });

    test('splits large lists into several queries', () async {
      final sizes = <int>[];
      final svc = RoleLookupService(fetcher: (ids) async {
        sizes.add(ids.length);
        return {};
      });
      for (var i = 0; i < 200; i++) {
        svc.roleOf('00000000-0000-4000-8000-${i.toString().padLeft(12, '0')}');
      }
      await svc.flush();
      expect(sizes, [80, 80, 40]);
    });

    test('seed fills the cache without a query and notifies', () async {
      var asked = 0;
      var notified = 0;
      final svc = RoleLookupService(fetcher: (ids) async {
        asked++;
        return {};
      })
        ..addListener(() => notified++);
      svc.seed({owner: 'root_admin', 'not-an-id': 'admin'});
      expect(notified, 1);
      expect(svc.roleOf(owner), 'root_admin');
      await svc.flush();
      expect(asked, 0);
    });
  });

  group('badge widgets', () {
    testWidgets('WbRoleBadge shows label and role for screen readers',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: Column(children: [
            WbRoleBadge(role: 'root-admin'),
            WbRoleBadge(role: 'Admin', size: WbRoleBadgeSize.labelled),
            WbRoleBadge(role: 'user'),
          ]),
        ),
      ));
      await tester.pump();
      expect(find.text('Inhaber'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.bySemanticsLabel('Rolle: Inhaber · Root-Admin'),
          findsOneWidget);
    });

    testWidgets('WbUserRoleBadge appears once profiles answers',
        (tester) async {
      final svc = RoleLookupService(
          fetcher: (ids) async => {owner: 'moderator'});
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Column(children: [
            WbUserRoleBadge(identity: owner, service: svc),
            WbUserRoleBadge(identity: 'guest-1234567890', service: svc),
          ]),
        ),
      ));
      expect(find.text('Moderator'), findsNothing);
      await tester.runAsync(svc.flush);
      await tester.pump();
      expect(find.text('Moderator'), findsOneWidget);
    });
  });
}
