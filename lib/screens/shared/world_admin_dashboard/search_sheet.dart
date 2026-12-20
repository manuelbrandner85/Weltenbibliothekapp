// GLOBAL ADMIN SEARCH: part of world_admin_dashboard library.
//
// Opens a bottom sheet with ONE search field that fans out to:
//   - areas      (name, line and other words for it)
//   - members    (name and username)
//   - articles   (title and summary)
//   - videos     (title and category)
//   - the log    (the sentences as they are shown)
//
// Only areas the role may open are searched. A tap opens the area with the
// search text filled in. An area that did not answer is named, so "nothing
// found" is never said when the search itself failed.
part of '../world_admin_dashboard.dart';

class _GlobalSearchResult {
  final String group; // 'areas' | 'users' | 'articles' | 'videos' | 'audit'
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const _GlobalSearchResult({
    required this.group,
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
  });
}

Future<void> showGlobalAdminSearch(
  BuildContext context, {
  required Color accent,
  required Color accentBright,
  required String? role,
  required void Function(String section, {String? query}) onJump,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF110F0D),
    shape: const WBSlabShape(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final mq = MediaQuery.of(ctx);
      return Padding(
        padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
        child: FractionallySizedBox(
          heightFactor: 0.85,
          child: _GlobalSearchSheet(
            accent: accent,
            accentBright: accentBright,
            role: role,
            onJump: onJump,
          ),
        ),
      );
    },
  );
}

class _GlobalSearchSheet extends StatefulWidget {
  final Color accent;
  final Color accentBright;
  final String? role;
  final void Function(String section, {String? query}) onJump;
  const _GlobalSearchSheet({
    required this.accent,
    required this.accentBright,
    required this.role,
    required this.onJump,
  });

  @override
  State<_GlobalSearchSheet> createState() => _GlobalSearchSheetState();
}

