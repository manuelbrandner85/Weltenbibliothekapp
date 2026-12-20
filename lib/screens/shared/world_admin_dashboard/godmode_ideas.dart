// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../world_admin_dashboard.dart';

extension _GodModeIdeas on _GodModeTabState {
  // ─────────────── Tab 2: KI-Ideen ─────────────────────────────────────────
  Widget _buildSuggestTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoBox(
          'Die KI analysiert die App und schlägt konkrete Maßnahmen vor -- '
          'jede markiert als Bug, Neuerung, Erweiterung, Verbesserung, Performance '
          'oder UX, immer mit einer Begründung WARUM.',
        ),
        const SizedBox(height: 14),
        _buildAreaFilter(),
        const SizedBox(height: 8),
        _buildWorldFilter(),
        const SizedBox(height: 10),
        // C6: Voting-Toggle (2 Modelle + Judge -> beste 5).
        GestureDetector(
          onTap: () => setState(() => _vote = !_vote),
          child: Row(children: [
            Icon(
              _vote ? Icons.how_to_vote_rounded : Icons.how_to_vote_outlined,
              size: 16,
              color: _vote ? _ab : Colors.white38,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Multi-Modell-Voting (2 KIs + Judge, langsamer, bessere Auswahl)',
                style: TextStyle(
                    color: _vote ? _ab : Colors.white54, fontSize: 12),
              ),
            ),
            Switch(
              value: _vote,
              onChanged: (v) => setState(() => _vote = v),
              activeColor: _ab,
            ),
          ]),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _suggesting ? null : _generateSuggestions,
            icon: _suggesting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(Icons.auto_awesome_rounded, size: 18, color: _ab),
            label: Text(
              _suggesting ? 'KI denkt nach ...' : 'Vorschläge generieren',
              style: TextStyle(color: _ab, fontSize: 13),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: BorderSide(color: _a.withValues(alpha: 0.6)),
              shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        if (_learnedFromLast.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildLearnedBanner(),
        ],
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildSourceBadge(),
          const SizedBox(height: 10),
          _buildTypeFilter(),
          if (_selectedTitles.isNotEmpty) ...[
            const SizedBox(height: 10),
            _buildBatchBuildBar(),
          ],
        ],
        if (_suggestions.isEmpty && !_suggesting)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text(
                'Noch keine Vorschläge -- oben "Generieren" tippen.',
                style: TextStyle(color: Colors.white60, fontSize: 13),
              ),
            ),
          ),
        ..._visibleSuggestions().map(_buildSuggestionCard),
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: 12),
          _buildLoadMore(),
        ],
      ],
    );
  }

  // Sichtbare Vorschlaege nach Dismiss + Typ/Gemerkt-Filter (N4).
  List<GodModeSuggestion> _visibleSuggestions() {
    return _suggestions.where((s) {
      if (_dismissedTitles.contains(s.title)) return false;
      if (_typeFilter == 'saved') return _savedTitles.contains(s.title);
      if (_typeFilter != null) return s.type == _typeFilter;
      return true;
    }).toList();
  }

  // Zeigt, von welcher KI die Vorschläge stammen.
  Widget _buildSourceBadge() {
    const color = Colors.tealAccent;
    final label = switch (_lastSource) {
      'claude' => 'Von Claude, nach einem Blick in den Code der App',
      'voting' => 'Von mehreren kostenlosen KIs gemeinsam',
      _ => 'Von einer kostenlosen KI ($_lastSource)',
    };
    return Row(children: [
      const Icon(Icons.smart_toy_rounded, size: 14, color: color),
      const SizedBox(width: 6),
      Expanded(
        child: Text(label,
            style: const TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w500)),
      ),
    ]);
  }

  // N4: Filter nach Massnahmen-Typ + "Gemerkt".
  Widget _buildTypeFilter() {
    final chips = <(String?, String)>[
      (null, 'Alle'),
      ...GodModeType.all.map((t) => (t.slug, '${t.emoji} ${t.label}')),
      ('saved', '★ Gemerkt'),
    ];
    return SizedBox(
      height: 30,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: chips.map((c) {
          final sel = c.$1 == _typeFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => setState(() => _typeFilter = c.$1),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 10),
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

  // N3: weitere Vorschlaege nachladen.
  Widget _buildLoadMore() {
    return SizedBox(
      width: double.infinity,
      child: TextButton.icon(
        onPressed: (_loadingMore || _suggesting) ? null : _loadMore,
        icon: _loadingMore
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(Icons.add_rounded, size: 16, color: _ab),
        label: Text(_loadingMore ? 'Lädt ...' : 'Mehr laden',
            style: TextStyle(color: _ab, fontSize: 12)),
      ),
    );
  }

  Widget _buildLearnedBanner() {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: WBBoxDecoration(
        color: Colors.tealAccent.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.school_rounded, size: 14, color: Colors.tealAccent),
          const SizedBox(width: 6),
          const Text('NEU GELERNTE BEREICHE',
              style: TextStyle(
                  color: Colors.tealAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2)),
        ]),
        const SizedBox(height: 8),
        Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _learnedFromLast.map((t) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: WBBoxDecoration(
                  color: Colors.tealAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(t,
                    style: const TextStyle(
                        color: Colors.tealAccent, fontSize: 12)),
              );
            }).toList()),
      ]),
    );
  }

  // I3: Welt-Fokus -- schraenkt die Vorschlaege auf eine Welt ein.
  Widget _buildWorldFilter() {
    const worlds = <(String?, String)>[
      (null, '🌐 Alle Welten'),
      ('materie', '🔵 Materie'),
      ('energie', '🟣 Energie'),
      ('vorhang', '🟡 Vorhang'),
      ('ursprung', '🟢 Ursprung'),
    ];
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: worlds.map((e) {
          final sel = e.$1 == _world;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() => _world = e.$1);
                _generateSuggestions(); // F3: sofort neu
              },
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: WBBoxDecoration(
                  color: sel
                      ? _ab.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: sel ? _ab : Colors.white12),
                ),
                child: Text(e.$2,
                    style: TextStyle(
                        color: sel ? _ab : Colors.white54, fontSize: 12)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAreaFilter() {
    final entries = <(String?, String)>[
      (null, 'Gemischt'),
      ...GodModeCategory.all.map((c) => (c.label, c.label)),
      ..._topics.map((t) => (t.label, t.label)),
    ];
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: entries.map((e) {
          final sel = e.$1 == _suggestArea;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() => _suggestArea = e.$1);
                _generateSuggestions(); // F3: Filterwechsel -> sofort neu
              },
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: WBBoxDecoration(
                  color: sel
                      ? _ab.withValues(alpha: 0.18)
                      : Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: sel ? _ab : Colors.white12),
                ),
                child: Text(e.$2,
                    style: TextStyle(
                        color: sel ? _ab : Colors.white54, fontSize: 12)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSuggestionCard(GodModeSuggestion s) {
    final t = s.typeInfo;
    final saved = _savedTitles.contains(s.title);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Color(t.colorValue).withValues(alpha: 0.30)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _typeBadge(t),
          const SizedBox(width: 6),
          _miniBadge(s.categoryLabel, Colors.white24),
          const Spacer(),
          // I1: Mehrfachauswahl fuer Sammel-Bauen.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() {
              if (_selectedTitles.contains(s.title)) {
                _selectedTitles.remove(s.title);
              } else {
                _selectedTitles.add(s.title);
              }
            }),
            child: Padding(
                padding: const EdgeInsets.all(15),
                child: Icon(
                  _selectedTitles.contains(s.title)
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 18,
                  color:
                      _selectedTitles.contains(s.title) ? _ab : Colors.white30,
                )),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _toggleSaved(s.title),
            child: Padding(
                padding: const EdgeInsets.all(15),
                child: Icon(
                  saved ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 18,
                  color: saved ? Colors.amber : Colors.white30,
                )),
          ),
        ]),
        const SizedBox(height: 6),
        // N2: Nutzen/Aufwand-Bewertung.
        Row(children: [
          _miniBadge('Nutzen ${s.impact}/5',
              Colors.greenAccent.withValues(alpha: 0.45)),
          const SizedBox(width: 6),
          _miniBadge('Aufwand ${s.effort}/5',
              Colors.orangeAccent.withValues(alpha: 0.45)),
        ]),
        const SizedBox(height: 9),
        Text(s.title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 5),
        Text(s.description,
            style: const TextStyle(
                color: Colors.white60, fontSize: 12.5, height: 1.45)),
        if (s.reason.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: WBBoxDecoration(
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(9),
              border: Border(
                  left: BorderSide(color: Color(t.colorValue), width: 2.5)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.lightbulb_outline_rounded,
                  size: 13, color: Colors.amberAccent),
              const SizedBox(width: 7),
              Expanded(
                child: RichText(
                    text: TextSpan(children: [
                  const TextSpan(
                      text: 'Warum: ',
                      style: TextStyle(
                          color: Colors.amberAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                  TextSpan(
                      text: s.reason,
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 12, height: 1.4)),
                ])),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _showPlan(s),
            icon: const Icon(Icons.account_tree_outlined, size: 14),
            label: const Text('Plan ansehen', style: TextStyle(fontSize: 12)),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white54,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _dismissedTitles.add(s.title)),
              icon: const Icon(Icons.close_rounded, size: 15),
              label: const Text('Ablehnen', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white38,
                side: const BorderSide(color: Colors.white12),
                padding: const EdgeInsets.symmetric(vertical: 9),
                shape: WBSlabShape(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.tonalIcon(
              onPressed: _submitting ? null : () => _submitSuggestion(s),
              icon: const Icon(Icons.rocket_launch_rounded, size: 15),
              label: const Text('Bauen lassen', style: TextStyle(fontSize: 12)),
              style: FilledButton.styleFrom(
                backgroundColor: _a.withValues(alpha: 0.25),
                foregroundColor: _ab,
                padding: const EdgeInsets.symmetric(vertical: 9),
                shape: WBSlabShape(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}
