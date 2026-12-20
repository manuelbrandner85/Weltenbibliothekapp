// GENERATED SPLIT (TEIL 1B): part of world_admin_dashboard library.
// No logic changes -- structural extraction only.
part of '../world_admin_dashboard.dart';

// ═══════════════════════════════════════════════════════════
// 📜 AUDIT-LOG TAB
// ═══════════════════════════════════════════════════════════
// ═════════════════════════════════════════════════════════════════════════════
// TAB – PROTOKOLL WRAPPER (Audit-Log + Username-Antraege)
// 2026-06-07: Reports lebten frueher als 3. Sub-Tab hier mit; sind jetzt
// EINMALIG unter Moderation -> Protokoll hat nur noch Audit + Usernamen.
// Klassenname bleibt _AuditReportsWrapper aus Patch-Kompatibilitaet.
// ═════════════════════════════════════════════════════════════════════════════
class _AuditReportsWrapper extends StatefulWidget {
  final String world;
  final Color accent;
  final Color accentBright;
  final bool isRootAdmin;
  const _AuditReportsWrapper({
    required this.world,
    required this.accent,
    required this.accentBright,
    this.isRootAdmin = false,
  });

  @override
  State<_AuditReportsWrapper> createState() => _AuditReportsWrapperState();
}

class _AuditReportsWrapperState extends State<_AuditReportsWrapper>
    with SingleTickerProviderStateMixin {
  late TabController _ctrl;
  int _openUsernameRequests = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = TabController(length: 2, vsync: this);
    _loadUsernameRequestsCount();
  }

  Future<void> _loadUsernameRequestsCount() async {
    try {
      final headers = await AdminAuthService.instance.headers();
      final res = await http
          .get(
              Uri.parse(
                  '${ApiConfig.workerUrl}/api/admin/username-change-requests'),
              headers: headers)
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final total =
            (data['total'] as int?) ?? (data['requests'] as List?)?.length ?? 0;
        setState(() => _openUsernameRequests = total);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('audit_tabs: silent catch -> $e');
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        color: const Color(0xFF100E0C),
        child: TabBar(
          controller: _ctrl,
          indicatorColor: widget.accent,
          labelColor: widget.accentBright,
          unselectedLabelColor: Colors.white38,
          labelStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          tabs: [
            const Tab(
                icon: Icon(Icons.history_rounded, size: 16), text: 'Protokoll'),
            Tab(
              icon: Stack(clipBehavior: Clip.none, children: [
                const Icon(Icons.edit_note_rounded, size: 16),
                if (_openUsernameRequests > 0)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 1),
                      decoration: WBBoxDecoration(
                        color: Colors.amberAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('$_openUsernameRequests',
                          style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
              ]),
              text: 'Namen',
            ),
          ],
        ),
      ),
      Expanded(
        child: TabBarView(
          controller: _ctrl,
          children: [
            _AuditLogTab(
                world: widget.world,
                accent: widget.accent,
                accentBright: widget.accentBright,
                isRootAdmin: widget.isRootAdmin),
            _UsernameRequestsTab(
              world: widget.world,
              accent: widget.accent,
              accentBright: widget.accentBright,
              onChanged: _loadUsernameRequestsCount,
            ),
          ],
        ),
      ),
    ]);
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// TAB – REPORTS-INBOX
// ═════════════════════════════════════════════════════════════════════════════
class _ReportsInboxTab extends StatefulWidget {
  final Color accent;
  final Color accentBright;
  final VoidCallback onChanged;
  final bool isRootAdmin;
  // Wer darf Meldungen loeschen/leeren? Admin + Root (Worker erzwingt es).
  final bool canDelete;

  /// Name written to the chat server when a message is deleted from here.
  final String adminName;

  /// Opens a person in the member list; null = not allowed.
  final void Function(String name)? onOpenUser;

  /// Sample rows for preview pictures; nothing is loaded then.
  final List<Map<String, dynamic>>? sample;
  const _ReportsInboxTab({
    required this.accent,
    required this.accentBright,
    required this.onChanged,
    this.isRootAdmin = false,
    this.canDelete = false,
    this.adminName = '',
    this.onOpenUser,
    this.sample,
  });

  @override
  State<_ReportsInboxTab> createState() => _ReportsInboxTabState();
}

class _ReportsInboxTabState extends State<_ReportsInboxTab> {
  List<Map<String, dynamic>> _reports = [];
  Map<String, int> _counts = {};
  Map<String, int> _byType = {};
  bool _loading = true;
  String _filterStatus = 'open';
  String _filterType = 'all';
  String? _error;

