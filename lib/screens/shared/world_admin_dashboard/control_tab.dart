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
  static const _tabs = ['Schalter', 'Ankündigungen', 'Inhalte'];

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

// ── Feature Flags Panel ────────────────────────────────────────────────────
class _FeatureFlagsPanel extends StatefulWidget {
  final Color accent, accentBright;
  final AdminState admin;
  const _FeatureFlagsPanel(
      {required this.accent, required this.accentBright, required this.admin});

  @override
  State<_FeatureFlagsPanel> createState() => _FeatureFlagsPanelState();
}

class _FeatureFlagsPanelState extends State<_FeatureFlagsPanel> {
  List<Map<String, dynamic>> _flags = [];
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
      final flags =
          await WorldAdminServiceV162.getFeatureFlags(throwOnError: true);
      if (mounted)
        setState(() {
          _flags = flags;
          _loading = false;
          _error = null;
        });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = _adminErr(e, what: 'Das Laden der Schalter');
        });
      }
    }
  }

  Future<void> _toggle(Map<String, dynamic> flag, bool enable) async {
    if (_processing) return;
    setState(() => _processing = true);
    final ok = await WorldAdminServiceV162.setFeatureFlag(
      key: flag['key'] as String,
      enabled: enable,
      world: flag['world'] as String?,
      // Keep the notice text; without it the server would clear it.
      value: flag['value'] as String?,
      adminUsername: widget.admin.username,
    );
    if (!mounted) return;
    setState(() => _processing = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(enable
            ? '${flag['key']} ist jetzt an'
            : '${flag['key']} ist jetzt aus'),
        backgroundColor: const Color(0xFF201B18),
      ));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Schalter ließ sich nicht umstellen.'),
        backgroundColor: Colors.red,
      ));
    }
  }

  /// What a known switch does in the app, in plain words.
  static String? _flagMeaning(String key) {
    if (key == 'maintenance') {
      return 'Wartungsarbeiten: Hinweis auf der Startseite und in allen Welten';
    }
    if (key.startsWith('banner_')) {
      final w = key.substring(7);
      final name = w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}';
      return 'Hinweis oben in der Welt $name (braucht einen Text)';
    }
    return null;
  }

  /// Changes the text a switch shows in the app.
  Future<void> _editText(Map<String, dynamic> flag) async {
    final ctrl = TextEditingController(text: flag['value']?.toString() ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        shape: WBSlabShape(borderRadius: BorderRadius.circular(16)),
        title: const Text('Text des Hinweises',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          minLines: 2,
          maxLength: 300,
          style: const TextStyle(color: Colors.white),
          decoration: _inputDeco('Was sollen alle lesen?'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: widget.accent),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    if (ok != true || _processing) return;
    setState(() => _processing = true);
    final text = ctrl.text.trim();
    final saved = await WorldAdminServiceV162.setFeatureFlag(
      key: flag['key'] as String,
      enabled: flag['enabled'] as bool? ?? false,
      world: flag['world'] as String?,
      value: text.isEmpty ? null : text,
      adminUsername: widget.admin.username,
    );
    if (!mounted) return;
    setState(() => _processing = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved
          ? 'Text gespeichert'
          : 'Text ließ sich nicht speichern: ${_lastAdminError()}'),
      backgroundColor: saved ? const Color(0xFF201B18) : Colors.red,
    ));
    if (saved) _load();
  }

  Future<void> _addFlag() async {
    final keyCtrl = TextEditingController();
    final valueCtrl = TextEditingController();
    String? selectedWorld;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDs) => WBAlertDialog(
          backgroundColor: const Color(0xFF161311),
          shape: WBSlabShape(borderRadius: BorderRadius.circular(16)),
          title: const Text('Neuer Schalter',
              style: TextStyle(color: Colors.white)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: keyCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDeco('Name (z.B. beta_feature)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: valueCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDeco('Wert (optional, Text)'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String?>(
              value: selectedWorld,
              dropdownColor: const Color(0xFF201B18),
              decoration: _inputDeco('Welt (leer = global)'),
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
              onChanged: (v) => setDs(() => selectedWorld = v),
            ),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen',
                    style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: widget.accent),
              child: const Text('Erstellen'),
            ),
          ],
        ),
      ),
    );
    if (result != true || keyCtrl.text.trim().isEmpty) return;
    setState(() => _processing = true);
    final ok = await WorldAdminServiceV162.setFeatureFlag(
      key: keyCtrl.text.trim(),
      enabled: false,
      world: selectedWorld,
      value: valueCtrl.text.trim().isEmpty ? null : valueCtrl.text.trim(),
      adminUsername: widget.admin.username,
    );
    if (!mounted) return;
    setState(() => _processing = false);
    if (ok) {
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Schalter ließ sich nicht anlegen: ${_lastAdminError()}'),
        backgroundColor: Colors.orange.shade800,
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
    if (_loading) return const WBLoading();
    if (_error != null)
      return _AdminLoadError(message: _error!, onRetry: _load);
    final isRoot = widget.admin.isRootAdmin;
    return Stack(children: [
      ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // Honest note: the switches are stored and logged by the server,
          // but no app screen reads the feature_flags table yet.
          Container(
            margin: const EdgeInsets.only(bottom: 12),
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
                        'Schalter werden gespeichert und im Protokoll '
                        'vermerkt. Die App liest sie noch nicht aus: Ein '
                        'Schalter wirkt erst, wenn eine Funktion ihn abfragt.',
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
          ..._flags.map((flag) {
            final key = flag['key']?.toString() ?? '';
            final enabled = flag['enabled'] as bool? ?? false;
            final world = flag['world']?.toString();
            final value = flag['value']?.toString();
            final isMaintenance = key == 'maintenance';
            final isBanner = key.startsWith('banner_');
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: WBBoxDecoration(
                color: enabled
                    ? (isMaintenance ? Colors.red : widget.accent)
                        .withValues(alpha: 0.08)
                    : Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: enabled
                      ? (isMaintenance ? Colors.red : widget.accent)
                          .withValues(alpha: 0.35)
                      : Colors.white10,
                ),
              ),
              child: Row(children: [
                Icon(
                  isMaintenance
                      ? Icons.construction_rounded
                      : isBanner
                          ? Icons.announcement_rounded
                          : Icons.toggle_on_rounded,
                  color: enabled
                      ? (isMaintenance ? Colors.redAccent : widget.accentBright)
                      : Colors.white38,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(key,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                      if (_flagMeaning(key) != null)
                        Text(_flagMeaning(key)!,
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 12)),
                      if (world != null)
                        Text('Welt: $world',
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 12)),
                      if (value != null && value.isNotEmpty)
                        Text(value,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 12)),
                    ])),
                if (isRoot && (isMaintenance || isBanner))
                  IconButton(
                    tooltip: 'Text ändern',
                    onPressed: _processing ? null : () => _editText(flag),
                    icon: const Icon(Icons.edit_rounded,
                        color: Colors.white70, size: 20),
                  ),
                if (isRoot)
                  Switch(
                    value: enabled,
                    activeColor:
                        isMaintenance ? Colors.redAccent : widget.accent,
                    onChanged: _processing ? null : (v) => _toggle(flag, v),
                  )
                else
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: WBBoxDecoration(
                      color: enabled
                          ? Colors.green.withValues(alpha: 0.15)
                          : Colors.white10,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(enabled ? 'An' : 'Aus',
                        style: TextStyle(
                          color: enabled ? Colors.greenAccent : Colors.white38,
                          fontSize: 12,
                        )),
                  ),
              ]),
            );
          }),
          if (_flags.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Noch keine Schalter angelegt',
                    style: TextStyle(color: Colors.white70, fontSize: 15)),
              ),
            ),
          const SizedBox(height: 80),
        ],
      ),
      if (isRoot)
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            onPressed: _addFlag,
            backgroundColor: widget.accent,
            label: const Text('Neuer Schalter'),
            icon: const Icon(Icons.add_rounded),
          ),
        ),
    ]);
  }
}

