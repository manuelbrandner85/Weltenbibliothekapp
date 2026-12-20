part of '../world_admin_dashboard.dart';

// "Update-Stand": who has received the newest update and who already runs
// it. Always measured against the newest published update. Data from
// GET /api/admin/updates/people (root admin only), refreshed every minute
// while the section is open.
class _UpdatePeopleSection extends StatefulWidget {
  final Color accent, accentBright;

  /// Replaces the worker request (tests and preview pictures only).
  final Future<Map<String, dynamic>> Function()? loader;
  const _UpdatePeopleSection(
      {required this.accent, required this.accentBright, this.loader});
  @override
  State<_UpdatePeopleSection> createState() => _UpdatePeopleSectionState();
}

class _UpdatePeopleSectionState extends State<_UpdatePeopleSection> {
  static const _short = 8;
  static const _states = ['updated', 'received', 'older', 'silent'];
  static const _labels = {
    'updated': 'Aktualisiert',
    'received': 'Erhalten, Neustart fehlt',
    'older': 'Noch nicht erhalten',
    'silent': 'Noch keine Meldung',
  };
  static const _colors = {
    'updated': Color(0xFF6FCF97),
    'received': Color(0xFFF2C46D),
    'older': Color(0xFFE88B7D),
    'silent': Color(0xFF9A948C),
  };
  static const _icons = {
    'updated': Icons.check_circle_rounded,
    'received': Icons.restart_alt_rounded,
    'older': Icons.schedule_rounded,
    'silent': Icons.help_outline_rounded,
  };

  Map<String, dynamic>? _data;
  bool _failed = false;
  bool _loading = false;
  bool _all = false;
  String? _filter;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _load());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading || !mounted) return;
    setState(() => _loading = true);
    Map<String, dynamic>? d;
    try {
      d = await (widget.loader?.call() ??
          AdminApiClient.instance.getJson('/api/admin/updates/people'));
    } catch (_) {
      // The line under the title says so; the last picture stays.
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failed = d == null;
      _data = d ?? _data;
    });
  }

  static String _when(Object? iso) {
    final d = DateTime.tryParse('${iso ?? ''}')?.toLocal();
    if (d == null) return '–';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}., ${two(d.hour)}:${two(d.minute)} Uhr';
  }

  static String _line(Map<String, dynamic> p) {
    switch (p['state']) {
      case 'updated':
        return 'Aktiv seit ${_when(p['since'])}';
      case 'received':
        return 'Geladen am ${_when(p['since'])}, App neu öffnen fehlt';
      case 'older':
        return 'Zuletzt da ${_when(p['seenAt'])}';
      default:
        return 'Zuletzt da ${_when(p['seenAt'])}, App meldet noch nichts';
    }
  }

  int _count(String state, [String part = 'counts']) =>
      (((_data?[part] as Map?)?[state]) as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: _SectionLabel(
                  'Update-Stand', Icons.people_rounded, widget.accent),
            ),
            IconButton(
              tooltip: 'Update-Stand neu laden',
              icon: const Icon(Icons.refresh_rounded, color: Colors.white54),
              onPressed: _loading ? null : _load,
            ),
          ]),
          const SizedBox(height: 6),
          if (_failed)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text(
                'Der Update-Stand ist gerade nicht ladbar. '
                'Er wird gleich noch einmal geholt.',
                style: TextStyle(color: Color(0xFFF2C46D), fontSize: 13),
              ),
            ),
          if (_data != null)
            ..._content(_data!)
          else if (!_failed)
            const WBLoading(),
        ],
      );

  List<Widget> _content(Map<String, dynamic> d) {
    final newest = d['newest'] as Map?;
    if (newest == null) {
      return [_EmptyHint('Es wurde noch kein Update veröffentlicht.')];
    }
    final total = _states.fold<int>(0, (n, s) => n + _count(s));
    final people = (d['people'] as List? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .where((p) => _filter == null || p['state'] == _filter)
        .toList();
    final shown = _all ? people : people.take(_short).toList();
    final nameless = ['updated', 'received', 'older']
        .fold<int>(0, (n, s) => n + _count(s, 'unnamed'));
    return [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            'Neuestes Update vom ${_when(newest['publishedAt'])}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${_count('updated')} von $total haben es aktiv',
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
          ),
          if (total > 0) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Row(children: [
                for (final s in _states)
                  if (_count(s) > 0)
                    Expanded(
                      flex: _count(s),
                      child: Container(
                          height: 8,
                          margin: const EdgeInsets.only(right: 2),
                          color: _colors[s]),
                    ),
              ]),
            ),
            const SizedBox(height: 12),
            for (final s in _states)
              if (_count(s) > 0) _filterRow(s),
          ],
        ]),
      ),
      const SizedBox(height: 12),
      for (final p in shown) _person(p),
      if (people.length > _short)
        TextButton(
          onPressed: () => setState(() => _all = !_all),
          child: Text(
            _all ? 'Weniger zeigen' : 'Alle ${people.length} zeigen',
            style: TextStyle(color: widget.accentBright, fontSize: 14),
          ),
        ),
      if (nameless > 0)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'Dazu $nameless ${nameless == 1 ? 'Gerät' : 'Geräte'} ohne Namen, '
            'davon ${_count('updated', 'unnamed')} aktualisiert.',
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ),
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Text(
          'Gezählt wird immer gegen das neueste Update. Wer „Noch keine '
          'Meldung“ hat, war in den letzten 30 Tagen da, nutzt aber noch eine '
          'App, die ihren Stand nicht meldet.',
          style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4),
        ),
      ),
    ];
  }

  Widget _filterRow(String s) {
    final on = _filter == s;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() {
          _filter = on ? null : s;
          _all = false;
        }),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: on ? Colors.white.withValues(alpha: 0.08) : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(children: [
            Icon(_icons[s], size: 18, color: _colors[s]),
            const SizedBox(width: 10),
            Expanded(
              child: Text(_labels[s]!,
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
            ),
            Text('${_count(s)}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }

  Widget _person(Map<String, dynamic> p) {
    final state = '${p['state']}';
    final name = '${p['name'] ?? 'Mitglied'}';
    final url = '${p['avatarUrl'] ?? ''}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(children: [
        CircleAvatar(
          radius: 19,
          backgroundColor: widget.accent.withValues(alpha: 0.22),
          foregroundImage:
              url.startsWith('https://') ? NetworkImage(url) : null,
          onForegroundImageError:
              url.startsWith('https://') ? (_, __) {} : null,
          child: Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 15)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(
                p['version'] == null
                    ? _line(p)
                    : '${_line(p)} · ${p['version']}',
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ]),
        ),
        const SizedBox(width: 8),
        Icon(_icons[state],
            size: 20,
            color: _colors[state],
            semanticLabel: _labels[state] ?? state),
      ]),
    );
  }
}

/// The update state list with fixed data, for tests and preview pictures.
@visibleForTesting
Widget updatePeoplePreview(Future<Map<String, dynamic>> Function() loader,
        {Color accent = const Color(0xFFC9A24A),
        Color accentBright = const Color(0xFFE8C77A)}) =>
    _UpdatePeopleSection(
        accent: accent, accentBright: accentBright, loader: loader);
