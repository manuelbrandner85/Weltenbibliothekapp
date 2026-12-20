// v123: Steuerung Tab -- Feature Flags, Maintenance, Announcements, Content Queue, Banner.
// Root-Admin only (canManageKillSwitch). Admin+ for announcements and content queue.
part of '../world_admin_dashboard.dart';

// ═══════════════════════════════════════════════════════════════════════════
// STEUERUNG TAB
// ═══════════════════════════════════════════════════════════════════════════
class _ControlTab extends StatefulWidget {
  final Color accent, accentBright;
  final AdminState admin;
  const _ControlTab(
      {required this.accent, required this.accentBright, required this.admin});

  @override
  State<_ControlTab> createState() => _ControlTabState();
}

class _ControlTabState extends State<_ControlTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  static const _tabs = ['Infokarten', 'Geplante Nachrichten', 'Inhalte'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      TabBar(
        controller: _tabCtrl,
        indicatorColor: widget.accent,
        labelColor: widget.accentBright,
        unselectedLabelColor: Colors.white38,
        tabs: _tabs.map((t) => Tab(text: t)).toList(),
      ),
      Expanded(
        child: TabBarView(
          controller: _tabCtrl,
          children: [
            _FeatureFlagsPanel(
                accent: widget.accent,
                accentBright: widget.accentBright,
                admin: widget.admin),
            _AnnouncementsPanel(
                accent: widget.accent,
                accentBright: widget.accentBright,
                admin: widget.admin),
            _ContentQueuePanel(
                accent: widget.accent,
                accentBright: widget.accentBright,
                admin: widget.admin),
          ],
        ),
      ),
    ]);
  }
}

// ── Feature Flags Panel ("Schalter") ──────────────────────────────────────
// Only the switches an app feature reads (RemoteSwitches.knownKeys): the
// maintenance notice for the whole app and one notice per world.
class _FeatureFlagsPanel extends StatefulWidget {
  final Color accent, accentBright;
  final AdminState admin;

  /// Screenshot tests only: show these rows instead of loading.
  final List<Map<String, dynamic>>? previewFlags;
  const _FeatureFlagsPanel(
      {required this.accent,
      required this.accentBright,
      required this.admin,
      this.previewFlags});

  @override
  State<_FeatureFlagsPanel> createState() => _FeatureFlagsPanelState();
}

/// Admin "Schalter" page with sample rows (screenshot tests only).
Widget adminFlagsPreview() {
  final now = DateTime.now();
  String ago(int minutes) =>
      now.subtract(Duration(minutes: minutes)).toUtc().toIso8601String();
  return Scaffold(
    backgroundColor: _kAdminBg,
    body: SafeArea(
      child: _FeatureFlagsPanel(
        accent: const Color(0xFFD4AF37),
        accentBright: const Color(0xFFF2D27A),
        admin: const AdminState(
            isAdmin: true,
            isRootAdmin: true,
            isModerator: false,
            world: 'all',
            backendVerified: true,
            username: 'Weltenhüter',
            role: 'root_admin'),
        previewFlags: [
          {
            'key': 'maintenance',
            'enabled': true,
            'value': NoticeValue(
                    text: 'Wir ziehen auf einen neuen Server um.',
                    end: DateTime(now.year, now.month, now.day, 22))
                .encode(),
            'updated_by': 'Weltenhüter',
            'updated_at': ago(12),
          },
          {
            'key': 'banner_energie',
            'enabled': true,
            'world': 'energie',
            'value': NoticeValue(
                    text: 'Heute Abend gemeinsame Meditation um 21 Uhr.',
                    kind: NoticeKind.good,
                    until: now.add(const Duration(hours: 3)))
                .encode(),
            'updated_by': 'Weltenhüter',
            'updated_at': ago(90),
          },
          {
            'key': 'banner_materie',
            'enabled': true,
            'world': 'materie',
            'value': const NoticeValue(
                    text: 'Die Karte lädt gerade langsamer.',
                    kind: NoticeKind.warn)
                .encode(),
            'updated_by': 'Weltenhüter',
            'updated_at': ago(60 * 26),
          },
          {
            'key': 'banner_ursprung',
            'enabled': true,
            'world': 'ursprung',
            'value': null,
          },
          {
            'key': 'banner_vorhang',
            'enabled': false,
            'world': 'vorhang',
            'value': NoticeValue(
                    text: 'Neue Lektionen sind da.',
                    until: now.subtract(const Duration(hours: 2)))
                .encode(),
            'updated_by': 'Weltenhüter',
            'updated_at': ago(60 * 24 * 3),
          },
        ],
      ),
    ),
  );
}

