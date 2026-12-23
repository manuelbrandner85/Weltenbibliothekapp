import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/utils/start_dauer.dart';
import 'package:weltenbibliothek/widgets/loeschen.dart';
import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart'
    show kDebugMode, debugPrint, visibleForTesting;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show RealtimeChannel, PostgresChangeEvent, Supabase;
import 'package:youtube_player_flutter/youtube_player_flutter.dart'
    show
        YoutubePlayerController,
        YoutubePlayerFlags,
        YoutubePlayer,
        YoutubePlayerBuilder;

import '../../config/api_config.dart';
import '../../core/constants/roles.dart';
import '../../widgets/chat/chat_markdown_text.dart'; // W6: Modul-Vorschau
import '../../features/admin/state/admin_state.dart';
import '../../core/auth/admin_resolver.dart';
import '../../utils/suche.dart';
import '../../services/admin_api_client.dart';
import '../../services/admin_auth_service.dart';
import '../../services/admin_dashboard_api.dart';
import '../../services/moderation_actions.dart';
import '../../widgets/moderation/block_change_sheet.dart';
import '../../services/activity_heatmap_service.dart'; // 🔥 M2
import '../../services/admin_access.dart';
import '../../services/admin_work_counter.dart';
import '../../services/cloudflare_api_service.dart';
import '../../services/community_moderation.dart';
import '../../services/health_check_service.dart';
import '../../services/push_notification_helper.dart';
import '../../services/storage_service.dart';
import '../../services/godmode_service.dart';
import '../../widgets/werkstatt/werkstatt_auftrag_ansicht.dart';
import '../../services/supabase_service.dart';
import '../../services/world_admin_service.dart';
import '../../services/remote_switches.dart';
import '../../widgets/wb/wb_remote_notice.dart';
import '../../services/update_manifest.dart' show UpdateRollout;
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/community_safety.dart' show askRemoveReason;
import '../../widgets/responsive_web_container.dart';
import '../../services/unified_knowledge_service.dart';
import '../wissen/wissen_luecken_section.dart';
import '../wissen/wissen_ort.dart' show WissenArtikelScreen;
import 'admin/karten_admin_section.dart';
import 'admin/podcast_admin_section.dart';
import 'admin/tresor_admin_section.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../widgets/wb/wb_world_meta.dart';
import '../../utils/wb_network_image.dart';
import '../../widgets/wissen/artikel_bild.dart';
part 'world_admin_dashboard/admin_parts.dart';
part 'world_admin_dashboard/admin_previews.dart';
part 'world_admin_dashboard/audit_text.dart';
part 'world_admin_dashboard/lives_tab.dart';
part 'world_admin_dashboard/overview_tab.dart';
part 'world_admin_dashboard/users_tab.dart';
part 'world_admin_dashboard/chat_moderation_tab.dart';
part 'world_admin_dashboard/system_tab.dart';
part 'world_admin_dashboard/widgets.dart';
part 'world_admin_dashboard/merge_sheet.dart';
part 'world_admin_dashboard/notes_sheet.dart';
part 'world_admin_dashboard/moderation_sheet.dart';
part 'world_admin_dashboard/module_access_sheet.dart';
part 'world_admin_dashboard/moderation_queue_screen.dart';
part 'world_admin_dashboard/article_tab.dart';
part 'world_admin_dashboard/content_tabs.dart';
part 'world_admin_dashboard/spirit_module_tabs.dart';
part 'world_admin_dashboard/push_broadcast_tab.dart';
part 'world_admin_dashboard/audit_tabs.dart';
part 'world_admin_dashboard/requests_tabs.dart';
part 'world_admin_dashboard/user_detail_sheet.dart';
part 'world_admin_dashboard/restriction_sheet.dart';
part 'world_admin_dashboard/account_requests_sheet.dart';
part 'world_admin_dashboard/admin_hub.dart';
part 'world_admin_dashboard/admin_sections.dart';
part 'world_admin_dashboard/insights_tab.dart';
part 'world_admin_dashboard/app_errors_section.dart';
part 'world_admin_dashboard/control_tab.dart';
part 'world_admin_dashboard/search_sheet.dart';
part 'world_admin_dashboard/sensitive_sheets.dart';
part 'world_admin_dashboard/module_workshop_tab.dart';
part 'world_admin_dashboard/module_preview_sheet.dart';
part 'world_admin_dashboard/function_workshop.dart';
part 'world_admin_dashboard/godmode_tab.dart';
part 'world_admin_dashboard/godmode_ideas.dart';
part 'world_admin_dashboard/godmode_repo.dart';
part 'world_admin_dashboard/update_center_section.dart';
part 'world_admin_dashboard/update_people_section.dart';

