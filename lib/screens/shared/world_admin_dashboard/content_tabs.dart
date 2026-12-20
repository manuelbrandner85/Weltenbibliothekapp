// GENERATED SPLIT (TEIL 1B): part of world_admin_dashboard library.
// No logic changes -- structural extraction only.
part of '../world_admin_dashboard.dart';

// ═══════════════════════════════════════════════════════════
// 🔔 PUSH-BROADCAST TAB
// ═══════════════════════════════════════════════════════════
// ═════════════════════════════════════════════════════════════════════════════
// TAB – CONTENT INSIGHTS (Wrapper · Module + Spirit-Tools)
// ═════════════════════════════════════════════════════════════════════════════
class _ContentInsightsTab extends StatefulWidget {
  final Color accent;
  final Color accentBright;
  // videosOnly=true: Rolle hat keine vollen Content-Rechte (z.B. Moderator/
  // Admin) -> es wird NUR der Video-Manager gezeigt, ohne die anderen
  // Content-Sub-Tabs (Editor/Artikel).
  final bool videosOnly;

  /// May delete articles (admins).
  final bool canDelete;

  /// 0 modules, 1 articles, 2 videos.
  final int initialTab;
  final String initialQuery;
  const _ContentInsightsTab({
    required this.accent,
    required this.accentBright,
    this.videosOnly = false,
    this.canDelete = false,
    this.initialTab = 0,
    this.initialQuery = '',
  });

  @override
  State<_ContentInsightsTab> createState() => _ContentInsightsTabState();
}