class _FeatureFlagsPanelState extends State<_FeatureFlagsPanel> {
  Map<String, Map<String, dynamic>> _flags = {};
  bool _loading = true;
  bool _processing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final preview = widget.previewFlags;
    if (preview != null) {
      _flags = _byKey(preview);
      _loading = false;
    } else {
      _load();
    }
  }

  static Map<String, Map<String, dynamic>> _byKey(
      List<Map<String, dynamic>> rows) {
    final out = <String, Map<String, dynamic>>{};
    for (final r in rows) {
      final k = r['key']?.toString() ?? '';
      // Rows no app feature reads stay hidden.
      if (RemoteSwitches.knownKeys.contains(k)) out[k] = r;
    }
    return out;
  }

  Future<void> _load() async {
    try {
      final flags =
          await WorldAdminServiceV162.getFeatureFlags(throwOnError: true);
      if (mounted) {
        setState(() {
          _flags = _byKey(flags);
          _loading = false;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _adminErr(e, what: 'Das Laden der Schalter');
        });
      }
    }
  }

  static String? _worldOf(String key) =>
      key.startsWith('banner_') ? key.substring(7) : null;

  static String _worldName(String w) =>
      w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}';

  static String _title(String key) {
    if (key == 'maintenance') return 'Wartung (ganze App)';
    return 'Infokarte in ${_worldName(_worldOf(key) ?? '')}';
  }

  Map<String, dynamic> _row(String key) =>
      _flags[key] ?? {'key': key, 'enabled': false, 'world': _worldOf(key)};

  void _snack(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? Colors.red.shade800 : const Color(0xFF201B18),
    ));
  }

  /// Writes one switch. [value] is sent as stored text (null clears it).
  Future<bool> _write(String key, bool enabled, String? value) {
    final row = _row(key);
    return WorldAdminServiceV162.setFeatureFlag(
      key: key,
      enabled: enabled,
      world: row['world'] as String? ?? _worldOf(key),
      value: (value == null || value.trim().isEmpty) ? null : value,
      adminUsername: widget.admin.username,
    );
  }

  Future<NoticeValue?> _openEditor(String key,
      {String? title, NoticeValue? initial, String? saveLabel}) {
    return showDialog<NoticeValue>(
      context: context,
      builder: (ctx) => _NoticeEditorDialog(
        title: title ?? _title(key),
        initial: initial ?? NoticeValue.parse(_row(key)['value'] as String?),
        maintenance: key == 'maintenance',
        accent: widget.accent,
        saveLabel: saveLabel ?? 'Speichern',
        world: key == 'banner_all' ? 'alle' : _worldOf(key),
        suggest: _fetchNoticeSuggestions,
      ),
    );
  }

  Future<void> _toggle(String key, bool enable) async {
    if (_processing) return;
    final row = _row(key);
    final raw = row['value'] as String?;
    final current = NoticeValue.parse(raw);
    final isMaintenance = key == 'maintenance';
    String? value = raw;
    if (enable &&
        (isMaintenance ||
            current.text.isEmpty ||
            current.expiredAt(DateTime.now()))) {
      // Without a (valid) text users would see nothing: ask for it first.
      final v = await _openEditor(key,
          initial: current.expiredAt(DateTime.now())
              ? NoticeValue(text: current.text, kind: current.kind)
              : current,
          saveLabel: 'Einschalten');
      if (v == null) return; // cancelled: switch stays off
      if (!isMaintenance && v.text.isEmpty) {
        _snack('Ohne Text sehen Nutzer nichts. Der Schalter bleibt aus.');
        return;
      }
      value = v.encode();
    }
    setState(() => _processing = true);
    final ok = await _write(key, enable, value);
    if (!mounted) return;
    setState(() => _processing = false);
    if (ok) {
      _snack(enable
          ? '${_title(key)} ist jetzt an'
          : '${_title(key)} ist jetzt aus');
      _load();
    } else {
      _snack('Schalter ließ sich nicht umstellen: ${_lastAdminError()}',
          error: true);
    }
  }

  Future<void> _edit(String key) async {
    if (_processing) return;
    final v = await _openEditor(key);
    if (v == null || !mounted) return;
    var enabled = _row(key)['enabled'] as bool? ?? false;
    final turnedOff = enabled && key != 'maintenance' && v.text.isEmpty;
    if (turnedOff) enabled = false;
    setState(() => _processing = true);
    final saved = await _write(key, enabled, v.encode());
    if (!mounted) return;
    setState(() => _processing = false);
    if (saved) {
      _snack(turnedOff
          ? 'Text gelöscht. Die Infokarte ist jetzt aus.'
          : 'Text gespeichert');
      _load();
    } else {
      _snack('Text ließ sich nicht speichern: ${_lastAdminError()}',
          error: true);
    }
  }

  /// Same text, kind and end for all four world notices, all switched on.
  Future<void> _editAllWorlds() async {
    if (_processing) return;
    final v = await _openEditor('banner_all',
        title: 'Ein Text für alle Welten',
        initial: const NoticeValue(),
        saveLabel: 'In allen Welten zeigen');
    if (v == null || !mounted) return;
    if (v.text.isEmpty) {
      _snack('Ohne Text sehen Nutzer nichts. Nichts geändert.');
      return;
    }
    setState(() => _processing = true);
    final failed = <String>[];
    for (final w in RemoteSwitches.worlds) {
      final ok = await _write('banner_$w', true, v.encode());
      if (!ok) failed.add(_worldName(w));
    }
    if (!mounted) return;
    setState(() => _processing = false);
    if (failed.isEmpty) {
      _snack('Die Infokarte ist jetzt in allen vier Welten an');
    } else {
      _snack('Nicht gespeichert für: ${failed.join(', ')}', error: true);
    }
    _load();
  }

  Future<void> _preview(String key) async {
    final row = _row(key);
    final enabled = row['enabled'] as bool? ?? false;
    final n = RemoteNotice.fromValue(key, row['value'] as String?);
    final w = _worldOf(key);
    await showDialog<void>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(16)),
        title: const Text('So sieht es aus',
            style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                w == null
                    ? 'Oben auf der Startseite und in allen Welten:'
                    : 'Oben in der Welt ${_worldName(w)}:',
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 10),
            if (n != null)
              WbRemoteNoticeCard(notice: n)
            else
              const _FlagWarning(
                  'Nichts zu sehen: kein Text eingetragen oder abgelaufen.'),
            if (!enabled) ...[
              const SizedBox(height: 10),
              const Text('Der Schalter ist aus. Nutzer sehen das gerade nicht.',
                  style: TextStyle(color: Colors.white60, fontSize: 13)),
            ],
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Schließen',
                  style: TextStyle(color: Colors.white70))),
        ],
      ),
    );
  }

  static String _ago(DateTime t, DateTime now) {
    final d = now.difference(t);
    if (d.inMinutes < 1) return 'gerade eben';
    if (d.inMinutes < 60) return 'vor ${d.inMinutes} Min.';
    if (d.inHours < 24) return 'vor ${d.inHours} Std.';
    if (d.inDays < 7) {
      return d.inDays == 1 ? 'vor 1 Tag' : 'vor ${d.inDays} Tagen';
    }
    final l = t.toLocal();
    return 'am ${l.day}.${l.month}.${l.year}';
  }

  Widget _sectionHeader(String title, String sub, {Widget? action}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(
                    color: widget.accentBright,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
            const SizedBox(height: 2),
            Text(sub,
                style: const TextStyle(color: Colors.white60, fontSize: 13)),
          ]),
        ),
        if (action != null) action,
      ]),
    );
  }

  Widget _flagCard(String key, bool isRoot) {
    final row = _row(key);
    final enabled = row['enabled'] as bool? ?? false;
    final isMaintenance = key == 'maintenance';
    final now = DateTime.now();
    final v = NoticeValue.parse(row['value'] as String?);
    final kind = isMaintenance ? NoticeKind.maintenance : v.kind;
    final kindColor = WbRemoteNoticeCard.colorFor(kind);
    final expired = v.expiredAt(now);
    final updatedAt = DateTime.tryParse(row['updated_at']?.toString() ?? '');
    final by = row['updated_by']?.toString().trim() ?? '';
    final live = enabled && !expired && (isMaintenance || v.text.isNotEmpty);

    final lines = <Widget>[];
    if (v.text.isNotEmpty) {
      lines.add(Text(v.text,
          style: const TextStyle(
              color: Colors.white, fontSize: 14, height: 1.35)));
    } else if (isMaintenance) {
      lines.add(const Text(
          'Kein eigener Text: Nutzer sehen den Standardtext '
          '"${RemoteSwitches.maintenanceText}"',
          style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35)));
    } else {
      lines.add(
          const _FlagWarning('Kein Text eingetragen – Nutzer sehen nichts'));
    }
    final status = <String>[
      if (!isMaintenance && v.text.isNotEmpty) NoticeKind.label(v.kind),
      if (v.until != null && !expired)
        'endet ${NoticeValue.timeLabel(v.until!, now)}',
      if (isMaintenance && v.end != null && v.end!.isAfter(now))
        'voraussichtlich bis ${NoticeValue.timeLabel(v.end!, now)}',
    ];
    if (expired) {
      lines.add(const Padding(
        padding: EdgeInsets.only(top: 4),
        child: _FlagWarning('Abgelaufen – Nutzer sehen das nicht mehr'),
      ));
    }
    if (status.isNotEmpty) {
      lines.add(Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(status.join(' · '),
            style: TextStyle(
                color: kindColor, fontSize: 13, fontWeight: FontWeight.w600)),
      ));
    }
    if (updatedAt != null) {
      lines.add(Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
            by.isEmpty
                ? 'geändert ${_ago(updatedAt, now)}'
                : 'geändert von $by ${_ago(updatedAt, now)}',
            style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ));
    }

    final borderColor = live ? kindColor : Colors.white10;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 6),
      decoration: WBBoxDecoration(
        color: live
            ? kindColor.withValues(alpha: 0.07)
            : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: live ? borderColor.withValues(alpha: 0.4) : borderColor),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(WbRemoteNoticeCard.iconFor(kind),
                color: live ? kindColor : Colors.white38, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_title(key),
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
              Text(key,
                  style: const TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 6),
              ...lines,
            ]),
          ),
          if (isRoot)
            Semantics(
              label: '${_title(key)} ${enabled ? 'an' : 'aus'}',
              child: Switch(
                value: enabled,
                activeColor: isMaintenance ? Colors.redAccent : null,
                onChanged: _processing ? null : (on) => _toggle(key, on),
              ),
            )
          else
            Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: WBBoxDecoration(
                color: enabled
                    ? Colors.green.withValues(alpha: 0.15)
                    : Colors.white10,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(enabled ? 'An' : 'Aus',
                  style: TextStyle(
                    color: enabled ? Colors.greenAccent : Colors.white60,
                    fontSize: 12,
                  )),
            ),
        ]),
        Wrap(spacing: 4, children: [
          TextButton.icon(
            onPressed: () => _preview(key),
            icon: const Icon(Icons.visibility_rounded, size: 18),
            label: const Text('So sieht es aus'),
            style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size(48, 48)),
          ),
          if (isRoot)
            TextButton.icon(
              onPressed: _processing ? null : () => _edit(key),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text('Text ändern'),
              style: TextButton.styleFrom(
                  foregroundColor: widget.accentBright,
                  minimumSize: const Size(48, 48)),
            ),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const WBListLoading();
    if (_error != null) {
      return _AdminLoadError(message: _error!, onRetry: _load);
    }
    final isRoot = widget.admin.isRootAdmin;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF17140F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0x55D4AF37)),
          ),
          child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded,
                    color: Color(0xFFF2D27A), size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                      'Schalter an und Text eingetragen: Alle Nutzer sehen '
                      'die Infokarte innerhalb von etwa 5 Minuten oben in '
                      'der App. Jeder kann sie wegklicken, bei neuem Text '
                      'erscheint sie wieder. Eine Nachricht in die Glocke '
                      'schickst du unter „Geplante Nachrichten“.',
                      style: TextStyle(
                          color: Colors.white, fontSize: 14, height: 1.4)),
                ),
              ]),
        ),
        if (!isRoot)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Nur der Haupt-Admin kann Schalter ändern.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center),
          ),
        _sectionHeader('Ganze App',
            'Wartungskarte auf der Startseite und in allen Welten'),
        _flagCard('maintenance', isRoot),
        _sectionHeader('Je Welt', 'Eine Infokarte oben in einer Welt'),
        if (isRoot)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton.icon(
              onPressed: _processing ? null : _editAllWorlds,
              icon: const Icon(Icons.public_rounded, size: 18),
              label: const Text('Ein Text für alle Welten'),
              style: OutlinedButton.styleFrom(
                foregroundColor: widget.accentBright,
                side: BorderSide(color: widget.accent.withValues(alpha: 0.6)),
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        for (final w in RemoteSwitches.worlds) _flagCard('banner_$w', isRoot),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Amber warning line used on the Schalter page.
class _FlagWarning extends StatelessWidget {
  const _FlagWarning(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.warning_amber_rounded,
          color: Color(0xFFFFD25E), size: 18),
      const SizedBox(width: 6),
      Expanded(
        child: Text(text,
            style: const TextStyle(
                color: Color(0xFFFFD25E),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.35)),
      ),
    ]);
  }
}

