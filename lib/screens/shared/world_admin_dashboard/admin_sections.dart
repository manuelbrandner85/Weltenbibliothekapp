// ADMIN SECTIONS: part of world_admin_dashboard library.
//
// The one place where admin areas are registered. The start page, the group
// pages, the global search jumps and the back button all read this list.
//
// ADD A NEW SECTION (e.g. "Karten"): append ONE _AdminSectionDef to
// [_adminSectionRegistry] below with a unique key, a group key from
// [_adminGroups], a role check and a builder. If the widget lives in a new
// file of this folder, also add `part 'world_admin_dashboard/<file>.dart';`
// to lib/screens/shared/world_admin_dashboard.dart. Nothing else is needed.
part of '../world_admin_dashboard.dart';

/// A task group on the start page (photo card -> list of its sections).
/// Plain class (no Dart 3 named record types -- those crash dart2js).
class _AdminGroupDef {
  final String key;
  final String title;
  final String subtitle;
  final IconData icon;

  /// Real photo from assets/images used as the group header.
  final String image;
  const _AdminGroupDef({
    required this.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.image,
  });
}

/// Live numbers shown as badges on the start page and on section tiles.
class _AdminBadges {
  final int openReports;
  final int pendingUsernameRequests;
  final int failedPushes;
  final int pendingVideos;

  /// Objections, deletions, returns and account links nobody answered yet.
  final int accountRequests;

  /// False until the server has answered once: then 0 really means none.
  final bool accountRequestsKnown;
  final bool maintenanceFlag;
  const _AdminBadges({
    this.openReports = 0,
    this.pendingUsernameRequests = 0,
    this.failedPushes = 0,
    this.pendingVideos = 0,
    this.accountRequests = 0,
    this.accountRequestsKnown = false,
    this.maintenanceFlag = false,
  });
}

/// Everything a section builder may need.
class _AdminSectionCtx {
  /// The key that was asked for; may be the twin of the section shown.
  final String sectionKey;
  final AdminState admin;
  final Color accent;
  final Color accentBright;

  /// Pre-filled search text (start page field, jumps from other areas).
  final String userQuery;

  /// Call after an action that changes a badge number (report solved ...).
  final VoidCallback onBadgesChanged;

  /// Open another section by key.
  final void Function(String key, {String? query}) open;
  const _AdminSectionCtx({
    required this.sectionKey,
    required this.admin,
    required this.accent,
    required this.accentBright,
    required this.userQuery,
    required this.onBadgesChanged,
    required this.open,
  });
}

class _AdminSectionDef {
  final String key;

  /// Key from [_adminGroups], or 'start' for a tile of its own on the start
  /// page.
  final String group;
  final IconData icon;
  final String title;

  /// One short line in simple German: what you can do here.
  final String subtitle;
  final bool Function(String? role) visible;
  final Widget Function(_AdminSectionCtx c) build;

  /// Optional badge number for the tile (0 = no badge).
  final int Function(_AdminBadges b)? badge;
  const _AdminSectionDef({
    required this.key,
    required this.group,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.visible,
    required this.build,
    this.badge,
  });
}

const List<_AdminGroupDef> _adminGroups = [
  _AdminGroupDef(
    key: 'inhalte',
    title: 'Inhalte',
    subtitle: 'Module, Artikel, Videos, Podcast, Karten und Werkstatt',
    icon: Icons.menu_book_rounded,
    image: 'assets/images/geheim/archiv.jpg',
  ),
  _AdminGroupDef(
    key: 'mitglieder',
    title: 'Mitglieder',
    subtitle: 'Nutzer, Namens-Anträge, wer online ist, Zahlen',
    icon: Icons.people_rounded,
    image: 'assets/images/tools/materie_personen.webp',
  ),
  _AdminGroupDef(
    key: 'moderation',
    title: 'Moderation',
    subtitle: 'Meldungen prüfen und erledigen',
    icon: Icons.gpp_good_rounded,
    image: 'assets/images/geheim/hueter.jpg',
  ),
  _AdminGroupDef(
    key: 'live',
    title: 'Live & Chat',
    subtitle: 'Chaträume beobachten und eingreifen',
    icon: Icons.forum_rounded,
    image: 'assets/images/tools/vorhang_livestream.webp',
  ),
  _AdminGroupDef(
    key: 'kommunikation',
    title: 'Kommunikation',
    subtitle: 'Mitteilungen aufs Handy und geplante Nachrichten',
    icon: Icons.notifications_active_rounded,
    image: 'assets/images/tools/materie_telefon.webp',
  ),
  _AdminGroupDef(
    key: 'system',
    title: 'System',
    subtitle: 'Zustand, Updates, Infokarten und Protokoll',
    icon: Icons.monitor_heart_rounded,
    image: 'assets/images/tools/materie_werkzeuge.webp',
  ),
];

