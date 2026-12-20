// HUB: part of world_admin_dashboard library.
// Calm start page (what needs you now, server + update state, task groups)
// and the group pages. Sections come from admin_sections.dart.
part of '../world_admin_dashboard.dart';

// Admin colours: the app's dark wood/gold style. Body text white/white70 on
// near-black reaches WCAG AA (>= 4.5:1); gold is used for accents only.
const Color _kAdminBg = Color(0xFF0B0A08);
const Color _kAdminCard = Color(0xFF17140F);
const Color _kAdminLine = Color(0x33D4AF37);
const Color _kAdminGold = Color(0xFFD4AF37);
const Color _kAdminGoldBright = Color(0xFFF2D27A);
const Color _kAdminInk = Color(0xFF15120C);
// Solid fills (buttons, chips) behind white text: bronze reaches 5:1.
const Color _kAdminBronze = Color(0xFF8A6A1F);
const Color _kAdminAlert = Color(0xFFFF8A65);
const Color _kAdminOk = Color(0xFF81C784);

/// Server and update state for the start page. null fields = still loading.
class _AdminStartStatus {
  final HealthStatus? health;
  final bool healthChecked;
  final String? latestVersion;
  final int? rolloutPercent;
  final bool rolloutPaused;
  final bool updatesLoaded;
  final bool updatesFailed;
  const _AdminStartStatus({
    this.health,
    this.healthChecked = false,
    this.latestVersion,
    this.rolloutPercent,
    this.rolloutPaused = false,
    this.updatesLoaded = false,
    this.updatesFailed = false,
  });
}

/// One "needs you now" entry. Plain class, no record types.
class _AdminTodo {
  final IconData icon;
  final String text;
  final String section;
  final bool warning;
  const _AdminTodo(this.icon, this.text, this.section, {this.warning = false});
}

String _plural(int n, String one, String many) => n == 1 ? one : many;

class _AdminHub extends StatefulWidget {
  final String? role;
  final String? username;
  final bool serverAnswers;
  final _AdminBadges badges;
  final _AdminStartStatus status;

  /// Open a section by key, or a group page by group key.
  final void Function(String section) onOpen;
  final void Function(String group) onOpenGroup;

  /// Run a user search -> opens the Nutzer section with the query.
  final void Function(String query) onSearch;

  /// Open the global search sheet (users + content + protocol).
  final VoidCallback onOpenGlobalSearch;

  const _AdminHub({
    required this.role,
    required this.username,
    required this.serverAnswers,
    required this.badges,
    required this.status,
    required this.onOpen,
    required this.onOpenGroup,
    required this.onSearch,
    required this.onOpenGlobalSearch,
  });

  @override
  State<_AdminHub> createState() => _AdminHubState();
}