  // B2: KI-Moderation -- pro Report-ID das Triage-Ergebnis + laufende Calls.
  final Map<String, Map<String, dynamic>> _triage = {};
  final Set<String> _triaging = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _runTriage(Map<String, dynamic> r) async {
    final id = r['id'] as String?;
    if (id == null) return;
    setState(() => _triaging.add(id));
    final res = await WorldAdminServiceV162.triageReport(
      title: r['title']?.toString() ?? '',
      body: r['body']?.toString(),
      type: r['type']?.toString(),
    );
    if (!mounted) return;
    setState(() {
      _triaging.remove(id);
      if (res != null) _triage[id] = res;
    });
    if (res == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Die KI konnte das gerade nicht einschätzen.'),
        backgroundColor: meldungFehler,
      ));
    }
  }

  Color _sevColor(String sev) {
    switch (sev) {
      case 'kritisch':
        return Colors.red;
      case 'hoch':
        return Colors.orangeAccent;
      case 'mittel':
        return Colors.amber;
      default:
        return Colors.greenAccent;
    }
  }

  Widget _buildTriageResult(Map<String, dynamic> t) {
    final sev = (t['severity'] as String?) ?? 'mittel';
    final action = (t['action'] as String?) ?? '';
    final summary = (t['summary'] as String?) ?? '';
    final c = _sevColor(sev);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: WBBoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.auto_awesome, size: 12, color: c),
            const SizedBox(width: 4),
            Text('KI: ${sev.toUpperCase()}',
                style: TextStyle(
                    color: c, fontSize: 12, fontWeight: FontWeight.bold)),
          ]),
          if (summary.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(summary,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
          if (action.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('→ $action',
                style: TextStyle(
                    color: c.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    );
  }

  Future<void> _load() async {
    if (widget.sample != null) {
      _reports = widget.sample!;
      _loading = false;
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final uri = Uri.parse('${ApiConfig.workerUrl}/api/admin/reports')
          .replace(queryParameters: {
        if (_filterStatus != 'all') 'status': _filterStatus,
        if (_filterType != 'all') 'type': _filterType,
        'limit': '100',
      });
      final headers = await AdminAuthService.instance.headers();
      final res = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200 && mounted) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        setState(() {
          _reports = ((data['reports'] as List?) ?? const [])
              .cast<Map<String, dynamic>>();
          _counts =
              ((data['counts'] as Map?)?.cast<String, dynamic>() ?? const {})
                  .map((k, v) => MapEntry(k, (v as num).toInt()));
          _byType =
              ((data['by_type'] as Map?)?.cast<String, dynamic>() ?? const {})
                  .map((k, v) => MapEntry(k, (v as num).toInt()));
          _loading = false;
        });
      } else if (mounted) {
        setState(() {
          _error = _adminHttpErr(res.statusCode, res.body);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = _adminErr(e, what: 'Das Laden der Meldungen');
          _loading = false;
        });
      }
    }
  }

  Future<void> _setStatus(Map<String, dynamic> report, String status,
      {String? note}) async {
    final id = report['id'] as String?;
    if (id == null) return;
    try {
      final adminHeaders = await AdminAuthService.instance.headers();
      final res = await http
          .patch(
            Uri.parse('${ApiConfig.workerUrl}/api/admin/reports/$id'),
            headers: {
              'Content-Type': 'application/json',
              ...adminHeaders,
            },
            body: jsonEncode({
              'status': status,
              if (note != null) 'resolution_note': note,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(const {
                'reviewing': 'Meldung ist jetzt in Bearbeitung.',
                'resolved': 'Meldung als erledigt markiert.',
                'dismissed': 'Meldung verworfen.',
                'open': 'Meldung wieder geöffnet.',
              }[status] ??
              'Status geändert.'),
          backgroundColor: widget.accent,
        ));
        _load();
        widget.onChanged();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Das hat nicht geklappt: '
              '${_adminHttpErr(res.statusCode, res.body)}'),
          backgroundColor: meldungFehler,
        ));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Netzwerk. Bitte erneut versuchen.'),
        backgroundColor: meldungFehler,
      ));
    }
  }

  // Meldung loeschen (nur root_admin -- Worker prueft Rolle zusaetzlich).
  Future<void> _deleteReport(Map<String, dynamic> report) async {
    final id = report['id'] as String?;
    if (id == null) return;
    final sure = await _askAdmin(context,
        title: 'Meldung löschen?',
        text: '„${report['title'] ?? ''}“ verschwindet für immer. Willst du '
            'sie nur abschließen, wähle „Erledigt“ oder „Verwerfen“.');
    if (!sure || !mounted) return;
    final ok = await WorldAdminServiceV162.deleteReport(id);
    if (!mounted) return;
    if (ok) {
      setState(() => _reports.removeWhere((e) => e['id'] == id));
      widget.onChanged();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Meldung gelöscht'), backgroundColor: meldungErfolg));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Löschen hat nicht geklappt.'),
          backgroundColor: meldungFehler));
    }
  }

  static const _statusNames = {
    'open': 'Offen',
    'reviewing': 'In Arbeit',
    'resolved': 'Erledigt',
    'dismissed': 'Verworfen',
  };
  static const _typeNames = {
    'bug': 'Fehler',
    'content': 'Inhalt',
    'feedback': 'Rückmeldung',
    'voice': 'Sprache',
  };

  /// "Status „Offen“, Art „Fehler“", empty when nothing is filtered.
  String get _filterText => [
        if (_filterStatus != 'all') 'Status „${_statusNames[_filterStatus]}“',
        if (_filterType != 'all') 'Art „${_typeNames[_filterType]}“',
      ].join(', ');

  void _say(String text, {bool ok = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(text),
        backgroundColor:
            ok ? const Color(0xFF2E6B33) : const Color(0xFF8A3B22)));
  }

  Future<void> _clearReports() async {
    final filter = _filterText;
    final sure = await _askAdmin(context,
        title:
            filter.isEmpty ? 'Alle Meldungen löschen?' : 'Meldungen löschen?',
        text: filter.isEmpty
            ? 'Wirklich alle Meldungen löschen, auch die offenen? Das lässt '
                'sich nicht rückgängig machen.'
            : 'Gelöscht werden nur Meldungen mit $filter. Alle anderen '
                'bleiben. Das lässt sich nicht rückgängig machen.');
    if (!sure || !mounted) return;
    try {
      final n = await AdminDashboardApi.clearReports(
          status: _filterStatus, type: _filterType);
      _say(n == 1 ? 'Eine Meldung gelöscht.' : '$n Meldungen gelöscht.');
    } catch (e) {
      _say(_adminErr(e, what: 'Das Löschen'), ok: false);
    }
    if (!mounted) return;
    widget.onChanged();
    _load();
  }

  // ── Acting on what was reported ─────────────────────────────────────────

  Map<String, dynamic> _contextOf(Map<String, dynamic> r) => r['context'] is Map
      ? Map<String, dynamic>.from(r['context'] as Map)
      : const {};

  Future<void> _deleteReported(Map<String, dynamic> r) async {
    final c = _contextOf(r);
    final sure = await _askAdmin(context,
        title: 'Nachricht löschen?',
        text: 'Die gemeldete Nachricht verschwindet für alle aus dem Chat. '
            'Das lässt sich nicht rückgängig machen.');
    if (!sure || !mounted) return;
    try {
      await CloudflareApiService().deleteChatMessage(
        messageId: '${r['target_id']}',
        roomId: '${c['room_id'] ?? ''}',
        userId: '${c['author_id'] ?? ''}',
        username: widget.adminName.isEmpty ? 'Team' : widget.adminName,
        isAdmin: true,
      );
      _say('Nachricht gelöscht. Die Meldung kannst du jetzt abschließen.');
    } catch (_) {
      _say(
          'Löschen hat nicht geklappt. Vielleicht ist die Nachricht schon weg.',
          ok: false);
    }
  }

  /// Reports whose author id is the sign-in, not the profile.
  static const _bySignIn = {
    'chat_message',
    'community_post',
    'community_comment',
  };

  /// Removes a reported post or comment; the worker checks the rank, tells
  /// the author and closes the reports about it.
  Future<void> _removeReported(Map<String, dynamic> r) async {
    final post = _contextOf(r)['kind'] == 'community_post';
    final reason =
        await askRemoveReason(context, post ? 'Beitrag' : 'Kommentar');
    if (reason == null || !mounted) return;
    final problem = await const CommunityModeration()
        .remove(post ? 'post' : 'comment', '${r['target_id']}', reason);
    if (!mounted) return;
    _say(problem ?? 'Entfernt. Die Meldung ist abgeschlossen.',
        ok: problem == null);
    if (problem == null) _load();
  }

  Future<void> _muteReported(Map<String, dynamic> r) async {
    final c = _contextOf(r);
    final name = '${c['author'] ?? 'Diese Person'}';
    final reason = await _askReason(
      context,
      title: '24 Stunden stummschalten?',
      text: '$name kann 24 Stunden lang in keinem Chat schreiben. Danach geht '
          'es von selbst wieder. Der Grund wird der Person gezeigt.',
      action: 'Stummschalten',
    );
    if (reason == null || !mounted) return;
    try {
      await AdminDashboardApi.mute('${c['author_id']}',
          reason: reason, signInId: _bySignIn.contains(c['kind']));
      _say('$name ist für 24 Stunden stumm.');
    } catch (e) {
      _say(_adminErr(e, what: 'Das Stummschalten'), ok: false);
    }
  }

  /// What the report is about, in words instead of raw data.
  List<String> _contextLines(Map<String, dynamic> r) {
    final c = _contextOf(r);
    const names = {
      'world': 'Welt',
      'room_id': 'Raum',
      'room': 'Raum',
      'author': 'Geschrieben von',
      'reason': 'Grund',
      'screen': 'Seite',
      'app_version': 'App-Version',
      'version': 'App-Version',
      'device': 'Gerät',
    };
    const reasons = {
      'spam': 'Werbung',
      'hate': 'Hass',
      'abuse': 'Beleidigung',
      'misinfo': 'Falsche Angaben',
    };
    return [
      for (final e in c.entries)
        if (names[e.key] != null &&
            '${e.value ?? ''}'.isNotEmpty &&
            e.value != 'other')
          '${names[e.key]}: ${switch (e.key) {
            'world' => _adminWorldName(e.value),
            'room_id' ||
            'room' =>
              _adminWorldName('${e.value}'.replaceFirst('-allgemein', '')),
            'reason' => reasons['${e.value}'] ?? '${e.value}',
            _ => '${e.value}',
          }}',
    ];
  }

  Widget _actBtn(IconData icon, String text, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 20),
          label: Text(text),
          style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white24),
              minimumSize: const Size.fromHeight(48)),
        ),
      );

  List<Widget> _reportActions(BuildContext sheet, Map<String, dynamic> r) {
    final c = _contextOf(r);
    final author = '${c['author'] ?? ''}';
    final hasId = '${c['author_id'] ?? ''}'.isNotEmpty;
    void run(void Function() f) {
      Navigator.pop(sheet);
      f();
    }

    final list = [
      if (c['kind'] == 'chat_message' && '${r['target_id'] ?? ''}'.isNotEmpty)
        _actBtn(Icons.delete_rounded, 'Nachricht löschen',
            () => run(() => _deleteReported(r))),
      if ((c['kind'] == 'community_post' || c['kind'] == 'community_comment') &&
          '${r['target_id'] ?? ''}'.isNotEmpty)
        _actBtn(
            Icons.delete_rounded,
            c['kind'] == 'community_post'
                ? 'Beitrag entfernen'
                : 'Kommentar entfernen',
            () => run(() => _removeReported(r))),
      if (hasId)
        _actBtn(Icons.volume_off_rounded, '24 Stunden stummschalten',
            () => run(() => _muteReported(r))),
      if (author.isNotEmpty && widget.onOpenUser != null)
        _actBtn(Icons.person_rounded, '@$author ansehen',
            () => run(() => widget.onOpenUser!(author))),
    ];
    return [if (list.isNotEmpty) const SizedBox(height: 16), ...list];
  }

  Future<void> _showDetail(Map<String, dynamic> r) async {
    final noteCtrl = TextEditingController();
    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D0B0A),
      isScrollControlled: true,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.78,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Center(
                child: Container(
              width: 42,
              height: 4,
              decoration: WBBoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            )),
            const SizedBox(height: 16),
            Row(children: [
              _typeChip(r['type'] as String? ?? '?', big: true),
              const SizedBox(width: 8),
              _severityChip(r['severity'] as String? ?? 'medium'),
              const Spacer(),
              _statusChip(r['status'] as String? ?? 'open'),
            ]),
            const SizedBox(height: 14),
            Text(r['title']?.toString() ?? '',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(
                '@${r['username'] ?? 'anonym'} · ${_fmt(r['created_at'] as String? ?? '')}',
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
            if ((r['body'] as String?)?.isNotEmpty == true) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SelectableText(r['body'].toString(),
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13, height: 1.5)),
              ),
            ],
            for (final line in _contextLines(r))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(line,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14)),
              ),
            ..._reportActions(ctx, r),
            if ((r['resolution_note'] as String?)?.isNotEmpty == true) ...[
              const SizedBox(height: 14),
              const Text('So wurde entschieden',
                  style: TextStyle(
                      color: Colors.white60, fontSize: 12, letterSpacing: 2)),
              const SizedBox(height: 4),
              Text(r['resolution_note'].toString(),
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
              Text(
                  '— @${r['reviewed_by'] ?? '?'} · ${_fmt(r['reviewed_at'] as String? ?? '')}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ],
            const SizedBox(height: 22),
            const Text('Bearbeiten',
                style: TextStyle(
                    color: Colors.white54, fontSize: 12, letterSpacing: 1.5)),
            const SizedBox(height: 8),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              maxLength: 400,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Notiz/Lösung (optional)',
                hintStyle: const TextStyle(color: Colors.white60),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.04),
                border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.white12),
                ),
                enabledBorder: WBInsetBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.white12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _setStatus(r, 'reviewing',
                      note: noteCtrl.text.trim().isEmpty
                          ? null
                          : noteCtrl.text.trim());
                },
                icon: const Icon(Icons.remove_red_eye_rounded, size: 16),
                label: const Text('In Arbeit'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: Colors.black),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _setStatus(r, 'resolved',
                      note: noteCtrl.text.trim().isEmpty
                          ? null
                          : noteCtrl.text.trim());
                },
                icon: const Icon(Icons.check_circle_rounded, size: 16),
                label: const Text('Erledigt'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _setStatus(r, 'dismissed',
                      note: noteCtrl.text.trim().isEmpty
                          ? null
                          : noteCtrl.text.trim());
                },
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Verwerfen'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade700,
                    foregroundColor: Colors.white),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _setStatus(r, 'open');
                },
                icon: const Icon(Icons.replay_rounded, size: 16),
                label: const Text('Erneut öffnen'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white),
              ),
              if (widget.canDelete)
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _deleteReport(r);
                  },
                  icon: const Icon(Icons.delete_forever_rounded, size: 16),
                  label: const Text('Löschen'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade900,
                      foregroundColor: Colors.white),
                ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _typeChip(String type, {bool big = false}) {
    final String label;
    final Color color;
    switch (type) {
      case 'bug':
        label = 'Fehler';
        color = Colors.red;
        break;
      case 'content':
        label = 'Inhalt';
        color = Colors.orange;
        break;
      case 'feedback':
        label = 'Rückmeldung';
        color = Colors.blue;
        break;
      case 'voice':
        label = 'Sprache';
        color = Colors.purple;
        break;
      default:
        label = '?';
        color = Colors.grey;
    }
    return Container(
      padding:
          EdgeInsets.symmetric(horizontal: big ? 10 : 6, vertical: big ? 5 : 2),
      decoration: WBBoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(big ? 10 : 6),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color,
              fontSize: big ? 13 : 12,
              fontWeight: FontWeight.bold)),
    );
  }

  Widget _severityChip(String sev) {
    final String label;
    final Color color;
    switch (sev) {
      case 'low':
        label = 'Niedrig';
        color = Colors.grey;
        break;
      case 'high':
        label = 'Hoch';
        color = Colors.orange;
        break;
      case 'critical':
        label = 'Dringend';
        color = Colors.red;
        break;
      case 'medium':
      default:
        label = 'Mittel';
        color = Colors.blue;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: WBBoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label,
          style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5)),
    );
  }

  Widget _statusChip(String status) {
    final String label;
    final Color color;
    switch (status) {
      case 'reviewing':
        label = 'In Arbeit';
        color = const Color(0xFFFFC107);
        break;
      case 'resolved':
        label = 'Erledigt';
        color = Colors.green;
        break;
      case 'dismissed':
        label = 'Verworfen';
        color = Colors.grey;
        break;
      case 'open':
      default:
        label = 'Offen';
        color = Colors.redAccent;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: WBBoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1)),
    );
  }

  String _fmt(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}. ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }

  Widget _filterPill(String label, String value, String current, int? count,
      void Function(String) onTap) {
    final sel = current == value;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: WBBoxDecoration(
          color: sel
              ? widget.accent.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: sel ? widget.accent : Colors.transparent),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label,
              style: TextStyle(
                  color: sel ? widget.accentBright : Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          if (count != null && count > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('$count',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // Filter-Leiste
      Container(
        color: const Color(0xFF100E0C),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Status',
                style: TextStyle(
                    color: Colors.white60, fontSize: 12, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            SizedBox(
                height: 30,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _filterPill('Offen', 'open', _filterStatus, _counts['open'],
                        (v) {
                      setState(() => _filterStatus = v);
                      _load();
                    }),
                    _filterPill('In Arbeit', 'reviewing', _filterStatus,
                        _counts['reviewing'], (v) {
                      setState(() => _filterStatus = v);
                      _load();
                    }),
                    _filterPill('Erledigt', 'resolved', _filterStatus,
                        _counts['resolved'], (v) {
                      setState(() => _filterStatus = v);
                      _load();
                    }),
                    _filterPill('Verworfen', 'dismissed', _filterStatus,
                        _counts['dismissed'], (v) {
                      setState(() => _filterStatus = v);
                      _load();
                    }),
                    _filterPill('Alle', 'all', _filterStatus, null, (v) {
                      setState(() => _filterStatus = v);
                      _load();
                    }),
                  ],
                )),
            const SizedBox(height: 8),
            const Text('Art',
                style: TextStyle(
                    color: Colors.white60, fontSize: 12, letterSpacing: 1.5)),
            const SizedBox(height: 4),
            SizedBox(
                height: 30,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _filterPill('Alle', 'all', _filterType, null, (v) {
                      setState(() => _filterType = v);
                      _load();
                    }),
                    _filterPill('Fehler', 'bug', _filterType, _byType['bug'],
                        (v) {
                      setState(() => _filterType = v);
                      _load();
                    }),
                    _filterPill(
                        'Inhalt', 'content', _filterType, _byType['content'],
                        (v) {
                      setState(() => _filterType = v);
                      _load();
                    }),
                    _filterPill('Rückmeldung', 'feedback', _filterType,
                        _byType['feedback'], (v) {
                      setState(() => _filterType = v);
                      _load();
                    }),
                    _filterPill(
                        'Sprache', 'voice', _filterType, _byType['voice'], (v) {
                      setState(() => _filterType = v);
                      _load();
                    }),
                  ],
                )),
            // Admin+: alle (gefilterten) Meldungen loeschen.
            if (widget.canDelete && _reports.isNotEmpty) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _clearReports,
                  icon: const Icon(Icons.delete_sweep_rounded,
                      size: 16, color: Colors.redAccent),
                  label: Text(
                      _filterText.isEmpty
                          ? 'Alle Meldungen löschen'
                          : 'Nur diese Auswahl löschen',
                      style: const TextStyle(
                          color: Colors.redAccent, fontSize: 12)),
                ),
              ),
            ],
          ],
        ),
      ),

      Expanded(
        child: _loading
            ? const WBListLoading()
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.error_outline_rounded,
                            color: Colors.redAccent, size: 40),
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13),
                            textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                            onPressed: _load, child: const Text('Neu laden')),
                      ]),
                    ),
                  )
                : _reports.isEmpty
                    ? RefreshIndicator(
                        color: widget.accent,
                        onRefresh: () async => _load(),
                        child: ListView(children: const [
                          SizedBox(height: 80),
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: Column(children: [
                                Icon(Icons.inbox_rounded,
                                    color: Colors.white24, size: 60),
                                SizedBox(height: 12),
                                Text('Hier ist keine Meldung.',
                                    style: TextStyle(
                                        color: Colors.white54, fontSize: 13)),
                              ]),
                            ),
                          ),
                        ]),
                      )
                    : RefreshIndicator(
                        color: widget.accent,
                        onRefresh: () async => _load(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _reports.length,
                          itemBuilder: (_, i) {
                            final r = _reports[i];
                            final card = Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => _showDetail(r),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: WBBoxDecoration(
                                      color: const Color(0xFF161311),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.white12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(children: [
                                          _typeChip(
                                              r['type'] as String? ?? '?'),
                                          const SizedBox(width: 6),
                                          _severityChip(
                                              r['severity'] as String? ??
                                                  'medium'),
                                          const Spacer(),
                                          _statusChip(
                                              r['status'] as String? ?? 'open'),
                                        ]),
                                        const SizedBox(height: 8),
                                        Text(r['title']?.toString() ?? '',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis),
                                        if ((r['body'] as String?)
                                                ?.isNotEmpty ==
                                            true) ...[
                                          const SizedBox(height: 4),
                                          Text(r['body'].toString(),
                                              style: const TextStyle(
                                                  color: Colors.white54,
                                                  fontSize: 12,
                                                  height: 1.3),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis),
                                        ],
                                        const SizedBox(height: 6),
                                        Row(children: [
                                          Expanded(
                                            child: Text(
                                                '@${r['username'] ?? 'anonym'} · ${_fmt(r['created_at'] as String? ?? '')}',
                                                style: const TextStyle(
                                                    color: Colors.white60,
                                                    fontSize: 12)),
                                          ),
                                          if (_triage[r['id']] == null)
                                            TextButton.icon(
                                              onPressed:
                                                  _triaging.contains(r['id'])
                                                      ? null
                                                      : () => _runTriage(r),
                                              icon: _triaging.contains(r['id'])
                                                  ? const SizedBox(
                                                      width: 12,
                                                      height: 12,
                                                      child:
                                                          CircularProgressIndicator(
                                                              strokeWidth: 2))
                                                  : const Icon(
                                                      Icons.auto_awesome,
                                                      size: 13),
                                              label: const Text('KI-Analyse',
                                                  style:
                                                      TextStyle(fontSize: 12)),
                                              style: TextButton.styleFrom(
                                                foregroundColor:
                                                    widget.accentBright,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8),
                                                minimumSize: const Size(0, 48),
                                              ),
                                            ),
                                        ]),
                                        if (_triage[r['id']] != null) ...[
                                          const SizedBox(height: 6),
                                          _buildTriageResult(_triage[r['id']]!),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                            if (!widget.canDelete) return card;
                            final id = r['id'] as String?;
                            if (id == null) return card;
                            // Admin+: per Swipe loeschbar.
                            return Dismissible(
                              key: ValueKey('report_$id'),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding:
                                    const EdgeInsets.only(right: 20, bottom: 8),
                                child: const Icon(Icons.delete_forever_rounded,
                                    color: Colors.redAccent),
                              ),
                              confirmDismiss: (_) async {
                                await _deleteReport(r);
                                return false; // _deleteReport pflegt Liste selbst.
                              },
                              child: card,
                            );
                          },
                        ),
                      ),
      ),
    ]);
  }
}