bool _canModerate(String? r) =>
    AppRoles.canDeleteMessages(r) || AppRoles.canViewModTools(r);
// Protocol and name requests: admins and root only, not moderators.
bool _canSeeAudit(String? r) => AppRoles.canViewAuditLog(r);

final List<_AdminSectionDef> _adminSectionRegistry = [
  // ── Inhalte ────────────────────────────────────────────────────────────
  _AdminSectionDef(
    key: 'content',
    group: 'inhalte',
    icon: Icons.article_rounded,
    title: 'Module, Artikel, Videos',
    subtitle: 'Lernmodule bearbeiten, Artikel und Videos pflegen',
    visible: AppRoles.canEditContent,
    build: (c) => _ContentInsightsTab(
        accent: c.accent,
        accentBright: c.accentBright,
        canDelete: AppRoles.canViewAuditLog(c.admin.role),
        initialQuery: c.userQuery,
        initialTab: c.sectionKey == 'videos'
            ? 2
            : c.userQuery.isEmpty
                ? 0
                : 1),
  ),
  _AdminSectionDef(
    key: 'videos',
    group: 'inhalte',
    icon: Icons.play_circle_outline_rounded,
    title: 'Videos',
    subtitle: 'Videos der Welten verwalten',
    // Moderators without content rights only get the video list.
    visible: (r) =>
        AppRoles.canAccessAdminDashboard(r) && !AppRoles.canEditContent(r),
    build: (c) => _ContentInsightsTab(
        accent: c.accent,
        accentBright: c.accentBright,
        initialQuery: c.userQuery,
        videosOnly: true),
  ),
  _AdminSectionDef(
    key: 'video_queue',
    group: 'inhalte',
    icon: Icons.playlist_add_check_rounded,
    title: 'Videos freigeben',
    subtitle: 'Neue Vorschläge ansehen und freigeben oder ablehnen',
    visible: AppRoles.canCreateAnnouncements,
    badge: (b) => b.pendingVideos,
    build: (c) => _ContentQueuePanel(
        accent: c.accent, accentBright: c.accentBright, admin: c.admin),
  ),
  _AdminSectionDef(
    key: 'werkstatt',
    group: 'inhalte',
    icon: Icons.auto_awesome,
    title: 'Werkstatt',
    subtitle: 'Module und Werkzeuge mit KI bauen',
    // The server lets only admins build modules.
    visible: AppRoles.canCreateAnnouncements,
    build: (c) => c.admin.isRootAdmin
        ? _WerkstattTab(accent: c.accent, accentBright: c.accentBright)
        : _ModuleWorkshopTab(
            accent: c.accent, accentBright: c.accentBright, isRootAdmin: false),
  ),
  _AdminSectionDef(
    key: 'podcast',
    group: 'inhalte',
    icon: Icons.mic_rounded,
    title: 'Podcast',
    subtitle: 'Folgen je Welt erstellen und freigeben',
    visible: AppRoles.canEditContent,
    build: (c) => PodcastAdminSection(accent: c.accentBright),
  ),
  _AdminSectionDef(
    key: 'karten',
    group: 'inhalte',
    icon: Icons.map,
    title: 'Karten',
    subtitle: 'Vorschläge prüfen, Videos tauschen',
    visible: AppRoles.canEditContent,
    build: (c) => KartenAdminSection(accent: c.accentBright),
  ),
  _AdminSectionDef(
    key: 'tresor',
    group: 'inhalte',
    icon: Icons.lock_outline_rounded,
    title: 'Tresor',
    subtitle: 'Wer die tiefen Akten sehen darf',
    // Root admin only; the database checks it again.
    visible: AppRoles.isRootAdmin,
    build: (c) => TresorAdminSection(accent: c.accentBright),
  ),
  _AdminSectionDef(
    key: 'wissen_luecken',
    group: 'inhalte',
    icon: Icons.help_outline_rounded,
    title: 'Wissenslücken',
    subtitle: 'Fragen, auf die die Bibliothek noch keine Antwort hat',
    visible: AppRoles.isAdmin,
    build: (c) => WissenLueckenSection(accent: c.accentBright),
  ),

  // ── Start page ─────────────────────────────────────────────────────────
  _AdminSectionDef(
    key: 'account_requests',
    group: 'start',
    icon: Icons.inbox_rounded,
    title: 'Anträge',
    subtitle: 'Einspruch gegen eine Sperre, Rückkehr, Konto löschen oder '
        'verknüpfen, gesperrte Namen',
    visible: AppRoles.canBanUsers,
    badge: (b) => b.accountRequests,
    build: (c) => _AccountRequestsSection(
        accent: c.accent,
        accentBright: c.accentBright,
        onChanged: c.onBadgesChanged),
  ),

  // ── Mitglieder ─────────────────────────────────────────────────────────
  _AdminSectionDef(
    key: 'users',
    group: 'mitglieder',
    icon: Icons.manage_accounts_rounded,
    title: 'Nutzer',
    subtitle: 'Suchen, sperren, Rollen und Notizen',
    visible: AppRoles.canViewUserList,
    build: (c) => _UsersTab(
        key: ValueKey('users-${c.userQuery.isEmpty ? '_' : c.userQuery}'),
        world: 'all',
        admin: c.admin,
        accent: c.accent,
        accentBright: c.accentBright,
        onOpenRequests: () => c.open('account_requests'),
        initialQuery: c.userQuery),
  ),
  _AdminSectionDef(
    key: 'username_requests',
    group: 'mitglieder',
    icon: Icons.badge_rounded,
    title: 'Namens-Anträge',
    subtitle: 'Wünsche nach einem neuen Nutzernamen annehmen oder ablehnen',
    // Name requests stay with the whole team, as before.
    visible: (r) => AppRoles.canViewAuditLog(r) || AppRoles.isAdmin(r),
    badge: (b) => b.pendingUsernameRequests,
    build: (c) => _UsernameRequestsTab(
        world: 'all',
        accent: c.accent,
        accentBright: c.accentBright,
        onChanged: c.onBadgesChanged),
  ),
  _AdminSectionDef(
    key: 'online',
    group: 'mitglieder',
    icon: Icons.sensors_rounded,
    title: 'Online & Rollen',
    subtitle: 'Wer gerade da ist und was jede Rolle darf',
    visible: AppRoles.canAccessAdminDashboard,
    build: (c) => _OverviewTab(
        world: 'all',
        admin: c.admin,
        accent: c.accent,
        accentBright: c.accentBright),
  ),
  _AdminSectionDef(
    key: 'insights',
    group: 'mitglieder',
    icon: Icons.insights_rounded,
    title: 'Zahlen & Entwicklung',
    subtitle: 'Wachstum, aktive Zeiten, Welten im Vergleich',
    visible: AppRoles.isAdmin,
    build: (c) => _InsightsTab(
        accent: c.accent, accentBright: c.accentBright, admin: c.admin),
  ),

  // ── Moderation ─────────────────────────────────────────────────────────
  _AdminSectionDef(
    key: 'reports',
    group: 'moderation',
    icon: Icons.flag_rounded,
    title: 'Meldungen',
    subtitle: 'Gemeldete Nutzer, Beiträge und Nachrichten',
    visible: _canModerate,
    badge: (b) => b.openReports,
    build: (c) => _ReportsInboxTab(
      accent: c.accent,
      accentBright: c.accentBright,
      isRootAdmin: c.admin.isRootAdmin,
      canDelete: AppRoles.canViewAuditLog(c.admin.role),
      adminName: c.admin.username ?? '',
      onOpenUser: AppRoles.canViewUserList(c.admin.role)
          ? (name) => c.open('users', query: name)
          : null,
      onChanged: c.onBadgesChanged,
    ),
  ),

  // ── Live & Chat ────────────────────────────────────────────────────────
  _AdminSectionDef(
    key: 'livestreams',
    group: 'live',
    icon: Icons.live_tv_rounded,
    title: 'Laufende Livestreams',
    subtitle: 'Wer gerade live ist, und einen Livestream beenden',
    visible: _canModerate,
    build: (c) => _LivesTab(accent: c.accent, accentBright: c.accentBright),
  ),
  _AdminSectionDef(
    key: 'chat',
    group: 'live',
    icon: Icons.chat_bubble_rounded,
    title: 'Chat-Aufsicht',
    subtitle: 'Nachrichten aller Räume lesen, löschen, Nutzer stummschalten',
    visible: _canModerate,
    build: (c) => _ChatModerationTab(
        world: 'all',
        admin: c.admin,
        accent: c.accent,
        accentBright: c.accentBright),
  ),

  // ── Kommunikation ──────────────────────────────────────────────────────
  _AdminSectionDef(
    key: 'push',
    group: 'kommunikation',
    icon: Icons.notifications_active_rounded,
    title: 'Mitteilungen',
    subtitle: 'Nachricht aufs Handy an alle oder an eine Person',
    visible: AppRoles.canCreateAnnouncements,
    badge: (b) => b.failedPushes,
    build: (c) =>
        _PushBroadcastTab(accent: c.accent, accentBright: c.accentBright),
  ),
  _AdminSectionDef(
    key: 'announcements',
    group: 'kommunikation',
    icon: Icons.announcement_rounded,
    title: 'Geplante Nachrichten',
    subtitle: 'Nachricht in die Glocke der App, zu einer festen Zeit',
    visible: AppRoles.canCreateAnnouncements,
    build: (c) => _AnnouncementsPanel(
        accent: c.accent, accentBright: c.accentBright, admin: c.admin),
  ),

  // ── System ─────────────────────────────────────────────────────────────
  _AdminSectionDef(
    key: 'system',
    group: 'system',
    icon: Icons.monitor_heart_rounded,
    title: 'Zustand & Updates',
    subtitle: 'Server prüfen, Profile abgleichen, Update-Zentrale',
    // Admin and root only (isAdmin also counts moderators and editors).
    visible: AppRoles.canViewAuditLog,
    build: (c) => _SystemTab(
        accent: c.accent, accentBright: c.accentBright, admin: c.admin),
  ),
  _AdminSectionDef(
    key: 'flags',
    group: 'system',
    icon: Icons.toggle_on_rounded,
    title: 'Infokarten und Wartung',
    subtitle: 'Karte oben in einer Welt und die Wartung an- oder ausschalten',
    visible: AppRoles.canCreateAnnouncements,
    build: (c) => _FeatureFlagsPanel(
        accent: c.accent, accentBright: c.accentBright, admin: c.admin),
  ),
  _AdminSectionDef(
    key: 'audit',
    group: 'system',
    icon: Icons.history_rounded,
    title: 'Protokoll',
    subtitle: 'Wer hat wann was im Admin-Bereich getan',
    visible: _canSeeAudit,
    build: (c) => _AuditLogTab(
        world: 'all',
        initialQuery: c.userQuery,
        accent: c.accent,
        accentBright: c.accentBright,
        isRootAdmin: c.admin.isRootAdmin),
  ),
];