/// Dialog to write a notice: text, kind (world notices), automatic end and,
/// for maintenance, the expected end. Shows a live preview of the card.
/// Returns the new value, or null when cancelled.
class _NoticeEditorDialog extends StatefulWidget {
  const _NoticeEditorDialog({
    required this.title,
    required this.initial,
    required this.maintenance,
    required this.accent,
    required this.saveLabel,
    this.world,
    this.suggest,
    this.initialSuggestions = const [],
    this.initialAiError,
  });
  final String title;
  final NoticeValue initial;
  final bool maintenance;
  final Color accent;
  final String saveLabel;

  /// World key, 'alle' for all worlds, null for maintenance.
  final String? world;

  /// Optional AI suggestions; null hides the button.
  final _NoticeSuggester? suggest;

  /// Screenshot tests only.
  final List<String> initialSuggestions;
  final String? initialAiError;

  @override
  State<_NoticeEditorDialog> createState() => _NoticeEditorDialogState();
}

class _NoticeEditorDialogState extends State<_NoticeEditorDialog> {
  late final TextEditingController _text =
      TextEditingController(text: widget.initial.text);
  late String _kind = widget.initial.kind;
  late DateTime? _until = widget.initial.until;
  late DateTime? _end = widget.initial.end;
  late List<String> _suggestions = widget.initialSuggestions;
  late String? _aiError = widget.initialAiError;
  bool _thinking = false;

