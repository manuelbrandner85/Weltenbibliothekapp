// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../world_admin_dashboard.dart';

extension _GodModeRepo on _GodModeTabState {
  // ─────────────── Tab 5: Repo ──────────────────────────────────────────────
  Widget _buildRepoTab() {
    return RefreshIndicator(
      color: _ab,
      backgroundColor: const Color(0xFF161311),
      onRefresh: _loadRepo,
      child: _loadingRepo
          ? const WBListLoading()
          : ListView(
              padding: const EdgeInsets.all(14),
              children: [
                _repoPipelineCard(),
                _repoCoverageCard(),
                _repoCrashCard(),
                _repoStatsHeader(),
                _repoSection('🔀 Offene PRs', _repo.pulls, Colors.tealAccent),
                _repoSection(
                    '❌ Fehlgeschlagene CI', _repo.runs, Colors.redAccent),
                _repoSection('🐞 Offene Issues', _repo.issues, Colors.amber),
                _repoSection(
                    '📝 Letzte Commits', _repo.commits, Colors.white54),
              ],
            ),
    );
  }

  // Batch E: Crash-getrieben -- haeufigste Laufzeitfehler + 1-Tap-Fix-Auftrag.
  Widget _repoCrashCard() {
    if (_crashes.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: WBBoxDecoration(
        color: Colors.red.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withValues(alpha: 0.22)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.bug_report_rounded, size: 16, color: Colors.red.shade300),
          const SizedBox(width: 7),
          Text('HÄUFIGE FEHLER (CRASH-GETRIEBEN)',
              style: TextStyle(
                  color: Colors.red.shade200,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2)),
        ]),
        const SizedBox(height: 10),
        for (final c in _crashes) _crashRow(c),
      ]),
    );
  }

  Widget _crashRow(GodModeCrash c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${c.count}x  ${c.error}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white, fontSize: 12, height: 1.3)),
            if (c.library.isNotEmpty || c.context.isNotEmpty)
              Text(
                [c.library, c.context].where((s) => s.isNotEmpty).join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
          ]),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: _submitting ? null : () => _fixCrash(c),
          icon: const Icon(Icons.build_rounded, size: 13),
          label: const Text('Fix', style: TextStyle(fontSize: 12)),
          style: TextButton.styleFrom(
            foregroundColor: Colors.amberAccent,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
      ]),
    );
  }

  void _fixCrash(GodModeCrash c) {
    _editAndBuild(
      category: 'bugfix',
      type: 'bug',
      title:
          'Fix: ${c.error.length > 90 ? '${c.error.substring(0, 90)}...' : c.error}',
      description: 'Wiederkehrender Laufzeitfehler (${c.count}x aufgetreten).\n'
          '${c.library.isNotEmpty ? 'Library: ${c.library}\n' : ''}'
          '${c.context.isNotEmpty ? 'Kontext: ${c.context}\n' : ''}'
          'Fehlertext: ${c.error}\n\n'
          'Bitte die Ursache finden und robust beheben (Null-Safety, Guard, '
          'try/catch wo sinnvoll) und einen Test ergänzen.',
      source: 'manual',
    );
  }

  // Batch D: App-Abdeckungs-Karte -- jeder Bereich + wie oft/zuletzt verbessert.
  Widget _repoCoverageCard() {
    if (_coverage.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.map_rounded, size: 16, color: _ab),
          const SizedBox(width: 7),
          const Text('APP-ABDECKUNG',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.4)),
        ]),
        const SizedBox(height: 10),
        for (final a in _coverage) _coverageRow(a),
      ]),
    );
  }

  Widget _coverageRow(GodModeArea a) {
    // "Luecke" = viele Screens, aber 0 Auftraege -> hervorheben.
    final gap = a.requests == 0 && a.screens > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(a.label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600)),
              if (gap) ...[
                const SizedBox(width: 6),
                _miniBadge('Lücke', Colors.amber.withValues(alpha: 0.5)),
              ],
            ]),
            const SizedBox(height: 2),
            Text(
              '${a.screens} Screens  ·  ${a.requests} Aufträge',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ]),
        ),
        TextButton.icon(
          onPressed: () => _ideasForArea(a.key),
          icon: const Icon(Icons.auto_awesome_rounded, size: 13),
          label: const Text('Ideen', style: TextStyle(fontSize: 12)),
          style: TextButton.styleFrom(
            foregroundColor: _ab,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
      ]),
    );
  }

  // Batch D: gezielt Vorschlaege fuer einen Bereich generieren.
  void _ideasForArea(String key) {
    setState(() {
      _world = const {'materie', 'energie', 'vorhang', 'ursprung'}.contains(key)
          ? key
          : null;
    });
    _tc.animateTo(1); // KI-Ideen-Tab
    _generateSuggestions();
  }

  // D: Pipeline-Cockpit -- Builder-Modell, letztes Release, App-Version.
  Widget _repoPipelineCard() {
    final modelLabel = _repo.model == 'claude-opus-5-5'
        ? 'Claude Opus 5.5'
        : (_repo.model.isEmpty ? 'Claude (Standard)' : _repo.model);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(13),
      decoration: WBBoxDecoration(
        gradient: LinearGradient(
          colors: [
            _a.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.03)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _a.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.precision_manufacturing_rounded, size: 16, color: _ab),
          const SizedBox(width: 7),
          const Text('PIPELINE',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.4)),
        ]),
        const SizedBox(height: 10),
        _pipeRow(Icons.smart_toy_rounded, 'Builder-Modell', modelLabel),
        _pipeRow(Icons.psychology_alt_rounded, 'Reasoning-Modell',
            'Multi-Provider (s. KI-Provider unten)'),
        _pipeRow(Icons.new_releases_rounded, 'Letzte Version',
            _repo.releaseTag.isEmpty ? '--' : _repo.releaseTag),
        _pipeRow(
            Icons.phone_android_rounded,
            'App-Version',
            _repo.latestVersion.isEmpty
                ? '--'
                : 'v${_repo.latestVersion}  (min v${_repo.minVersion})'),
        if (_repo.modelNote.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(_repo.modelNote,
              style: const TextStyle(
                  color: Colors.white60, fontSize: 12, height: 1.4)),
        ],
      ]),
    );
  }

  Widget _pipeRow(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(children: [
          Icon(icon, size: 14, color: Colors.white38),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis),
          ),
        ]),
      );

  // C5: Provider-Status + Auftrag-Statistik.
  Widget _repoStatsHeader() {
    final s = _repo.stats;
    final p = _repo.providers;
    if (s.isEmpty && p.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (s.isNotEmpty)
          Text(
            'Aufträge: ${s['total'] ?? 0}  ·  offen ${s['open'] ?? 0}  ·  '
            'erledigt ${s['done'] ?? 0}  ·  fehlgeschlagen ${s['failed'] ?? 0}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        if (p.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('KI-PROVIDER',
              style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: p.entries.map((e) {
              final on = e.value;
              final c = on ? Colors.greenAccent : Colors.white24;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: WBBoxDecoration(
                  color: c.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.withValues(alpha: 0.4)),
                ),
                child: Text('${on ? '●' : '○'} ${e.key}',
                    style: TextStyle(
                        color: on ? Colors.greenAccent : Colors.white60,
                        fontSize: 12)),
              );
            }).toList(),
          ),
        ],
      ]),
    );
  }

  Widget _repoSection(
      String title, List<GodModeRepoEntry> items, Color accent) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Text('$title (${items.length})',
            style: TextStyle(
                color: accent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5)),
      ),
      if (items.isEmpty)
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child:
              Text('—', style: TextStyle(color: Colors.white60, fontSize: 12)),
        )
      else
        ...items.map((e) => InkWell(
              onTap: e.url.isEmpty ? null : () => _openUrl(e.url),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: WBBoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(children: [
                  Expanded(
                    child: Text(e.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 12.5)),
                  ),
                  if (e.meta.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(e.meta,
                        style: TextStyle(
                            color: accent.withValues(alpha: 0.8),
                            fontSize: 12)),
                  ],
                  if (e.url.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.only(left: 6),
                      child: Icon(Icons.open_in_new_rounded,
                          size: 13, color: Colors.white30),
                    ),
                ]),
              ),
            )),
      const SizedBox(height: 10),
    ]);
  }

  // S2: Auftraege nach Status-Gruppe filtern.
  List<GodModeRequest> _filteredRequests() {
    return _requests.where((r) {
      final st = r.status.toLowerCase();
      switch (_reqFilter) {
        case 'open':
          return !['merged', 'done', 'completed', 'failed', 'error', 'rejected']
              .contains(st);
        case 'done':
          return ['merged', 'done', 'completed'].contains(st);
        case 'failed':
          return ['failed', 'error', 'rejected'].contains(st);
        default:
          return true;
      }
    }).toList();
  }

  Widget _buildReqFilter() {
    const chips = <(String?, String)>[
      (null, 'Alle'),
      ('open', 'In Arbeit'),
      ('done', 'Erledigt'),
      ('failed', 'Fehlgeschlagen'),
    ];
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: chips.map((c) {
          final sel = c.$1 == _reqFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => setState(() => _reqFilter = c.$1),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: WBBoxDecoration(
                  color: sel
                      ? _ab.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: sel ? _ab : Colors.white12),
                ),
                child: Text(c.$2,
                    style: TextStyle(
                        color: sel ? _ab : Colors.white54, fontSize: 12)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Batch3: Roadmap-Leiste im Status-Tab.
  Widget _buildRoadmapBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: _showRoadmap,
          icon: const Icon(Icons.timeline_rounded, size: 15),
          label: const Text('Roadmap & Priorisierung',
              style: TextStyle(fontSize: 12)),
          style: TextButton.styleFrom(foregroundColor: _ab),
        ),
      ),
    );
  }

  // Batch3: KI-priorisierte Roadmap der offenen Auftraege als Sheet.
  Future<void> _showRoadmap() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<String>(
            future: GodModeService.roadmap(),
            builder: (ctx, snap) {
              return ListView(
                controller: scroll,
                children: [
                  Row(children: [
                    Icon(Icons.timeline_rounded, size: 18, color: _ab),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('Roadmap & Priorisierung',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  const Text(
                    'KI-Priorisierung der offenen Aufträge (Quick-Wins zuerst, Epics).',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  if (snap.connectionState != ConnectionState.done)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: WBLoading(),
                    )
                  else if ((snap.data ?? '').isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Text(
                        'Keine offenen Aufträge für eine Roadmap (oder KI ausgelastet).',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                    )
                  else
                    SelectableText(
                      snap.data!,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13, height: 1.55),
                    ),
                  const SizedBox(height: 10),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatusListHeader() {
    final hasDeletable = _requests.any((r) =>
        r.status == 'merged' || r.status == 'failed' || r.status == 'rejected');
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
      child: Row(children: [
        Text(
          '${_requests.length} Aufträge',
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: _showRules,
          icon: const Icon(Icons.checklist, size: 15),
          label: const Text('Regeln', style: TextStyle(fontSize: 12)),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white54,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
        ),
        if (hasDeletable)
          TextButton.icon(
            onPressed: _confirmClearDone,
            icon: const Icon(Icons.delete_sweep_outlined, size: 15),
            label:
                const Text('Erledigte löschen', style: TextStyle(fontSize: 12)),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white38,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
          ),
      ]),
    );
  }

  Future<void> _confirmClearDone() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => WBAlertDialog(
        backgroundColor: const Color(0xFF201B18),
        title: const Text('Erledigte löschen?',
            style: TextStyle(color: Colors.white, fontSize: 15)),
        content: const Text(
          'Alle live gegangenen, fehlgeschlagenen und abgelehnten Einträge werden gelöscht.',
          style: TextStyle(color: Colors.white60, fontSize: 13),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Löschen',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final toDelete = _requests
        .where((r) =>
            r.status == 'merged' ||
            r.status == 'failed' ||
            r.status == 'rejected')
        .toList();
    for (final r in toDelete) {
      await GodModeService.deleteRequest(r.id);
    }
    _snack('${toDelete.length} Einträge gelöscht.');
    _loadRequests();
  }

  Future<void> _deleteRequest(GodModeRequest r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => WBAlertDialog(
        backgroundColor: const Color(0xFF201B18),
        title: const Text('Eintrag löschen?',
            style: TextStyle(color: Colors.white, fontSize: 15)),
        content: Text(r.title,
            style: const TextStyle(color: Colors.white60, fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Löschen',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final deleted = await GodModeService.deleteRequest(r.id);
    if (!mounted) return;
    if (deleted) {
      setState(() => _requests = _requests.where((x) => x.id != r.id).toList());
      _snack('Eintrag gelöscht.');
    } else {
      _snack('Löschen fehlgeschlagen.', color: Colors.red.shade700);
    }
  }

  Future<void> _retryRequest(GodModeRequest r) async {
    setState(() => _submitting = true);
    final res = await GodModeService.retryRequest(r.id);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.success) {
      _snack('Auftrag #${res.issueNumber} erneut angelegt.',
          color: Colors.green.shade700);
      _loadRequests();
    } else {
      _snack(res.message, color: Colors.red.shade700);
    }
  }

  Widget _buildRequestTile(GodModeRequest r) {
    final st = _statusStyle(r.status);
    final t = r.typeInfo;
    final isFailed = r.status == 'failed' || r.status == 'rejected';
    return GestureDetector(
      onTap: () => _showRequestDetail(r),
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: WBBoxDecoration(
          color: const Color(0xFF161311),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(r.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: WBBoxDecoration(
                color: st.color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(st.label,
                  style: TextStyle(
                      color: st.color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
          ]),
          _buildProgress(r),
          const SizedBox(height: 8),
          Row(children: [
            if (t != null) ...[_typeBadge(t), const SizedBox(width: 6)],
            Flexible(
              child: Text(
                '${r.isAi ? '🤖 KI' : (r.isChat ? '💬 Chat' : '👤 Manuell')}  ·  ${r.categoryLabel}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ),
            const Spacer(),
            if (r.issueUrl != null)
              _linkChip('Issue #${r.issueNumber ?? '?'}', r.issueUrl),
            if (r.prUrl != null) ...[
              const SizedBox(width: 6),
              _linkChip('Änderung ${r.prNumber ?? ''}', r.prUrl),
            ],
          ]),
          if (r.error != null && r.error!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: WBBoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.error_outline_rounded,
                    size: 13, color: Colors.red.shade300),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(_humanError(r.error!),
                      style:
                          TextStyle(color: Colors.red.shade300, fontSize: 12)),
                ),
              ]),
            ),
          ],
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            // S3: fehlgeschlagenen Auftrag mit angepasstem Prompt neu absetzen.
            if (isFailed)
              TextButton.icon(
                onPressed: _submitting
                    ? null
                    : () => _editAndBuild(
                          category: r.category,
                          type: r.wbType ?? 'verbesserung',
                          title: r.title,
                          description: r.description,
                          source: 'manual',
                        ),
                icon: const Icon(Icons.edit_rounded, size: 14),
                label: const Text('Bearbeiten', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: _ab,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
              ),
            if (isFailed) const SizedBox(width: 6),
            if (isFailed)
              TextButton.icon(
                onPressed: _submitting ? null : () => _retryRequest(r),
                icon: _submitting
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.refresh_rounded, size: 14),
                label: const Text('Nochmal', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.amberAccent,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            if (isFailed) const SizedBox(width: 6),
            IconButton(
              tooltip: 'Löschen',
              icon: const Icon(Icons.delete_outline_rounded, size: 17),
              color: Colors.white60,
              onPressed: () => _deleteRequest(r),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              visualDensity: VisualDensity.standard,
            ),
          ]),
        ]),
      ),
    );
  }

  // Werkstatt: Fortschritt in Prozent mit aktuellem Schritt.
  Widget _buildProgress(GodModeRequest r) {
    final done = r.isReady || r.isLive;
    final p = done ? 100 : r.progress;
    if (p <= 0 && !r.isRunning) return const SizedBox(height: 2);
    final col = _statusStyle(r.status).color;
    final step =
        (r.step ?? '').isNotEmpty ? r.step! : _statusStyle(r.status).label;
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: p / 100,
            minHeight: 4,
            backgroundColor: Colors.white.withValues(alpha: 0.07),
            valueColor: AlwaysStoppedAnimation<Color>(col),
          ),
        ),
        const SizedBox(height: 4),
        Text('$p %  ·  $step',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ]),
    );
  }

  // Werkstatt: Detail eines Auftrags (Plan, Fragen, Vorschau, Live).
  Future<void> _showRequestDetail(GodModeRequest r) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.8,
          maxChildSize: 0.95,
          builder: (ctx, scroll) => WerkstattAuftragAnsicht(
            request: r,
            accent: _ab,
            scrollController: scroll,
            onOpenUrl: _openUrl,
            onChanged: _loadRequests,
            onEdit: () {
              Navigator.of(ctx).pop();
              _editAndBuild(
                category: r.category,
                type: r.wbType ?? 'verbesserung',
                title: r.title,
                description: r.description,
                source: 'manual',
              );
            },
          ),
        ),
      ),
    );
    if (mounted) _loadRequests();
  }

  // Werkstatt: Projektregeln, die jeder Auftrag beachtet.
  Future<void> _showRules() async {
    var rules = await GodModeService.rules();
    if (!mounted) return;
    final ctrl = TextEditingController();
    var busy = false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel(Icons.checklist, 'PROJEKTREGELN'),
              const SizedBox(height: 6),
              const Text('Claude hält sich bei jedem Auftrag an diese Regeln.',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.4),
                child: rules.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text('Noch keine eigenen Regeln.',
                            style: TextStyle(color: Colors.white54)),
                      )
                    : ListView(shrinkWrap: true, children: [
                        for (final rule in rules)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(rule.rule,
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 13)),
                            trailing: IconButton(
                              tooltip: 'Regel entfernen',
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: Colors.white60),
                              onPressed: busy
                                  ? null
                                  : () async {
                                      setSheet(() => busy = true);
                                      await GodModeService.deleteRule(rule.id);
                                      rules = await GodModeService.rules();
                                      setSheet(() => busy = false);
                                    },
                            ),
                          ),
                      ]),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ctrl,
                minLines: 1,
                maxLines: 4,
                maxLength: 600,
                style: const TextStyle(color: Colors.white, fontSize: 13),
                decoration: _editDecoration('Neue Regel'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: busy
                      ? null
                      : () async {
                          final t = ctrl.text.trim();
                          if (t.length < 3) return;
                          setSheet(() => busy = true);
                          final res = await GodModeService.addRule(t);
                          if (res.ok) {
                            ctrl.clear();
                            rules = await GodModeService.rules();
                          } else {
                            _snack(res.message, color: Colors.red.shade700);
                          }
                          setSheet(() => busy = false);
                        },
                  style: FilledButton.styleFrom(
                      backgroundColor: _ab,
                      foregroundColor: const Color(0xFF1A1408)),
                  child: const Text('Regel speichern'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    ctrl.dispose();
  }

  String _humanError(String raw) {
    switch (raw) {
      case 'verify_gate_red':
        return 'Eine Prüfung ist fehlgeschlagen. Claude bessert von selbst nach.';
      case 'no_pr_created':
        return 'Daraus ist nichts geworden. Beschreib den Auftrag bitte genauer.';
      default:
        return 'Fehler: $raw';
    }
  }
}