class _ContentInsightsTabState extends State<_ContentInsightsTab>
    with SingleTickerProviderStateMixin {
  TabController? _ctrl;

  @override
  void initState() {
    super.initState();
    // Nur ein TabController wenn die vollen Content-Tabs gezeigt werden.
    // 2026-06-07 Konsolidierung: Content = Modul-Editor + Artikel + Videos.
    //   - "Meldungen" lebt jetzt einmalig unter Moderation.
    //   - "Fortschritt" lebt jetzt unter Insights.
    if (!widget.videosOnly) {
      _ctrl = TabController(
          length: 3, vsync: this, initialIndex: widget.initialTab);
    }
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Eingeschraenkte Ansicht: nur Video-Manager (Moderator/Admin ohne
    // Content-Edit-Recht).
    if (widget.videosOnly) {
      return _VideoManagerTab(
          accent: widget.accent,
          accentBright: widget.accentBright,
          initialQuery: widget.initialQuery);
    }
    return Column(children: [
      Container(
        color: const Color(0xFF100E0C),
        child: TabBar(
          controller: _ctrl,
          isScrollable: true,
          indicatorColor: widget.accent,
          labelColor: widget.accentBright,
          unselectedLabelColor: Colors.white38,
          labelStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(icon: Icon(Icons.edit_note_rounded, size: 16), text: 'Module'),
            Tab(icon: Icon(Icons.article_rounded, size: 16), text: 'Artikel'),
            Tab(
                icon: Icon(Icons.play_circle_outline_rounded, size: 16),
                text: 'Videos'),
          ],
        ),
      ),
      Expanded(
        child: TabBarView(
          controller: _ctrl,
          children: [
            _ModuleEditorTab(
                accent: widget.accent, accentBright: widget.accentBright),
            _ArticleManagerTab(
                accent: widget.accent,
                accentBright: widget.accentBright,
                canDelete: widget.canDelete,
                initialQuery:
                    widget.initialTab == 1 ? widget.initialQuery : ''),
            _VideoManagerTab(
                accent: widget.accent,
                accentBright: widget.accentBright,
                initialQuery:
                    widget.initialTab == 2 ? widget.initialQuery : ''),
          ],
        ),
      ),
    ]);
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// SUB-TAB – MODULE-EDITOR (Vorhang + Ursprung Felder bearbeiten)
// ═════════════════════════════════════════════════════════════════════════════
class _ModuleEditorTab extends StatefulWidget {
  final Color accent;
  final Color accentBright;
  const _ModuleEditorTab({required this.accent, required this.accentBright});

  @override
  State<_ModuleEditorTab> createState() => _ModuleEditorTabState();
}

class _ModuleEditorTabState extends State<_ModuleEditorTab> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;
  String _typeFilter = 'all';
  String _search = '';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // AUDIT-FIX (Bug-Sweep 2): Admin-Auth-Header anhaengen.
      final headers = await AdminAuthService.instance.headers();
      final res = await http
          .get(Uri.parse('${ApiConfig.workerUrl}/api/admin/progress'),
              headers: headers)
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200 && mounted) {
        setState(() {
          _data = jsonDecode(res.body) as Map<String, dynamic>;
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
          _error = _adminErr(e, what: 'Das Laden der Module');
          _loading = false;
        });
      }
    }
  }

  Future<void> _openEditor(String moduleType, String moduleCode) async {
    // Volles Modul vom Worker laden
    try {
      final headers = await AdminAuthService.instance.headers();
      final res = await http
          .get(
              Uri.parse(
                  '${ApiConfig.workerUrl}/api/admin/module/$moduleType/$moduleCode'),
              headers: headers)
          .timeout(const Duration(seconds: 10));
      if (!mounted) return;
      if (res.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Das Modul ließ sich nicht laden: '
              '${_adminHttpErr(res.statusCode, res.body)}'),
          backgroundColor: Colors.redAccent,
        ));
        return;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final module = data['module'] as Map<String, dynamic>?;
      if (module == null) return;
      if (!mounted) return;
      await _showEditorSheet(moduleType, moduleCode, module);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Netzwerk. Bitte erneut versuchen.'),
        backgroundColor: Colors.redAccent,
      ));
    }
  }

  Future<void> _showEditorSheet(
      String moduleType, String moduleCode, Map<String, dynamic> module) async {
    final title =
        TextEditingController(text: module['title']?.toString() ?? '');
    final subtitle =
        TextEditingController(text: module['subtitle']?.toString() ?? '');
    final theory =
        TextEditingController(text: module['theory_content']?.toString() ?? '');
    final caseStudy =
        TextEditingController(text: module['case_study']?.toString() ?? '');
    final exercise = TextEditingController(
        text: module['exercise_description']?.toString() ?? '');
    final duration = TextEditingController(
        text: '${module['exercise_duration_minutes'] ?? 15}');
    final xp = TextEditingController(text: '${module['xp_reward'] ?? 50}');
    final youtube = TextEditingController(
        text: module['youtube_search_query']?.toString() ?? '');
    final freq = TextEditingController(
        text: module['audio_frequency_hz']?.toString() ?? '');
    final questions = quizQuestions(module['test_questions']);

    bool saving = false;

    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0D0B0A),
      isScrollControlled: true,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => DraggableScrollableSheet(
          initialChildSize: 0.9,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          expand: false,
          builder: (_, scroll) => ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            children: [
              Center(
                  child: Container(
                width: 42,
                height: 4,
                decoration: WBBoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2)),
              )),
              const SizedBox(height: 14),
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: WBBoxDecoration(
                    color: widget.accent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(moduleCode,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: WBBoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(_adminWorldName(moduleType),
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13)),
                ),
              ]),
              const SizedBox(height: 14),
              _editorField('Titel', title),
              _editorField('Untertitel', subtitle),
              _editorField('Lerntext', theory, maxLines: 8),
              _editorField('Beispiel', caseStudy, maxLines: 4),
              _editorField('Übung', exercise, maxLines: 5),
              Row(children: [
                Expanded(
                    child: _editorField('Dauer in Minuten', duration,
                        keyboardType: TextInputType.number)),
                const SizedBox(width: 10),
                Expanded(
                    child: _editorField('Punkte', xp,
                        keyboardType: TextInputType.number)),
              ]),
              _editorField('Danach wird auf YouTube gesucht', youtube),
              _editorField('Ton in Hertz, zum Beispiel 432', freq,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              _QuizForm(
                  questions: questions,
                  accent: widget.accent,
                  accentBright: widget.accentBright),
              const SizedBox(height: 22),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: saving ? null : () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Abbrechen'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: saving
                        ? null
                        : () async {
                            final problem = quizProblem(questions);
                            if (problem != null) {
                              await _tellAdmin(
                                  ctx, 'Das Quiz ist noch nicht fertig', problem);
                              return;
                            }
                            setSheet(() => saving = true);
                            final payload = <String, dynamic>{
                              'title': title.text.trim(),
                              'subtitle': subtitle.text.trim(),
                              'theory_content': theory.text.trim(),
                              'case_study': caseStudy.text.trim(),
                              'exercise_description': exercise.text.trim(),
                              'youtube_search_query': youtube.text.trim(),
                              'admin': 'admin',
                            };
                            final d = int.tryParse(duration.text.trim());
                            if (d != null) {
                              payload['exercise_duration_minutes'] = d;
                            }
                            final x = int.tryParse(xp.text.trim());
                            if (x != null) payload['xp_reward'] = x;
                            final f = double.tryParse(freq.text.trim());
                            if (f != null) payload['audio_frequency_hz'] = f;
                            // An unreadable old quiz stays as it is until
                            // somebody writes new questions.
                            if (questions.isNotEmpty ||
                                module['test_questions'] is List) {
                              payload['test_questions'] = questions;
                            }

                            try {
                              final adminHeaders =
                                  await AdminAuthService.instance.headers();
                              final res = await http
                                  .patch(
                                    Uri.parse(
                                        '${ApiConfig.workerUrl}/api/admin/module/$moduleType/$moduleCode'),
                                    headers: {
                                      'Content-Type': 'application/json',
                                      ...adminHeaders,
                                    },
                                    body: jsonEncode(payload),
                                  )
                                  .timeout(const Duration(seconds: 12));
                              if (!mounted || !ctx.mounted) return;
                              if (res.statusCode == 200) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(
                                  content: Text('Modul gespeichert.'),
                                  backgroundColor: const Color(0xFF3A3220),
                                ));
                                _load();
                              } else {
                                setSheet(() => saving = false);
                                await _tellAdmin(
                                    ctx,
                                    'Speichern hat nicht geklappt',
                                    _adminHttpErr(res.statusCode, res.body));
                              }
                            } catch (e) {
                              setSheet(() => saving = false);
                              if (!ctx.mounted) return;
                              await _tellAdmin(
                                  ctx,
                                  'Speichern hat nicht geklappt',
                                  _adminErr(e, what: 'Das Speichern'));
                            }
                          },
                    icon: saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.save_rounded),
                    label: Text(saving ? 'Speichere…' : 'Speichern'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editorField(String label, TextEditingController ctrl,
      {int maxLines = 1, TextInputType? keyboardType, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(
            color: Colors.white, fontSize: 14, height: 1.4),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70, fontSize: 14),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white60, fontSize: 12),
          isDense: true,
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
          focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: widget.accent),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const WBListLoading();
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline_rounded,
                color: Colors.redAccent, size: 40),
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _load, child: const Text('Neu laden')),
          ]),
        ),
      );
    }
    final all = <Map<String, dynamic>>[
      for (final w in _artikelWelten.keys)
        if (_data?[w] is Map && _data![w]['modules'] is List)
          for (final m in _data![w]['modules'] as List)
            if (m is Map) {...Map<String, dynamic>.from(m), '__type': w},
    ];

    final filtered = all.where((m) {
      if (_typeFilter != 'all' && m['__type'] != _typeFilter) return false;
      if (_search.isNotEmpty) {
        final q = _search.toLowerCase();
        final blob =
            '${m['code'] ?? ''} ${m['title'] ?? ''} ${m['branch'] ?? ''}'
                .toLowerCase();
        if (!blob.contains(q)) return false;
      }
      return true;
    }).toList();

    return Column(children: [
      // Filter-Leiste
      Container(
        color: const Color(0xFF100E0C),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(children: [
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Titel, Thema oder Nummer suchen',
              hintStyle: const TextStyle(color: Colors.white60, fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded,
                  color: Colors.white38, size: 18),
              isDense: true,
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
              suffixIcon: _search.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Leeren',
                      icon: const Icon(Icons.clear_rounded,
                          color: Colors.white60, size: 16),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _search = '');
                      },
                    ),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
          const SizedBox(height: 8),
          Wrap(runSpacing: 6, children: [
            ...['all', ..._artikelWelten.keys].map((t) {
              final sel = _typeFilter == t;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: GestureDetector(
                  onTap: () => setState(() => _typeFilter = t),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: WBBoxDecoration(
                      color: sel
                          ? widget.accent.withValues(alpha: 0.25)
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: sel ? widget.accent : Colors.transparent),
                    ),
                    child: Text(
                        t == 'all'
                            ? 'Alle'
                            : t[0].toUpperCase() + t.substring(1),
                        style: TextStyle(
                          color: sel ? widget.accentBright : Colors.white60,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        )),
                  ),
                ),
              );
            }),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text('${filtered.length} Module',
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ),
          ]),
        ]),
      ),
      Expanded(
        child: RefreshIndicator(
          color: widget.accent,
          onRefresh: () async => _load(),
          child: filtered.isEmpty
              ? ListView(children: const [
                  SizedBox(height: 60),
                  Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Keine Module für diesen Filter.',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 13)),
                    ),
                  ),
                ])
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final m = filtered[i];
                    final type = m['__type'] as String;
                    final code = m['code']?.toString() ?? '';
                    final title = m['title']?.toString() ?? code;
                    final branch = m['branch']?.toString() ?? '';
                    final xpReward =
                        int.tryParse('${m['xp_reward'] ?? 0}') ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _openEditor(type, code),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: WBBoxDecoration(
                              color: const Color(0xFF161311),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: WBBoxDecoration(
                                  color: widget.accent.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(code,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(title,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 1),
                                      Text(branch,
                                          style: const TextStyle(
                                              color: Colors.white60,
                                              fontSize: 12,
                                              letterSpacing: 0.6),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                    ]),
                              ),
                              if (xpReward > 0)
                                Text('$xpReward P.',
                                    style: const TextStyle(
                                        color: Color(0xFFFFC107),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold)),
                              const SizedBox(width: 6),
                              const Icon(Icons.edit_rounded,
                                  color: Colors.white38, size: 16),
                            ]),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    ]);
  }
}

