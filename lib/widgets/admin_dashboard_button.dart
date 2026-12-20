/// ADMIN ENTRY POINTS
///
/// Small crown button that opens the admin area. Used in the title bar of
/// all four worlds, at the top of the start page and (as a list row) in the
/// profile settings. Visible only for staff roles.
///
/// Colour by role:
///   - Root-Admin     -> gold
///   - Admin          -> blue
///   - Moderator      -> green
///   - Content-Editor -> purple
///
/// Tap opens the admin start page. Long press opens the last used admin
/// section (falls back to the start page). The badge shows open work:
/// reports + name requests + videos waiting (see AdminWorkCounter).
library;

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../core/constants/roles.dart';
import '../features/admin/state/admin_state.dart';
import '../screens/shared/world_admin_dashboard.dart';
import '../services/admin_access.dart';
import '../services/admin_work_counter.dart';
import '../services/haptic_service.dart';
import '../services/storage_service.dart';
import 'wb/wb_emoji_icon.dart';

/// Where the crown sits: in a title bar, or on the start page.
enum AdminCrownStyle { appBar, portal }

/// Colours per role. Plain class, no record types.
class AdminRoleColors {
  final Color accent;
  final Color bright;
  const AdminRoleColors(this.accent, this.bright);

  static AdminRoleColors of(String? role) {
    if (AppRoles.isRootAdmin(role)) {
      return const AdminRoleColors(Color(0xFFEBBE3A), Color(0xFFFFDE66));
    }
    if (role == AppRoles.contentEditor) {
      return const AdminRoleColors(Color(0xFF9E38FF), Color(0xFFBB85FF));
    }
    if (role == AppRoles.moderator) {
      return const AdminRoleColors(Color(0xFF22C55E), Color(0xFF55E089));
    }
    return const AdminRoleColors(Color(0xFF1970FF), Color(0xFF6395FF));
  }
}

/// Opens the admin area. [lastUsed] = long press: open the last used section
/// (the dashboard checks the role and falls back to its start page).
Future<void> openAdminArea(
  BuildContext context, {
  required String world,
  bool lastUsed = false,
}) async {
  String? target;
  var showHint = false;
  try {
    final prefs = await SharedPreferences.getInstance();
    target = prefs.getString(kAdminLastTargetKey);
    if (!lastUsed &&
        target != null &&
        !(prefs.getBool(kAdminLongPressHintKey) ?? false)) {
      showHint = true;
      await prefs.setBool(kAdminLongPressHintKey, true);
    }
  } catch (e) {
    if (kDebugMode) debugPrint('admin entry: prefs unavailable -> $e');
  }
  if (!context.mounted) return;
  if (lastUsed) {
    HapticService.mediumImpact();
  } else {
    HapticService.selectionClick();
  }
  if (showHint) {
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      const SnackBar(
        content: Text(kAdminLongPressHint),
        duration: Duration(seconds: 4),
      ),
    );
  }
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => WorldAdminDashboard(
        world: world,
        initialTarget: lastUsed ? target : null,
      ),
    ),
  );
}

/// Local fallback when adminStateProvider has not answered yet: cached
/// profile role, the web flag, and the known staff account names that
/// AdminStateNotifier maps as well. The server checks every action again.
class AdminLocalAccess {
  final bool isStaff;
  final String? role;
  final bool resolved;
  const AdminLocalAccess(
      {this.isStaff = false, this.role, this.resolved = false});

  static Future<AdminLocalAccess> resolve() async {
    try {
      final storage = StorageService();
      final mUser = storage.getMaterieProfile()?.username;
      final eUser = storage.getEnergieProfile()?.username;
      final mRole = storage.getMaterieProfile()?.role;
      final eRole = storage.getEnergieProfile()?.role;

      final usernameMatch = AppRoles.isRootAdminByUsername(mUser) ||
          AppRoles.isRootAdminByUsername(eUser) ||
          AppRoles.isContentEditorByUsername(mUser) ||
          AppRoles.isContentEditorByUsername(eUser);
      final roleMatch = AppRoles.isAdmin(mRole) || AppRoles.isAdmin(eRole);

      var webMatch = false;
      String? webRole;
      try {
        final prefs = await SharedPreferences.getInstance();
        webMatch = prefs.getBool('web_is_admin') ?? false;
        if (webMatch) webRole = prefs.getString('web_user_role');
      } catch (e) {
        if (kDebugMode) debugPrint('admin entry: silent catch -> $e');
      }

      String? role;
      if (mRole != null && mRole.isNotEmpty) role = mRole;
      if (role == null && eRole != null && eRole.isNotEmpty) role = eRole;
      if (role == null &&
          (AppRoles.isRootAdminByUsername(mUser) ||
              AppRoles.isRootAdminByUsername(eUser))) {
        role = AppRoles.rootAdmin;
      }
      if (role == null &&
          (AppRoles.isContentEditorByUsername(mUser) ||
              AppRoles.isContentEditorByUsername(eUser))) {
        role = AppRoles.contentEditor;
      }
      if (role == null && webMatch) role = webRole ?? AppRoles.admin;

      return AdminLocalAccess(
        isStaff: usernameMatch || roleMatch || webMatch,
        role: role,
        resolved: true,
      );
    } catch (_) {
      return const AdminLocalAccess(resolved: true);
    }
  }
}