// ── Announcements Panel ────────────────────────────────────────────────────
class _AnnouncementsPanel extends StatefulWidget {
  final Color accent, accentBright;
  final AdminState admin;
  const _AnnouncementsPanel(
      {required this.accent, required this.accentBright, required this.admin});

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
          _error = _adminErr(e, what: 'Das Laden der Ankündigungen');
        });
      }
    }
  }

  Future<void> _create() async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    DateTime runAt = DateTime.now().add(const Duration(hours: 1));
    bool push = false;
    String? world;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setDs) => WBAlertDialog(
          backgroundColor: const Color(0xFF161311),
          shape: WBSlabShape(borderRadius: BorderRadius.circular(16)),
          title: const Text('Neue Ankündigung',
              style: TextStyle(color: Colors.white, fontSize: 16)),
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
                  'Sendezeit: ${runAt.toLocal().toString().substring(0, 16)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                trailing: IconButton(
                  tooltip: 'Planen',
                  icon:
                      const Icon(Icons.schedule_rounded, color: Colors.white54),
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
                const Text('Mitteilung aufs Handy senden',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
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
              child: const Text('Planen'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) return;
    setState(() => _processing = true);
    final created = await WorldAdminServiceV162.createAnnouncement(
      title: titleCtrl.text.trim(),
      body: bodyCtrl.text.trim(),
      runAt: runAt,
      world: world,
      push: push,
      adminUsername: widget.admin.username,
    );
    if (!mounted) return;
    setState(() => _processing = false);
    if (created) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Ankündigung geplant'),
        backgroundColor: Colors.green.shade800,
      ));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Planen hat nicht geklappt: ${_lastAdminError()}'),
        backgroundColor: Colors.orange.shade800,
      ));
    }
  }

  Future<void> _delete(String id) async {
    // Deleting cannot be undone, so ask first (before: one tap deleted).
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        title: const Text('Ankündigung löschen?',
            style: TextStyle(color: Colors.white)),
        content: const Text(
            'Die Ankündigung wird entfernt und nicht mehr gezeigt. Das lässt '
            'sich nicht rückgängig machen.',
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
        content: Text('Ankündigung gelöscht'),
      ));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Löschen hat nicht geklappt: ${_lastAdminError()}'),
        backgroundColor: Colors.orange.shade800,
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
    if (_loading) return const WBLoading();
    if (_error != null)
      return _AdminLoadError(message: _error!, onRetry: _load);
    return Stack(children: [
      ListView(
        padding: const EdgeInsets.all(12),
        children: [
          ..._items.map((item) {
            final id = item['id']?.toString() ?? '';
            final title = item['title']?.toString() ?? '';
            final body = item['body']?.toString() ?? '';
            final runAt = item['run_at']?.toString() ?? '';
            final sent = item['sent'] as bool? ?? false;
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
                Icon(sent ? Icons.check_circle_rounded : Icons.schedule_rounded,
                    color: sent ? Colors.white30 : widget.accentBright,
                    size: 18),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                      Text(body,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Wrap(spacing: 8, children: [
                        if (runAt.isNotEmpty)
                          Text(_fmtTs(runAt),
                              style: const TextStyle(
                                  color: Colors.white60, fontSize: 12)),
                        if (world != null)
                          Text('[$world]',
                              style: const TextStyle(
                                  color: Colors.white60, fontSize: 12)),
                        if (push)
                          const Text('[Push]',
                              style: TextStyle(
                                  color: Colors.orangeAccent, fontSize: 12)),
                        Text(sent ? 'Gesendet' : 'Ausstehend',
                            style: TextStyle(
                                color:
                                    sent ? Colors.white30 : Colors.greenAccent,
                                fontSize: 12)),
                      ]),
                    ])),
                if (!sent)
                  IconButton(
                    tooltip: 'Löschen',
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Colors.white60, size: 18),
                    onPressed: () => _delete(id),
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
              ]),
            );
          }),
          if (_items.isEmpty)
            const Center(
                child: Padding(
              padding: EdgeInsets.all(24),
              child: Text('Keine Ankündigungen geplant',
                  style: TextStyle(color: Colors.white60)),
            )),
          const SizedBox(height: 80),
        ],
      ),
      Positioned(
        right: 16,
        bottom: 16,
        child: FloatingActionButton.extended(
          onPressed: _processing ? null : _create,
          backgroundColor: widget.accent,
          label: const Text('Planen'),
          icon: const Icon(Icons.add_rounded),
        ),
      ),
    ]);
  }

  String _fmtTs(String ts) {
    try {
      final dt = DateTime.parse(ts).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return ts;
    }
  }
}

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
    final ok = await WorldAdminServiceV162.confirmArchiveVideo(id);
    if (mounted) setState(() => _processing = false);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Video freigeschaltet'),
        backgroundColor: Colors.green.shade800,
      ));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Freischalten hat nicht geklappt: ${_lastAdminError()}'),
        backgroundColor: Colors.orange.shade800,
      ));
    }
  }

  Future<void> _reject(String id) async {
    setState(() => _processing = true);
    final ok = await WorldAdminServiceV162.rejectArchiveVideo(id);
    if (mounted) setState(() => _processing = false);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Video abgelehnt'),
        backgroundColor: Colors.red.shade800,
      ));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Ablehnen hat nicht geklappt: ${_lastAdminError()}'),
        backgroundColor: Colors.orange.shade800,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const WBLoading();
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
