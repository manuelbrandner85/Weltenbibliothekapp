// ARTICLES: part of world_admin_dashboard library.
// List of all articles and the workshop: topic ideas per world, AI draft,
// editing, publishing. A published article appears at once in its world
// (tab "Wissen", "Neuigkeiten" and the app search).
part of '../world_admin_dashboard.dart';

const _artikelWelten = {
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};

String _artikelOrt(String welt) =>
    'In ${_artikelWelten[welt] ?? welt}: im Reiter „Wissen“ unter „Neue '
    'Artikel“, bei den Neuigkeiten und in der Suche.';

class _ArticleManagerTab extends StatefulWidget {
  final Color accent, accentBright;

  /// Sample rows for preview pictures; nothing is loaded then.
  final List<Map<String, dynamic>>? sample;
  const _ArticleManagerTab(
      {required this.accent, required this.accentBright, this.sample});
  @override
  State<_ArticleManagerTab> createState() => _ArticleManagerTabState();
}

class _ArticleManagerTabState extends State<_ArticleManagerTab> {
  List<Map<String, dynamic>>? _articles;
  bool _loading = true;
  String _worldFilter = 'all';
  String _statusFilter = 'all';
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.sample != null) {
      _articles = widget.sample;
      _loading = false;
      return;
    }
    if (!mounted) return;
    setState(() => _loading = true);
    final world = _worldFilter, status = _statusFilter;
    final rows = await WorldAdminServiceV162.getArticles(
      world: world == 'all' ? null : world,
      status: status,
      limit: 200,
    );
    // A newer filter has its own answer.
    if (!mounted || world != _worldFilter || status != _statusFilter) return;
    setState(() {
      _articles = rows;
      _loading = false;
    });
  }

  void _snack(String msg, {bool ok = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: ok ? const Color(0xFF2E6B33) : const Color(0xFF8A3B22),
    ));
  }

  String _fmtDate(dynamic v) {
    final dt = DateTime.tryParse('${v ?? ''}')?.toLocal();
    if (dt == null) return '–';
    String z(int n) => n.toString().padLeft(2, '0');
    return '${z(dt.day)}.${z(dt.month)}.${dt.year}';
  }

  Future<void> _change(
      Map<String, dynamic> a, Map<String, dynamic> fields, String done) async {
    final id = '${a['id'] ?? ''}';
    if (id.isEmpty || _busy.contains(id)) return;
    setState(() => _busy.add(id));
    final ok = await WorldAdminServiceV162.updateArticle(
        articleId: id, fields: fields);
    if (!mounted) return;
    setState(() => _busy.remove(id));
    _snack(ok ? done : 'Das hat nicht geklappt. Bitte nochmal versuchen.',
        ok: ok);
    if (ok) _load();
  }

  void _togglePublished(Map<String, dynamic> a) {
    final on = a['is_published'] == true;
    _change(
        a,
        {'is_published': !on},
        on
            ? 'Der Artikel ist jetzt ein Entwurf, Nutzer sehen ihn nicht mehr.'
            : 'Veröffentlicht. ${_artikelOrt('${a['world']}')}');
  }

  void _toggleFeatured(Map<String, dynamic> a) {
    final on = a['is_featured'] == true;
    _change(
        a,
        {'is_featured': !on},
        on
            ? 'Steht nicht mehr unter „Empfohlen“.'
            : 'Steht jetzt im Reiter „Wissen“ unter „Empfohlen“.');
  }

  void _view(Map<String, dynamic> a) => Navigator.push<void>(
        context,
        MaterialPageRoute(
          builder: (_) => WissenArtikelScreen(
            id: '${a['id']}',
            titel: '${a['title'] ?? ''}',
            welt: '${a['world'] ?? ''}',
          ),
        ),
      );

  Future<void> _openWorkshop([Map<String, dynamic>? article]) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ArticleWorkshopSheet(
        accent: widget.accent,
        accentBright: widget.accentBright,
        initialWorld: _worldFilter == 'all' ? 'materie' : _worldFilter,
        article: article,
      ),
    );
    if (mounted) _load();
  }

  Widget _filter(Map<String, String> items, String value,
          ValueChanged<String> onChanged) =>
      DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          dropdownColor: const Color(0xFF201B18),
          iconEnabledColor: Colors.white70,
          items: [
            for (final e in items.entries)
              DropdownMenuItem(
                value: e.key,
                child: Text(e.value,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
              ),
          ],
          onChanged: (v) {
            if (v == null) return;
            setState(() => onChanged(v));
            _load();
          },
        ),
      );

  Widget _tile(Map<String, dynamic> a) {
    final published = a['is_published'] == true;
    final featured = a['is_featured'] == true;
    final busy = _busy.contains('${a['id']}');
    final world = '${a['world'] ?? ''}';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
      decoration: WBBoxDecoration(
        color: const Color(0xFF161311),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: Text('${a['title'] ?? '–'}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  fontSize: 15)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _MiniPill(
                label: published ? 'Veröffentlicht' : 'Entwurf',
                color: published ? _kAdminOk : _kAdminAlert),
            _MiniPill(
                label: _artikelWelten[world] ?? world,
                color: widget.accentBright),
            Text(
              '${a['username'] ?? 'Redaktion'}, '
              '${_fmtDate(a['published_at'] ?? a['created_at'])}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
        Row(children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: busy ? null : () => _togglePublished(a),
                style: TextButton.styleFrom(
                    foregroundColor:
                        published ? Colors.white70 : widget.accentBright,
                    padding: EdgeInsets.zero),
                child: Text(busy
                    ? 'Wird gespeichert …'
                    : published
                        ? 'Zurückziehen'
                        : 'Veröffentlichen'),
              ),
            ),
          ),
          IconButton(
            tooltip: featured ? 'Nicht mehr empfehlen' : 'Empfehlen',
            onPressed: busy ? null : () => _toggleFeatured(a),
            icon: Icon(
                featured ? Icons.star_rounded : Icons.star_border_rounded,
                color: featured ? Colors.amber : Colors.white70,
                size: 22),
          ),
          if (published)
            IconButton(
              tooltip: 'In der App ansehen',
              onPressed: () => _view(a),
              icon: const Icon(Icons.visibility_rounded,
                  color: Colors.white70, size: 22),
            ),
          IconButton(
            tooltip: 'Bearbeiten',
            onPressed: busy ? null : () => _openWorkshop(a),
            icon:
                const Icon(Icons.edit_rounded, color: Colors.white70, size: 20),
          ),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final articles = _articles ?? const [];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _openWorkshop(),
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: const Text('Neuen Artikel erstellen'),
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.accentBright,
              foregroundColor: _kAdminInk,
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          Expanded(
            child: _filter({'all': 'Alle Welten', ..._artikelWelten},
                _worldFilter, (v) => _worldFilter = v),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _filter(const {
              'all': 'Alle Artikel',
              'published': 'Veröffentlicht',
              'unpublished': 'Entwürfe',
            }, _statusFilter, (v) => _statusFilter = v),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded,
                color: widget.accentBright, size: 20),
            onPressed: _load,
            tooltip: 'Aktualisieren',
          ),
        ]),
      ),
      Expanded(
        child: _loading
            ? const WBLoading()
            : _articles == null
                ? const _EmptyHint('Die Artikel ließen sich nicht laden. '
                    'Tippe oben auf Aktualisieren.')
                : articles.isEmpty
                    ? const _EmptyHint('Hier ist noch kein Artikel. '
                        'Oben kannst du einen erstellen.')
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: widget.accent,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: articles.length,
                          itemBuilder: (_, i) => _tile(articles[i]),
                        ),
                      ),
      ),
    ]);
  }
}

