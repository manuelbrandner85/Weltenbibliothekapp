part of '../world_admin_dashboard.dart';

// "Fehler auf den Handys": what went wrong in the app on people's phones,
// grouped, without any hint to a person. GET /api/admin/app-errors.
class _AppErrorsSection extends StatefulWidget {
  final Color accent;

  /// Replaces the worker request (tests and preview pictures only).
  final Future<Map<String, dynamic>> Function(int days)? loader;
  const _AppErrorsSection({required this.accent, this.loader});
  @override
  State<_AppErrorsSection> createState() => _AppErrorsSectionState();
}

class _AppErrorsSectionState extends State<_AppErrorsSection> {
  static const _short = 4;
  int _days = 7;
  Map<String, dynamic>? _data;
  bool _failed = false;
  bool _all = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final days = _days;
    setState(() {
      _failed = false;
      _data = null;
    });
    try {
      final d = await (widget.loader ?? AdminDashboardApi.appErrors)(days);
      if (mounted && days == _days) setState(() => _data = d);
    } catch (_) {
      if (mounted && days == _days) setState(() => _failed = true);
    }
  }

  Future<void> _copy(Map<String, dynamic> g) async {
    await Clipboard.setData(ClipboardData(
        text: '${g['error']}\n${g['place'] ?? ''}\n${g['context'] ?? ''}\n'
            '${g['count']}x, ${(g['versions'] as List? ?? const []).join(', ')}'));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Fehlertext kopiert.')));
  }

  Widget _row(Map<String, dynamic> g) {
    final last = DateTime.tryParse('${g['last'] ?? ''}')?.toLocal();
    final versions = (g['versions'] as List? ?? const []).join(', ');
    final sub = [
      if (g['place'] != null) '${g['place']}',
      if (last != null)
        'zuletzt ${last.day}.${last.month}., '
            '${last.hour}:${last.minute.toString().padLeft(2, '0')} Uhr',
      if (versions.isNotEmpty) 'Version $versions',
    ].join('\n');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Text('${g['count']}×',
          style: TextStyle(
              color: widget.accent, fontSize: 16, fontWeight: FontWeight.w700)),
      title: Text('${g['error']}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontSize: 14)),
      subtitle: Text(sub,
          style: const TextStyle(
              color: Colors.white70, fontSize: 12, height: 1.4)),
      trailing: IconButton(
        tooltip: 'Fehlertext kopieren',
        icon: const Icon(Icons.copy_rounded, color: Colors.white70, size: 20),
        onPressed: () => _copy(g),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = (_data?['groups'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final shown = _all ? groups : groups.take(_short).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SectionLabel(
          'Fehler auf den Handys', Icons.error_outline_rounded, widget.accent),
      const SizedBox(height: 6),
      const Text(
          'Die App meldet Fehler von selbst, ohne Namen und ohne Konto. '
          'Fehlendes Internet zählt nicht dazu.',
          style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        for (final d in const [1, 7, 30])
          ChoiceChip(
            label: Text(d == 1 ? 'Heute' : '$d Tage'),
            selected: _days == d,
            onSelected: (_) {
              _days = d;
              _load();
            },
          ),
      ]),
      const SizedBox(height: 4),
      if (_failed)
        _AdminLoadError(
            message: 'Die Fehlermeldungen ließen sich nicht laden.',
            onRetry: _load)
      else if (_data == null)
        const SizedBox(height: 160, child: WBListLoading(rows: 2))
      else if (groups.isEmpty)
        _EmptyHint('In dieser Zeit ist kein Fehler gemeldet worden.')
      else ...[
        for (final g in shown) _row(g),
        if (groups.length > _short)
          TextButton(
            onPressed: () => setState(() => _all = !_all),
            child: Text(_all
                ? 'Weniger zeigen'
                : 'Alle ${groups.length} Fehler zeigen'),
          ),
      ],
    ]);
  }
}