/// Shared access state for the entry points: provider state (passed in or
/// read from the nearest ProviderScope) plus the local fallback.
mixin _AdminEntryAccess<T extends StatefulWidget> on State<T> {
  String get entryWorld;
  AdminState? get passedState;

  AdminLocalAccess _local = const AdminLocalAccess();
  AdminState? _provided;
  ProviderSubscription<AdminState>? _sub;
  bool _countRequested = false;

  @override
  void initState() {
    super.initState();
    AdminLocalAccess.resolve().then((v) {
      if (mounted) setState(() => _local = v);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (passedState != null || _sub != null) return;
    // Without a ProviderScope (e.g. a preview) only the fallback is used.
    try {
      final c = ProviderScope.containerOf(context, listen: false);
      _sub = c.listen<AdminState>(adminStateProvider(entryWorld), (_, next) {
        if (mounted) setState(() => _provided = next);
      });
      _provided = c.read(adminStateProvider(entryWorld));
    } catch (e) {
      if (kDebugMode) debugPrint('admin entry: no admin state -> $e');
    }
  }

  @override
  void dispose() {
    _sub?.close();
    super.dispose();
  }

  AdminState? get _state => passedState ?? _provided;

  String? get entryRole => _state?.role ?? _local.role;

  bool get entryHasAccess {
    final s = _state;
    final ok = AppRoles.canAccessAdminDashboard(entryRole) ||
        (s != null && (s.isAdmin || s.isRootAdmin || s.isModerator)) ||
        _local.isStaff;
    if (ok && !_countRequested) {
      _countRequested = true;
      AdminWorkCounter.instance.refresh(role: entryRole);
    }
    return ok;
  }
}

/// Crown button for the title bar of a world or the start page.
class AdminCrownButton extends StatefulWidget {
  const AdminCrownButton({
    super.key,
    required this.world,
    this.adminState,
    this.style = AdminCrownStyle.appBar,
  });

  /// World whose admin state is used (and passed to the dashboard).
  final String world;

  /// Admin state of the world screen; null = read it from the ProviderScope.
  final AdminState? adminState;
  final AdminCrownStyle style;

  @override
  State<AdminCrownButton> createState() => _AdminCrownButtonState();
}

class _AdminCrownButtonState extends State<AdminCrownButton>
    with _AdminEntryAccess<AdminCrownButton> {
  @override
  String get entryWorld => widget.world;

  @override
  AdminState? get passedState => widget.adminState;

  @override
  Widget build(BuildContext context) {
    if (!entryHasAccess) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: AdminWorkCounter.instance,
      builder: (context, _) => AdminCrownIcon(
        role: entryRole,
        count: AdminWorkCounter.instance.total,
        style: widget.style,
        onTap: () => openAdminArea(context, world: widget.world),
        onLongPress: () =>
            openAdminArea(context, world: widget.world, lastUsed: true),
      ),
    );
  }
}

/// The crown itself (no state, also used by the preview pictures).
class AdminCrownIcon extends StatelessWidget {
  const AdminCrownIcon({
    super.key,
    required this.role,
    required this.count,
    this.style = AdminCrownStyle.appBar,
    this.onTap,
    this.onLongPress,
  });

  final String? role;
  final int count;
  final AdminCrownStyle style;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = AdminRoleColors.of(role);
    final badge = adminBadgeLabel(count);
    final portal = style == AdminCrownStyle.portal;
    final face = AdminCrownFace(colors: colors, diameter: portal ? 38 : 36);
    return Semantics(
      button: true,
      label: badge == null
          ? 'Admin-Bereich öffnen'
          : 'Admin-Bereich öffnen, $badge offen',
      onLongPressHint: 'zuletzt genutzten Bereich öffnen',
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onTap,
          onLongPress: onLongPress,
          radius: 24,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                face,
                // Anchored on the left so "99+" grows away from the crown.
                if (badge != null)
                  Positioned(
                    top: portal ? 1 : 3,
                    left: 28,
                    child: _CountBadge(label: badge),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Real crown in a ring of the role colour.
class AdminCrownFace extends StatelessWidget {
  const AdminCrownFace({super.key, required this.colors, this.diameter = 36});
  final AdminRoleColors colors;
  final double diameter;

  @override
  Widget build(BuildContext context) => Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.accent.withValues(alpha: 0.16),
          border: Border.all(
              color: colors.bright.withValues(alpha: 0.75), width: 1.5),
        ),
        alignment: Alignment.center,
        child: WBEmojiIcon('👑', size: diameter * 0.72),
      );
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 18),
        height: 18,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFB3261E),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: const Color(0xFF0B0A08), width: 1.5),
        ),
        child: Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                height: 1.1,
                fontWeight: FontWeight.w700)),
      );
}