class _AdminHubState extends State<_AdminHub> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _has(String key) =>
      _visibleSections(widget.role).any((s) => s.key == key);

  List<_AdminTodo> _todos() {
    final b = widget.badges;
    final out = <_AdminTodo>[];
    if (_has('reports') && b.openReports > 0) {
      out.add(_AdminTodo(
          Icons.flag_rounded,
          '${b.openReports} offene ${_plural(b.openReports, 'Meldung', 'Meldungen')}',
          'reports',
          warning: true));
    }
    if (_has('username_requests') && b.pendingUsernameRequests > 0) {
      out.add(_AdminTodo(
          Icons.badge_rounded,
          '${b.pendingUsernameRequests} ${_plural(b.pendingUsernameRequests, 'Namens-Antrag wartet', 'Namens-Anträge warten')}',
          'username_requests'));
    }
    if (_has('video_queue') && b.pendingVideos > 0) {
      out.add(_AdminTodo(
          Icons.playlist_add_check_rounded,
          '${b.pendingVideos} ${_plural(b.pendingVideos, 'Video wartet', 'Videos warten')} auf Freigabe',
          'video_queue'));
    }
    if (_has('push') && b.failedPushes > 0) {
      out.add(_AdminTodo(
          Icons.error_outline_rounded,
          '${b.failedPushes} ${_plural(b.failedPushes, 'Mitteilung kam', 'Mitteilungen kamen')} nicht an',
          'push'));
    }
    final st = widget.status;
    if (_has('system') &&
        st.healthChecked &&
        st.health == HealthStatus.unhealthy) {
      out.add(const _AdminTodo(
          Icons.warning_amber_rounded, 'Ein Dienst antwortet nicht', 'system',
          warning: true));
    }
    if (_has('system') && st.rolloutPaused) {
      out.add(const _AdminTodo(Icons.system_update_rounded,
          'Die Update-Verteilung ist angehalten', 'system'));
    }
    if (_has('flags') && b.maintenanceFlag) {
      out.add(const _AdminTodo(
          Icons.toggle_on_rounded, 'Die Wartungskarte ist an', 'flags'));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final groups = _adminGroups
        .where((g) => _visibleSections(widget.role, group: g.key).isNotEmpty)
        .toList();
    return Container(
      color: _kAdminBg,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          _hero(),
          const SizedBox(height: 16),
          _searchRow(),
          const SizedBox(height: 22),
          _heading('Braucht dich jetzt'),
          const SizedBox(height: 10),
          _todoCard(),
          if (_has('account_requests')) ...[
            const SizedBox(height: 12),
            _requestsTile(),
          ],
          if (_has('system')) ...[
            const SizedBox(height: 22),
            _heading('Zustand'),
            const SizedBox(height: 10),
            _statusRow(),
          ],
          const SizedBox(height: 26),
          _heading('Bereiche'),
          const SizedBox(height: 10),
          for (final g in groups) ...[
            _groupCard(g),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _heading(String text) => Semantics(
        header: true,
        child: Text(text,
            style: const TextStyle(
                color: _kAdminGoldBright,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3)),
      );

  Widget _hero() {
    final ok = widget.serverAnswers;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 168,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset('assets/images/geheim/fluestern.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.2),
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: _kAdminCard)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x33000000), Color(0xE6080604)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Admin-Bereich',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                AdminSignedInLine(username: widget.username, role: widget.role),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xB3000000),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: (ok ? _kAdminOk : _kAdminAlert)
                            .withValues(alpha: 0.7)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(ok ? Icons.verified_rounded : Icons.sync_rounded,
                        size: 15, color: ok ? _kAdminOk : _kAdminAlert),
                    const SizedBox(width: 6),
                    Text(
                        ok
                            ? 'Mit dem Server verbunden'
                            : 'Verbindung wird geprüft',
                        style: TextStyle(
                            color: ok ? _kAdminOk : _kAdminAlert,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ]),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _searchRow() {
    final searchUsers = _has('users');
    return Row(children: [
      if (searchUsers)
        Expanded(
          child: TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => widget.onSearch(v.trim()),
            decoration: InputDecoration(
              hintText: 'Nutzer suchen',
              hintStyle: const TextStyle(color: Colors.white60, fontSize: 15),
              prefixIcon:
                  const Icon(Icons.search_rounded, color: _kAdminGoldBright),
              filled: true,
              fillColor: _kAdminCard,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _kAdminLine),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: _kAdminGoldBright, width: 1.5),
              ),
            ),
          ),
        ),
      if (searchUsers) const SizedBox(width: 10),
      SizedBox(
        height: 52,
        child: OutlinedButton.icon(
          onPressed: widget.onOpenGlobalSearch,
          style: OutlinedButton.styleFrom(
            foregroundColor: _kAdminGoldBright,
            side: const BorderSide(color: _kAdminLine),
            backgroundColor: _kAdminCard,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: const Icon(Icons.travel_explore_rounded, size: 20),
          label: Text(searchUsers ? 'Alles' : 'Alles durchsuchen',
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      ),
    ]);
  }

  Widget _todoCard() {
    final todos = _todos();
    if (todos.isEmpty) {
      // Open requests stand right below; "all done" would be wrong then.
      if (_has('account_requests') && widget.badges.accountRequests > 0) {
        return const SizedBox.shrink();
      }
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _kAdminCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _kAdminLine),
        ),
        child: const Row(children: [
          Icon(Icons.check_circle_rounded, color: _kAdminOk, size: 28),
          SizedBox(width: 14),
          Expanded(
            child: Text('Alles erledigt. Gerade wartet nichts auf dich.',
                style: TextStyle(color: Colors.white, fontSize: 15)),
          ),
        ]),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: _kAdminCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kAdminLine),
      ),
      child: Column(children: [
        for (var i = 0; i < todos.length; i++) ...[
          if (i > 0)
            const Divider(height: 1, thickness: 1, color: Color(0x1FFFFFFF)),
          _todoRow(todos[i]),
        ],
      ]),
    );
  }

  /// Requests stand here on their own, with their number, even when none is
  /// open: objections and locked names are looked up here.
  Widget _requestsTile() {
    final s = _findAdminSection('account_requests')!;
    final n = widget.badges.accountRequests;
    final state = !widget.badges.accountRequestsKnown
        ? 'Einspruch, Rückkehr, Konto löschen oder verknüpfen'
        : n == 0
            ? 'Kein Antrag offen'
            : '$n ${_plural(n, 'Antrag wartet', 'Anträge warten')} auf dich';
    return _AdminSectionTile(
      icon: s.icon,
      title: s.title,
      subtitle: state,
      badge: n,
      onTap: () => widget.onOpen(s.key),
    );
  }

  Widget _todoRow(_AdminTodo t) {
    final c = t.warning ? _kAdminAlert : _kAdminGoldBright;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onOpen(t.section),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(children: [
              Icon(t.icon, color: c, size: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Text(t.text,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              Text('Ansehen',
                  style: TextStyle(
                      color: c, fontSize: 14, fontWeight: FontWeight.w600)),
              Icon(Icons.chevron_right_rounded, color: c),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _statusRow() {
    final st = widget.status;
    String healthText;
    Color healthColor;
    if (!st.healthChecked) {
      healthText = 'Wird geprüft';
      healthColor = Colors.white70;
    } else {
      switch (st.health) {
        case HealthStatus.healthy:
          healthText = 'Alles läuft';
          healthColor = _kAdminOk;
          break;
        case HealthStatus.degraded:
          healthText = 'Langsam';
          healthColor = _kAdminGoldBright;
          break;
        case HealthStatus.unhealthy:
          healthText = 'Störung';
          healthColor = _kAdminAlert;
          break;
        default:
          healthText = 'Unbekannt';
          healthColor = Colors.white70;
      }
    }
    String updText;
    String updSub;
    Color updColor = Colors.white;
    if (st.updatesFailed) {
      updText = 'Nicht abrufbar';
      updSub = 'Später erneut versuchen';
      updColor = Colors.white70;
    } else if (!st.updatesLoaded) {
      updText = 'Wird geladen';
      updSub = '';
      updColor = Colors.white70;
    } else {
      updText = st.latestVersion == null
          ? 'Keine Version'
          : 'Version ${st.latestVersion}';
      updSub = st.rolloutPaused
          ? 'Verteilung angehalten'
          : 'An ${st.rolloutPercent ?? 100} % verteilt';
      if (st.rolloutPaused) updColor = _kAdminGoldBright;
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: _statusTile(
          icon: Icons.dns_rounded,
          title: 'Server',
          value: healthText,
          sub: 'Server, Datenbank, Live',
          color: healthColor,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _statusTile(
          icon: Icons.system_update_rounded,
          title: 'Updates',
          value: updText,
          sub: updSub,
          color: updColor,
        ),
      ),
    ]);
  }

  Widget _statusTile({
    required IconData icon,
    required String title,
    required String value,
    required String sub,
    required Color color,
  }) {
    return Material(
      color: _kAdminCard,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => widget.onOpen('system'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _kAdminLine),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(icon, size: 18, color: _kAdminGoldBright),
              const SizedBox(width: 6),
              Text(title,
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ]),
            const SizedBox(height: 8),
            Text(value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: color, fontSize: 17, fontWeight: FontWeight.w700)),
            if (sub.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(sub,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _groupCard(_AdminGroupDef g) {
    final sections = _visibleSections(widget.role, group: g.key);
    var badge = 0;
    for (final s in sections) {
      badge += s.badge?.call(widget.badges) ?? 0;
    }
    return _AdminPhotoBanner(
      image: g.image,
      icon: g.icon,
      title: g.title,
      subtitle: _groupSubtitle(g, widget.role),
      height: 116,
      badge: badge,
      trailing:
          '${sections.length} ${_plural(sections.length, 'Bereich', 'Bereiche')}',
      onTap: () => widget.onOpenGroup(g.key),
    );
  }
}

/// Photo card with dark gradient, used for groups (start page) and as the
/// header of a group page.
class _AdminPhotoBanner extends StatelessWidget {
  final String image;
  final IconData icon;
  final String title;
  final String subtitle;
  final double height;
  final int badge;
  final String? trailing;
  final VoidCallback? onTap;
  const _AdminPhotoBanner({
    required this.image,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.height,
    this.badge = 0,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final body = SizedBox(
      height: height,
      child: Stack(fit: StackFit.expand, children: [
        Image.asset(image,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, __, ___) => const ColoredBox(color: _kAdminCard)),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
              colors: [Color(0x40000000), Color(0xF20A0806)],
              stops: [0.0, 0.75],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xCC0B0A08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _kAdminGold.withValues(alpha: 0.6)),
              ),
              child: Icon(icon, color: _kAdminGoldBright, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 13.5)),
                  if (trailing != null) ...[
                    const SizedBox(height: 4),
                    Text(trailing!,
                        style: const TextStyle(
                            color: _kAdminGoldBright,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ),
            if (badge > 0) _AdminCountBadge(badge),
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ]),
        ),
      ]),
    );
    final card =
        ClipRRect(borderRadius: BorderRadius.circular(16), child: body);
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: card),
      ),
    );
  }
}