// ── WORKSHOP ────────────────────────────────────────────────────────────────

class _ArticleWorkshopSheet extends StatefulWidget {
  final Color accent;
  final Color accentBright;
  final String initialWorld;

  /// The article to change; null = a new one.
  final Map<String, dynamic>? article;

  /// Sample topics for preview pictures; nothing is loaded then.
  final List<Map<String, dynamic>>? sampleTopics;

  /// Preview pictures: show the page after publishing.
  final bool samplePublished;
  const _ArticleWorkshopSheet({
    required this.accent,
    required this.accentBright,
    required this.initialWorld,
    this.article,
    this.sampleTopics,
    this.samplePublished = false,
  });

  @override
  State<_ArticleWorkshopSheet> createState() => _ArticleWorkshopSheetState();
}

class _ArticleWorkshopSheetState extends State<_ArticleWorkshopSheet> {
  final _topicCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _excerptCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  late String _world = widget.initialWorld;
  bool _generating = false;
  bool _expanding = false;
  bool _saving = false;
  bool _publish = true;
  bool _hasDraft = false;
  bool _wasPublished = false;
  String? _editId;
  String _category = '';
  List<String> _tags = const [];

  List<Map<String, dynamic>> _topics = const [];
  final Map<String, Set<String>> _shown = {};
  bool _topicsLoading = false;
  String? _topicsError;
  String? _error;