/// "Admin-Bereich" row for the profile settings. Only visible for staff.
class AdminProfileEntry extends StatefulWidget {
  const AdminProfileEntry({super.key, this.world = 'materie'});
  final String world;

  @override
  State<AdminProfileEntry> createState() => _AdminProfileEntryState();
}

class _AdminProfileEntryState extends State<AdminProfileEntry>
    with _AdminEntryAccess<AdminProfileEntry> {
  @override
  String get entryWorld => widget.world;

  @override
  AdminState? get passedState => null;

  @override
  Widget build(BuildContext context) {
    if (!entryHasAccess) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: AdminWorkCounter.instance,
      builder: (context, _) => AdminProfileRow(
        role: entryRole,
        count: AdminWorkCounter.instance.total,
        onTap: () => openAdminArea(context, world: widget.world),
        onLongPress: () =>
            openAdminArea(context, world: widget.world, lastUsed: true),
      ),
    );
  }
}

/// The profile row itself (no state, also used by the preview pictures).
class AdminProfileRow extends StatelessWidget {
  const AdminProfileRow({
    super.key,
    required this.role,
    required this.count,
    this.onTap,
    this.onLongPress,
  });

  final String? role;
  final int count;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = AdminRoleColors.of(role);
    final badge = adminBadgeLabel(count);
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF14110F),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.accent.withValues(alpha: 0.35)),
        ),
        // Own transparent Material so the ripple shows above the card.
        child: Material(
          type: MaterialType.transparency,
          child: ListTile(
            minVerticalPadding: 12,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            leading: AdminCrownFace(colors: colors, diameter: 40),
            title: const Text('Admin-Bereich',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
            subtitle: Text(
                '${adminRoleLabel(role)} · lange drücken: zuletzt genutzt',
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              if (badge != null) _CountBadge(label: badge),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: Colors.white54),
            ]),
            onTap: onTap,
            onLongPress: onLongPress,
          ),
        ),
      ),
    );
  }
}

// ── Preview pictures (screenshot tests only, no backend) ─────────────────

/// Start page top bar with the crown and an open-work badge.
Widget adminCrownPortalPreview({String role = 'root_admin', int count = 7}) {
  return Scaffold(
    backgroundColor: const Color(0xFF0B0A08),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Anno MMXXVI  ·  Vol. V',
                      style: TextStyle(fontSize: 12, color: Colors.white54)),
                  SizedBox(height: 4),
                  Text('Willkommen, Lena',
                      style: TextStyle(fontSize: 14, color: Colors.white70)),
                ],
              ),
            ),
            AdminCrownIcon(
                role: role, count: count, style: AdminCrownStyle.portal),
            Padding(
              padding: const EdgeInsets.all(5),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.10)),
                ),
                child:
                    const Icon(Icons.settings, size: 16, color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// World title bars with the crown in every role colour (and "99+").
Widget adminCrownWorldBarPreview() {
  Widget bar(String title, String role, int count) => Container(
        height: 56,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.only(left: 16, right: 8),
        color: const Color(0xFF15120F),
        child: Row(children: [
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w300)),
          ),
          const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.search_rounded, color: Color(0xFF6395FF)),
          ),
          AdminCrownIcon(role: role, count: count),
          const SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.settings_outlined, color: Colors.white),
          ),
        ]),
      );
  return Scaffold(
    backgroundColor: const Color(0xFF0B0A08),
    body: SafeArea(
      child: ListView(children: [
        bar('Materie', AppRoles.rootAdmin, 7),
        bar('Energie', AppRoles.admin, 0),
        bar('Vorhang', AppRoles.moderator, 3),
        bar('Ursprung', AppRoles.contentEditor, 120),
      ]),
    ),
  );
}

/// The "Admin-Bereich" row of the profile settings.
Widget adminProfileEntryPreview() {
  return Scaffold(
    backgroundColor: const Color(0xFF080706),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          AdminProfileRow(role: AppRoles.rootAdmin, count: 7),
          AdminProfileRow(role: AppRoles.moderator, count: 0),
        ],
      ),
    ),
  );
}