/// Old section keys (search jumps, older code) -> current key.
const Map<String, String> _adminSectionAliases = {
  'moderation': 'reports',
  'overview': 'online',
  'module_workshop': 'werkstatt',
  'godmode': 'werkstatt',
  'control': 'announcements',
};

_AdminSectionDef? _findAdminSection(String key) {
  final k = _adminSectionAliases[key] ?? key;
  for (final s in _adminSectionRegistry) {
    if (s.key == k) return s;
  }
  return null;
}

List<_AdminSectionDef> _visibleSections(String? role, {String? group}) =>
    _adminSectionRegistry
        .where((s) => s.visible(role) && (group == null || s.group == group))
        .toList();

/// Other words people look for, so the search finds an area by them too.
const Map<String, String> _adminSectionWords = {
  'account_requests': 'Antrag Einspruch Reaktivierung Löschung Blacklist',
  'users': 'Sperre Mitglieder Personen Bann',
  'username_requests': 'Umbenennen Nutzername',
  'push': 'Push Benachrichtigung',
  'announcements': 'Ankündigung Hinweis Termin planen Glocke',
  'flags': 'Schalter Hinweis Banner Wartungsarbeiten',
  'system': 'Server Update Störung',
  'audit': 'Verlauf Log',
};

/// Areas of this [role] whose name, line or other words fit [query].
List<_AdminSectionDef> _searchSections(String query, String? role) => [
      for (final s in _visibleSections(role))
        if (sucheTrifft(query.toLowerCase(),
            [s.title, s.subtitle, _adminSectionWords[s.key]]))
          s,
    ];