// =============================================================================
// SUB-TAB - VIDEO-MANAGER (Mediathek einpflegen + bestaetigen)
// =============================================================================
class _VideoManagerTab extends StatefulWidget {
  final Color accent, accentBright;
  final String initialQuery;
  const _VideoManagerTab(
      {required this.accent,
      required this.accentBright,
      this.initialQuery = ''});
  @override
  State<_VideoManagerTab> createState() => _VideoManagerTabState();
}

class _VideoManagerTabState extends State<_VideoManagerTab> {
  List<Map<String, dynamic>>? _videos;
  bool _loading = true;
  String _worldFilter = 'all';
  String _statusFilter = 'all';
  late final _search = TextEditingController(text: widget.initialQuery);
  Timer? _typing;

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    final q = _search.text.trim();
    final rows = await WorldAdminServiceV162.getArchiveVideos(
      world: _worldFilter == 'all' ? null : _worldFilter,
      status: _statusFilter,
      query: q,
      limit: 500,
    );
    // A newer search has its own answer.
    if (mounted && q == _search.text.trim()) {
      setState(() {
        _videos = rows;
        _loading = false;
      });
    }
  }

  void _snack(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color ?? const Color(0xFF201B18),
    ));
  }

  String _fmtDate(dynamic v) {
    if (v == null) return '-';
    try {
      final dt = DateTime.parse(v.toString()).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
    } catch (_) {
      return '-';
    }
  }

  Future<void> _confirm(Map<String, dynamic> v) async {
    final id = v['id'] as String? ?? '';
    if (id.isEmpty) return;
    final ok = await WorldAdminServiceV162.confirmArchiveVideo(id);
    _snack(ok ? 'Video bestätigt (sichtbar)' : 'Fehler beim Bestätigen',
        color: ok ? Colors.green : Colors.orange);
    if (ok) _load();
  }

  Future<void> _reject(Map<String, dynamic> v) async {
    final id = v['id'] as String? ?? '';
    if (id.isEmpty) return;
    final ok = await WorldAdminServiceV162.rejectArchiveVideo(id);
    _snack(ok ? 'Video ausgeblendet' : 'Fehler beim Ausblenden',
        color: ok ? Colors.teal : Colors.orange);
    if (ok) _load();
  }

  Future<void> _delete(Map<String, dynamic> v) async {
    final id = v['id'] as String? ?? '';
    if (id.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        title: const Text('Video löschen?',
            style: TextStyle(color: Colors.white, fontSize: 15)),
        content: const Text('Das Video wird endgültig entfernt.',
            style: TextStyle(color: Colors.white70, fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white54))),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child:
                  const Text('Löschen', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await WorldAdminServiceV162.deleteArchiveVideo(id);
    _snack(ok ? 'Video gelöscht' : 'Fehler beim Löschen',
        color: ok ? Colors.green : Colors.orange);
    if (ok) _load();
  }

  Future<void> _addVideo() async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _AddVideoDialog(
        accent: widget.accent,
        accentBright: widget.accentBright,
      ),
    );
    if (saved == true) {
      _snack('Video eingepflegt + sichtbar', color: Colors.green);
      _load();
    }
  }

  // Nachtraegliche Bearbeitung von Kategorie + Welten eines Videos.
  Future<void> _editVideo(Map<String, dynamic> v) async {
    final id = v['id'] as String? ?? '';
    if (id.isEmpty) return;
    const allWorlds = ['materie', 'energie', 'vorhang', 'ursprung'];
    final categoryCtrl =
        TextEditingController(text: (v['category'] as String?) ?? '');
    final rawWorlds = v['worlds'];
    final selectedWorlds = <String>{
      ...(rawWorlds is List ? rawWorlds.map((e) => e.toString()) : <String>[]),
    };
    // C3: Modul-Verknuepfung
    final moduleCodeCtrl =
        TextEditingController(text: (v['module_code'] as String?) ?? '');
    String moduleWorld = (v['module_world'] as String?) ?? 'vorhang';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => WBAlertDialog(
          backgroundColor: const Color(0xFF161311),
          shape: WBSlabShape(borderRadius: BorderRadius.circular(18)),
          title: const Text('Video bearbeiten',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (v['youtube_title'] ?? v['raw_title'] ?? '-').toString(),
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 14),
                const Text('Welten',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        letterSpacing: 1.2)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: allWorlds.map((w) {
                    final sel = selectedWorlds.contains(w);
                    return GestureDetector(
                      onTap: () => setLocal(() {
                        if (sel) {
                          selectedWorlds.remove(w);
                        } else {
                          selectedWorlds.add(w);
                        }
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: WBBoxDecoration(
                          color: sel
                              ? widget.accent.withValues(alpha: 0.25)
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: sel ? widget.accent : Colors.white24),
                        ),
                        child: Text(w,
                            style: TextStyle(
                                color:
                                    sel ? widget.accentBright : Colors.white70,
                                fontSize: 12,
                                fontWeight:
                                    sel ? FontWeight.w700 : FontWeight.normal)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: categoryCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    labelText: 'Kategorie',
                    labelStyle: const TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    border: WBInsetBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.white12)),
                    enabledBorder: WBInsetBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.white12)),
                    focusedBorder: WBInsetBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: widget.accent)),
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Modul-Verknüpfung (optional)',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        letterSpacing: 1.2)),
                const SizedBox(height: 6),
                Row(children: [
                  SizedBox(
                    width: 110,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: moduleWorld,
                        isDense: true,
                        dropdownColor: const Color(0xFF201B18),
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                        items: const [
                          DropdownMenuItem(
                              value: 'vorhang', child: Text('Vorhang')),
                          DropdownMenuItem(
                              value: 'ursprung', child: Text('Ursprung')),
                          DropdownMenuItem(
                              value: 'materie', child: Text('Materie')),
                          DropdownMenuItem(
                              value: 'energie', child: Text('Energie')),
                        ],
                        onChanged: (val) =>
                            setLocal(() => moduleWorld = val ?? 'vorhang'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: moduleCodeCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: 'Nummer des Moduls, zum Beispiel V-03',
                        labelStyle: const TextStyle(
                            color: Colors.white60, fontSize: 12),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: WBInsetBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: Colors.white12)),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 4),
                const Text('Leer lassen = keine Verknüpfung',
                    style: TextStyle(color: Colors.white60, fontSize: 12)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedWorlds.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                    content: Text('Mindestens eine Welt wählen'),
                    backgroundColor: Colors.orange,
                  ));
                  return;
                }
                Navigator.pop(ctx, true);
              },
              style: ElevatedButton.styleFrom(backgroundColor: widget.accent),
              child: const Text('Speichern',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    final ok = await WorldAdminServiceV162.updateArchiveVideo(
      videoId: id,
      category:
          categoryCtrl.text.trim().isEmpty ? null : categoryCtrl.text.trim(),
      worlds: selectedWorlds.toList(),
      moduleCode: moduleCodeCtrl.text.trim(),
      moduleWorld: moduleWorld,
    );
    _snack(ok ? 'Video aktualisiert' : 'Fehler beim Aktualisieren',
        color: ok ? Colors.green : Colors.orange);
    if (ok) _load();
  }

  @override
  Widget build(BuildContext context) {
    final videos = _videos ?? [];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
        child: _AdminSearchField(
          controller: _search,
          hint: 'Video suchen',
          onChanged: (_) {
            setState(() {});
            _typing?.cancel();
            _typing = Timer(const Duration(milliseconds: 400), _load);
          },
        ),
      ),
      // Filter-Leiste
      Container(
        color: const Color(0xFF100E0C),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(children: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _worldFilter,
              dropdownColor: const Color(0xFF201B18),
              iconEnabledColor: Colors.white54,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              isDense: true,
              items: const [
                DropdownMenuItem(value: 'all', child: Text('Alle Welten')),
                DropdownMenuItem(value: 'materie', child: Text('Materie')),
                DropdownMenuItem(value: 'energie', child: Text('Energie')),
                DropdownMenuItem(value: 'vorhang', child: Text('Vorhang')),
                DropdownMenuItem(value: 'ursprung', child: Text('Ursprung')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _worldFilter = v);
                _load();
              },
            ),
          ),
          const SizedBox(width: 12),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _statusFilter,
              dropdownColor: const Color(0xFF201B18),
              iconEnabledColor: Colors.white54,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              isDense: true,
              items: const [
                DropdownMenuItem(value: 'all', child: Text('Alle')),
                DropdownMenuItem(value: 'confirmed', child: Text('Sichtbar')),
                DropdownMenuItem(value: 'pending', child: Text('Wartend')),
                DropdownMenuItem(value: 'rejected', child: Text('Versteckt')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _statusFilter = v);
                _load();
              },
            ),
          ),
          const Spacer(),
          Text('${videos.length}',
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: widget.accent, size: 18),
            onPressed: _load,
            tooltip: 'Aktualisieren',
            padding: EdgeInsets.zero,
            constraints:
                          const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        ]),
      ),
      // Liste
      Expanded(
        child: _loading
            ? const WBListLoading()
            : _videos == null
                ? const _EmptyHint(
                    'Die Videos ließen sich nicht laden. Tippe oben auf '
                    'Aktualisieren.')
                : videos.isEmpty
                    ? const _EmptyHint('Hier ist kein Video.')
                    : RefreshIndicator(
                        onRefresh: _load,
                        color: widget.accent,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: videos.length,
                          itemBuilder: (ctx, i) {
                            final v = videos[i];
                            final title =
                                (v['youtube_title'] ?? v['raw_title'] ?? '-')
                                    .toString();
                            final status = v['status'] as String? ?? 'pending';
                            final category = v['category'] as String?;
                            final rawWorlds = v['worlds'];
                            final worlds = rawWorlds is List
                                ? rawWorlds.map((e) => e.toString()).toList()
                                : <String>[];
                            final thumb = v['thumbnail_url'] as String? ?? '';
                            final statusColor = status == 'confirmed'
                                ? Colors.green
                                : status == 'rejected'
                                    ? Colors.white24
                                    : Colors.amber;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: WBBoxDecoration(
                                color: const Color(0xFF161311),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.06)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(children: [
                                  // Thumbnail
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: thumb.isNotEmpty
                                        ? Image.network(
                                            thumb,
                                            width: 72,
                                            height: 48,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Container(
                                              width: 72,
                                              height: 48,
                                              color: const Color(0xFF201B18),
                                              child: const Icon(
                                                  Icons.broken_image_rounded,
                                                  color: Colors.white24,
                                                  size: 18),
                                            ),
                                          )
                                        : Container(
                                            width: 72,
                                            height: 48,
                                            color: const Color(0xFF201B18),
                                            child: const Icon(
                                                Icons
                                                    .play_circle_outline_rounded,
                                                color: Colors.white24,
                                                size: 18),
                                          ),
                                  ),
                                  const SizedBox(width: 10),
                                  // Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(title,
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 4),
                                        Wrap(
                                          spacing: 4,
                                          runSpacing: 4,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            _MiniPill(
                                                label: const {
                                                      'confirmed': 'Sichtbar',
                                                      'pending': 'Wartet',
                                                      'rejected': 'Versteckt',
                                                    }[status] ??
                                                    status,
                                                color: statusColor),
                                            for (final w in worlds)
                                              _MiniPill(
                                                  label: _adminWorldName(w),
                                                  color: widget.accent
                                                      .withValues(alpha: 0.7)),
                                            if (category != null)
                                              Text(category,
                                                  style: const TextStyle(
                                                      color: Colors.white60,
                                                      fontSize: 12)),
                                            Text(
                                                '· ${_fmtDate(v['created_at'])}',
                                                style: const TextStyle(
                                                    color: Colors.white60,
                                                    fontSize: 12)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Actions
                                  Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (status != 'confirmed')
                                            IconButton(
                                              icon: const Icon(
                                                  Icons.check_circle_rounded,
                                                  color: Colors.green,
                                                  size: 18),
                                              tooltip: 'Bestätigen',
                                              onPressed: () => _confirm(v),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(
                                                  minWidth: 30, minHeight: 30),
                                            ),
                                          if (status == 'confirmed')
                                            IconButton(
                                              icon: const Icon(
                                                  Icons.visibility_off_rounded,
                                                  color: Colors.white60,
                                                  size: 18),
                                              tooltip: 'Ausblenden',
                                              onPressed: () => _reject(v),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(
                                                  minWidth: 30, minHeight: 30),
                                            ),
                                          IconButton(
                                            icon: Icon(Icons.edit_rounded,
                                                color: widget.accent, size: 16),
                                            tooltip:
                                                'Kategorie/Welten bearbeiten',
                                            onPressed: () => _editVideo(v),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(
                                                minWidth: 30, minHeight: 30),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                color: Colors.red,
                                                size: 16),
                                            tooltip: 'Löschen',
                                            onPressed: () => _delete(v),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(
                                                minWidth: 30, minHeight: 30),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ]),
                              ),
                            );
                          },
                        ),
                      ),
      ),
      // C2: Batch-Aktionen wenn wartende Videos da sind
      if (videos.any((v) => v['status'] == 'pending'))
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _batchBusy ? null : () => _batch('confirm'),
                icon: const Icon(Icons.done_all_rounded, size: 15),
                label: const Text('Alle freigeben',
                    style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.green,
                  side: const BorderSide(color: Colors.green),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _batchBusy ? null : () => _batch('reject'),
                icon: const Icon(Icons.block_rounded, size: 15),
                label:
                    const Text('Alle ablehnen', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                ),
              ),
            ),
          ]),
        ),
      // Buttons: KI-Vorschläge + Video einpflegen
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _suggestBusy ? null : _openVideoSuggestions,
              icon: _suggestBusy
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.auto_awesome, size: 15),
              label:
                  const Text('KI-Vorschläge', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: widget.accentBright,
                side: BorderSide(color: widget.accent),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _addVideo,
              icon:
                  const Icon(Icons.add_rounded, color: Colors.white, size: 18),
              label: const Text('Einpflegen',
                  style: TextStyle(color: Colors.white, fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.accent,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ]),
      ),
    ]);
  }

  bool _batchBusy = false;
  bool _suggestBusy = false;

  // C2: Batch confirm/reject aller wartenden Videos.
  Future<void> _batch(String action) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF161311),
        title: Text(
            action == 'confirm'
                ? 'Alle wartenden freigeben?'
                : 'Alle wartenden ablehnen?',
            style: const TextStyle(color: Colors.white, fontSize: 15)),
        content: Text(
            action == 'confirm'
                ? 'Alle wartenden Videos werden sichtbar geschaltet.'
                : 'Alle wartenden Videos werden versteckt.',
            style: const TextStyle(color: Colors.white70, fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white54))),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                  backgroundColor:
                      action == 'confirm' ? Colors.green : Colors.redAccent),
              child: const Text('OK', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _batchBusy = true);
    final count = await WorldAdminServiceV162.batchVideos(
        action: action, allPending: true);
    if (!mounted) return;
    setState(() => _batchBusy = false);
    _snack(
        count > 0
            ? '$count Video(s) ${action == 'confirm' ? 'freigegeben' : 'abgelehnt'}'
            : 'Keine Änderung',
        color: count > 0 ? Colors.green : Colors.orange);
    if (count > 0) _load();
  }

  // C1: KI-Video-Vorschläge als Bottom-Sheet.
  Future<void> _openVideoSuggestions() async {
    var world = _worldFilter;
    if (world == 'all') {
      final picked = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          backgroundColor: const Color(0xFF161311),
          title: const Text('Für welche Welt?',
              style: TextStyle(color: Colors.white, fontSize: 18)),
          children: [
            for (final w in _artikelWelten.entries)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, w.key),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                child: Text(w.value,
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ),
          ],
        ),
      );
      if (picked == null || !mounted) return;
      world = picked;
    }
    setState(() => _suggestBusy = true);
    final candidates =
        await WorldAdminServiceV162.aiSuggestVideos(world: world);
    if (!mounted) return;
    setState(() => _suggestBusy = false);
    if (candidates.isEmpty) {
      // Say why nothing came back (all already in the archive, server
      // unreachable ...) instead of a bare "nothing found".
      _snack(
          WorldAdminServiceV162.lastVideoSuggestNote ??
              'Keine Vorschläge gefunden',
          color: Colors.orange);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _VideoSuggestionsSheet(
        accent: widget.accent,
        accentBright: widget.accentBright,
        world: world,
        candidates: candidates,
        onAdded: _load,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ADD VIDEO DIALOG (Schritt-basiert: Suche → Ergebnis → Konfiguration)
// ═══════════════════════════════════════════════════════════════════════════

enum _VStep { input, loading, results, configuring }

class _AddVideoDialog extends StatefulWidget {
  final Color accent;
  final Color accentBright;
  const _AddVideoDialog({required this.accent, required this.accentBright});

  @override
  State<_AddVideoDialog> createState() => _AddVideoDialogState();
}

class _AddVideoDialogState extends State<_AddVideoDialog> {
  final _queryCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();

  _VStep _step = _VStep.input;
  List<YoutubeSearchResult> _results = [];
  YoutubeSearchResult? _selected;
  final Set<String> _selectedWorlds = {};
  String? _detectedTitle;
  String? _suggestSource;
  bool _suggesting = false;
  bool _saving = false;
  String? _errorMsg;
  String? _saveError;

  @override
  void dispose() {
    _queryCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  bool _isYoutubeUrl(String s) {
    final t = s.trim();
    return t.contains('youtube.com') ||
        t.contains('youtu.be') ||
        RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(t);
  }

  String? _extractId(String input) {
    final t = input.trim();
    final patterns = [
      RegExp(r'[?&]v=([a-zA-Z0-9_-]{11})'),
      RegExp(r'youtu\.be/([a-zA-Z0-9_-]{11})'),
      RegExp(r'/embed/([a-zA-Z0-9_-]{11})'),
      RegExp(r'/shorts/([a-zA-Z0-9_-]{11})'),
      RegExp(r'/live/([a-zA-Z0-9_-]{11})'),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(t);
      if (m != null) return m.group(1);
    }
    if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(t)) return t;
    return null;
  }

  Future<void> _onSearch() async {
    final q = _queryCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _step = _VStep.loading;
      _errorMsg = null;
    });
    if (_isYoutubeUrl(q)) {
      final videoId = _extractId(q) ?? q;
      setState(() {
        _selected = YoutubeSearchResult(
          videoId: videoId,
          title: '',
          thumbnailUrl: '',
        );
        _step = _VStep.configuring;
      });
      _runSuggest(q);
    } else {
      final results = await WorldAdminServiceV162.searchYoutubeVideos(q);
      if (!mounted) return;
      if (results.isEmpty) {
        setState(() {
          _step = _VStep.input;
          _errorMsg = 'Keine Videos gefunden -- anderen Suchbegriff versuchen.';
        });
      } else {
        setState(() {
          _results = results;
          _step = _VStep.results;
        });
      }
    }
  }

  void _selectVideo(YoutubeSearchResult video) {
    setState(() {
      _selected = video;
      _step = _VStep.configuring;
      _selectedWorlds.clear();
      _categoryCtrl.clear();
      _detectedTitle = null;
      _suggestSource = null;
      _saveError = null;
    });
    _runSuggest(video.videoId);
  }

  Future<void> _runSuggest(String urlOrId) async {
    setState(() => _suggesting = true);
    final res = await WorldAdminServiceV162.suggestVideoClassification(urlOrId);
    if (!mounted) return;
    setState(() {
      _suggesting = false;
      if (res == null) return;
      _detectedTitle = res['title'] as String?;
      _suggestSource = res['source'] as String?;
      final worlds = (res['worlds'] as List?)
              ?.map((e) => e.toString())
              .where((w) =>
                  ['materie', 'energie', 'vorhang', 'ursprung'].contains(w))
              .toList() ??
          const [];
      if (worlds.isNotEmpty) {
        _selectedWorlds
          ..clear()
          ..addAll(worlds);
      }
      final cat = res['category'] as String?;
      if (cat != null && cat.isNotEmpty) _categoryCtrl.text = cat;
      final sel = _selected;
      if (sel != null &&
          sel.title.isEmpty &&
          _detectedTitle?.isNotEmpty == true) {
        _selected = YoutubeSearchResult(
          videoId: sel.videoId,
          title: _detectedTitle!,
          thumbnailUrl: sel.thumbnailUrl,
          channelTitle: sel.channelTitle,
        );
      }
    });
  }

  Future<void> _save() async {
    final sel = _selected;
    if (sel == null || _selectedWorlds.isEmpty) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final video = await WorldAdminServiceV162.createArchiveVideo(
      youtubeUrl: sel.videoId,
      worlds: _selectedWorlds.toList(),
      category: _categoryCtrl.text.trim(),
      status: 'confirmed',
    );
    if (!mounted) return;
    if (video != null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _saving = false;
        _saveError = 'Einpflegen fehlgeschlagen -- URL oder ID prüfen.';
      });
    }
  }

  void _goBack() {
    setState(() {
      _step = _VStep.input;
      _results.clear();
      _selected = null;
      _selectedWorlds.clear();
      _detectedTitle = null;
      _suggestSource = null;
      _saveError = null;
    });
  }

  Future<void> _showPreview(String videoId, String title) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _VideoPreviewDialog(
        videoId: videoId,
        title: title,
        accent: widget.accent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WBAlertDialog(
      backgroundColor: const Color(0xFF161311),
      shape: WBSlabShape(borderRadius: BorderRadius.circular(20)),
      title: Row(children: [
        Icon(Icons.add_circle_outline_rounded, color: widget.accent, size: 18),
        const SizedBox(width: 8),
        const Expanded(
          child: Text('Video einpflegen',
              style: TextStyle(color: Colors.white, fontSize: 15)),
        ),
        if (_step != _VStep.input && _step != _VStep.loading)
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded,
                color: Colors.white54, size: 18),
            onPressed: _goBack,
            padding: EdgeInsets.zero,
            constraints:
                          const BoxConstraints(minWidth: 48, minHeight: 48),
            tooltip: 'Zurück zur Suche',
          ),
      ]),
      content: SizedBox(width: 500, child: _buildContent()),
      actions: _buildActions(),
    );
  }

  Widget _buildContent() {
    switch (_step) {
      case _VStep.input:
        return _buildInputStep();
      case _VStep.loading:
        return const SizedBox(
          height: 120,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Suche läuft...',
                  style: TextStyle(color: Colors.white54, fontSize: 13)),
            ]),
          ),
        );
      case _VStep.results:
        return _buildResultsStep();
      case _VStep.configuring:
        return _buildConfiguringStep();
    }
  }

  Widget _buildInputStep() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(
        controller: _queryCtrl,
        style: const TextStyle(color: Colors.white),
        onSubmitted: (_) => _onSearch(),
        autofocus: true,
        decoration: InputDecoration(
          labelText: 'YouTube-URL oder Suchbegriff',
          hintText: 'z.B. "Quantenbewusstsein" oder https://youtu.be/...',
          labelStyle: const TextStyle(color: Colors.white54),
          hintStyle: const TextStyle(color: Colors.white60, fontSize: 12),
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.05),
          border: WBInsetBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.white12),
          ),
          suffixIcon:
              Icon(Icons.search_rounded, color: widget.accentBright, size: 20),
        ),
      ),
      if (_errorMsg != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(_errorMsg!,
              style: const TextStyle(color: Colors.orange, fontSize: 12)),
        ),
      const SizedBox(height: 8),
      const Text(
        'Tipp: Themennamen eingeben zum Suchen,\noder YouTube-URL direkt einfügen.',
        style: TextStyle(color: Colors.white60, fontSize: 12),
      ),
    ]);
  }

  Widget _buildResultsStep() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 380),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: _results.length,
        separatorBuilder: (_, __) =>
            const Divider(color: Colors.white12, height: 1),
        itemBuilder: (_, i) => _YoutubeResultCard(
          result: _results[i],
          accent: widget.accent,
          accentBright: widget.accentBright,
          onPreview: () => _showPreview(_results[i].videoId, _results[i].title),
          onSelect: () => _selectVideo(_results[i]),
        ),
      ),
    );
  }

  Widget _buildConfiguringStep() {
    final sel = _selected;
    if (sel == null) return const SizedBox.shrink();
    final thumb = sel.thumbnailUrl.isNotEmpty
        ? sel.thumbnailUrl
        : 'https://img.youtube.com/vi/${sel.videoId}/mqdefault.jpg';
    final displayTitle = _detectedTitle?.isNotEmpty == true
        ? _detectedTitle!
        : sel.title.isNotEmpty
            ? sel.title
            : sel.videoId;

    return SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Selected video preview header
        Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              thumb,
              width: 100,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 100,
                height: 56,
                color: Colors.white12,
                child:
                    const Icon(Icons.videocam_rounded, color: Colors.white38),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(displayTitle,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              if (sel.channelTitle?.isNotEmpty == true)
                Text(sel.channelTitle!,
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 12)),
              GestureDetector(
                onTap: () => _showPreview(sel.videoId, displayTitle),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.play_circle_outline_rounded,
                      color: widget.accentBright, size: 14),
                  const SizedBox(width: 4),
                  Text('Vorschau',
                      style:
                          TextStyle(color: widget.accentBright, fontSize: 12)),
                ]),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        // KI-Status
        if (_suggesting)
          const Row(children: [
            SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 8),
            Text('KI analysiert Video...',
                style: TextStyle(color: Colors.white60, fontSize: 12)),
          ])
        else if (_suggestSource != null)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Vorschlag via '
              '${_suggestSource == 'heuristic' ? 'Keywords' : 'KI'}'
              ' -- bitte prüfen',
              style: TextStyle(color: widget.accentBright, fontSize: 12),
            ),
          ),
        const SizedBox(height: 10),
        // Welt-Chips
        const Align(
          alignment: Alignment.centerLeft,
          child: Text('Welten (mind. eine):',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: ['materie', 'energie', 'vorhang', 'ursprung'].map((w) {
            final isSelected = _selectedWorlds.contains(w);
            return FilterChip(
              label: Text(w[0].toUpperCase() + w.substring(1)),
              selected: isSelected,
              onSelected: (s) => setState(() {
                if (s) {
                  _selectedWorlds.add(w);
                } else {
                  _selectedWorlds.remove(w);
                }
              }),
              backgroundColor: const Color(0xFF201B18),
              selectedColor: widget.accent.withValues(alpha: 0.3),
              labelStyle: TextStyle(
                color: isSelected ? widget.accentBright : Colors.white54,
                fontSize: 12,
              ),
              checkmarkColor: widget.accentBright,
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
        // Kategorie
        TextField(
          controller: _categoryCtrl,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: 'Kategorie (optional)',
            hintText: 'z.B. Doku, Vortrag, Interview',
            labelStyle: const TextStyle(color: Colors.white54),
            hintStyle: const TextStyle(color: Colors.white60),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            border: WBInsetBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.white12),
            ),
          ),
        ),
        if (_saveError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_saveError!,
                style: const TextStyle(color: Colors.orange, fontSize: 12)),
          ),
      ]),
    );
  }

  List<Widget> _buildActions() {
    final cancelBtn = TextButton(
      onPressed: (_saving || _suggesting) ? null : () => Navigator.pop(context),
      child: const Text('Abbrechen', style: TextStyle(color: Colors.white54)),
    );
    if (_step == _VStep.input) {
      return [
        cancelBtn,
        ElevatedButton(
          onPressed: _onSearch,
          style: ElevatedButton.styleFrom(backgroundColor: widget.accent),
          child: const Text('Suchen / Laden',
              style: TextStyle(color: Colors.white)),
        ),
      ];
    }
    if (_step == _VStep.configuring) {
      return [
        cancelBtn,
        ElevatedButton(
          onPressed: (_saving || _suggesting || _selectedWorlds.isEmpty)
              ? null
              : _save,
          style: ElevatedButton.styleFrom(backgroundColor: widget.accent),
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Einpflegen', style: TextStyle(color: Colors.white)),
        ),
      ];
    }
    return [cancelBtn];
  }
}

