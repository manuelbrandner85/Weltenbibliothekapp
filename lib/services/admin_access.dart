// Shared, side-effect free rules for the admin entry points: badge label,
// open-work sum, last used admin area and the "Inhaber" (owner) label.
// The owner is never identified by a fixed name: only role root_admin counts.
import '../core/constants/roles.dart';

/// SharedPreferences key: last opened admin target. A section key
/// ("reports") or a group key with prefix "g:" ("g:system").
const String kAdminLastTargetKey = 'admin_last_target';

/// SharedPreferences key: the long-press hint was shown once.
const String kAdminLongPressHintKey = 'admin_longpress_hint_shown';

/// Text of the one-time hint about the long press.
const String kAdminLongPressHint = 'Lange drücken: zuletzt genutzter Bereich';

/// Open work an admin should look at: open reports, waiting name requests,
/// videos waiting for approval and unanswered account requests. Negative inputs count as 0.
int adminOpenWork({
  int openReports = 0,
  int pendingUsernameRequests = 0,
  int pendingVideos = 0,
  int accountRequests = 0,
}) {
  int pos(int v) => v < 0 ? 0 : v;
  return pos(openReports) +
      pos(pendingUsernameRequests) +
      pos(pendingVideos) +
      pos(accountRequests);
}

/// Badge text for a count: null hides the badge (0 or less), above 99 the
/// badge shows "99+".
String? adminBadgeLabel(int count) {
  if (count <= 0) return null;
  if (count > 99) return '99+';
  return '$count';
}

/// True when a stored value is old enough to be loaded again.
bool adminCountsStale(DateTime? lastLoaded, DateTime now,
    {Duration maxAge = const Duration(minutes: 2)}) {
  if (lastLoaded == null) return true;
  return now.difference(lastLoaded) >= maxAge;
}

/// Decides where a long press opens. Returns the stored target when this role
/// may still open it, otherwise null (= admin start page).
String? resolveLastAdminTarget(
  String? stored, {
  required bool Function(String sectionKey) sectionAllowed,
  required bool Function(String groupKey) groupAllowed,
}) {
  final s = stored?.trim() ?? '';
  if (s.isEmpty) return null;
  if (s.startsWith('g:')) {
    final g = s.substring(2);
    if (g.isEmpty) return null;
    return groupAllowed(g) ? s : null;
  }
  return sectionAllowed(s) ? s : null;
}

/// The owner of the app is the account with role root_admin.
bool isAdminOwner(String? role) => AppRoles.isRootAdmin(role);

/// Role name for the admin header, in plain German.
String adminRoleLabel(String? role) {
  if (AppRoles.isRootAdmin(role)) return 'Root-Admin (Inhaber)';
  if (role == AppRoles.admin) return 'Admin';
  if (role == AppRoles.contentEditor) return 'Redaktion';
  if (role == AppRoles.moderator) return 'Moderation';
  return 'Mitarbeit';
}

/// "Angemeldet als <name> · <Rolle>" for the admin header.
String adminSignedInLine(String? username, String? role) {
  final name = username?.trim() ?? '';
  final label = adminRoleLabel(role);
  if (name.isEmpty) return 'Angemeldet · $label';
  return 'Angemeldet als $name · $label';
}

/// Owner accounts seen in this session (role root_admin). Lists that only
/// carry a name or an id (protocol, chat) use this to show the "Inhaber"
/// pill. Filled from the user list and from the signed-in admin.
class AdminOwnerRegistry {
  AdminOwnerRegistry._();

  static final Set<String> _names = <String>{};
  static final Set<String> _ids = <String>{};

  /// Remember an account when its role is root_admin.
  static void note({String? username, String? userId, String? role}) {
    if (!isAdminOwner(role)) return;
    final n = username?.trim() ?? '';
    final i = userId?.trim() ?? '';
    if (n.isNotEmpty) _names.add(n);
    if (i.isNotEmpty) _ids.add(i);
  }

  /// Exact match: names differing in case are other accounts.
  static bool isOwnerName(String? username) {
    final n = username?.trim() ?? '';
    return n.isNotEmpty && _names.contains(n);
  }

  static bool isOwnerId(String? userId) {
    final i = userId?.trim() ?? '';
    return i.isNotEmpty && _ids.contains(i);
  }

  /// Tests only.
  static void clear() {
    _names.clear();
    _ids.clear();
  }
}