class _AuditLogTab extends StatefulWidget {
  final String world;
  final Color accent;
  final Color accentBright;
  final bool isRootAdmin;
  final String initialQuery;

  /// Sample rows for preview pictures; nothing is loaded then.
  final List<Map<String, dynamic>>? sample;
  const _AuditLogTab(
      {required this.world,
      required this.accent,
      required this.accentBright,
      this.isRootAdmin = false,
      this.initialQuery = '',
      this.sample});

  @override
  State<_AuditLogTab> createState() => _AuditLogTabState();
}

class _AuditLogTabState extends State<_AuditLogTab> {
  late final _search = TextEditingController(text: widget.initialQuery);
  List<Map<String, dynamic>> _logs = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  bool _undoing = false;
  String _group = 'all';
  String _range = 'all'; // 'today' | '7d' | '30d' | 'all'
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  DateTime? _time(Map<String, dynamic> l) =>
      DateTime.tryParse('${l['timestamp'] ?? l['created_at'] ?? ''}')
          ?.toLocal();

  Future<void> _load({bool more = false}) async {
    if (widget.sample != null) {
      _logs = widget.sample!;
      _loading = false;
      _hasMore = true;
      return;
    }
    setState(() {
      _loading = !more;
      _loadingMore = more;
      _error = null;
    });
    try {
      final page = await AdminDashboardApi.log(
          before: more && _logs.isNotEmpty
              ? '${_logs.last['timestamp'] ?? ''}'
              : null);
      if (!mounted) return;
      setState(() {
        _logs = [if (more) ..._logs, ...page.rows];
        _hasMore = page.hasMore;
      });
    } catch (e) {
      if (!mounted) return;
      final text = _adminErr(e, what: 'Das Laden des Protokolls');
      if (more) {
        _toast(text, ok: false);
      } else {
        setState(() => _error = text);
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  bool _inRange(DateTime? t) {
    if (_range == 'all' || t == null) return true;
    final now = DateTime.now();
    if (_range == 'today') {
      return t.year == now.year && t.month == now.month && t.day == now.day;
    }
    return now.difference(t).inDays < (_range == '7d' ? 7 : 30);
  }

  List<Map<String, dynamic>> get _shown {
    final q = _search.text.trim().toLowerCase();
    return _logs.where((l) {
      if (_group != 'all' && auditGroup('${l['action'] ?? ''}') != _group) {
        return false;
      }
      if (!_inRange(_time(l))) return false;
      return q.isEmpty ||
          '${auditSentence(l)} ${auditExtra(l)}'.toLowerCase().contains(q);
    }).toList();
  }

  void _toast(String m, {bool ok = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(m),
        backgroundColor:
            ok ? const Color(0xFF2E6B33) : const Color(0xFF8A3B22)));
  }

  Future<void> _copyTable(List<Map<String, dynamic>> rows) async {
    String cell(String s) =>
        '"${s.replaceAll('"', '""').replaceAll('\n', ' ')}"';
    final text = [
      'Zeit;Was;Mehr',
      for (final l in rows)
        [
          cell(_adminWhen(l['timestamp'])),
          cell(auditSentence(l)),
          cell(auditExtra(l)),
        ].join(';'),
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    _toast('${rows.length} Einträge als Tabelle kopiert.');
  }

  Future<void> _undo(Map<String, dynamic> l) async {
    final sure = await _askAdmin(
      context,
      title: 'Rückgängig machen?',
      text: auditSentence(l),
      action: 'Rückgängig machen',
      danger: false,
    );
    if (!sure || !mounted) return;
    setState(() => _undoing = true);
    try {
      await AdminDashboardApi.undo('${l['id']}');
      _toast('Das ist rückgängig gemacht.');
      await _load();
    } catch (e) {
      _toast(_adminErr(e, what: 'Das Zurücknehmen'), ok: false);
    } finally {
      if (mounted) setState(() => _undoing = false);
    }
  }

  Future<void> _deleteEntry(Map<String, dynamic> l) async {
    final logId = '${l['log_id'] ?? ''}';
    final sure = await _askAdmin(context,
        title: 'Eintrag löschen?',
        text: '${auditSentence(l)}\n\nDanach ist nicht mehr zu sehen, dass '
            'das passiert ist. Das lässt sich nicht rückgängig machen.');
    if (!sure) return;
    final ok = await WorldAdminServiceV162.deleteAuditEntry(
        world: widget.world, logId: logId);
    if (!mounted) return;
    if (ok) setState(() => _logs.removeWhere((e) => e['log_id'] == logId));
    _toast(
        ok
            ? 'Eintrag gelöscht.'
            : 'Löschen hat nicht geklappt: ${_lastAdminError()}',
        ok: ok);
  }

  Future<void> _clearAll() async {
    final sure = await _askAdmin(context,
        title: 'Ganzes Protokoll löschen?',
        text: 'Alle Einträge verschwinden für immer, auch die älteren, die '
            'hier noch nicht zu sehen sind.',
        action: 'Alles löschen');
    if (!sure) return;
    final ok = await WorldAdminServiceV162.clearAuditLog(world: widget.world);
    if (!mounted) return;
    _toast(
        ok
            ? 'Protokoll geleert.'
            : 'Leeren hat nicht geklappt: ${_lastAdminError()}',
        ok: ok);
    if (ok) _load();
  }

  Widget _chips(Map<String, String> items, String value,
          ValueChanged<String> onChanged) =>
      SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            for (final e in items.entries)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(e.value,
                      style: TextStyle(
                          fontSize: 13,
                          color: value == e.key ? _kAdminInk : Colors.white)),
                  selected: value == e.key,
                  showCheckmark: false,
                  backgroundColor: const Color(0xFF1F1B17),
                  selectedColor: widget.accentBright,
                  onSelected: (_) => setState(() => onChanged(e.key)),
                ),
              ),
          ],
        ),
      );

  Widget _row(Map<String, dynamic> l) {
    final action = '${l['action'] ?? ''}';
    final group = auditGroup(action);
    final extra = auditExtra(l);
    final color = action.contains('delete') || group == 'sperren'
        ? _kAdminAlert
        : widget.accentBright;
    final undo = widget.isRootAdmin && l['undo_payload'] != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: WBBoxDecoration(
        color: const Color(0xFF161311),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(_auditIcon(group, action), color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(auditSentence(l),
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, height: 1.35)),
            if (extra.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(extra,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 13, height: 1.35)),
              ),
            const SizedBox(height: 3),
            Text(_adminWhen(l['timestamp']),
                style: const TextStyle(color: Colors.white60, fontSize: 13)),
            if (undo)
              TextButton.icon(
                onPressed: _undoing ? null : () => _undo(l),
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: const Text('Rückgängig'),
                style: TextButton.styleFrom(
                    foregroundColor: widget.accentBright,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 44)),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _item(Map<String, dynamic> l) {
    final logId = '${l['log_id'] ?? ''}';
    // Only real log entries can go; edited and deleted chat messages are
    // read from the chat itself.
    if (!widget.isRootAdmin || !logId.startsWith('audit_')) return _row(l);
    return Dismissible(
      key: ValueKey(logId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20, bottom: 8),
        child:
            const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
      ),
      confirmDismiss: (_) async {
        await _deleteEntry(l);
        return false;
      },
      child: _row(l),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = _shown;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 4),
        child: Row(children: [
          Expanded(
            child: _AdminSearchField(
              controller: _search,
              hint: 'Name oder was passiert ist',
              onChanged: (_) => setState(() {}),
            ),
          ),
          IconButton(
            tooltip: 'Aktualisieren',
            icon: Icon(Icons.refresh_rounded, color: widget.accentBright),
            onPressed: _loading ? null : _load,
          ),
          PopupMenuButton<String>(
            tooltip: 'Mehr',
            color: const Color(0xFF201B18),
            iconColor: Colors.white70,
            onSelected: (v) => v == 'copy' ? _copyTable(rows) : _clearAll(),
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: 'copy',
                  child: Text('Als Tabelle kopieren',
                      style: TextStyle(color: Colors.white))),
              if (widget.isRootAdmin)
                const PopupMenuItem(
                    value: 'clear',
                    child: Text('Ganzes Protokoll löschen',
                        style: TextStyle(color: _kAdminAlert))),
            ],
          ),
        ]),
      ),
      _chips(const {
        'all': 'Immer',
        'today': 'Heute',
        '7d': '7 Tage',
        '30d': '30 Tage',
      }, _range, (v) => _range = v),
      _chips(_auditGroups, _group, (v) => _group = v),
      const SizedBox(height: 6),
      Expanded(
        child: _loading
            ? const WBListLoading()
            : _error != null
                ? _AdminLoadError(message: _error!, onRetry: _load)
                : RefreshIndicator(
                    onRefresh: _load,
                    color: widget.accent,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                      itemCount: rows.length + 1,
                      itemBuilder: (_, i) {
                        if (i < rows.length) return _item(rows[i]);
                        return Column(children: [
                          if (rows.isEmpty)
                            const _EmptyHint('Dazu gibt es keinen Eintrag.'),
                          if (_hasMore)
                            _OlderButton(
                                busy: _loadingMore,
                                onTap: () => _load(more: true)),
                        ]);
                      },
                    ),
                  ),
      ),
    ]);
  }
}