class _AdminCountBadge extends StatelessWidget {
  final int count;
  const _AdminCountBadge(this.count);
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(left: 8, right: 4),
        constraints: const BoxConstraints(minWidth: 28),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFB3261E),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text('$count',
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700)),
      );
}

/// A group page: photo header and one large tile per section.
class _AdminGroupPage extends StatelessWidget {
  final _AdminGroupDef group;
  final String? role;
  final _AdminBadges badges;
  final void Function(String section) onOpen;
  const _AdminGroupPage({
    required this.group,
    required this.role,
    required this.badges,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final sections = _visibleSections(role, group: group.key);
    return Container(
      color: _kAdminBg,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          _AdminPhotoBanner(
            image: group.image,
            icon: group.icon,
            title: group.title,
            subtitle: _groupSubtitle(group, role),
            height: 150,
          ),
          const SizedBox(height: 16),
          for (final s in sections) ...[
            _AdminSectionTile(
              icon: s.icon,
              title: s.title,
              subtitle: s.subtitle,
              badge: s.badge?.call(badges) ?? 0,
              onTap: () => onOpen(s.key),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// One area as a large tile: icon, name, one line and the open number.
class _AdminSectionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int badge;
  final VoidCallback onTap;
  const _AdminSectionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: _kAdminCard,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _kAdminLine),
            ),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _kAdminGold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: _kAdminGoldBright, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13.5)),
                  ],
                ),
              ),
              if (badge > 0) _AdminCountBadge(badge),
              const Icon(Icons.chevron_right_rounded, color: Colors.white70),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Preview of the start page with sample numbers (screenshot tests only).