  /// Id of the article after saving; shows the closing page.
  String? _savedId;
  bool _savedPublic = false;

  bool get _busy => _generating || _expanding || _saving;

  @override
  void initState() {
    super.initState();
    final a = widget.article;
    if (a != null) {
      _apply(a);
      _hasDraft = true;
      _editId = '${a['id'] ?? ''}';
      _wasPublished = a['is_published'] == true;
      if (_artikelWelten.containsKey(a['world'])) _world = '${a['world']}';
    }
    if (widget.sampleTopics != null) {
      _topics = widget.sampleTopics!;
      if (widget.samplePublished) {
        _savedId = 'beispiel';
        _savedPublic = true;
      }
    } else if (a == null) {
      _loadTopics();
    }
  }

  @override
  void dispose() {
    _topicCtrl.dispose();
    _titleCtrl.dispose();
    _excerptCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _apply(Map<String, dynamic> a) {
    _titleCtrl.text = '${a['title'] ?? ''}';
    _excerptCtrl.text = '${a['excerpt'] ?? ''}';
    _contentCtrl.text = '${a['content'] ?? ''}';
    _category = '${a['category'] ?? ''}';
    _tags = [
      if (a['tags'] is List)
        for (final t in a['tags'] as List) '$t',
    ];
  }

  Future<void> _loadTopics() async {
    final world = _world;
    setState(() {
      _topicsLoading = true;
      _topicsError = null;
      _topics = const [];
    });
    final shown = _shown.putIfAbsent(world, () => {});
    final res = await WorldAdminServiceV162.articleTopics(world: world, known: [
      ...shown,
      for (final e in UnifiedKnowledgeService.mitgelieferteArtikel)
        if (e.world == world) e.title,
    ]);
    // A quick change of the world must not show the topics of the old one.
    if (!mounted || world != _world) return;
    setState(() {
      _topicsLoading = false;
      final list = res['topics'];
      if (list is List) {
        _topics = [
          for (final t in list)
            if (t is Map) Map<String, dynamic>.from(t),
        ];
        shown.addAll(_topics.map((t) => '${t['titel']}'));
      } else {
        _topicsError = '${res['error'] ?? 'Das hat nicht geklappt.'}';
      }
    });
  }

  void _chooseWorld(String w) {
    if (w == _world || _busy) return;
    setState(() => _world = w);
    if (!_hasDraft && widget.sampleTopics == null) _loadTopics();
  }

  Future<void> _generate([String? topic]) async {
    if (topic != null) _topicCtrl.text = topic;
    final text = _topicCtrl.text.trim();
    if (text.length < 3) {
      setState(() => _error = 'Bitte gib ein Thema ein oder wähle eines aus.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _generating = true;
      _error = null;
    });
    final res =
        await WorldAdminServiceV162.generateArticle(topic: text, world: _world);
    if (!mounted) return;
    setState(() {
      _generating = false;
      if (res['article'] is Map) {
        _apply(Map<String, dynamic>.from(res['article'] as Map));
        _hasDraft = true;
      } else {
        _error = '${res['error'] ?? 'Das hat nicht geklappt.'}';
      }
    });
  }

  Future<void> _expand() async {
    if (_titleCtrl.text.trim().isEmpty && _contentCtrl.text.trim().isEmpty) {
      return;
    }
    setState(() {
      _expanding = true;
      _error = null;
    });
    final res = await WorldAdminServiceV162.expandArticle(
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      world: _world,
    );
    if (!mounted) return;
    setState(() {
      _expanding = false;
      if (res['article'] is Map) {
        _apply(Map<String, dynamic>.from(res['article'] as Map));
      } else {
        _error = '${res['error'] ?? 'Das hat nicht geklappt.'}';
      }
    });
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty || _contentCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Titel und Text dürfen nicht leer sein.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final res = await WorldAdminServiceV162.saveArticle(
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      world: _world,
      excerpt:
          _excerptCtrl.text.trim().isEmpty ? null : _excerptCtrl.text.trim(),
      category: _category.isEmpty ? null : _category,
      tags: _tags.isEmpty ? null : _tags,
      isPublished: _publish,
      editId: _editId,
      wasPublished: _wasPublished,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      final id = '${res['id'] ?? ''}';
      if (id.isEmpty) {
        _error = '${res['error'] ?? 'Das hat nicht geklappt.'}';
      } else {
        _savedId = id;
        _savedPublic = res['is_published'] == true;
      }
    });
  }