// ── Einzelne Suchergebnis-Karte ──────────────────────────────────────────────

class _YoutubeResultCard extends StatelessWidget {
  final YoutubeSearchResult result;
  final Color accent;
  final Color accentBright;
  final VoidCallback onPreview;
  final VoidCallback onSelect;

  const _YoutubeResultCard({
    required this.result,
    required this.accent,
    required this.accentBright,
    required this.onPreview,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final thumb = result.thumbnailUrl.isNotEmpty
        ? result.thumbnailUrl
        : 'https://img.youtube.com/vi/${result.videoId}/mqdefault.jpg';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      child: Row(children: [
        GestureDetector(
          onTap: onPreview,
          child: Stack(alignment: Alignment.center, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                thumb,
                width: 88,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 88,
                  height: 50,
                  color: Colors.white12,
                  child: const Icon(Icons.videocam_rounded,
                      color: Colors.white38, size: 20),
                ),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 18),
            ),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(result.title,
                style: const TextStyle(color: Colors.white, fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            if (result.channelTitle?.isNotEmpty == true)
              Text(result.channelTitle!,
                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ]),
        ),
        const SizedBox(width: 6),
        ElevatedButton(
          onPressed: onSelect,
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          child: const Text('Auswählen',
              style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
      ]),
    );
  }
}

// ── Video-Vorschau-Dialog (inline YoutubePlayer) ─────────────────────────────

class _VideoPreviewDialog extends StatefulWidget {
  final String videoId;
  final String title;
  final Color accent;
  const _VideoPreviewDialog(
      {required this.videoId, required this.title, required this.accent});

