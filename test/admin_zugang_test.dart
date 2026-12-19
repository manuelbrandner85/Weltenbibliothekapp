// Rules for the admin entry points: badge sum and cap, last used area with
// fallback, and who counts as "Inhaber".
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/screens/shared/world_admin_dashboard.dart'
    show adminSectionAllowed, adminGroupAllowed;
import 'package:weltenbibliothek/services/admin_access.dart';

void main() {
  group('open work badge', () {
    test('sums reports, name requests and videos', () {
      expect(
          adminOpenWork(
              openReports: 3, pendingUsernameRequests: 1, pendingVideos: 4),
          8);
    });

    test('negative numbers count as zero', () {
      expect(adminOpenWork(openReports: -2, pendingVideos: 5), 5);
    });

    test('hidden at zero, capped at 99+', () {
      expect(adminBadgeLabel(0), isNull);
      expect(adminBadgeLabel(-1), isNull);
      expect(adminBadgeLabel(1), '1');
      expect(adminBadgeLabel(99), '99');
      expect(adminBadgeLabel(100), '99+');
      expect(adminBadgeLabel(5000), '99+');
    });

    test('loads again only after two minutes', () {
      final t = DateTime(2026, 12, 19, 12);
      expect(adminCountsStale(null, t), isTrue);
      expect(adminCountsStale(t, t.add(const Duration(seconds: 119))), isFalse);
      expect(adminCountsStale(t, t.add(const Duration(minutes: 2))), isTrue);
    });
  });

  group('last used area', () {
    bool sec(String k) => k == 'reports' || k == 'users';
    bool grp(String g) => g == 'system';

    test('allowed section and group are kept', () {
      expect(
          resolveLastAdminTarget('reports',
              sectionAllowed: sec, groupAllowed: grp),
          'reports');
      expect(
          resolveLastAdminTarget('g:system',
              sectionAllowed: sec, groupAllowed: grp),
          'g:system');
    });

    test('unknown, empty or forbidden falls back to the start page', () {
      for (final v in [null, '', '  ', 'flags', 'g:', 'g:live']) {
        expect(
            resolveLastAdminTarget(v, sectionAllowed: sec, groupAllowed: grp),
            isNull,
            reason: 'value $v');
      }
    });

    test('real registry respects the role', () {
      expect(adminSectionAllowed('reports', 'root_admin'), isTrue);
      expect(adminSectionAllowed('does_not_exist', 'root_admin'), isFalse);
      // A normal user may open nothing.
      expect(adminSectionAllowed('reports', 'user'), isFalse);
      expect(adminGroupAllowed('system', 'user'), isFalse);
      expect(adminGroupAllowed('system', 'root_admin'), isTrue);
      expect(adminGroupAllowed('nope', 'root_admin'), isFalse);
      // Moderators reach the video list through its twin section.
      expect(
          adminSectionAllowed('videos', 'moderator') ||
              adminSectionAllowed('content', 'moderator'),
          isTrue);
    });
  });

  group('Inhaber', () {
    tearDown(AdminOwnerRegistry.clear);

    test('only root_admin is the owner', () {
      expect(isAdminOwner('root_admin'), isTrue);
      expect(isAdminOwner('root-admin'), isTrue);
      for (final r in ['admin', 'moderator', 'content_editor', 'user', null]) {
        expect(isAdminOwner(r), isFalse, reason: 'role $r');
      }
    });

    test('header line names the role', () {
      expect(adminSignedInLine('Bibliothekar', 'root_admin'),
          'Angemeldet als Bibliothekar · Root-Admin (Inhaber)');
      expect(adminSignedInLine('mara', 'admin'), 'Angemeldet als mara · Admin');
      expect(adminSignedInLine('', 'moderator'), 'Angemeldet · Moderation');
      expect(
          adminSignedInLine(null, 'content_editor'), 'Angemeldet · Redaktion');
    });

    test('registry keeps only root_admin accounts, exact names', () {
      AdminOwnerRegistry.note(
          username: 'Chef', userId: 'u1', role: 'root_admin');
      AdminOwnerRegistry.note(username: 'Helfer', userId: 'u2', role: 'admin');
      expect(AdminOwnerRegistry.isOwnerName('Chef'), isTrue);
      expect(AdminOwnerRegistry.isOwnerName('chef'), isFalse);
      expect(AdminOwnerRegistry.isOwnerName('Helfer'), isFalse);
      expect(AdminOwnerRegistry.isOwnerId('u1'), isTrue);
      expect(AdminOwnerRegistry.isOwnerId('u2'), isFalse);
      expect(AdminOwnerRegistry.isOwnerName(''), isFalse);
    });
  });
}