  InputDecoration _deco(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70, fontSize: 14),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
      );

  static const _spinner = SizedBox(
      width: 16,
      height: 16,
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white));

  List<Widget> _topicList() => [
        Row(children: [
          Expanded(
            child: Text('Ideen für ${_artikelWelten[_world] ?? _world}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: _topicsLoading || _busy || widget.sampleTopics != null
                ? null
                : _loadTopics,
            style: TextButton.styleFrom(
                foregroundColor: widget.accentBright,
                disabledForegroundColor: widget.sampleTopics != null
                    ? widget.accentBright
                    : Colors.white38),
            child: const Text('Andere Ideen'),
          ),
        ]),
        const SizedBox(height: 4),
        if (_topicsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Row(children: [
              _spinner,
              SizedBox(width: 12),
              Expanded(
                child: Text('Die KI sucht Themen, die es noch nicht gibt …',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
              ),
            ]),
          )
        else if (_topicsError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(_topicsError!,
                style: const TextStyle(color: _kAdminAlert, fontSize: 14)),
          ),
        for (final t in _topics)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: _busy ? null : () => _generate('${t['titel']}'),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${t['titel']}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 15, height: 1.3)),
                      if ('${t['warum'] ?? ''}'.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text('${t['warum']}',
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  height: 1.35)),
                        ),
                      if (t['gefragt'] == true)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('Danach haben Nutzer gefragt',
                              style: TextStyle(
                                  color: widget.accentBright, fontSize: 13)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        TextField(
          controller: _topicCtrl,
          enabled: !_busy,
          style: const TextStyle(color: Colors.white),
          decoration: _deco('Oder ein eigenes Thema'),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: _busy ? null : () => _generate(),
          icon: _generating
              ? _spinner
              : const Icon(Icons.auto_awesome_motion, size: 18),
          label: Text(_generating
              ? 'Die KI schreibt, das dauert etwas …'
              : 'Artikel schreiben lassen'),
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.accentBright,
            foregroundColor: _kAdminInk,
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ];

  List<Widget> _editor() => [
        TextField(
          controller: _titleCtrl,
          maxLines: null,
          style: const TextStyle(color: Colors.white),
          decoration: _deco('Titel'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _excerptCtrl,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          maxLines: 3,
          minLines: 1,
          decoration: _deco('Kurz gesagt, worum es geht'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _contentCtrl,
          style:
              const TextStyle(color: Colors.white, fontSize: 14, height: 1.45),
          maxLines: 16,
          minLines: 8,
          decoration: _deco('Text'),
        ),
        if (_tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('Schlagworte: ${_tags.join(', ')}',
                style: const TextStyle(color: Colors.white70, fontSize: 13)),
          ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _busy ? null : _expand,
          icon: _expanding
              ? _spinner
              : const Icon(Icons.auto_awesome_motion, size: 18),
          label: Text(
              _expanding ? 'Die KI schreibt weiter …' : 'Ausführlicher machen'),
          style: OutlinedButton.styleFrom(
            foregroundColor: widget.accentBright,
            side: BorderSide(color: widget.accent),
            minimumSize: const Size.fromHeight(46),
          ),
        ),
        SwitchListTile(
          value: _publish,
          onChanged: _busy ? null : (v) => setState(() => _publish = v),
          title: const Text('Für alle sichtbar',
              style: TextStyle(color: Colors.white, fontSize: 15)),
          subtitle: Text(
              _publish
                  ? _artikelOrt(_world)
                  : 'Nur hier im Admin-Bereich als Entwurf.',
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          activeColor: widget.accentBright,
          contentPadding: EdgeInsets.zero,
        ),
        const SizedBox(height: 6),
        ElevatedButton.icon(
          onPressed: _busy ? null : _save,
          icon: _saving
              ? _spinner
              : const Icon(Icons.check_circle_rounded, size: 18),
          label: Text(_saving
              ? 'Wird gespeichert …'
              : !_publish
                  ? 'Als Entwurf speichern'
                  : _wasPublished
                      ? 'Änderungen speichern'
                      : 'Jetzt veröffentlichen'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade700,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      ];

  List<Widget> _done() => [
        const SizedBox(height: 12),
        const Icon(Icons.check_circle_rounded, color: _kAdminOk, size: 52),
        const SizedBox(height: 14),
        Text(
          _savedPublic
              ? 'Dein Artikel ist veröffentlicht'
              : 'Als Entwurf gespeichert',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          _savedPublic
              ? _artikelOrt(_world)
              : 'Nutzer sehen ihn noch nicht. In der Artikel-Liste kannst du '
                  'ihn jederzeit veröffentlichen.',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white70, fontSize: 15, height: 1.45),
        ),
        const SizedBox(height: 22),
        if (_savedPublic)
          ElevatedButton(
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => WissenArtikelScreen(
                    id: _savedId!, titel: _titleCtrl.text, welt: _world),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.accentBright,
              foregroundColor: _kAdminInk,
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Artikel ansehen'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
              foregroundColor: Colors.white70,
              minimumSize: const Size.fromHeight(46)),
          child: const Text('Fertig'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (_, scroll) => ListView(
            controller: scroll,
            padding: const EdgeInsets.all(20),
            children: [
              Row(children: [
                Expanded(
                  child: Text(
                      _editId == null ? 'Neuer Artikel' : 'Artikel bearbeiten',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  tooltip: 'Schließen',
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                ),
              ]),
              if (_savedId != null)
                ..._done()
              else ...[
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 4, children: [
                  for (final w in _artikelWelten.entries)
                    ChoiceChip(
                      label: Text(w.value,
                          style: TextStyle(
                              fontSize: 14,
                              color:
                                  _world == w.key ? _kAdminInk : Colors.white)),
                      selected: _world == w.key,
                      showCheckmark: false,
                      onSelected: _busy ? null : (_) => _chooseWorld(w.key),
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      selectedColor: widget.accentBright,
                    ),
                ]),
                const SizedBox(height: 16),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_error!,
                        style:
                            const TextStyle(color: _kAdminAlert, fontSize: 14)),
                  ),
                if (_hasDraft) ..._editor() else ..._topicList(),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ── PREVIEWS (screenshot tests only) ────────────────────────────────────────

Widget _articlePreviewPage(Widget child) => Scaffold(
      backgroundColor: _kAdminBg,
      body: SafeArea(child: child),
    );

Widget adminArticleListPreview(List<Map<String, dynamic>> articles) =>
    _articlePreviewPage(_ArticleManagerTab(
        accent: _kAdminGold,
        accentBright: _kAdminGoldBright,
        sample: articles));

Widget adminArticleWorkshopPreview({
  String world = 'materie',
  List<Map<String, dynamic>> topics = const [],
  Map<String, dynamic>? article,
  bool published = false,
}) =>
    _articlePreviewPage(_ArticleWorkshopSheet(
      accent: _kAdminGold,
      accentBright: _kAdminGoldBright,
      initialWorld: world,
      article: article,
      sampleTopics: topics,
      samplePublished: published,
    ));