Widget adminStartPreview({
  String role = 'root_admin',
  bool allDone = false,
}) {
  final badges = allDone
      ? const _AdminBadges(accountRequestsKnown: true)
      : const _AdminBadges(
          openReports: 3,
          pendingUsernameRequests: 1,
          pendingVideos: 4,
          accountRequests: 2,
          accountRequestsKnown: true,
          failedPushes: 2);
  return Scaffold(
    backgroundColor: _kAdminBg,
    body: SafeArea(
      child: _AdminHub(
        role: role,
        username: 'Weltenhüter',
        serverAnswers: true,
        badges: badges,
        status: _AdminStartStatus(
          health: allDone ? HealthStatus.healthy : HealthStatus.degraded,
          healthChecked: true,
          latestVersion: '5.80.0',
          rolloutPercent: 100,
          rolloutPaused: !allDone,
          updatesLoaded: true,
        ),
        onOpen: (_) {},
        onOpenGroup: (_) {},
        onSearch: (_) {},
        onOpenGlobalSearch: () {},
      ),
    ),
  );
}

/// Preview of one group page (screenshot tests only).
Widget adminGroupPreview(String groupKey, {String role = 'root_admin'}) {
  final g = _findAdminGroup(groupKey) ?? _adminGroups.first;
  return Scaffold(
    backgroundColor: _kAdminBg,
    body: SafeArea(
      child: _AdminGroupPage(
        group: g,
        role: role,
        badges: const _AdminBadges(
            openReports: 3, pendingUsernameRequests: 1, pendingVideos: 4),
        onOpen: (_) {},
      ),
    ),
  );
}

/// All group keys, in start-page order (screenshot tests only).
List<String> adminGroupKeys() => _adminGroups.map((g) => g.key).toList();