  Future<void> _leave() async {
    final changed = _text.text != widget.initial.text;
    if (changed &&
        !await _askAdmin(context,
            title: 'Text verwerfen?',
            text: 'Dein Text ist noch nicht gespeichert und ginge verloren.',
            action: 'Verwerfen')) {
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  String get _aiKind => widget.maintenance ? NoticeKind.maintenance : _kind;

  Future<void> _askAi() async {
    final suggest = widget.suggest;
    if (suggest == null || _thinking) return;
    setState(() {
      _thinking = true;
      _aiError = null;
    });
    try {
      final list = await suggest(_aiKind, widget.world, _text.text.trim());
      if (!mounted) return;
      setState(() {
        _suggestions = list;
        _aiError = list.isEmpty
            ? 'Die KI hatte gerade keine Idee. Bitte nochmal versuchen.'
            : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiError = e is _NoticeAiError
          ? e.message
          : 'Die KI ist gerade nicht erreichbar. Du kannst den Text '
              'trotzdem selbst schreiben.');
    } finally {
      if (mounted) setState(() => _thinking = false);
    }
  }

  void _useSuggestion(String s) {
    final t = s.length > NoticeValue.maxText
        ? s.substring(0, NoticeValue.maxText)
        : s;
    _text.value = TextEditingValue(
        text: t, selection: TextSelection.collapsed(offset: t.length));
  }

  Widget _aiSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label('KI-Vorschläge (optional)'),
      OutlinedButton.icon(
        onPressed: _thinking ? null : _askAi,
        icon: _thinking
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.auto_awesome_rounded, size: 18),
        label: Text(_thinking
            ? 'KI denkt nach …'
            : _text.text.trim().isEmpty
                ? 'Vorschläge'
                : 'Vorschläge (Text verbessern)'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFF2D27A),
          side: BorderSide(color: widget.accent.withValues(alpha: 0.6)),
          minimumSize: const Size(48, 48),
        ),
      ),
      if (_aiError != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _FlagWarning(_aiError!),
        ),
      if (_suggestions.isNotEmpty) ...[
        const Padding(
          padding: EdgeInsets.only(top: 8, bottom: 4),
          child: Text('Antippen zum Übernehmen, danach frei änderbar:',
              style: TextStyle(color: Colors.white60, fontSize: 13)),
        ),
        for (final s in _suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _useSuggestion(s),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: _text.text.trim() == s
                            ? widget.accent
                            : Colors.white12),
                  ),
                  child: Text(s,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14, height: 1.35)),
                ),
              ),
            ),
          ),
      ],
    ]);
  }

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  NoticeValue get _value => NoticeValue(
        text: _text.text.trim(),
        kind: widget.maintenance ? NoticeKind.info : _kind,
        until: _until,
        end: widget.maintenance ? _end : null,
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(t,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    final preview = RemoteNotice.fromValue(
        widget.maintenance ? 'maintenance' : 'banner_preview', _value.encode());
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (did, _) {
          if (!did) _leave();
        },
        child: WBAlertDialog(
          backgroundColor: const Color(0xFF161311),
          shape: WBSlabShape(borderRadius: BorderRadius.circular(16)),
          title:
              Text(widget.title, style: const TextStyle(color: Colors.white)),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _text,
                    maxLines: 4,
                    minLines: 2,
                    maxLength: NoticeValue.maxText,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: widget.maintenance
                          ? 'Leer lassen für den Standardtext'
                          : 'Was sollen alle lesen?',
                      hintStyle: const TextStyle(color: Colors.white60),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.05),
                      border: WBInsetBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  if (!widget.maintenance) ...[
                    _label('Art'),
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      for (final k in NoticeKind.worldKinds)
                        ChoiceChip(
                          selected: _kind == k,
                          // The kind icon stays visible when selected.
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _kind = k),
                          avatar: Icon(WbRemoteNoticeCard.iconFor(k),
                              size: 18, color: WbRemoteNoticeCard.colorFor(k)),
                          label: Text(NoticeKind.label(k)),
                        ),
                    ]),
                  ],
                  if (widget.suggest != null) _aiSection(),
                  if (widget.maintenance) ...[
                    _label('Voraussichtlich fertig'),
                    _NoticeTimeChoice(
                      value: _end,
                      noneLabel: 'keine Angabe',
                      onChanged: (t) => setState(() => _end = t),
                    ),
                  ],
                  _label('Automatisch aus'),
                  _NoticeTimeChoice(
                    value: _until,
                    noneLabel: 'kein Ende',
                    onChanged: (t) => setState(() => _until = t),
                  ),
                  _label('So sieht es aus'),
                  if (preview != null)
                    WbRemoteNoticeCard(notice: preview)
                  else
                    const _FlagWarning(
                        'Kein Text eingetragen – Nutzer sehen nichts'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: _leave,
                child: const Text('Abbrechen',
                    style: TextStyle(color: Colors.white70))),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, _value),
              style: ElevatedButton.styleFrom(
                  backgroundColor: widget.accent,
                  foregroundColor: Colors.black),
              child: Text(widget.saveLabel),
            ),
          ],
        ));
  }
}