class _GlobalSearchSheetState extends State<_GlobalSearchSheet> {
  final TextEditingController _ctrl = TextEditingController();
  Timer? _debounce;
  String _query = '';
  bool _loading = false;
  List<_GlobalSearchResult> _results = [];
  List<String> _failed = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _run(v.trim());
    });
  }

  Future<void> _run(String q) async {
    setState(() {
      _query = q;
      _failed = const [];
      _loading = q.length >= 2;
      if (q.length < 2) _results = [];
    });
    if (q.length < 2) return;
    final failed = <String>[];
    Future<List<_GlobalSearchResult>> part(String section, String name,
        Future<List<_GlobalSearchResult>> Function() search) async {
      if (!adminSectionAllowed(section, widget.role)) return const [];
      try {
        return await search();
      } catch (_) {
        failed.add(name);
        return const [];
      }
    }

    final groups = await Future.wait([
      part('users', 'Personen', () => _searchUsers(q.toLowerCase())),
      part('content', 'Artikel', () => _searchArticles(q)),
      part('videos', 'Videos', () => _searchVideos(q)),
      part('audit', 'Protokoll', () => _searchLog(q.toLowerCase())),
    ]);
    // A newer search has its own answer.
    if (!mounted || q != _query) return;
    setState(() {
      _results = [
        for (final s in _searchSections(q, widget.role))
          _GlobalSearchResult(
            group: 'areas',
            title: s.title,
            subtitle: s.subtitle,
            icon: s.icon,
            onTap: () => _jump(s.key, ''),
          ),
        for (final g in groups) ...g,
      ];
      _failed = failed;
      _loading = false;
    });
  }

  void _jump(String section, String query) {
    Navigator.of(context).pop();
    widget.onJump(section, query: query);
  }

  Future<List<_GlobalSearchResult>> _searchUsers(String lower) async {
    final users = await WorldAdminService.getAllUsers();
    return [
      for (final u in users
          .where((u) => sucheTrifft(lower, [u.username, u.displayName]))
          .take(5))
        _GlobalSearchResult(
          group: 'users',
          title: '@${u.username}',
          subtitle: [
            if ((u.displayName ?? '').isNotEmpty) u.displayName!,
            _adminRoleName(u.role),
          ].join(', '),
          icon: Icons.person_rounded,
          onTap: () => _jump('users', u.username),
        ),
    ];
  }

  Future<List<_GlobalSearchResult>> _searchArticles(String q) async {
    final list = await WorldAdminServiceV162.getArticles(query: q, limit: 5);
    if (list == null) throw StateError('articles');
    return [
      for (final a in list)
        _GlobalSearchResult(
          group: 'articles',
          title: '${a['title'] ?? 'Ohne Titel'}',
          subtitle: _adminWorldName(a['world'] ?? ''),
          icon: Icons.article_rounded,
          onTap: () => _jump('content', '${a['title'] ?? q}'),
        ),
    ];
  }

  Future<List<_GlobalSearchResult>> _searchVideos(String q) async {
    final list = await AdminInhalteApi.getArchiveVideos(query: q, limit: 5);
    if (list == null) throw StateError('videos');
    return [
      for (final v in list)
        _GlobalSearchResult(
          group: 'videos',
          title: '${v['youtube_title'] ?? v['raw_title'] ?? 'Ohne Titel'}',
          subtitle: [
            if (v['worlds'] is List)
              for (final w in v['worlds'] as List) _adminWorldName(w),
          ].join(', '),
          icon: Icons.play_circle_outline_rounded,
          onTap: () =>
              _jump('videos', '${v['youtube_title'] ?? v['raw_title'] ?? q}'),
        ),
    ];
  }

  Future<List<_GlobalSearchResult>> _searchLog(String lower) async {
    final page = await AdminDashboardApi.log(limit: 300);
    return [
      for (final l in page.rows
          .where((l) => '${auditSentence(l)} ${auditExtra(l)}'
              .toLowerCase()
              .contains(lower))
          .take(5))
        _GlobalSearchResult(
          group: 'audit',
          title: auditSentence(l),
          subtitle: _adminWhen(l['timestamp']),
          icon: Icons.history_rounded,
          onTap: () => _jump('audit', _query),
        ),
    ];
  }

  Map<String, List<_GlobalSearchResult>> get _grouped {
    final map = <String, List<_GlobalSearchResult>>{};
    for (final r in _results) {
      map.putIfAbsent(r.group, () => []).add(r);
    }
    return map;
  }

  String _groupLabel(String group) {
    switch (group) {
      case 'areas':
        return 'Bereiche';
      case 'users':
        return 'Nutzer';
      case 'articles':
        return 'Artikel';
      case 'videos':
        return 'Videos';
      case 'audit':
        return 'Protokoll';
      default:
        return group;
    }
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _grouped;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Container(
          width: 40,
          height: 4,
          decoration: WBBoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _ctrl,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            onChanged: _onChanged,
            decoration: InputDecoration(
              hintText: 'Bereich, Person, Artikel oder Video',
              hintStyle: const TextStyle(color: Colors.white60, fontSize: 14),
              prefixIcon:
                  Icon(Icons.search_rounded, color: widget.accentBright),
              suffixIcon: _loading
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: widget.accentBright,
                        ),
                      ),
                    )
                  : (_query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Leeren',
                          icon: const Icon(Icons.clear_rounded,
                              color: Colors.white54, size: 18),
                          onPressed: () {
                            _ctrl.clear();
                            _run('');
                          },
                        )
                      : null),
              filled: true,
              fillColor: const Color(0x66000000),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    BorderSide(color: widget.accent.withValues(alpha: 0.2)),
              ),
              enabledBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    BorderSide(color: widget.accent.withValues(alpha: 0.2)),
              ),
              focusedBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: widget.accentBright, width: 1.5),
              ),
            ),
          ),
        ),
        const Divider(color: Colors.white10, height: 1),
        if (_failed.isNotEmpty && !_loading)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
            child: Row(children: [
              Expanded(
                child: Text(
                    'Hier hat die Suche nicht geklappt: ${_failed.join(', ')}.',
                    style: const TextStyle(color: _kAdminAlert, fontSize: 14)),
              ),
              TextButton(
                  onPressed: () => _run(_query), child: const Text('Nochmal')),
            ]),
          ),
        Expanded(
          child: _query.length < 2
              ? Center(
                  child: Text(
                    'Mindestens 2 Zeichen eingeben',
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                )
              : _results.isEmpty && !_loading
                  ? const Center(
                      child: Text('Keine Treffer',
                          style: TextStyle(color: Colors.white60)),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      children: grouped.entries.expand((entry) {
                        return <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                            child: Text(
                              _groupLabel(entry.key),
                              style: TextStyle(
                                color: widget.accentBright,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                          ...entry.value.map((r) => ListTile(
                                dense: true,
                                leading: Icon(r.icon,
                                    color: widget.accent, size: 20),
                                title: Text(r.title,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 14)),
                                subtitle: r.subtitle == null
                                    ? null
                                    : Text(r.subtitle!,
                                        style: const TextStyle(
                                            color: Colors.white54,
                                            fontSize: 12)),
                                onTap: r.onTap,
                              )),
                        ];
                      }).toList(),
                    ),
        ),
      ],
    );
  }
}