/// Titles the admin search finds for [query] (tests).
@visibleForTesting
List<String> adminSectionTitles(String query, String? role) =>
    [for (final s in _searchSections(query, role)) s.title];

/// Names only what this role can open in the group.
String _groupSubtitle(_AdminGroupDef g, String? role) {
  final open = _visibleSections(role, group: g.key);
  final all = _adminSectionRegistry.where((s) => s.group == g.key).length;
  return open.length == all ? g.subtitle : open.map((s) => s.title).join(', ');
}

_AdminGroupDef? _findAdminGroup(String key) {
  for (final g in _adminGroups) {
    if (g.key == key) return g;
  }
  return null;
}

/// Section [key] for this [role], or its twin: 'videos' and 'content' show
/// the same list for moderators and editors. null = not allowed.
_AdminSectionDef? _sectionFor(String key, String? role) {
  final def = _findAdminSection(key);
  if (def == null || def.visible(role)) return def;
  const twin = {'videos': 'content', 'content': 'videos'};
  final other =
      twin[def.key] == null ? null : _findAdminSection(twin[def.key]!);
  return other != null && other.visible(role) ? other : null;
}

bool adminSectionAllowed(String key, String? role) =>
    _sectionFor(key, role) != null;

/// True when [role] sees at least one section of group [key].
bool adminGroupAllowed(String key, String? role) =>
    _findAdminGroup(key) != null &&
    _visibleSections(role, group: key).isNotEmpty;