/// Asks for AI suggestions: kind, world ('alle' or null), current text.
typedef _NoticeSuggester = Future<List<String>> Function(
    String kind, String? world, String text);

/// A friendly German reason why there are no AI suggestions.
class _NoticeAiError implements Exception {
  const _NoticeAiError(this.message);
  final String message;
}

/// Three AI suggestions from the worker (free AI chain, nothing stored).
Future<List<String>> _fetchNoticeSuggestions(
    String kind, String? world, String text) async {
  try {
    final data = await AdminApiClient.instance.postJson(
      '/api/admin/notice-suggestions',
      body: {
        'kind': kind,
        if (world != null) 'world': world,
        'text': text,
      },
      timeout: const Duration(seconds: 40),
    );
    final list = data['suggestions'] as List? ?? const [];
    return list
        .whereType<String>()
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .take(3)
        .toList();
  } on AdminApiException catch (e) {
    if (kDebugMode) debugPrint('notice suggestions: ${e.statusCode}');
    if (e.statusCode == 0) {
      throw const _NoticeAiError('Keine Verbindung. Du kannst den Text '
          'trotzdem selbst schreiben.');
    }
    throw _NoticeAiError(e.grund);
  } catch (e) {
    if (kDebugMode) debugPrint('notice suggestions: $e');
    throw const _NoticeAiError('Die KI ist gerade nicht erreichbar. Du '
        'kannst den Text trotzdem selbst schreiben.');
  }
}

/// Quick choices for a point in time: none, in 1 hour, tonight 22:00,
/// tomorrow 0:00 or a picked date and time.
class _NoticeTimeChoice extends StatefulWidget {
  const _NoticeTimeChoice(
      {required this.value, required this.noneLabel, required this.onChanged});
  final DateTime? value;
  final String noneLabel;
  final ValueChanged<DateTime?> onChanged;

  @override
  State<_NoticeTimeChoice> createState() => _NoticeTimeChoiceState();
}