// ═════════════════════════════════════════════════════════════════════════════
// MODERATION HUB – two sub-tabs reusing existing widgets.
//  - "Chat"      -> _ChatModerationTab (live chat moderation)
//  - "Meldungen" -> _AuditReportsWrapper (existing reports inbox)
//
// Choice for "Meldungen": _ModerationQueueScreen builds its OWN Scaffold+AppBar
// (moderation_queue_screen.dart:58), so embedding it inside a TabBarView would
// produce a double header. _AuditReportsWrapper is the lowest-risk reuse -- it
// already hosts the reports/flags inbox without a nested Scaffold, compiles
// cleanly, and preserves the moderation queue function.
// ═════════════════════════════════════════════════════════════════════════════
class _ModerationHub extends StatelessWidget {
  final String world;
  final AdminState admin;
  final Color accent;
  final Color accentBright;
  const _ModerationHub({
    required this.world,
    required this.admin,
    required this.accent,
    required this.accentBright,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(children: [
        Container(
          color: const Color(0xFF100E0C),
          child: TabBar(
            indicatorColor: accent,
            labelColor: accentBright,
            unselectedLabelColor: Colors.white38,
            labelStyle:
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            tabs: const [
              Tab(
                  icon: Icon(Icons.chat_bubble_rounded, size: 16),
                  text: 'Chat'),
              Tab(icon: Icon(Icons.flag_rounded, size: 16), text: 'Meldungen'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(children: [
            _ChatModerationTab(
                world: world,
                admin: admin,
                accent: accent,
                accentBright: accentBright),
            // Reports-Inbox lebt direkt unter Moderation -- KEIN
            // _AuditReportsWrapper hier mehr, damit Audit-Log und
            // Username-Antraege nicht doppelt erscheinen (die liegen unter
            // Protokoll). 2026-06-07 Konsolidierung.
            _ReportsInboxTab(
              accent: accent,
              accentBright: accentBright,
              isRootAdmin: admin.isRootAdmin,
              canDelete: AppRoles.isAdmin(admin.role),
              onChanged: () {},
            ),
          ]),
        ),
      ]),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SHARED CONFIRM HELPER
// ═════════════════════════════════════════════════════════════════════════════

/// Shared confirmation dialog for destructive admin actions.
/// Returns the entered reason if confirmed, or null if cancelled.
/// Provided for consistency for future/hub actions; existing call sites are
/// intentionally left untouched (out of scope).
Future<String?> showAdminConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Bestätigen',
  bool requireReason = false,
  Color accent = const Color(0xFFE091EE),
}) async {
  final reasonCtrl = TextEditingController();
  final result = await showDialog<String?>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setLocal) {
        return WBAlertDialog(
          backgroundColor: const Color(0xFF181512),
          shape: WBSlabShape(borderRadius: BorderRadius.circular(16)),
          title: Text(title,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message,
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
              if (requireReason) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: reasonCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  maxLines: 2,
                  onChanged: (_) => setLocal(() {}),
                  decoration: InputDecoration(
                    hintText: 'Begründung (Pflicht)…',
                    hintStyle:
                        const TextStyle(color: Colors.white60, fontSize: 13),
                    filled: true,
                    fillColor: const Color(0x66000000),
                    border: WBInsetBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:
                          BorderSide(color: accent.withValues(alpha: 0.3)),
                    ),
                    enabledBorder: WBInsetBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:
                          BorderSide(color: accent.withValues(alpha: 0.3)),
                    ),
                    focusedBorder: WBInsetBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: accent, width: 1.5),
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.black,
              ),
              onPressed: (requireReason && reasonCtrl.text.trim().isEmpty)
                  ? null
                  : () => Navigator.of(ctx).pop(reasonCtrl.text.trim().isEmpty
                      ? ''
                      : reasonCtrl.text.trim()),
              child: Text(confirmLabel),
            ),
          ],
        );
      });
    },
  );
  return result;
}

/// "Angemeldet als <name> · <Rolle>"; the owner (root_admin) also gets the
/// gold "Inhaber" look.
class AdminSignedInLine extends StatelessWidget {
  final String? username;
  final String? role;
  const AdminSignedInLine({super.key, this.username, this.role});

  @override
  Widget build(BuildContext context) {
    final owner = isAdminOwner(role);
    return Row(children: [
      if (owner)
        const WBEmojiIcon('👑', size: 18)
      else
        const Icon(Icons.verified_user_rounded,
            size: 16, color: Colors.white70),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          adminSignedInLine(username, role),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: owner ? FontWeight.w600 : FontWeight.w400),
        ),
      ),
    ]);
  }
}

/// Preview picture: the "Angemeldet als ..." line for each role.
Widget adminHeaderPreview() {
  return Scaffold(
    backgroundColor: _kAdminBg,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final r in const [
            'root_admin',
            'admin',
            'moderator',
            'content_editor'
          ])
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _kAdminCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _kAdminLine),
              ),
              child: AdminSignedInLine(
                  username: r == 'root_admin' ? 'Bibliothekar' : 'mara_$r',
                  role: r),
            ),
        ],
      ),
    ),
  );
}