// ─────────────────────────────────────────────────────────────────────────────
// WORLD ADMIN DASHBOARD
// Start page -> task group -> section. Sections are registered once in
// world_admin_dashboard/admin_sections.dart (_adminSectionRegistry).
// ─────────────────────────────────────────────────────────────────────────────
class WorldAdminDashboard extends ConsumerStatefulWidget {
  final String world;

  /// Long press on an admin entry: last used section key, or "g:<group>".
  /// Checked against the role once it is known; unknown = start page.
  final String? initialTarget;
  const WorldAdminDashboard(
      {super.key, required this.world, this.initialTarget});

  @override
  ConsumerState<WorldAdminDashboard> createState() =>
      _WorldAdminDashboardState();
}

class _WorldAdminDashboardState extends ConsumerState<WorldAdminDashboard> {
  // Navigation: both null = start page. A group without a section = group
  // page. A section opened from the start page has no group set, so back
  // returns straight to the start page.
  String? _activeGroup;
  String? _activeSection;

  // Pre-filled search query when the start page search opens the user list.
  String _pendingUserSearch = '';

  _AdminBadges _badges = const _AdminBadges();
  _AdminStartStatus _status = const _AdminStartStatus();

  // Long-press target, applied once in build when the role is known.
  late String? _pendingTarget = widget.initialTarget;

