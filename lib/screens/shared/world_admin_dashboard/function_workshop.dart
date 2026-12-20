part of '../world_admin_dashboard.dart';

// ═══════════════════════════════════════════════════════════════════════════
// FUNKTIONS-WERKSTATT (Materie/Energie) — Funktion bauen lassen + Inhalte
// ═══════════════════════════════════════════════════════════════════════════
class _FunctionWorkshop extends StatefulWidget {
  final String world;
  final Color accent;
  final Color accentBright;
  final bool isRootAdmin;
  const _FunctionWorkshop({
    super.key,
    required this.world,
    required this.accent,
    required this.accentBright,
    this.isRootAdmin = false,
  });

  @override
  State<_FunctionWorkshop> createState() => _FunctionWorkshopState();
}

class _FunctionWorkshopState extends State<_FunctionWorkshop>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  // Funktion-Tab
  bool _extend = false;
  final _fnTitle = TextEditingController();
  final _fnTarget = TextEditingController();
  final _fnDesc = TextEditingController();
  bool _requesting = false;
  String? _resultMsg;
  String? _resultUrl;

  // Inhalte-Tab
  List<Map<String, dynamic>> _contentTables = const [];
  String? _activeTable;
  List<Map<String, dynamic>> _rows = const [];
  List<String> _columns = const [];
  bool _contentLoading = false;

  // Tools-Tab (T1/T4)
  List<Map<String, dynamic>> _tools = const [];
  bool _toolsLoading = false;
  String _toolSearch = ''; // B1: Suche/Filter

  // KI & Status-Tab (T2/T3)
  List<Map<String, dynamic>> _toolSuggestions = const [];
  List<Map<String, dynamic>> _toolRequests = const [];
  bool _scanningTools = false;
  final Set<String> _toolSugBusy = {};

  // Freigaben: offene Admin-Anfragen, die der Root-Admin freigeben/ablehnen kann.
  List<Map<String, dynamic>> _toolApprovals = const [];
  final Set<String> _approvalBusy = {};

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _loadTools();
    _loadContentTables();
    _loadToolSuggestions();
    _loadToolRequests();
    if (widget.isRootAdmin) _loadToolApprovals();
  }

  Future<void> _loadToolApprovals() async {
    // Welt-uebergreifend laden: der Root-Admin soll JEDE offene Admin-Anfrage
    // sehen, egal in welcher Welt er gerade steht.
    final a = await AdminWerkstattApi.getToolApprovals('');
    if (!mounted) return;
    setState(() => _toolApprovals = a);
  }

  Future<void> _decideApproval(String id, bool approve) async {
    setState(() => _approvalBusy.add(id));
    final res = approve
        ? await AdminWerkstattApi.approveToolRequest(id)
        : await AdminWerkstattApi.rejectToolRequest(id);
    if (!mounted) return;
    setState(() => _approvalBusy.remove(id));
    if (res['success'] == true) {
      _snack(approve
          ? 'Freigegeben. Claude plant es jetzt, du siehst es bei den Aufträgen.'
          : 'Anfrage abgelehnt.');
      await _loadToolApprovals();
      await _loadToolRequests();
    } else {
      _snack('Aktion fehlgeschlagen: ${res['error'] ?? ''}',
          c: Colors.redAccent);
    }
  }

  Future<void> _loadToolSuggestions() async {
    final s = await AdminWerkstattApi.getToolSuggestions(widget.world);
    if (!mounted) return;
    setState(() => _toolSuggestions = s);
  }

  Future<void> _loadToolRequests() async {
    final r = await AdminWerkstattApi.getToolRequests(widget.world);
    if (!mounted) return;
    setState(() => _toolRequests = r);
  }

  Future<void> _scanTools() async {
    setState(() => _scanningTools = true);
    final n = await AdminWerkstattApi.scanTools(widget.world);
    if (!mounted) return;
    setState(() => _scanningTools = false);
    _snack(n is String
        ? n
        : n == 0
            ? 'Gerade gibt es keine neuen Vorschläge.'
            : '$n neue Tool-Vorschläge');
    await _loadToolSuggestions();
  }

  Future<void> _acceptToolSuggestion(Map<String, dynamic> s) async {
    final id = s['id']?.toString() ?? '';
    setState(() => _toolSugBusy.add(id));
    final res = await AdminWerkstattApi.acceptToolSuggestion(id);
    if (!mounted) return;
    setState(() => _toolSugBusy.remove(id));
    if (res['success'] == true) {
      _snack('Claude plant jetzt „${s['name']}“. Du findest es bei den '
          'Aufträgen im God Mode.');
    } else {
      _snack('${res['error'] ?? 'Hat nicht geklappt. Bitte nochmal tippen.'}',
          c: Colors.redAccent);
    }
    await _loadToolSuggestions();
    await _loadToolRequests();
    await _loadTools();
  }

  Future<void> _rejectToolSuggestion(Map<String, dynamic> s) async {
    final id = s['id']?.toString() ?? '';
    setState(() => _toolSugBusy.add(id));
    final ok = await AdminWerkstattApi.rejectToolSuggestion(id);
    if (!mounted) return;
    setState(() => _toolSugBusy.remove(id));
    if (ok) _loadToolSuggestions();
  }

  Future<void> _loadTools() async {
    setState(() => _toolsLoading = true);
    final t = await AdminWerkstattApi.getTools(widget.world);
    if (!mounted) return;
    setState(() {
      _tools = t;
      _toolsLoading = false;
    });
  }

  @override
  void dispose() {
    _fnTitle.dispose();
    _fnTarget.dispose();
    _fnDesc.dispose();
    _tabs.dispose();
    super.dispose();
  }

  void _snack(String m, {Color? c}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(m), backgroundColor: c ?? const Color(0xFF201C18)));
  }

  bool _ideaBusy = false;
  // Batch2b: Komplett-Spezifikation + gewaehlte Vorlage.
  bool _specBusy = false;
  String? _selectedTemplate;

  // Batch2b: Vorlage anwenden -- fuellt Titel-Prefix + strukturierten Starter.
  void _applyTemplate(String type) {
    const starters = {
      'Rechner':
          'Ein Rechner: der Nutzer gibt Werte ein, das Tool berechnet ein Ergebnis.\n'
              'Eingaben: ...\nBerechnung/Formel: ...\nAusgabe: ... (mit kurzer Deutung).',
      'Quiz':
          'Ein Quiz: mehrere Fragen mit Auswahlantworten, am Ende ein ausgewertetes Ergebnis.\n'
              'Fragen: ...\nAuswertung: ...',
      'Tracker':
          'Ein Tracker: der Nutzer erfasst regelmäßig Einträge, das Tool zeigt Verlauf/Statistik.\n'
              'Was wird erfasst: ...\nDarstellung: Liste + einfacher Verlaufsgraph.',
      'Generator':
          'Ein Generator: erzeugt auf Knopfdruck ein Ergebnis nach Regeln.\n'
              'Eingaben/Parameter: ...\nGenerierungs-Regeln: ...',
      'Orakel':
          'Ein Orakel/Zieh-Tool: zufällige Karte/Botschaft aus einem Set, mit Deutung.\n'
              'Set/Karten: ...\nDeutung pro Ergebnis: ...',
    };
    setState(() {
      _selectedTemplate = type;
      if (_fnTitle.text.trim().isEmpty) _fnTitle.text = '$type: ';
      _fnDesc.text = starters[type] ?? '';
    });
  }

  // Batch2b: KI-Komplett-Spezifikation aus dem Titel/Stichwort generieren.
  Future<void> _generateFullSpec() async {
    final title = _fnTitle.text.trim();
    if (title.length < 2) {
      _snack('Bitte zuerst einen Titel/Stichwort eingeben.', c: Colors.orange);
      return;
    }
    setState(() => _specBusy = true);
    final spec = await AdminWerkstattApi.toolSpec(
      world: widget.world,
      title: title,
      template: _selectedTemplate,
    );
    if (!mounted) return;
    setState(() => _specBusy = false);
    if (spec != null && spec.isNotEmpty) {
      setState(() => _fnDesc.text = spec);
      _snack('KI-Komplett-Spezifikation eingesetzt -- prüfen & anpassen.');
    } else {
      _snack('Keine Spezifikation erhalten (KI evtl. ausgelastet).',
          c: Colors.orange);
    }
  }

  // KI-Vorschlag holen und in die Felder einsetzen (neu ODER Verbesserung).
  Future<void> _suggestFunctionIdea() async {
    setState(() => _ideaBusy = true);
    final res = await AdminWerkstattApi.getToolIdea(
      world: widget.world,
      mode: _extend ? 'extend' : 'new',
      target: _extend ? _fnTarget.text.trim() : null,
    );
    if (!mounted) return;
    setState(() => _ideaBusy = false);
    if (res != null) {
      setState(() {
        if ((res['title'] as String?)?.isNotEmpty ?? false) {
          _fnTitle.text = res['title'] as String;
        }
        if ((res['description'] as String?)?.isNotEmpty ?? false) {
          _fnDesc.text = res['description'] as String;
        }
      });
      _snack('KI-Vorschlag eingesetzt — du kannst ihn anpassen.');
    } else {
      _snack('Kein Vorschlag erhalten (KI evtl. ausgelastet)',
          c: Colors.orange);
    }
  }

  Future<void> _requestFunction() async {
    final title = _fnTitle.text.trim();
    final desc = _fnDesc.text.trim();
    if (title.length < 3 || desc.length < 10) {
      _snack('Titel (min. 3) und Beschreibung (min. 10 Zeichen) nötig');
      return;
    }
    setState(() {
      _requesting = true;
      _resultMsg = null;
      _resultUrl = null;
    });
    final res = await AdminWerkstattApi.requestTool(
      title: title,
      description: desc,
      world: widget.world,
      mode: _extend ? 'extend' : 'new',
      target: _extend ? _fnTarget.text.trim() : null,
    );
    if (!mounted) return;
    setState(() => _requesting = false);
    if (res['success'] == true) {
      setState(() {
        _resultUrl = (res['issue_url'] ?? res['prefill_url'])?.toString();
        _resultMsg = res['pending_approval'] == true
            ? (res['message']?.toString() ??
                'Zur Freigabe an den Root-Admin gesendet. Das Tool wird nach Freigabe gebaut.')
            : res['auto_created'] == true
                ? 'Dein Wunsch ist angekommen. Claude baut die Funktion.'
                : 'Anfrage vorbereitet — öffne den Link und klicke "Submit".';
      });
      _fnTitle.clear();
      _fnDesc.clear();
      _fnTarget.clear();
    } else {
      _snack('Anfrage fehlgeschlagen: ${res['error'] ?? ''}',
          c: Colors.redAccent);
    }
  }

  Future<void> _loadContentTables() async {
    final t = await AdminWerkstattApi.getContentTables(widget.world);
    if (!mounted) return;
    setState(() => _contentTables = t);
  }

  Future<void> _loadRows(String table) async {
    setState(() {
      _activeTable = table;
      _contentLoading = true;
    });
    final data = await AdminWerkstattApi.getContentRows(
        world: widget.world, table: table);
    if (!mounted) return;
    setState(() {
      _rows = (data['rows'] as List).cast<Map<String, dynamic>>();
      _columns = (data['columns'] as List).cast<String>();
      _contentLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabs,
          indicatorColor: widget.accentBright,
          labelColor: widget.accentBright,
          unselectedLabelColor: Colors.white38,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(
              icon: const Icon(Icons.apps_rounded, size: 16),
              text: _tools.isEmpty ? 'Tools' : 'Tools (${_tools.length})',
            ),
            const Tab(
                icon: Icon(Icons.build_circle_outlined, size: 16),
                text: 'Funktion (KI baut)'),
            Tab(
              icon: const Icon(Icons.lightbulb_outline, size: 16),
              text: _toolSuggestions.isEmpty
                  ? 'KI & Status'
                  : 'KI & Status (${_toolSuggestions.length})',
            ),
            const Tab(
                icon: Icon(Icons.dataset_outlined, size: 16), text: 'Inhalte'),
          ],
        ),
        const Divider(color: Colors.white10, height: 1),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _buildToolsTab(),
              _buildFunctionTab(),
              _buildKiStatusTab(),
              _buildContentTab(),
            ],
          ),
        ),
      ],
    );
  }

  // ── Tab: Tools-Verzeichnis (T1) + bearbeiten/erweitern (T4) ──
  Widget _buildToolsTab() {
    if (_toolsLoading) {
      return const WBListLoading();
    }
    // B1: Filter nach Suchbegriff (Name/Kategorie/Beschreibung).
    final q = _toolSearch.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _tools
        : _tools.where((t) {
            final hay =
                '${t['name'] ?? ''} ${t['category'] ?? ''} ${t['description'] ?? ''}'
                    .toLowerCase();
            return hay.contains(q);
          }).toList();
    // Nach Kategorie gruppieren.
    final byCat = <String, List<Map<String, dynamic>>>{};
    for (final t in filtered) {
      final c = (t['category'] as String?) ?? 'Allgemein';
      byCat.putIfAbsent(c, () => []).add(t);
    }
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        // A1: Kurz-Hilfe
        Container(
          padding: const EdgeInsets.all(8),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: WBBoxDecoration(
            color: widget.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.info_outline, size: 13, color: widget.accentBright),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Alle Tools dieser Welt. "Ändern lassen" baut Claude um. '
                  '"Inhalte" öffnet die Daten des Tools.',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            // A3: Status-Legende
            Wrap(spacing: 12, runSpacing: 4, children: const [
              _StatusLegend(
                  color: Colors.green, label: 'live = aktiv in der App'),
              _StatusLegend(
                  color: Colors.amber, label: 'im_bau = Claude baut gerade'),
              _StatusLegend(
                  color: Colors.white38,
                  label: 'geplant = noch nicht gestartet'),
            ]),
          ]),
        ),
        // B1: Suchfeld
        TextField(
          style: const TextStyle(color: Colors.white, fontSize: 13),
          decoration: _deco('Tool suchen …').copyWith(
              prefixIcon:
                  const Icon(Icons.search, size: 18, color: Colors.white38)),
          onChanged: (v) => setState(() => _toolSearch = v),
        ),
        const SizedBox(height: 8),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text('Keine Treffer.',
                  style: TextStyle(color: Colors.white60)),
            ),
          ),
        for (final entry in byCat.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
            child: Text(entry.key.toUpperCase(),
                style: TextStyle(
                    color: widget.accentBright,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8)),
          ),
          for (final t in entry.value) _buildToolTile(t),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _editTool(null),
          icon: const Icon(Icons.add, size: 16),
          label: const Text('Tool manuell eintragen'),
          style: OutlinedButton.styleFrom(
            foregroundColor: widget.accentBright,
            side: BorderSide(color: widget.accent),
          ),
        ),
      ],
    );
  }

  Widget _buildToolTile(Map<String, dynamic> t) {
    final status = (t['status'] as String?) ?? 'live';
    final statusColor = status == 'live'
        ? Colors.green
        : (status == 'im_bau' ? Colors.amber : Colors.white38);
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text((t['name'] as String?) ?? '',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: WBBoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(status,
                  style: TextStyle(color: statusColor, fontSize: 12)),
            ),
          ]),
          if ((t['description'] as String?)?.isNotEmpty ?? false) ...[
            const SizedBox(height: 3),
            Text(t['description'].toString(),
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
          const SizedBox(height: 6),
          Row(children: [
            TextButton.icon(
              onPressed: () => _extendTool(t),
              icon: const Icon(Icons.auto_fix_high, size: 14),
              label:
                  const Text('Ändern lassen', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                  foregroundColor: widget.accentBright,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 48)),
            ),
            if ((t['content_table'] as String?)?.isNotEmpty ?? false)
              TextButton.icon(
                onPressed: () {
                  _tabs.animateTo(2);
                  _loadRows(t['content_table'] as String);
                },
                icon: const Icon(Icons.dataset_outlined, size: 14),
                label: const Text('Inhalte', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                    foregroundColor: Colors.white54,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 48)),
              ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.edit, size: 15, color: Colors.white60),
              tooltip: 'Metadaten bearbeiten',
              onPressed: () => _editTool(t),
            ),
          ]),
        ],
      ),
    );
  }

  // T4: Bestehendes Tool aendern lassen -> Funktion-Tab im Extend-Modus.
  void _extendTool(Map<String, dynamic> t) {
    setState(() {
      _extend = true;
      _fnTarget.text = (t['name'] as String?) ?? '';
      _fnTitle.text = '${t['name']} erweitern';
      _fnDesc.clear();
      _resultMsg = null;
    });
    _tabs.animateTo(1);
  }

  // Tool-Metadaten bearbeiten/anlegen (Verzeichnis-Pflege).
  Future<void> _editTool(Map<String, dynamic>? t) async {
    final nameCtrl = TextEditingController(text: t?['name']?.toString() ?? '');
    final catCtrl =
        TextEditingController(text: t?['category']?.toString() ?? 'Allgemein');
    final descCtrl =
        TextEditingController(text: t?['description']?.toString() ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF201C18),
        title: Text(t == null ? 'Tool eintragen' : 'Tool bearbeiten',
            style: const TextStyle(color: Colors.white, fontSize: 15)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
                controller: nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _deco('Name')),
            const SizedBox(height: 8),
            TextField(
                controller: catCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _deco('Kategorie')),
            const SizedBox(height: 8),
            TextField(
                controller: descCtrl,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: _deco('Beschreibung')),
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
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    final ok = await AdminWerkstattApi.saveTool({
      if (t?['id'] != null) 'id': t!['id'],
      'world': widget.world,
      'name': nameCtrl.text.trim(),
      'category': catCtrl.text.trim(),
      'description': descCtrl.text.trim(),
    });
    _snack(ok ? 'Gespeichert' : 'Speichern fehlgeschlagen',
        c: ok ? Colors.green : Colors.redAccent);
    if (ok) _loadTools();
  }

  // ── Tab 1: Funktion anfragen (Claude baut) ──
  Widget _buildFunctionTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: WBBoxDecoration(
            color: Colors.amber.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.25)),
          ),
          child: Text(
            '${widget.world == 'materie' || widget.world == 'energie' ? '${wbWorldName(widget.world)} hat interaktive Funktionen/Tools (kein Quiz). ' : '${wbWorldName(widget.world)} hat neben Lern-Modulen auch interaktive Funktionen/Tools. '}'
            'Beschreibe eine neue Funktion oder eine Erweiterung — die KI verfasst eine Spezifikation, '
            'schickt den Wunsch an Claude. Du gibst das Ergebnis frei, dann kommt es mit einem Update.',
            style:
                const TextStyle(color: Colors.amber, fontSize: 12, height: 1.4),
          ),
        ),
        const SizedBox(height: 14),
        Row(children: [
          ChoiceChip(
            label: const Text('Neue Funktion'),
            selected: !_extend,
            onSelected: (_) => setState(() => _extend = false),
            selectedColor: widget.accent,
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Bestehende erweitern'),
            selected: _extend,
            onSelected: (_) => setState(() => _extend = true),
            selectedColor: widget.accent,
          ),
        ]),
        const SizedBox(height: 12),
        // Batch2b: Template-Bibliothek (nur fuer neue Funktionen).
        if (!_extend) ...[
          const Text('Vorlage (optional):',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 6, children: [
            for (final tpl in const [
              'Rechner',
              'Quiz',
              'Tracker',
              'Generator',
              'Orakel'
            ])
              ChoiceChip(
                label: Text(tpl, style: const TextStyle(fontSize: 12)),
                selected: _selectedTemplate == tpl,
                onSelected: (_) => _applyTemplate(tpl),
                selectedColor: widget.accent,
                backgroundColor: Colors.white.withValues(alpha: 0.05),
                labelStyle: TextStyle(
                    color: _selectedTemplate == tpl
                        ? Colors.white
                        : Colors.white70),
              ),
          ]),
          const SizedBox(height: 10),
        ],
        if (_extend) ...[
          TextField(
            controller: _fnTarget,
            style: const TextStyle(color: Colors.white),
            decoration: _deco(switch (widget.world) {
              'energie' => 'Welches Tool? (z.B. Numerologie, Tarot, Chakren)',
              'materie' => 'Welches Tool? (z.B. Kaninchenbau, Krypto-Tracker)',
              _ => 'Welches Tool? (Name des bestehenden Tools)',
            }),
          ),
          const SizedBox(height: 10),
        ],
        // KI-Vorschlag: fuellt Titel + Beschreibung; Komplett-Spezifikation: voller Spec.
        Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: _ideaBusy ? null : _suggestFunctionIdea,
                icon: _ideaBusy
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.auto_awesome, size: 14),
                label: Text(
                  _extend ? 'KI-Verbesserungsvorschlag' : 'KI-Idee',
                  style: const TextStyle(fontSize: 12),
                ),
                style:
                    TextButton.styleFrom(foregroundColor: widget.accentBright),
              ),
              TextButton.icon(
                onPressed: _specBusy ? null : _generateFullSpec,
                icon: _specBusy
                    ? const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.article_rounded, size: 14),
                label: const Text('KI-Komplett-Spezifikation',
                    style: TextStyle(fontSize: 12)),
                style:
                    TextButton.styleFrom(foregroundColor: widget.accentBright),
              ),
            ],
          ),
        ),
        TextField(
          controller: _fnTitle,
          style: const TextStyle(color: Colors.white),
          decoration: _deco('Kurzer Titel der Funktion'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _fnDesc,
          style: const TextStyle(color: Colors.white),
          maxLines: 6,
          decoration: _deco(
              'Was soll die Funktion können? Eingaben, Ausgaben, Ablauf …'),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _requesting ? null : _requestFunction,
          icon: _requesting
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.auto_awesome),
          label: Text(_requesting
              ? 'KI erstellt Spezifikation …'
              : 'Anfragen & bauen lassen'),
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.accentBright.withValues(alpha: 0.85),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(46),
          ),
        ),
        if (_resultMsg != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green.withValues(alpha: 0.4)),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_resultMsg!,
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
              if (_resultUrl != null) ...[
                const SizedBox(height: 6),
                SelectableText(_resultUrl!,
                    style: TextStyle(color: widget.accentBright, fontSize: 12)),
              ],
            ]),
          ),
        ],
      ],
    );
  }

  // ── Tab: KI-Vorschlaege (T2) + Status der Anfragen (T3) ──
  Widget _buildKiStatusTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Root-Admin: offene Admin-Anfragen freigeben/ablehnen (welt-uebergreifend).
        // Immer sichtbar, damit der Root-Admin weiss, wo die Freigabe sitzt.
        if (widget.isRootAdmin) ...[
          Row(children: [
            const Icon(Icons.verified_user, size: 16, color: Colors.amber),
            const SizedBox(width: 6),
            Text('FREIGABEN (${_toolApprovals.length})',
                style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8)),
            const Spacer(),
            IconButton(
              tooltip: 'Aktualisieren',
              icon: const Icon(Icons.refresh, size: 16, color: Colors.white60),
              onPressed: _loadToolApprovals,
            ),
          ]),
          const Text(
            'Hier gibst du Tool-Anfragen von Admins frei (oder lehnst ab). '
            'Erst nach Freigabe wird gebaut.',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 8),
          if (_toolApprovals.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Keine offenen Freigaben.',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
            )
          else
            for (final a in _toolApprovals) _buildApprovalCard(a),
          const Divider(color: Colors.white12, height: 28),
        ],
        ElevatedButton.icon(
          onPressed: _scanningTools ? null : _scanTools,
          icon: _scanningTools
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.auto_awesome, size: 16),
          label: Text(
              _scanningTools ? 'KI denkt nach …' : 'KI-Tool-Vorschläge holen'),
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.accentBright.withValues(alpha: 0.8),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(44),
          ),
        ),
        const SizedBox(height: 14),
        if (_toolSuggestions.isNotEmpty) ...[
          Text('KI-VORSCHLÄGE (${_toolSuggestions.length})',
              style: TextStyle(
                  color: widget.accentBright,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8)),
          const SizedBox(height: 6),
          for (final s in _toolSuggestions) _buildToolSuggestionCard(s),
          const SizedBox(height: 16),
        ],
        Row(children: [
          Text('ANFRAGEN-STATUS',
              style: TextStyle(
                  color: widget.accentBright,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8)),
          const Spacer(),
          IconButton(
            tooltip: 'Aktualisieren',
            icon: const Icon(Icons.refresh, size: 16, color: Colors.white60),
            onPressed: _loadToolRequests,
          ),
        ]),
        const SizedBox(height: 6),
        if (_toolRequests.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Noch keine Anfragen.',
                style: TextStyle(color: Colors.white60)),
          )
        else
          for (final r in _toolRequests) _buildRequestStatusTile(r),
      ],
    );
  }

  Widget _buildApprovalCard(Map<String, dynamic> a) {
    final id = a['id']?.toString() ?? '';
    final busy = _approvalBusy.contains(id);
    final mode = (a['mode'] as String?) == 'extend' ? 'Erweiterung' : 'Neu';
    final target = (a['target'] as String?) ?? '';
    final by = (a['requested_by'] as String?) ?? '?';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: WBBoxDecoration(
        color: Colors.amber.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Quelle eindeutig: diese Anfrage kommt von einem Admin (nicht von der KI).
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: WBBoxDecoration(
              color: Colors.amber.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text('👤 ADMIN-ANFRAGE - @$by',
                style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5)),
          ),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: WBBoxDecoration(
              color: Colors.amber.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(mode,
                style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0)),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: WBBoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(((a['world'] as String?) ?? '').toUpperCase(),
                style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text((a['title'] as String?) ?? '',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ),
        ]),
        if (target.isNotEmpty) ...[
          const SizedBox(height: 3),
          Text('Tool: $target',
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
        const SizedBox(height: 4),
        Text((a['description'] as String?) ?? '',
            style: const TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 8),
        if (busy)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(4),
              child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          )
        else
          Row(children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _decideApproval(id, true),
                icon: const Icon(Icons.check, size: 16),
                label: const Text('Freigeben & bauen'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.withValues(alpha: 0.85),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () => _decideApproval(id, false),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side:
                    BorderSide(color: Colors.redAccent.withValues(alpha: 0.5)),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              child: const Text('Ablehnen'),
            ),
          ]),
      ]),
    );
  }

  Widget _buildToolSuggestionCard(Map<String, dynamic> s) {
    final id = s['id']?.toString() ?? '';
    final busy = _toolSugBusy.contains(id);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Quelle eindeutig: dieser Vorschlag kommt von der KI (nicht von einem Admin).
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: WBBoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text('🤖 KI-VORSCHLAG',
                style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8)),
          ),
          const Spacer(),
          if ((s['category'] as String?)?.isNotEmpty ?? false)
            Text(s['category'].toString(),
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ]),
        const SizedBox(height: 5),
        Text((s['name'] as String?) ?? '',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
        if ((s['description'] as String?)?.isNotEmpty ?? false) ...[
          const SizedBox(height: 3),
          Text(s['description'].toString(),
              style: const TextStyle(color: Colors.white60, fontSize: 12)),
        ],
        if ((s['rationale'] as String?)?.isNotEmpty ?? false) ...[
          const SizedBox(height: 3),
          Text(s['rationale'].toString(),
              style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontStyle: FontStyle.italic)),
        ],
        const SizedBox(height: 6),
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: busy ? null : () => _acceptToolSuggestion(s),
              icon: busy
                  ? const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.check, size: 14),
              label: const Text('Annehmen & bauen',
                  style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: busy ? null : () => _rejectToolSuggestion(s),
            style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white54,
                side: const BorderSide(color: Colors.white24)),
            child: const Text('Ablehnen', style: TextStyle(fontSize: 12)),
          ),
        ]),
      ]),
    );
  }

  Widget _buildRequestStatusTile(Map<String, dynamic> r) {
    final ghState = r['gh_state'] as String?;
    final prUrl = r['pr_url'] as String?;
    final status = r['status'] as String?;
    String label;
    Color color;
    if (prUrl != null) {
      label = 'Bereit zur Freigabe';
      color = Colors.lightBlueAccent;
    } else if (ghState == 'closed') {
      label = 'Erledigt';
      color = Colors.green;
    } else if (status == 'pending_approval') {
      label = 'Wartet auf Freigabe';
      color = Colors.amberAccent;
    } else if (status == 'rejected') {
      label = 'Abgelehnt';
      color = Colors.redAccent;
    } else if (ghState == 'open' || status == 'issue_created') {
      label = 'Wird gebaut';
      color = Colors.amber;
    } else {
      label = 'Angefragt';
      color = Colors.white54;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text((r['title'] as String?) ?? '',
                style: const TextStyle(color: Colors.white, fontSize: 12)),
            if (prUrl != null)
              SelectableText(prUrl,
                  style: TextStyle(color: widget.accentBright, fontSize: 12)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: WBBoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8)),
          child: Text(label,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }

  // ── Tab 2: Inhalte verwalten ──
  Widget _buildContentTab() {
    if (_contentTables.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Für diese Welt gibt es aktuell keine direkt editierbaren Inhalte.\n'
            'Nutze die Funktions-Werkstatt, um neue Tools/Inhalte bauen zu lassen.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60),
          ),
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(children: [
            const Text('Inhaltstyp:',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _activeTable,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF201B18),
                  hint: const Text('Auswählen …',
                      style: TextStyle(color: Colors.white60)),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  items: [
                    for (final t in _contentTables)
                      DropdownMenuItem(
                        value: t['table'] as String,
                        child:
                            Text(t['label'] as String? ?? t['table'] as String),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) _loadRows(v);
                  },
                ),
              ),
            ),
            if (_activeTable != null)
              IconButton(
                icon: Icon(Icons.add_circle, color: widget.accentBright),
                tooltip: 'Neuer Eintrag',
                onPressed: () => _editRow(null),
              ),
          ]),
        ),
        const Divider(color: Colors.white10, height: 1),
        Expanded(
          child: _activeTable == null
              ? const Center(
                  child: Text('Inhaltstyp wählen',
                      style: TextStyle(color: Colors.white60)))
              : _contentLoading
                  ? const WBLoading()
                  : _rows.isEmpty
                      ? const Center(
                          child: Text('Keine Einträge',
                              style: TextStyle(color: Colors.white60)))
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _rows.length,
                          itemBuilder: (_, i) => _buildRowTile(_rows[i]),
                        ),
        ),
      ],
    );
  }

  String _rowTitle(Map<String, dynamic> r) {
    for (final k in [
      'name',
      'title',
      'label',
      'symbol',
      'keyword',
      'animal',
      'number'
    ]) {
      final v = r[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return r['id']?.toString() ?? '(ohne Titel)';
  }

  Widget _buildRowTile(Map<String, dynamic> r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        dense: true,
        title: Text(_rowTitle(r),
            style: const TextStyle(color: Colors.white, fontSize: 13)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            tooltip: 'Bearbeiten',
            icon: const Icon(Icons.edit, size: 16, color: Colors.white54),
            onPressed: () => _editRow(r),
          ),
          IconButton(
            tooltip: 'Löschen',
            icon: const Icon(Icons.delete_outline,
                size: 16, color: Colors.redAccent),
            onPressed: () => _deleteRow(r),
          ),
        ]),
        onTap: () => _editRow(r),
      ),
    );
  }

  Future<void> _deleteRow(Map<String, dynamic> r) async {
    final id = r['id'];
    if (id == null) {
      _snack('Eintrag ohne id kann nicht gelöscht werden');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF201C18),
        title: const Text('Eintrag löschen?',
            style: TextStyle(color: Colors.white)),
        content:
            Text(_rowTitle(r), style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Löschen',
                  style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true) return;
    final done = await AdminWerkstattApi.deleteContentRow(
        world: widget.world, table: _activeTable!, id: id);
    _snack(done ? 'Gelöscht' : 'Löschen fehlgeschlagen');
    if (done) _loadRows(_activeTable!);
  }

  Future<void> _editRow(Map<String, dynamic>? existing) async {
    final cols = _columns.isNotEmpty
        ? _columns
        : (existing?.keys.toList() ?? const <String>[]);
    final ctrls = <String, TextEditingController>{};
    for (final c in cols) {
      if (c == 'id' || c == 'created_at' || c == 'updated_at') continue;
      final v = existing?[c];
      ctrls[c] = TextEditingController(
          text: v == null ? '' : (v is String ? v : jsonEncode(v)));
    }
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (_, scroll) => ListView(
            controller: scroll,
            padding: const EdgeInsets.all(16),
            children: [
              Text(existing == null ? 'Neuer Eintrag' : 'Eintrag bearbeiten',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              for (final e in ctrls.entries) ...[
                Text(e.key,
                    style: TextStyle(
                        color: widget.accentBright,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                TextField(
                  controller: e.value,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  maxLines: null,
                  minLines: 1,
                  decoration: _deco(null),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(ctx, true),
                icon: const Icon(Icons.save, size: 16),
                label: const Text('Speichern'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(46),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
    if (saved != true) return;
    final row = <String, dynamic>{};
    for (final e in ctrls.entries) {
      final raw = e.value.text;
      // Versuche JSON zu parsen (fuer jsonb-Spalten), sonst String.
      dynamic val = raw;
      final trimmed = raw.trim();
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          val = jsonDecode(trimmed);
        } catch (_) {/* bleibt String */}
      }
      row[e.key] = val;
    }
    final ok = await AdminWerkstattApi.saveContentRow(
      world: widget.world,
      table: _activeTable!,
      row: row,
      id: existing?['id'],
    );
    _snack(ok ? 'Gespeichert' : 'Speichern fehlgeschlagen',
        c: ok ? Colors.green : Colors.redAccent);
    if (ok) _loadRows(_activeTable!);
  }

  InputDecoration _deco(String? hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white60, fontSize: 12),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );
}

// A3: kleine Status-Legende (Punkt + Text).
class _StatusLegend extends StatelessWidget {
  final Color color;
  final String label;
  const _StatusLegend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
    ]);
  }
}