  @override
  State<_VideoPreviewDialog> createState() => _VideoPreviewDialogState();
}

class _VideoPreviewDialogState extends State<_VideoPreviewDialog> {
  late YoutubePlayerController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(autoPlay: true, mute: false),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _ctrl,
        showVideoProgressIndicator: true,
        progressIndicatorColor: widget.accent,
      ),
      builder: (ctx, player) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          player,
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 4, 4),
            child: Row(children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Schließen',
                    style: TextStyle(color: Colors.white54, fontSize: 12)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// C1+C4: KI-Video-Vorschläge Sheet — Kandidaten + Qualitätscheck + Einpflegen
// ═══════════════════════════════════════════════════════════════════════════
class _VideoSuggestionsSheet extends StatefulWidget {
  final Color accent;
  final Color accentBright;
  final String world;
  final List<Map<String, dynamic>> candidates;
  final VoidCallback onAdded;
  const _VideoSuggestionsSheet({
    required this.accent,
    required this.accentBright,
    required this.world,
    required this.candidates,
    required this.onAdded,
  });

  @override
  State<_VideoSuggestionsSheet> createState() => _VideoSuggestionsSheetState();
}

class _VideoSuggestionsSheetState extends State<_VideoSuggestionsSheet> {
  final Set<String> _busy = {};
  final Set<String> _added = {};
  final Map<String, Map<String, dynamic>> _quality = {};

  void _snack(String m, {Color? c}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(m), backgroundColor: c ?? const Color(0xFF201B18)));
  }

  Future<void> _add(Map<String, dynamic> v) async {
    final vid = v['video_id'] as String? ?? '';
    if (vid.isEmpty) return;
    setState(() => _busy.add(vid));
    final res = await WorldAdminServiceV162.createArchiveVideo(
      youtubeUrl: 'https://www.youtube.com/watch?v=$vid',
      worlds: [widget.world],
      rawTitle: v['title'] as String?,
      status: 'confirmed',
    );
    if (!mounted) return;
    setState(() {
      _busy.remove(vid);
      if (res != null) _added.add(vid);
    });
    if (res != null) {
      _snack('Video eingepflegt', c: Colors.green);
      widget.onAdded();
    } else {
      _snack('Einpflegen fehlgeschlagen', c: Colors.redAccent);
    }
  }

  Future<void> _qualityCheck(Map<String, dynamic> v) async {
    final vid = v['video_id'] as String? ?? '';
    if (vid.isEmpty) return;
    setState(() => _busy.add('q_$vid'));
    final res = await WorldAdminServiceV162.checkVideoQuality(
      title: v['title']?.toString() ?? '',
      channel: v['channel_title']?.toString(),
    );
    if (!mounted) return;
    setState(() {
      _busy.remove('q_$vid');
      if (res != null) _quality[vid] = res;
    });
  }

  Color _scoreColor(int s) {
    if (s >= 70) return Colors.green;
    if (s >= 40) return Colors.amber;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            Icon(Icons.auto_awesome, color: widget.accentBright, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text('KI-Video-Vorschläge · ${widget.world}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold)),
            ),
            IconButton(
              tooltip: 'Schließen',
              icon: const Icon(Icons.close, color: Colors.white54),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ]),
          const SizedBox(height: 8),
          for (final v in widget.candidates) _buildCandidate(v),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildCandidate(Map<String, dynamic> v) {
    final vid = v['video_id'] as String? ?? '';
    final added = _added.contains(vid);
    final q = _quality[vid];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: widget.accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                (v['thumbnail_url'] ?? '').toString(),
                width: 100,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 100,
                  height: 56,
                  color: Colors.white10,
                  child: const Icon(Icons.ondemand_video,
                      color: Colors.white24, size: 20),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text((v['title'] ?? '').toString(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  if ((v['channel_title'] ?? '').toString().isNotEmpty)
                    Text(v['channel_title'].toString(),
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                  if ((v['query'] ?? '').toString().isNotEmpty)
                    Text('🔎 ${v['query']}',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 12)),
                ],
              ),
            ),
          ]),
          if (q != null) ...[
            const SizedBox(height: 8),
            Builder(builder: (_) {
              final score = (q['score'] as num?)?.toInt() ?? 50;
              final reasons = ((q['reasons'] as List?) ?? const [])
                  .map((e) => e.toString())
                  .toList();
              final c = _scoreColor(score);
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
                      Icon(Icons.verified, size: 12, color: c),
                      const SizedBox(width: 4),
                      Text(
                          'Qualität: $score/100 · ${(q['verdict'] ?? '').toString()}',
                          style: TextStyle(
                              color: c,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ]),
                    for (final r in reasons)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('• $r',
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 12)),
                      ),
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: 8),
          Row(children: [
            if (q == null)
              TextButton.icon(
                onPressed:
                    _busy.contains('q_$vid') ? null : () => _qualityCheck(v),
                icon: _busy.contains('q_$vid')
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.fact_check, size: 14),
                label: const Text('KI-Check', style: TextStyle(fontSize: 12)),
                style:
                    TextButton.styleFrom(foregroundColor: widget.accentBright),
              ),
            const Spacer(),
            if (added)
              const Chip(
                label: Text('Hinzugefügt',
                    style: TextStyle(color: Colors.green, fontSize: 12)),
                backgroundColor: Color(0x1A4CAF50),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              )
            else
              ElevatedButton.icon(
                onPressed: _busy.contains(vid) ? null : () => _add(v),
                icon: _busy.contains(vid)
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.add, size: 15),
                label: const Text('Einpflegen', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ]),
        ],
      ),
    );
  }
}