class _NoticeTimeChoiceState extends State<_NoticeTimeChoice> {
  // 'none', 'hour', 'tonight', 'midnight', 'pick'
  late String _choice = widget.value == null ? 'none' : 'pick';

  void _set(String choice, DateTime? t) {
    setState(() => _choice = choice);
    widget.onChanged(t);
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final start = widget.value ?? now.add(const Duration(hours: 1));
    final day = await showDatePicker(
      context: context,
      initialDate: start.isBefore(now) ? now : start,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Tag wählen',
      cancelText: 'Abbrechen',
      confirmText: 'Weiter',
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
      helpText: 'Uhrzeit wählen',
      cancelText: 'Abbrechen',
      confirmText: 'Übernehmen',
    );
    if (time == null || !mounted) return;
    final t = DateTime(day.year, day.month, day.day, time.hour, time.minute);
    if (!t.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Dieser Zeitpunkt liegt schon in der Vergangenheit.')));
      return;
    }
    _set('pick', t);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final tonight = DateTime(now.year, now.month, now.day, 22);
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final v = widget.value;
    Widget chip(String id, String label, VoidCallback onTap) => ChoiceChip(
          selected: _choice == id,
          onSelected: (_) => onTap(),
          label: Text(label),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, runSpacing: 4, children: [
        chip('none', widget.noneLabel, () => _set('none', null)),
        chip('hour', '1 Std.',
            () => _set('hour', DateTime.now().add(const Duration(hours: 1)))),
        if (now.isBefore(tonight))
          chip(
              'tonight', 'heute Abend (22:00)', () => _set('tonight', tonight)),
        chip('midnight', 'morgen 0:00', () => _set('midnight', midnight)),
        chip('pick', 'Datum + Uhrzeit wählen', _pick),
      ]),
      if (v != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
              v.isAfter(now)
                  ? 'bis ${NoticeValue.timeLabel(v, now)}'
                  : 'Zeitpunkt ist schon vorbei',
              style: const TextStyle(color: Colors.white60, fontSize: 13)),
        ),
    ]);
  }
}

// ── Announcements Panel ────────────────────────────────────────────────────
class _AnnouncementsPanel extends StatefulWidget {
  final Color accent, accentBright;
  final AdminState admin;

  /// Sample rows for preview pictures; nothing is loaded then.
  final List<Map<String, dynamic>>? sample;
  const _AnnouncementsPanel(
      {required this.accent,
      required this.accentBright,
      required this.admin,
      this.sample});

  @override
  State<_AnnouncementsPanel> createState() => _AnnouncementsPanelState();
}