  // v103: the dashboard is one global tool for ALL worlds. widget.world only
  // keys adminStateProvider so the role from the world wrapper is reused.
  // Gold on dark, like the rest of the app. _accent is the bronze used for
  // solid fills behind white text (>= 5:1); _accentBright is the gold used
  // for text and icons on the dark background.
  static const Color _accent = _kAdminBronze;
  static const Color _accentBright = _kAdminGoldBright;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _waitForState();
      _loadHubBadges();
      _loadStartStatus();
    });
  }

  /// Badge numbers for the start page. Same endpoints the sections use. Each
  /// number is loaded on its own: a failing one stays 0 and never blocks.
  Future<void> _loadHubBadges() async {
    var reports = _badges.openReports;
    var names = _badges.pendingUsernameRequests;
    var pushes = _badges.failedPushes;
    var videos = _badges.pendingVideos;
    var maint = _badges.maintenanceFlag;
    var requests = _badges.accountRequests;
    var requestsKnown = _badges.accountRequestsKnown;
    final role = ref.read(adminStateProvider(widget.world)).role;
    await Future.wait([
      () async {
        try {
          final d =
              await WorldAdminServiceV162.getReports(status: 'open', limit: 1);
          if (d != null) {
            reports = ((d['counts'] as Map?)?['open'] as num?)?.toInt() ?? 0;
          }
        } catch (_) {/* stays as before */}
      }(),
      () async {
        try {
          final d = await AdminApiClient.instance
              .getJson('/api/admin/username-change-requests');
          names = (d['total'] as num?)?.toInt() ??
              (d['requests'] as List?)?.length ??
              0;
        } catch (_) {/* stays as before */}
      }(),
      () async {
        try {
          final st = await AdminInhalteApi.getPushStats();
          if (st != null) pushes = (st['total_failed'] as num?)?.toInt() ?? 0;
        } catch (_) {/* stays as before */}
      }(),
      () async {
        try {
          videos = !AppRoles.canCreateAnnouncements(role)
              ? 0
              : (await WorldAdminServiceV162.getPendingVideos()).length;
        } catch (_) {/* stays as before */}
      }(),
      () async {
        try {
          requests = !AppRoles.canViewUserList(role)
              ? 0
              : (await AdminDashboardApi.accountRequests()).length;
          requestsKnown = true;
        } catch (_) {/* stays as before */}
      }(),
      () async {
        try {
          final flags = await WorldAdminServiceV162.getFeatureFlags();
          maint = flags.any((f) =>
              (f['key'] as String?) == 'maintenance' &&
              (f['enabled'] as bool? ?? false) &&
              // Over by its end time: nobody sees it any more.
              !NoticeValue.parse(f['value'] as String?)
                  .expiredAt(DateTime.now()));
        } catch (_) {/* stays as before */}
      }(),
    ]);
    // Same numbers for the crown badge on every admin entry point.
    AdminWorkCounter.instance.setCounts(
      openReports: reports,
      pendingUsernameRequests: names,
      pendingVideos: videos,
      accountRequests: requests,
    );
    if (!mounted) return;
    setState(() => _badges = _AdminBadges(
          openReports: reports,
          pendingUsernameRequests: names,
          failedPushes: pushes,
          pendingVideos: videos,
          accountRequests: requests,
          accountRequestsKnown: requestsKnown,
          maintenanceFlag: maint,
        ));
  }

  /// Server health and update state for the "Zustand" tiles.
  Future<void> _loadStartStatus() async {
    final health = HealthCheckService();
    try {
      await health.checkAllServices();
    } catch (_) {/* overallStatus stays unknown */}
    var next =
        _AdminStartStatus(health: health.overallStatus, healthChecked: true);
    if (mounted) setState(() => _status = next);
    try {
      final d = await AdminApiClient.instance.getJson('/api/admin/updates');
      final cfg = (d['config'] as Map?) ?? const {};
      next = _AdminStartStatus(
        health: next.health,
        healthChecked: true,
        latestVersion: cfg['latestVersion'] as String?,
        rolloutPercent: (cfg['rolloutPercent'] as num?)?.toInt(),
        rolloutPaused: cfg['rolloutPaused'] == true,
        updatesLoaded: true,
      );
    } catch (_) {
      next = _AdminStartStatus(
          health: next.health, healthChecked: true, updatesFailed: true);
    }
    if (mounted) setState(() => _status = next);
  }

  void _openSection(String key, {String? query}) {
    final def = _findAdminSection(key);
    if (def == null) return;
    setState(() {
      _pendingUserSearch = query ?? '';
      _activeSection = def.key;
      // Keep the group when coming from its page, otherwise back -> start.
      if (_activeGroup != def.group) _activeGroup = null;
    });
    _rememberTarget(def.key);
  }

  void _openGroup(String g) {
    setState(() {
      _activeGroup = g;
      _activeSection = null;
    });
    _rememberTarget('g:$g');
  }

  /// Last used area for the long press on the admin entry points.
  Future<void> _rememberTarget(String target) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kAdminLastTargetKey, target);
    } catch (_) {/* only a shortcut, nothing to tell the admin */}
  }

  /// Opens the long-press target once the role is known. Not allowed or
  /// unknown -> stays on the start page.
  void _applyPendingTarget(String? role) {
    final stored = _pendingTarget;
    if (stored == null) return;
    _pendingTarget = null;
    final t = resolveLastAdminTarget(
      stored,
      sectionAllowed: (k) => adminSectionAllowed(k, role),
      groupAllowed: (g) => adminGroupAllowed(g, role),
    );
    if (t == null) return;
    if (t.startsWith('g:')) {
      _activeGroup = t.substring(2);
      _activeSection = null;
    } else {
      _activeSection = _findAdminSection(t)?.key;
      _activeGroup = null;
    }
  }

  void _goBack() {
    setState(() {
      if (_activeSection != null) {
        _activeSection = null;
        // Badge numbers may have changed inside the section.
        _loadHubBadges();
      } else {
        _activeGroup = null;
      }
    });
  }

  /// True when the server accepted this admin: at sign-in or with any of the
  /// latest calls.
  bool _serverAnswers(AdminState admin) =>
      admin.backendVerified ||
      AdminApiClient.instance.diagLog.any((c) => c.statusCode == 200);

  /// Fallback: pick highest role from backend state + local profile cache.
  /// Role-based only -- no username override (that would allow privilege
  /// escalation by setting a local username to a known admin name).
  /// AdminStateNotifier already handles the username->role mapping via
  /// isRootAdminByUsername in step 2.5, so the role is correct by the
  /// time it reaches here.
  AdminState _resolveLocalFallback(AdminState provider) {
    try {
      // TEIL 1A: single unified profile -- one local source.
      final storage = StorageService();
      final profile = storage.getProfile();

      final allUsernames = <String>[
        provider.username ?? '',
        profile?.username ?? '',
      ].where((u) => u.isNotEmpty).toList();

      if (allUsernames.isEmpty) return provider;

      final localUser = allUsernames.first;

      // Pick highest role from backend state + local cache (role-based only).
      final candidates = <String?>[
        provider.role,
        profile?.role,
      ].where((r) => r != null && r.isNotEmpty).cast<String>().toList();

      final effectiveRole = _highestRole(candidates) ?? provider.role;

      return AdminState(
        isAdmin: AppRoles.canAccessAdminDashboard(effectiveRole),
        isRootAdmin: AppRoles.isRootAdmin(effectiveRole),
        isModerator: AppRoles.isModerator(effectiveRole),
        world: provider.world,
        backendVerified: provider.backendVerified,
        username: localUser,
        role: effectiveRole,
      );
    } catch (_) {
      return provider;
    }
  }

  /// Rangliste der Rollen (hoechste zuerst): root_admin > admin >
  /// content_editor > moderator > user.
  String? _highestRole(List<String> roles) {
    const order = [
      'root_admin',
      'root-admin',
      'admin',
      'content_editor',
      'moderator',
      'user'
    ];
    for (final candidate in order) {
      if (roles.contains(candidate)) return candidate;
    }
    return roles.isEmpty ? null : roles.first;
  }

  Future<void> _waitForState() async {
    // v101: adminStateProvider wird NUR mit der Original-Welt (widget.world)
    // aufgerufen, damit der Cache aus dem World-Wrapper getroffen wird.
    // _selectedWorld dient nur dazu, Daten zu filtern -- nicht die Rolle
    // zu ermitteln. Sonst wuerde adminStateProvider('all') einen neuen
    // Notifier starten ohne lokalen Cache und das Dashboard haengt im
    // Loading-State.
    for (int i = 0; i < 8; i++) {
      final a = ref.read(adminStateProvider(widget.world));
      if (a.username != null && a.username!.isNotEmpty) return;
      await Future.delayed(const Duration(milliseconds: 400));
    }
  }

  @override
  Widget build(BuildContext context) {
    // v101: role/access ALWAYS from the original world.
    final providerAdmin = ref.watch(adminStateProvider(widget.world));
    final admin = _resolveLocalFallback(providerAdmin);

    // Supabase session is not required: root admin via InvisibleAuth has
    // none. Calls that need real auth go through the worker.
    if (admin.username == null || admin.username!.isEmpty) {
      return _loadingScaffold();
    }
    // Access gate: role-based only (no username bypass).
    final hasAccess = admin.isAdmin ||
        admin.isRootAdmin ||
        admin.isModerator ||
        AppRoles.canAccessAdminDashboard(admin.role ?? '');
    if (!hasAccess) return _accessDeniedScaffold();
    AdminOwnerRegistry.note(username: admin.username, role: admin.role);
    _applyPendingTarget(admin.role);

    var section =
        _activeSection == null ? null : _findAdminSection(_activeSection!);
    // 'videos' (moderators) and 'content' (editors) show the same video list;
    // a search jump picks whichever this role may open.
    if (section != null && !section.visible(admin.role)) {
      const twin = {'videos': 'content', 'content': 'videos'};
      final other = twin[section.key] == null
          ? null
          : _findAdminSection(twin[section.key]!);
      if (other != null && other.visible(admin.role)) section = other;
    }
    final group = _activeGroup == null ? null : _findAdminGroup(_activeGroup!);
    final atStart = section == null && group == null;
    final title = section?.title ?? group?.title ?? 'Admin-Bereich';
    final live = _serverAnswers(admin);

    final base = Theme.of(context);
    final theme = base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: _accent,
        onPrimary: Colors.white,
        secondary: _accentBright,
        onSecondary: _kAdminInk,
      ),
      // Large touch targets for every button in the admin area.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: (base.elevatedButtonTheme.style ?? const ButtonStyle()).copyWith(
          minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        ),
      ),
    );

    return PopScope(
      // System back walks the same path as the arrow: section -> group ->
      // start -> leave.
      canPop: atStart,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Theme(
        data: theme,
        child: WBScaffold(
          backgroundColor: _kAdminBg,
          appBar: WBGlassAppBar(
            world: WBWorld.neutral,
            titleWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
                if (!atStart)
                  Text(
                    section != null && group != null
                        ? 'Admin · ${group.title}'
                        : 'Admin-Bereich',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 12, color: _kAdminGoldBright),
                  ),
              ],
            ),
            actions: [
              Tooltip(
                message: live
                    ? 'Der Server hat geantwortet'
                    : 'Noch keine Antwort vom Server',
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    live ? Icons.verified_rounded : Icons.sync_rounded,
                    size: 20,
                    color: live ? _kAdminOk : _kAdminAlert,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: _accentBright),
                tooltip: 'Alles neu laden',
                onPressed: () {
                  ref.read(adminStateProvider(widget.world).notifier).refresh();
                  _loadHubBadges();
                  _loadStartStatus();
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Daten werden neu geladen …'),
                      backgroundColor: _kAdminCard,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: Colors.white, size: 20),
              tooltip: atStart
                  ? 'Admin-Bereich verlassen'
                  : (section != null && group != null
                      ? 'Zurück zu ${group.title}'
                      : 'Zurück zur Startseite'),
              onPressed: () {
                if (atStart) {
                  Navigator.pop(context);
                } else {
                  _goBack();
                }
              },
            ),
          ),
          // Constrain width on tablets; phones stay edge to edge.
          body: ResponsiveWebContainer(child: _body(admin, section, group)),
        ),
      ),
    );
  }

  Widget _body(
      AdminState admin, _AdminSectionDef? section, _AdminGroupDef? group) {
    if (section != null) {
      // A section is only built when the role may see it.
      final allowed = _sectionFor(section.key, admin.role);
      if (allowed == null) return _accessDeniedBody();
      return allowed.build(_AdminSectionCtx(
        sectionKey: section.key,
        admin: admin,
        accent: _accent,
        accentBright: _accentBright,
        userQuery: _pendingUserSearch,
        onBadgesChanged: _loadHubBadges,
        open: _openSection,
      ));
    }
    if (group != null) {
      return _AdminGroupPage(
        group: group,
        role: admin.role,
        badges: _badges,
        onOpen: _openSection,
      );
    }
    return _AdminHub(
      role: admin.role,
      username: admin.username,
      serverAnswers: _serverAnswers(admin),
      badges: _badges,
      status: _status,
      onOpen: _openSection,
      onOpenGroup: _openGroup,
      onSearch: (query) => _openSection('users', query: query),
      onOpenGlobalSearch: () => showGlobalAdminSearch(
        context,
        accent: _accent,
        accentBright: _accentBright,
        role: admin.role,
        onJump: _openSection,
      ),
    );
  }

  Widget _accessDeniedBody() => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Für diesen Bereich fehlt dir die Berechtigung.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 15)),
        ),
      );

  Widget _loadingScaffold() => WBScaffold(
        backgroundColor: const Color(0xFF0A0907),
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(
              width: 56,
              height: 56,
              child: CircularProgressIndicator(
                color: _accent,
                strokeWidth: 3,
              ),
            ),
            const SizedBox(height: 20),
            const Text('Admin-Bereich wird geladen…',
                style: TextStyle(color: Colors.white70, fontSize: 15)),
            const SizedBox(height: 8),
            const Text('Bitte warten',
                style: TextStyle(color: Colors.white60, fontSize: 12)),
          ]),
        ),
      );

  Widget _accessDeniedScaffold({String? reason}) => WBScaffold(
        backgroundColor: const Color(0xFF0A0907),
        appBar: WBGlassAppBar(
          world: WBWorld.neutral,
          title: 'Admin-Dashboard',
          leading: IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.arrow_back_ios_rounded,
                color: Colors.white70, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.red.withValues(alpha: 0.4), width: 2),
              ),
              child:
                  const Icon(Icons.lock_rounded, size: 40, color: Colors.red),
            ),
            const SizedBox(height: 20),
            const Text('Kein Zugriff',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 8),
            Text(
              reason ?? 'Dieser Bereich ist nur für Admins zugänglich.',
              style: const TextStyle(color: Colors.white54, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ]),
        ),
      );
}
