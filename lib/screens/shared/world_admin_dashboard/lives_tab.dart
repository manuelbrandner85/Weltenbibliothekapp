// LIVESTREAMS: part of world_admin_dashboard library.
// Every running livestream with the people in it; the team can end one.
// Streams in private rooms are only sent to the main admin by the server.
part of '../world_admin_dashboard.dart';

class _LivesTab extends StatefulWidget {
  final Color accent, accentBright;

  /// Sample rows for preview pictures; nothing is loaded then.
  final List<Map<String, dynamic>>? sample;
  const _LivesTab(
      {required this.accent, required this.accentBright, this.sample});

  @override
  State<_LivesTab> createState() => _LivesTabState();
}

class _LivesTabState extends State<_LivesTab> {
  List<Map<String, dynamic>> _lives = const [];
  bool _loading = true;
  String? _error;
  String? _ending;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.sample != null) {
      _lives = widget.sample!;
      _loading = false;
      return;
    }
    _load();
    _timer = Timer.periodic(
        const Duration(seconds: 20), (_) => _load(quiet: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final rows = await AdminDashboardApi.lives();
      if (!mounted) return;
      setState(() {
        _lives = rows;
        _error = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _adminErr(e, what: 'Das Laden der Livestreams');
        _loading = false;
      });
    }
  }

  String _title(Map<String, dynamic> l) {
    final t = '${l['title'] ?? ''}'.trim();
    if (l['private'] == true) {
      return t.isEmpty ? 'Privater Raum' : 'Privater Raum „$t“';
    }
    final world = _adminWorldName(l['world'] ?? '');
    return t.isEmpty || t == 'null' ? 'Livestream in $world' : t;
  }

  String _since(dynamic iso) {
    final t = DateTime.tryParse('${iso ?? ''}');
    if (t == null) return '';
    final m = DateTime.now().difference(t.toLocal()).inMinutes;
    if (m < 1) return 'gerade begonnen';
    if (m < 60) return 'seit $m Minuten';
    final h = m ~/ 60;
    return 'seit ${h == 1 ? 'einer Stunde' : '$h Stunden'}';
  }

  Future<void> _end(Map<String, dynamic> l) async {
    final room = '${l['room'] ?? ''}';
    final reason = await _askReason(
      context,
      title: 'Livestream beenden?',
      text: '${_title(l)} endet sofort für alle. Wer gerade dabei ist, '
          'bekommt eine Mitteilung mit deinem Grund.',
      action: 'Beenden',
      required: false,
    );
    if (reason == null || !mounted) return;
    setState(() => _ending = room);
    String text;
    var ok = true;
    try {
      final n = await AdminDashboardApi.endLive(room, reason: reason);
      text = n == 1
          ? 'Beendet. Eine Person war dabei.'
          : 'Beendet. $n Personen waren dabei.';
    } catch (e) {
      ok = false;
      text = _adminErr(e, what: 'Das Beenden');
    }
    if (!mounted) return;
    setState(() => _ending = null);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(text),
        backgroundColor:
            ok ? const Color(0xFF2E6B33) : const Color(0xFF8A3B22)));
    _load(quiet: true);
  }

  Widget _card(Map<String, dynamic> l) {
    final people = [
      for (final p in (l['people'] as List? ?? const []))
        if (p is Map) '${p['name'] ?? 'Ohne Namen'}',
    ];
    final host = '${l['host'] ?? ''}';
    final busy = _ending == l['room'];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        color: const Color(0xFF161311),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(
              l['private'] == true
                  ? Icons.lock_rounded
                  : Icons.live_tv_rounded,
              color: widget.accentBright,
              size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(_title(l),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.3,
                    fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 8),
        Text(
          [
            _adminWorldName(l['world'] ?? ''),
            people.length == 1 ? '1 Person' : '${people.length} Personen',
            _since(l['started_at']),
          ].where((s) => s.isNotEmpty && s != 'null').join(' · '),
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        if (host.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('Leitung: $host',
                style: const TextStyle(color: Colors.white, fontSize: 14)),
          ),
        if (people.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
                people.length > 12
                    ? '${people.take(12).join(', ')} und ${people.length - 12} weitere'
                    : people.join(', '),
                style: const TextStyle(
                    color: Colors.white70, fontSize: 14, height: 1.4)),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _ending == null ? () => _end(l) : null,
          icon: const Icon(Icons.stop_circle_rounded, size: 20),
          label: Text(busy ? 'Wird beendet …' : 'Livestream beenden'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _kAdminAlert,
            side: const BorderSide(color: _kAdminAlert),
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const WBListLoading();
    if (_error != null && _lives.isEmpty) {
      return _AdminLoadError(message: _error!, onRetry: _load);
    }
    return RefreshIndicator(
      onRefresh: () => _load(quiet: true),
      color: widget.accent,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(_error!,
                  style: const TextStyle(color: _kAdminAlert, fontSize: 14)),
            ),
          if (_lives.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: _EmptyHint('Gerade läuft kein Livestream.\n'
                  'Die Seite sieht alle 20 Sekunden selbst nach.'),
            ),
          for (final l in _lives) _card(l),
        ],
      ),
    );
  }
}