class _AnnouncementsPanelState extends State<_AnnouncementsPanel> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  bool _processing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.sample != null) {
      _items = widget.sample!;
      _loading = false;
      return;
    }
    try {
      final items =
          await WorldAdminServiceV162.getAnnouncements(throwOnError: true);
      if (mounted)
        setState(() {
          _items = items;
          _loading = false;
          _error = null;
        });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _adminErr(e, what: 'Das Laden der geplanten Nachrichten');
        });
      }
    }
  }

  /// Plans a new announcement, or changes [item].
  Future<void> _edit([Map<String, dynamic>? item]) async {
    final titleCtrl = TextEditingController(text: '${item?['title'] ?? ''}');
    final bodyCtrl = TextEditingController(text: '${item?['body'] ?? ''}');
    final now = DateTime.now();
    final planned = DateTime.tryParse('${item?['run_at'] ?? ''}')?.toLocal();
    // A missed one gets a new time, otherwise it would be missed again.
    DateTime runAt = planned != null && planned.isAfter(now)
        ? planned
        : now.add(const Duration(hours: 1));
    bool push = item?['push'] == true;
    String? world =
        _artikelWelten.containsKey(item?['world']) ? '${item!['world']}' : null;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDs) => WBAlertDialog(
          backgroundColor: const Color(0xFF161311),
          shape: WBSlabShape(borderRadius: BorderRadius.circular(16)),
          title: Text(
              item == null ? 'Neue Nachricht planen' : 'Nachricht ändern',
              style: const TextStyle(color: Colors.white, fontSize: 18)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                controller: titleCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDeco('Titel'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bodyCtrl,
                style: const TextStyle(color: Colors.white),
                maxLines: 3,
                decoration: _inputDeco('Nachricht'),
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Geht raus: ${_adminWhen(runAt.toIso8601String())}',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                trailing: IconButton(
                  tooltip: 'Zeit ändern',
                  icon:
                      const Icon(Icons.schedule_rounded, color: Colors.white70),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: ctx2,
                      initialDate: runAt,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked == null) return;
                    if (!ctx2.mounted) return;
                    final time = await showTimePicker(
                      context: ctx2,
                      initialTime: TimeOfDay.fromDateTime(runAt),
                    );
                    if (time == null) return;
                    setDs(() => runAt = DateTime(picked.year, picked.month,
                        picked.day, time.hour, time.minute));
                  },
                ),
              ),
              Row(children: [
                Checkbox(
                  value: push,
                  activeColor: widget.accent,
                  onChanged: (v) => setDs(() => push = v ?? false),
                ),
                const Expanded(
                  child: Text('Auch als Mitteilung aufs Handy',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                ),
              ]),
              DropdownButtonFormField<String?>(
                value: world,
                dropdownColor: const Color(0xFF201B18),
                decoration: _inputDeco('Welt (leer = alle)'),
                items: const [
                  DropdownMenuItem(
                      value: null,
                      child: Text('Alle Welten',
                          style: TextStyle(color: Colors.white70))),
                  DropdownMenuItem(
                      value: 'materie',
                      child: Text('Materie',
                          style: TextStyle(color: Colors.white70))),
                  DropdownMenuItem(
                      value: 'energie',
                      child: Text('Energie',
                          style: TextStyle(color: Colors.white70))),
                  DropdownMenuItem(
                      value: 'vorhang',
                      child: Text('Vorhang',
                          style: TextStyle(color: Colors.white70))),
                  DropdownMenuItem(
                      value: 'ursprung',
                      child: Text('Ursprung',
                          style: TextStyle(color: Colors.white70))),
                ],
                onChanged: (v) => setDs(() => world = v),
              ),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen',
                    style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: widget.accent),
              child: Text(item == null ? 'Planen' : 'Speichern'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _processing = true);
    try {
      await AdminDashboardApi.saveAnnouncement({
        'title': titleCtrl.text.trim(),
        'body': bodyCtrl.text.trim(),
        'run_at': runAt.toUtc().toIso8601String(),
        'world': world,
        'push': push,
      }, id: item == null ? null : '${item['id']}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Geplant für ${_adminWhen(runAt.toIso8601String())}.'),
        backgroundColor: meldungErfolg,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_adminErr(e, what: 'Das Speichern')),
        backgroundColor: meldungHinweis,
      ));
    }
    setState(() => _processing = false);
    _load();
  }

  Future<void> _delete(String id) async {
    // Deleting cannot be undone, so ask first (before: one tap deleted).
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        title: const Text('Geplante Nachricht löschen?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
            'Die Nachricht geht dann nicht raus. Das lässt sich nicht '
            'rückgängig machen.',
            style: TextStyle(color: Colors.white70, fontSize: 15)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final ok = await WorldAdminServiceV162.deleteAnnouncement(id);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Geplante Nachricht gelöscht'),
      ));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Löschen hat nicht geklappt: ${_lastAdminError()}'),
        backgroundColor: meldungHinweis,
      ));
    }
  }

  InputDecoration _inputDeco(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white60),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    if (_loading) return const WBListLoading();
    if (_error != null)
      return _AdminLoadError(message: _error!, onRetry: _load);
    return Stack(children: [
      ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
                'Eine geplante Nachricht kommt zur gewählten Zeit in die '
                'Glocke der App, auf Wunsch auch aufs Handy. Eine Karte, die '
                'oben in einer Welt stehen bleibt, findest du unter '
                '„Infokarten und Wartung“.',
                style: TextStyle(
                    color: Colors.white70, fontSize: 14, height: 1.4)),
          ),
          ..._items.map((item) {
            final id = item['id']?.toString() ?? '';
            final title = item['title']?.toString() ?? '';
            final body = item['body']?.toString() ?? '';
            final runAt = item['run_at']?.toString() ?? '';
            final state = '${item['state'] ?? ''}';
            final sent = item['sent'] == true;
            final missed = !sent && state == 'missed';
            final push = item['push'] as bool? ?? false;
            final world = item['world']?.toString();
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: WBBoxDecoration(
                color: sent
                    ? Colors.white.withValues(alpha: 0.03)
                    : widget.accent.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: sent
                      ? Colors.white10
                      : widget.accent.withValues(alpha: 0.25),
                ),
              ),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(
                    sent
                        ? Icons.check_circle_rounded
                        : missed
                            ? Icons.warning_amber_rounded
                            : Icons.schedule_rounded,
                    color: sent
                        ? Colors.white38
                        : missed
                            ? _kAdminAlert
                            : widget.accentBright,
                    size: 18),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title.isEmpty ? 'Ohne Titel' : title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 15)),
                      Text(body,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(
                          '${_adminWhen(runAt)}, '
                          '${world == null ? 'alle Welten' : _adminWorldName(world)}'
                          '${push ? ', mit Mitteilung aufs Handy' : ''}',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 13)),
                      const SizedBox(height: 2),
                      Text(
                          sent
                              ? 'Ist raus'
                              : missed
                                  ? 'Ging nicht raus. Tippe auf den Stift und '
                                      'gib eine neue Zeit an.'
                                  : 'Wartet',
                          style: TextStyle(
                              color: missed
                                  ? _kAdminAlert
                                  : sent
                                      ? Colors.white60
                                      : _kAdminOk,
                              fontSize: 13)),
                    ])),
                if (!sent)
                  Column(children: [
                    IconButton(
                      tooltip: 'Ändern',
                      icon: const Icon(Icons.edit_rounded,
                          color: Colors.white70, size: 20),
                      onPressed: _processing ? null : () => _edit(item),
                    ),
                    IconButton(
                      tooltip: 'Löschen',
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Colors.white70, size: 20),
                      onPressed: _processing ? null : () => _delete(id),
                    ),
                  ]),
              ]),
            );
          }),
          if (_items.isEmpty)
            const Center(
                child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Keine Nachricht geplant',
                  style: TextStyle(color: Colors.white60)),
            )),
          const SizedBox(height: 80),
        ],
      ),
      Positioned(
        right: 16,
        bottom: 16,
        child: FloatingActionButton.extended(
          onPressed: _processing ? null : () => _edit(),
          backgroundColor: widget.accent,
          foregroundColor: const Color(0xFF15110C),
          label: const Text('Planen'),
          icon: const Icon(Icons.add_rounded),
        ),
      ),
    ]);
  }
}

