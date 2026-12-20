// GENERATED SPLIT (TEIL 1B): part of world_admin_dashboard library.
// No logic changes -- structural extraction only.
part of '../world_admin_dashboard.dart';

// =============================================================================
// USER DETAIL SHEET
// =============================================================================
class _UserDetailSheet extends StatefulWidget {
  final WorldUser user;
  final Color accent, accentBright;
  final bool isRootAdmin;
  final String adminUsername;
  const _UserDetailSheet({
    required this.user,
    required this.accent,
    required this.accentBright,
    required this.isRootAdmin,
    required this.adminUsername,
  });

  @override
  State<_UserDetailSheet> createState() => _UserDetailSheetState();
}

class _UserDetailSheetState extends State<_UserDetailSheet> {
  Map<String, dynamic>? _detail;
  bool _loading = true;
  String? _error;
  // Open requests to link this older profile to a sign-in.
  List<Map<String, dynamic>> _linkRequests = const [];
  bool _linking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final data = await WorldAdminServiceV162.getUserDetail(widget.user.userId);
    if (!mounted) return;
    if (data == null) {
      setState(() {
        _loading = false;
        _error = 'Laden fehlgeschlagen';
      });
    } else {
      setState(() {
        _detail = data;
        _loading = false;
      });
      if (_needsLink(data['profile'])) unawaited(_loadLinkRequests());
    }
  }

  /// Older profile (only an old device id) that has no sign-in yet.
  static bool _needsLink(dynamic profile) {
    if (profile is! Map) return false;
    final legacy = (profile['legacy_user_id'] ?? '').toString();
    final uid = profile['auth_uid'];
    return legacy.isNotEmpty && (uid == null || uid.toString().isEmpty);
  }

  String get _profileId =>
      ((_detail?['profile'] as Map?)?['id'] ?? widget.user.userId).toString();

  Future<void> _loadLinkRequests() async {
    try {
      final res = await AdminApiClient.instance
          .getJson('/api/admin/account-requests?status=pending');
      final rows = (res['requests'] as List?) ?? const [];
      final mine = rows
          .whereType<Map>()
          .map((r) => Map<String, dynamic>.from(r))
          .where((r) =>
              r['type'] == 'profile_link' &&
              r['target_profile_id']?.toString() == _profileId)
          .toList();
      if (mounted) setState(() => _linkRequests = mine);
    } catch (_) {
      if (mounted) setState(() => _linkRequests = const []);
    }
  }

  /// Older rows hold the id of the admin instead of the name.
  static String _warnedBy(Map<String, dynamic> w) {
    final name = '${w['admin_username'] ?? ''}';
    return name.isEmpty || _auditId.hasMatch(name) ? 'dem Team' : name;
  }

  static String _serverText(Object e) {
    if (e is AdminApiException) {
      try {
        final body = jsonDecode(e.bodySnippet);
        if (body is Map && body['error'] != null) {
          return body['error'].toString();
        }
      } catch (_) {}
      if (e.statusCode == 403) return 'Dafür fehlen dir die Rechte.';
    }
    return 'Verknüpfen hat nicht geklappt. Bitte gleich noch einmal.';
  }

  Future<void> _link(String authUid, {String? requestId}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF14110F),
        title: const Text('Konto verknüpfen?',
            style: TextStyle(color: Colors.white)),
        content: Text(
          'Das alte Profil @${widget.user.username} gehört danach zu der '
          'Anmeldung $authUid. Das lässt sich nicht selbst rückgängig '
          'machen. Nur verknüpfen, wenn du sicher bist, dass es dieselbe '
          'Person ist.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Verknüpfen',
                style: TextStyle(color: widget.accentBright)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _linking = true);
    String message;
    try {
      await AdminApiClient.instance.postJson(
        '/api/admin/profiles/${Uri.encodeComponent(_profileId)}/link',
        body: {
          'auth_uid': authUid,
          if (requestId != null) 'request_id': requestId,
        },
      );
      message = 'Konto verknüpft.';
    } catch (e) {
      message = _serverText(e);
    }
    if (!mounted) return;
    setState(() => _linking = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    await _load();
  }

  Future<void> _linkByHand() async {
    final ctrl = TextEditingController();
    final uid = await showDialog<String>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF14110F),
        title: const Text('Anmeldung angeben',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Kennung der Anmeldung',
            labelStyle: TextStyle(color: Colors.white60),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Abbrechen',
                style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text('Weiter', style: TextStyle(color: widget.accentBright)),
          ),
        ],
      ),
    );
    if (uid == null || uid.isEmpty || !mounted) return;
    final valid = RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
            caseSensitive: false)
        .hasMatch(uid);
    if (!valid) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Das ist keine gültige Anmelde-ID.')));
      return;
    }
    await _link(uid);
  }

  Widget _buildLinkSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        _SectionLabel(
            'Altes Profil verknüpfen', Icons.link_rounded, widget.accentBright),
        const SizedBox(height: 6),
        const Text(
          'Dieses Profil stammt aus der Zeit vor der Anmeldung und gehört '
          'noch zu keinem Konto.',
          style: TextStyle(color: Colors.white60, fontSize: 12),
        ),
        const SizedBox(height: 8),
        if (_linkRequests.isEmpty)
          const Text('Keine offene Anfrage.',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
        ..._linkRequests.map((r) {
          final uid = (r['user_id'] ?? '').toString();
          return Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.all(10),
            decoration: WBBoxDecoration(
              color: widget.accent.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: widget.accent.withValues(alpha: 0.2)),
            ),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Anfrage vom ${_fmtDate(r['created_at'])}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                    Text(uid,
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              TextButton(
                onPressed: _linking || uid.isEmpty
                    ? null
                    : () => _link(uid, requestId: r['id']?.toString()),
                child: Text('Konto verknüpfen',
                    style: TextStyle(color: widget.accentBright)),
              ),
            ]),
          );
        }),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _linking ? null : _linkByHand,
            icon: Icon(Icons.link_rounded, color: widget.accent, size: 16),
            label: Text('Konto verknüpfen (Anmelde-ID eingeben)',
                style: TextStyle(color: widget.accent, fontSize: 12)),
          ),
        ),
      ],
    );
  }

  String _fmtDate(dynamic v) {
    if (v == null) return '–';
    try {
      final dt = DateTime.parse(v.toString()).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
    } catch (_) {
      return '–';
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => Container(
        decoration: const WBBoxDecoration(
          color: Color(0xFF161311),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
          // Handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40,
            height: 4,
            decoration: WBBoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: widget.accent.withValues(alpha: 0.15),
                child: Text(
                  widget.user.avatarEmoji?.isNotEmpty == true
                      ? widget.user.avatarEmoji!
                      : widget.user.username.isEmpty
                          ? '?'
                          : widget.user.username[0].toUpperCase(),
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.user.displayName ?? widget.user.username,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                    Text('@${widget.user.username}',
                        style: TextStyle(color: widget.accent, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Schließen',
                icon: const Icon(Icons.close_rounded, color: Colors.white60),
                onPressed: () => Navigator.pop(ctx),
              ),
            ]),
          ),
          const Divider(color: Colors.white10, height: 1),
          // Body
          Expanded(
            child: _loading
                ? const WBListLoading()
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline_rounded,
                                color: Colors.red, size: 36),
                            const SizedBox(height: 8),
                            Text(_error!,
                                style: const TextStyle(color: Colors.white54)),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _load,
                              child: Text('Erneut versuchen',
                                  style: TextStyle(color: widget.accent)),
                            ),
                          ],
                        ),
                      )
                    : _buildContent(scroll),
          ),
        ]),
      ),
    );
  }

  Widget _buildContent(ScrollController scroll) {
    final profile = _detail?['profile'] as Map<String, dynamic>? ?? {};
    final progress =
        _detail?['progress_summary'] as Map<String, dynamic>? ?? {};
    final warnings = (_detail?['warnings'] as List?) ?? [];
    final actions = (_detail?['recent_actions'] as List?) ?? [];

    final xp = profile['xp'] as int? ?? 0;
    final level = profile['level'] as int? ?? 1;
    final started = progress['started_modules'] as int? ?? 0;
    final completed = progress['completed_modules'] as int? ?? 0;

    return ListView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        // Stats row
        Row(children: [
          _DetailStat('XP', xp.toString(), Icons.auto_awesome_rounded,
              Colors.amber, widget.accent),
          const SizedBox(width: 10),
          _DetailStat('Level', level.toString(), Icons.star_rounded,
              Colors.orangeAccent, widget.accent),
          const SizedBox(width: 10),
          _DetailStat('Module', '$completed/$started', Icons.school_rounded,
              widget.accentBright, widget.accent),
        ]),
        const SizedBox(height: 16),

        // Profile meta
        _SectionLabel('Profil', Icons.person_rounded, widget.accent),
        const SizedBox(height: 8),
        _DetailRow(
            'Rolle', _adminRoleName(widget.user.role), Icons.shield_rounded),
        _DetailRow('Welt', _adminWorldName(profile['world'] ?? '–'),
            Icons.public_rounded),
        _DetailRow('Mitglied seit', _fmtDate(profile['created_at']),
            Icons.calendar_today_rounded),
        _DetailRow('Zuletzt gesehen', _fmtDate(profile['last_seen_at']),
            Icons.access_time_rounded),
        if ((profile['bio'] as String? ?? '').isNotEmpty)
          _DetailRow('Über sich', profile['bio'] as String, Icons.info_rounded),
        _DetailRow('Kennung', widget.user.userId, Icons.fingerprint_rounded),

        RunningBlocks(
            name: widget.user.displayName ?? widget.user.username,
            profileId: _profileId),

        if (_needsLink(profile)) _buildLinkSection(),

        if (warnings.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionLabel('Verwarnungen (${warnings.length})',
              Icons.warning_amber_rounded, Colors.orange),
          const SizedBox(height: 8),
          ...warnings.map((w) {
            final wMap = w as Map<String, dynamic>;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.all(10),
              decoration: WBBoxDecoration(
                color: Colors.orange.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wMap['reason'] as String? ?? 'Ohne Grund',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_adminWhen(wMap['created_at'])}, von ${_warnedBy(wMap)}',
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ]),
            );
          }),
        ],

        if (actions.isNotEmpty) ...[
          const SizedBox(height: 16),
          _SectionLabel('Was das Team getan hat (${actions.length})',
              Icons.history_rounded, widget.accentBright),
          const SizedBox(height: 8),
          ...actions.map((a) {
            final aMap = {
              'target_username': widget.user.username,
              ...Map<String, dynamic>.from(a as Map),
            };
            final extra = auditExtra(aMap);
            return Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(children: [
                const Icon(Icons.chevron_right_rounded,
                    color: Colors.white24, size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${auditSentence(aMap)}${extra.isEmpty ? '' : '\n$extra'}\n'
                    '${_adminWhen(aMap['created_at'])}',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13, height: 1.35),
                  ),
                ),
              ]),
            );
          }),
        ],

        // v124: Sensitive actions -- root_admin only.
        if (widget.isRootAdmin) ...[
          const SizedBox(height: 18),
          _SectionLabel(
              'Nur für Root-Admins', Icons.security_rounded, Colors.redAccent),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(Icons.visibility_rounded,
                    color: Colors.redAccent, size: 16),
                label: const Text('Als Nutzer ansehen',
                    style: TextStyle(color: Colors.redAccent, fontSize: 12)),
                onPressed: () => showImpersonationSheet(
                  context,
                  user: widget.user,
                  accent: widget.accent,
                  accentBright: widget.accentBright,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.amber),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                icon: const Icon(Icons.devices_rounded,
                    color: Colors.amber, size: 16),
                label: const Text('Verknüpfte Konten',
                    style: TextStyle(color: Colors.amber, fontSize: 12)),
                onPressed: () => showLinkedAccountsSheet(
                  context,
                  user: widget.user,
                  accent: widget.accent,
                  accentBright: widget.accentBright,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 6),
          const Text(
            'Beides steht danach im Protokoll. Beim Ansehen kannst du nichts '
            'verändern.',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _DetailStat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color, accent;
  const _DetailStat(this.label, this.value, this.icon, this.color, this.accent);

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 14)),
            Text(label,
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ]),
        ),
      );
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _DetailRow(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Icon(icon, size: 13, color: Colors.white24),
          const SizedBox(width: 6),
          Text('$label: ',
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
          Expanded(
            child: Text(value,
                style: const TextStyle(color: Colors.white60, fontSize: 12),
                overflow: TextOverflow.ellipsis),
          ),
        ]),
      );
}