/// Preview picture (screenshot test only).
Widget adminAnnouncementsPreview(List<Map<String, dynamic>> items) => Scaffold(
      backgroundColor: _kAdminBg,
      body: SafeArea(
        child: _AnnouncementsPanel(
            accent: _kAdminGold,
            accentBright: _kAdminGoldBright,
            admin: AdminState.empty('materie'),
            sample: items),
      ),
    );

// ── Content Queue Panel ────────────────────────────────────────────────────
class _ContentQueuePanel extends StatefulWidget {
  final Color accent, accentBright;
  final AdminState admin;
  const _ContentQueuePanel(
      {required this.accent, required this.accentBright, required this.admin});

  @override
  State<_ContentQueuePanel> createState() => _ContentQueuePanelState();
}

class _ContentQueuePanelState extends State<_ContentQueuePanel> {
  List<Map<String, dynamic>> _pending = [];
  bool _loading = true;
  bool _processing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final videos =
          await WorldAdminServiceV162.getPendingVideos(throwOnError: true);
      if (mounted)
        setState(() {
          _pending = videos;
          _loading = false;
          _error = null;
        });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _adminErr(e, what: 'Das Laden der Videos');
        });
      }
    }
  }

  Future<void> _confirm(String id) async {
    setState(() => _processing = true);
    final ok = await AdminInhalteApi.confirmArchiveVideo(id);
    if (mounted) setState(() => _processing = false);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Video freigeschaltet'),
        backgroundColor: meldungErfolg,
      ));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Freischalten hat nicht geklappt: ${_lastAdminError()}'),
        backgroundColor: meldungHinweis,
      ));
    }
  }

  Future<void> _reject(String id) async {
    setState(() => _processing = true);
    final ok = await AdminInhalteApi.rejectArchiveVideo(id);
    if (mounted) setState(() => _processing = false);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Video abgelehnt'),
        backgroundColor: meldungFehler,
      ));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Ablehnen hat nicht geklappt: ${_lastAdminError()}'),
        backgroundColor: meldungHinweis,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const WBListLoading();
    if (_error != null)
      return _AdminLoadError(message: _error!, onRetry: _load);
    if (_pending.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.check_circle_rounded,
                color: Colors.greenAccent, size: 40),
            SizedBox(height: 12),
            Text('Keine Videos warten auf Freigabe',
                style: TextStyle(color: Colors.white70, fontSize: 15)),
          ]),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _pending.length,
      itemBuilder: (ctx, i) {
        final v = _pending[i];
        final id = v['id']?.toString() ?? '';
        final title =
            v['youtube_title']?.toString() ?? v['raw_title']?.toString() ?? '–';
        final thumb = v['thumbnail_url']?.toString() ?? '';
        final category = v['category']?.toString();
        final worlds =
            (v['worlds'] as List?)?.map((e) => e.toString()).join(', ') ?? '';
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: widget.accent.withValues(alpha: 0.2)),
          ),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (thumb.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(thumb,
                    width: 80,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        width: 80, height: 56, color: Colors.white10)),
              )
            else
              Container(
                width: 80,
                height: 56,
                decoration: WBBoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.play_circle_outline_rounded,
                    color: Colors.white30),
              ),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  if (category != null)
                    Text('Kategorie: $category',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                  if (worlds.isNotEmpty)
                    Text('Welten: $worlds',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _processing ? null : () => _confirm(id),
                        icon: const Icon(Icons.check_rounded, size: 14),
                        label: const Text('Freischalten',
                            style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.greenAccent,
                          side: const BorderSide(color: Colors.green),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _processing ? null : () => _reject(id),
                        icon: const Icon(Icons.close_rounded, size: 14),
                        label: const Text('Ablehnen',
                            style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                        ),
                      ),
                    ),
                  ]),
                ])),
          ]),
        );
      },
    );
  }
}

/// The notice editor as a page (screenshot tests only).
Widget adminFlagEditorPreview(
    {bool maintenance = false,
    List<String> suggestions = const [],
    String? aiError}) {
  final now = DateTime.now();
  return Scaffold(
    backgroundColor: _kAdminBg,
    body: Center(
      child: _NoticeEditorDialog(
        title: maintenance ? 'Wartung (ganze App)' : 'Infokarte in Materie',
        initial: maintenance
            ? NoticeValue(
                text: 'Wir ziehen auf einen neuen Server um.',
                end: DateTime(now.year, now.month, now.day + 1, 1))
            : NoticeValue(
                text: 'Die Karte lädt gerade langsamer.',
                kind: NoticeKind.warn,
                until: DateTime(now.year, now.month, now.day + 2, 18)),
        maintenance: maintenance,
        accent: const Color(0xFFD4AF37),
        saveLabel: 'Speichern',
        world: maintenance ? null : 'materie',
        // No network in previews: the button is shown, nothing is asked.
        suggest: (kind, world, text) async => suggestions,
        initialSuggestions: suggestions,
        initialAiError: aiError,
      ),
    ),
  );
}
