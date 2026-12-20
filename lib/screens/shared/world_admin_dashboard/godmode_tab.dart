// God Mode: Root-Admin Entwickler-Konsole.
// part of world_admin_dashboard library.
part of '../world_admin_dashboard.dart';

// ═══════════════════════════════════════════════════════════════════════════
// GOD MODE -- Root-Admin Entwickler-Konsole
// ---------------------------------------------------------------------------
// Erlaubt dem Root-Admin, beliebige App-Aenderungen direkt aus der App heraus
// zu beauftragen: UI/UX, Features, Module, Bugfixes, Performance.
// Vier Tabs:
//   Chat    -- konversationaler Auftrag (wie Claude), Bestaetigung per Ja/Nein
//   KI-Ideen-- proaktive Vorschlaege mit Typ-Badge (Bug/Neuerung/...) + Warum
//   Bereiche-- selbstgelernte + manuelle Themen, zu denen die KI vorschlaegt
//   Status  -- Live-Liste aller Auftraege mit Typ + Issue/PR-Links
// Jeder Auftrag -> GitHub-Issue -> claude_werkstatt.yml: erst Plan mit
// Rueckfragen, nach Freigabe Bau, Pruefung und Vorschaubilder. Live geht es
// erst mit "Live bringen" (Rueckgaengig moeglich). Nur Root-Admin.
// ═══════════════════════════════════════════════════════════════════════════

class _GodModeTab extends StatefulWidget {
  final Color accent;
  final Color accentBright;
  const _GodModeTab({required this.accent, required this.accentBright});

  @override
  State<_GodModeTab> createState() => _GodModeTabState();
}

class _GodModeTabState extends State<_GodModeTab>
    with SingleTickerProviderStateMixin {
  late final TabController _tc;

  // Chat state
  final _chatCtrl = TextEditingController();
  final _chatScroll = ScrollController();
  final List<GodModeChatMessage> _chat = [];
  bool _chatBusy = false;
  GodModeReadyOrder? _pendingOrder;

  // Suggestions state
  List<GodModeSuggestion> _suggestions = const [];
  List<String> _learnedFromLast = const [];
  String? _suggestArea;
  bool _suggesting = false;

  // Topics state
  List<GodModeTopic> _topics = const [];
  bool _loadingTopics = true;
  final _topicCtrl = TextEditingController();

  // Requests state
  List<GodModeRequest> _requests = const [];
  bool _loadingReqs = true;
  bool _submitting = false;

  // Locally dismissed suggestions by title (robust gegen Re-Sort/Mehr-laden).
  final Set<String> _dismissedTitles = {};
  // F4: KI-Quelle des letzten Laufs (groq/openrouter/gemini/workers-ai/fallback).
  String _lastSource = '';
  // N4: aktiver Typ-Filter (slug) | 'saved' | null = alle.
  String? _typeFilter;
  // I3: optionaler Welt-Fokus (materie|energie|vorhang|ursprung) | null.
  String? _world;
  // C6: Multi-Modell-Voting beim Generieren.
  bool _vote = false;
  // C1: Typewriter-Timer fuer die Chat-Antwort.
  Timer? _typeTimer;
  // I1: mehrfach ausgewaehlte Vorschlaege (per Titel) fuer Sammel-Bauen.
  final Set<String> _selectedTitles = {};
  // S2: Status-Filter im Status-Tab (null=alle | open | done | failed).
  String? _reqFilter;
  // N3: lokal gemerkte Vorschlaege (per Titel, nicht persistiert).
  final Set<String> _savedTitles = {};
  bool _loadingMore = false;

  // B: Auto-Refresh waehrend Auftraege laufen + Status-Wechsel-Erkennung
  // (zeigt Snackbar wenn ein Auftrag gemergt/fehlgeschlagen ist).
  Timer? _statusTimer;
  Map<String, String> _lastStatuses = {};
  static const Set<String> _activeStatuses = {
    'queued',
    'issue_created',
    'planning',
    'building',
    'checking',
    'paused',
  };

  // C3: Voice-Input fuer den Chat.
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechReady = false;

  // Batch2: Screenshot-zu-Auftrag (multimodal).
  final ImagePicker _imagePicker = ImagePicker();
  bool _visionBusy = false;

  // Batch2: Screenshot waehlen -> KI formuliert Auftrag -> Bearbeiten-Sheet.
  Future<void> _pickScreenshot() async {
    if (_visionBusy) return;
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file == null) return;
      setState(() => _visionBusy = true);
      final bytes = await file.readAsBytes();
      final b64 = base64Encode(bytes);
      final mime = file.mimeType ??
          (file.path.toLowerCase().endsWith('.png')
              ? 'image/png'
              : 'image/jpeg');
      final hint = _chatCtrl.text.trim();
      final order =
          await GodModeService.vision(imageBase64: b64, mime: mime, hint: hint);
      if (!mounted) return;
      setState(() => _visionBusy = false);
      if (order == null) {
        _snack(
            'Aus dem Bild liess sich kein Auftrag erkennen -- bitte beschreiben.',
            color: Colors.orange);
        return;
      }
      _chatCtrl.clear();
      _editAndBuild(
        category: order.category,
        type: order.type,
        title: order.title,
        description: order.description,
        source: 'manual',
      );
    } catch (e) {
      if (mounted) setState(() => _visionBusy = false);
      _snack('Bild konnte nicht verarbeitet werden.', color: Colors.red);
    }
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }
    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: (s) {
          if ((s == 'done' || s == 'notListening') && mounted) {
            setState(() => _isListening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      if (!_speechReady) {
        _snack('Mikrofon nicht verfügbar oder Berechtigung fehlt.',
            color: Colors.orange);
        return;
      }
    }
    setState(() => _isListening = true);
    await _speech.listen(
      localeId: 'de_DE',
      onResult: (result) {
        if (!mounted) return;
        final base = _chatCtrl.text;
        final t = result.recognizedWords;
        _chatCtrl.text =
            base.isEmpty ? t : (result.finalResult ? '$base $t' : base);
        _chatCtrl.selection = TextSelection.fromPosition(
          TextPosition(offset: _chatCtrl.text.length),
        );
        if (result.finalResult) setState(() => _isListening = false);
      },
      listenFor: const Duration(seconds: 30),
    );
  }

  @override
  void initState() {
    super.initState();
    _tc = TabController(length: 5, vsync: this);
    _loadRequests();
    _loadTopics();
    _loadRepo(); // A1: Live-Repo-Insights
    _loadPersisted(); // C1/I2: Chat + Gemerkt aus letztem Mal wiederherstellen
  }

  // A1: Repo-Insights laden.
  GodModeRepoInsights _repo = GodModeRepoInsights.empty;
  bool _loadingRepo = true;
  // Batch D: App-Abdeckungs-Karte.
  List<GodModeArea> _coverage = const [];
  // Batch E: haeufigste Laufzeitfehler (Crash-getrieben).
  List<GodModeCrash> _crashes = const [];

  Future<void> _loadRepo() async {
    setState(() => _loadingRepo = true);
    final r = await GodModeService.repoInsights();
    final cov = await GodModeService.coverage();
    final crashes = await GodModeService.crashInsights();
    if (!mounted) return;
    setState(() {
      _repo = r;
      _coverage = cov;
      _crashes = crashes;
      _loadingRepo = false;
    });
  }

  // ── C1/I2: lokale Persistenz (SharedPreferences) ──────────────────────────
  static const _kSavedKey = 'godmode_saved_v1';
  static const _kChatKey = 'godmode_chat_v1';

  Future<void> _loadPersisted() async {
    try {
      final p = await SharedPreferences.getInstance();
      final saved = p.getStringList(_kSavedKey) ?? const [];
      final chatRaw = p.getString(_kChatKey);
      final restored = <GodModeChatMessage>[];
      if (chatRaw != null && chatRaw.isNotEmpty) {
        final list = jsonDecode(chatRaw);
        if (list is List) {
          for (final e in list) {
            if (e is Map && e['role'] is String && e['content'] is String) {
              restored.add(GodModeChatMessage(
                  e['role'] as String, e['content'] as String));
            }
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _savedTitles
          ..clear()
          ..addAll(saved);
        if (restored.isNotEmpty) {
          _chat
            ..clear()
            ..addAll(restored);
        }
      });
    } catch (_) {/* ignore */}
  }

  Future<void> _persistSaved() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(_kSavedKey, _savedTitles.toList());
    } catch (_) {}
  }

  Future<void> _persistChat() async {
    try {
      final p = await SharedPreferences.getInstance();
      // Nur die letzten 40 Nachrichten sichern.
      final tail = _chat.length > 40 ? _chat.sublist(_chat.length - 40) : _chat;
      await p.setString(
          _kChatKey, jsonEncode(tail.map((m) => m.toJson()).toList()));
    } catch (_) {}
  }

  Future<void> _clearChat() async {
    if (!await fragLoeschen(context,
        titel: 'Gespräch löschen?',
        text: 'Der ganze Verlauf mit der KI wird gelöscht.')) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _chat.clear();
      _pendingOrder = null;
    });
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_kChatKey);
    } catch (_) {}
  }

  void _toggleSaved(String title) {
    setState(() {
      if (_savedTitles.contains(title)) {
        _savedTitles.remove(title);
      } else {
        _savedTitles.add(title);
      }
    });
    _persistSaved();
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _statusTimer?.cancel();
    _tc.dispose();
    _chatCtrl.dispose();
    _chatScroll.dispose();
    _topicCtrl.dispose();
    super.dispose();
  }

  Color get _a => widget.accent;
  Color get _ab => widget.accentBright;

  void _snack(String msg, {Color? color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color ?? const Color(0xFF201B18),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 4),
    ));
  }

  // ───────────────────────────────────────────────────── data loaders
  Future<void> _loadRequests() async {
    setState(() => _loadingReqs = true);
    final list = await GodModeService.listRequests();
    if (!mounted) return;
    _detectStatusChanges(list);
    setState(() {
      _requests = list;
      _loadingReqs = false;
    });
    _syncAutoRefresh();
  }

  // B: stilles Nachladen fuer den Auto-Refresh-Timer (kein Spinner).
  Future<void> _refreshRequestsSilent() async {
    final list = await GodModeService.listRequests();
    if (!mounted) return;
    _detectStatusChanges(list);
    setState(() => _requests = list);
    _syncAutoRefresh();
  }

  // B: Snackbar bei Status-Wechsel (gemergt / fehlgeschlagen / PR offen).
  void _detectStatusChanges(List<GodModeRequest> fresh) {
    for (final r in fresh) {
      final prev = _lastStatuses[r.id];
      if (prev == null || prev == r.status) continue;
      final short =
          r.title.length > 42 ? '${r.title.substring(0, 42)}...' : r.title;
      switch (r.status) {
        case 'merged':
          _snack('"$short" ist live und kommt beim nächsten App-Start an.',
              color: Colors.green.shade700);
          break;
        case 'failed':
        case 'rejected':
          _snack('[!] "$short" fehlgeschlagen.', color: Colors.red.shade700);
          break;
        case 'pr_open':
        case 'ready':
          _snack('"$short": Vorschau bereit -- ansehen und live bringen.',
              color: Colors.green.shade800);
          break;
        case 'paused':
          _snack('"$short": kurze Pause, es geht von selbst weiter.',
              color: Colors.blueGrey.shade700);
          break;
        case 'awaiting_answers':
          _snack('"$short": Claude wartet auf deine Freigabe.',
              color: Colors.amber.shade900);
          break;
      }
    }
    _lastStatuses = {for (final r in fresh) r.id: r.status};
  }

  // B: Timer nur laufen lassen solange Auftraege aktiv sind (spart Requests).
  void _syncAutoRefresh() {
    final active = _requests.any((r) => _activeStatuses.contains(r.status));
    if (active) {
      _statusTimer ??= Timer.periodic(
        const Duration(seconds: 20),
        (_) => mounted ? _refreshRequestsSilent() : null,
      );
    } else {
      _statusTimer?.cancel();
      _statusTimer = null;
    }
  }

  Future<void> _loadTopics() async {
    setState(() => _loadingTopics = true);
    final list = await GodModeService.listTopics();
    if (!mounted) return;
    setState(() {
      _topics = list;
      _loadingTopics = false;
    });
  }

  Future<void> _generateSuggestions() async {
    setState(() {
      _suggesting = true;
      _suggestions = const [];
      _dismissedTitles.clear();
    });
    final res = await GodModeService.suggest(
        area: _suggestArea, world: _world, vote: _vote);
    if (!mounted) return;
    // N2: Quick-Wins zuerst (hoher Nutzen, niedriger Aufwand).
    final sorted = [...res.suggestions]
      ..sort((a, b) => b.score.compareTo(a.score));
    setState(() {
      _suggestions = sorted;
      _learnedFromLast = res.learnedTopics;
      _lastSource = res.source;
      _suggesting = false;
    });
    if (res.suggestions.isEmpty) {
      _snack(res.fehler ?? 'Gerade gibt es keine neuen Vorschläge.',
          color: Colors.orange);
    }
    if (res.learnedTopics.isNotEmpty) _loadTopics();
  }

  // N3: weitere Vorschlaege nachladen und (ohne Duplikate) anhaengen.
  Future<void> _loadMore() async {
    if (_loadingMore || _suggesting) return;
    setState(() => _loadingMore = true);
    final res = await GodModeService.suggest(
        area: _suggestArea, world: _world, vote: _vote);
    if (!mounted) return;
    final existing = _suggestions.map((s) => s.title).toSet();
    final merged = [
      ..._suggestions,
      ...res.suggestions.where((s) => !existing.contains(s.title)),
    ]..sort((a, b) => b.score.compareTo(a.score));
    setState(() {
      _suggestions = merged;
      if (res.source.isNotEmpty) _lastSource = res.source;
      if (res.learnedTopics.isNotEmpty) _learnedFromLast = res.learnedTopics;
      _loadingMore = false;
    });
    if (res.suggestions.isEmpty) {
      _snack(res.fehler ?? 'Gerade gibt es keine neuen Vorschläge.',
          color: Colors.orange);
    }
  }

  // ───────────────────────────────────────────────────── chat
  void _scrollChatDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScroll.hasClients) {
        _chatScroll.animateTo(
          _chatScroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendChat() async {
    final text = _chatCtrl.text.trim();
    if (text.isEmpty || _chatBusy) return;
    setState(() {
      _chat.add(GodModeChatMessage('user', text));
      _chatCtrl.clear();
      _chatBusy = true;
      _pendingOrder = null;
    });
    _scrollChatDown();

    final reply = await GodModeService.chat(_chat);
    if (!mounted) return;
    setState(() {
      _chatBusy = false;
      _pendingOrder = reply.readyToSubmit;
    });
    if (reply.message.isNotEmpty) {
      _typewriter(reply.message); // C1: pseudo-streaming
    } else {
      _persistChat();
    }
    _scrollChatDown();
  }

  // C1: laesst die Assistenten-Antwort live "tippen" (Typewriter). Echtes
  // Token-Streaming wuerde den geteilten AdminApiClient umbauen; dies gibt den
  // Live-Effekt ohne Risiko. Reduce-Motion -> sofort vollstaendig.
  void _typewriter(String full) {
    _typeTimer?.cancel();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final idx = _chat.length;
    _chat.add(const GodModeChatMessage('assistant', ''));
    if (reduceMotion) {
      setState(() => _chat[idx] = GodModeChatMessage('assistant', full));
      _persistChat();
      _scrollChatDown();
      return;
    }
    setState(() {});
    var shown = 0;
    final step = (full.length / 60).ceil().clamp(2, 40);
    _typeTimer = Timer.periodic(const Duration(milliseconds: 25), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      shown += step;
      final done = shown >= full.length;
      if (done) shown = full.length;
      setState(() {
        if (idx < _chat.length) {
          _chat[idx] =
              GodModeChatMessage('assistant', full.substring(0, shown));
        }
      });
      if (done) {
        t.cancel();
        _persistChat();
        _scrollChatDown();
      }
    });
    _scrollChatDown();
  }

  Future<void> _confirmPendingOrder() async {
    final o = _pendingOrder;
    if (o == null) return;
    // E: auch der Chat-Auftrag ist vor dem Bauen editierbar.
    setState(() => _pendingOrder = null);
    await _editAndBuild(
      category: o.category,
      type: o.type,
      title: o.title,
      description: o.description,
      source: 'chat',
      eigeneWorte: _eigeneWorte(),
    );
  }

  static const _uebergeben = 'Auftrag übergeben:';

  /// Was der Admin seit dem letzten Auftrag selbst geschrieben hat. Claude
  /// bekommt genau diese Worte, nicht nur die Zusammenfassung.
  String _eigeneWorte() {
    final ab = _chat
        .lastIndexWhere((m) => !m.isUser && m.content.startsWith(_uebergeben));
    final worte = _chat
        .skip(ab + 1)
        .where((m) => m.isUser)
        .map((m) => m.content.trim())
        .join('\n\n');
    return worte.length > 5500 ? worte.substring(worte.length - 5500) : worte;
  }

  void _declinePendingOrder() {
    setState(() {
      _pendingOrder = null;
      _chat.add(const GodModeChatMessage('user', 'Nein, bitte anpassen.'));
    });
    _sendChatFollowUp();
  }

  Future<void> _sendChatFollowUp() async {
    setState(() => _chatBusy = true);
    final reply = await GodModeService.chat(_chat);
    if (!mounted) return;
    setState(() {
      _chatBusy = false;
      if (reply.message.isNotEmpty) {
        _chat.add(GodModeChatMessage('assistant', reply.message));
      }
      _pendingOrder = reply.readyToSubmit;
    });
    _scrollChatDown();
  }

  // ───────────────────────────────────────────────────── submit (KI-Idee)
  // E: jeder Vorschlag laeuft jetzt durch ein Bearbeiten-Sheet -- Titel +
  // Prompt sind editierbar, bevor Claude baut.
  Future<void> _submitSuggestion(GodModeSuggestion s) => _editAndBuild(
        category: s.category,
        type: s.type,
        title: s.title,
        description: s.reason.isEmpty
            ? s.description
            : '${s.description}\n\nWarum: ${s.reason}',
        source: 'ai_suggestion',
      );

  // Low-level: Auftrag direkt absetzen (nach Bearbeiten).
  Future<void> _submitRaw({
    required String category,
    required String type,
    required String title,
    required String description,
    required String source,
    bool skipPlan = false,
    List<String> images = const [],
    String eigeneWorte = '',
  }) async {
    setState(() => _submitting = true);
    final res = await GodModeService.submit(
      category: category,
      type: type,
      title: title,
      description: description,
      source: source,
      skipPlan: skipPlan,
      images: images,
      eigeneWorte: eigeneWorte,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.success) {
      if (source == 'chat') {
        _chat.add(GodModeChatMessage('assistant', '$_uebergeben $title'));
        _persistChat();
      }
      _snack(res.message, color: Colors.green.shade700);
      _loadRequests();
      _tc.animateTo(3);
    } else {
      _snack(res.message, color: Colors.red.shade700);
    }
  }

  // I1: alle ausgewaehlten Vorschlaege nacheinander absetzen.
  Widget _buildBatchBuildBar() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: _submitting ? null : _buildSelected,
        icon: const Icon(Icons.playlist_add_check_rounded, size: 16),
        label: Text('${_selectedTitles.length} ausgewählte bauen lassen'),
        style: FilledButton.styleFrom(
          backgroundColor: _a.withValues(alpha: 0.3),
          foregroundColor: _ab,
          padding: const EdgeInsets.symmetric(vertical: 11),
        ),
      ),
    );
  }

  Future<void> _buildSelected() async {
    final picked =
        _suggestions.where((s) => _selectedTitles.contains(s.title)).toList();
    if (picked.isEmpty) return;
    setState(() => _submitting = true);
    var ok = 0;
    for (final s in picked) {
      final res = await GodModeService.submit(
        category: s.category,
        type: s.type,
        title: s.title,
        description: s.reason.isEmpty
            ? s.description
            : '${s.description}\n\nWarum: ${s.reason}',
        source: 'ai_suggestion',
      );
      if (res.success) ok++;
    }
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _selectedTitles.clear();
    });
    _snack('$ok/${picked.length} Aufträge angelegt.',
        color: ok > 0 ? Colors.green.shade700 : Colors.red.shade700);
    if (ok > 0) {
      _loadRequests();
      _tc.animateTo(3);
    }
  }

  // G1: Umsetzungs-Plan-Vorschau (Dateien/Schritte/Risiken/Aufwand) vor dem Bauen.
  Future<void> _showPlan(GodModeSuggestion s) async {
    final desc = s.reason.isEmpty
        ? s.description
        : '${s.description}\n\nWarum: ${s.reason}';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        builder: (ctx, scroll) => Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<String>(
            future: GodModeService.plan(title: s.title, description: desc),
            builder: (ctx, snap) {
              return ListView(
                controller: scroll,
                children: [
                  Row(children: [
                    Icon(Icons.account_tree_rounded, size: 18, color: _ab),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('Umsetzungsplan',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(s.title,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 14),
                  if (snap.connectionState != ConnectionState.done)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: WBLoading(),
                    )
                  else
                    SelectableText(
                      (snap.data ?? '').isEmpty
                          ? 'Kein Plan erhalten -- später erneut.'
                          : snap.data!,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13, height: 1.5),
                    ),
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // E: Bearbeiten-Sheet -- Titel + Prompt (das, was Claude baut) editierbar.
  Future<void> _editAndBuild({
    required String category,
    required String type,
    required String title,
    required String description,
    required String source,
    String eigeneWorte = '',
  }) async {
    final titleCtrl = TextEditingController(text: title);
    final descCtrl = TextEditingController(text: description);
    var skipPlan = false;
    var uploading = false;
    final images = <String>[];
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.edit_rounded, size: 18, color: _ab),
              const SizedBox(width: 8),
              const Text('Auftrag bearbeiten',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 4),
            Text(
                eigeneWorte.isEmpty
                    ? 'Genau diese Worte bekommt Claude.'
                    : 'Claude bekommt deine eigenen Worte aus dem Gespräch und diese Zusammenfassung.',
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: _editDecoration('Titel'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              minLines: 4,
              maxLines: 10,
              style: const TextStyle(
                  color: Colors.white, fontSize: 13, height: 1.4),
              decoration: _editDecoration('Was soll Claude machen?'),
            ),
            const SizedBox(height: 6),
            // Werkstatt: erst Plan mit Rueckfragen (Standard) oder direkt bauen;
            // Bilder (z. B. Bildschirmfotos) gehen mit an Claude.
            StatefulBuilder(
              builder: (ctx2, setSheet) => Column(children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: !skipPlan,
                  activeThumbColor: _ab,
                  onChanged: (v) => setSheet(() => skipPlan = !v),
                  title: const Text('Erst Plan zeigen',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                  subtitle: Text(
                      skipPlan
                          ? 'Claude baut sofort. Du siehst danach die Vorschau.'
                          : 'Claude schreibt zuerst einen Plan und fragt nach.',
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 12)),
                ),
                Row(children: [
                  TextButton.icon(
                    onPressed: uploading || images.length >= 6
                        ? null
                        : () async {
                            final file = await _imagePicker.pickImage(
                                source: ImageSource.gallery,
                                maxWidth: 1800,
                                imageQuality: 85);
                            if (file == null) return;
                            setSheet(() => uploading = true);
                            final bytes = await file.readAsBytes();
                            final n = file.name.toLowerCase();
                            final path = await GodModeService.uploadImage(
                                bytes,
                                n.endsWith('.png')
                                    ? 'image/png'
                                    : (n.endsWith('.webp')
                                        ? 'image/webp'
                                        : 'image/jpeg'));
                            setSheet(() {
                              uploading = false;
                              if (path != null) images.add(path);
                            });
                            if (path == null) {
                              _snack('Bild konnte nicht hochgeladen werden.',
                                  color: Colors.red.shade700);
                            }
                          },
                    icon: uploading
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.add_photo_alternate, size: 18),
                    label: const Text('Bild anhängen'),
                    style:
                        TextButton.styleFrom(foregroundColor: Colors.white70),
                  ),
                  if (images.isNotEmpty)
                    Text('${images.length} angehängt',
                        style: TextStyle(color: _ab, fontSize: 12)),
                ]),
              ]),
            ),
            const SizedBox(height: 8),
            Row(children: [
              // C: KI-Plan-Vorschau (betroffene Dateien + Schritte) vor dem Bauen.
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _showPlanRaw(titleCtrl.text.trim(), descCtrl.text.trim()),
                  icon: const Icon(Icons.account_tree_rounded, size: 15),
                  label: const Text('Vorschau'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _ab,
                    side: BorderSide(color: _a.withValues(alpha: 0.4)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () async {
                    final t = titleCtrl.text.trim();
                    final d = descCtrl.text.trim();
                    if (t.isEmpty || d.isEmpty) return;
                    // C: Duplikat-Warnung gegen offene/laufende Auftraege.
                    final dup = _findSimilarOpen(t);
                    if (dup != null) {
                      final go = await _confirmDuplicate(ctx, dup);
                      if (go != true) return;
                    }
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    _submitRaw(
                      category: category,
                      type: type,
                      title: t,
                      description: d,
                      source: source,
                      skipPlan: skipPlan,
                      images: List.of(images),
                      eigeneWorte: eigeneWorte,
                    );
                  },
                  icon: const Icon(Icons.rocket_launch_rounded, size: 16),
                  label: const Text('Auftrag geben'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _a.withValues(alpha: 0.3),
                    foregroundColor: _ab,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            // Batch A: grossen Auftrag in Teilaufgaben zerlegen.
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _showEpicDecompose(
                  category: category,
                  type: type,
                  title: titleCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  source: source,
                ),
                icon: const Icon(Icons.account_tree_outlined, size: 15),
                label: const Text('Als Epic zerlegen',
                    style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(foregroundColor: _ab),
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
    descCtrl.dispose();
  }

  // Batch A: Epic-Zerlegung -- KI splittet den Auftrag in Teilaufgaben, Admin
  // baut ausgewaehlte als einzelne Auftraege.
  Future<void> _showEpicDecompose({
    required String category,
    required String type,
    required String title,
    required String description,
    required String source,
  }) async {
    if (title.length < 3) {
      _snack('Bitte zuerst einen Titel eingeben.', color: Colors.orange);
      return;
    }
    final selected = <int>{};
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
        builder: (ctx, scroll) => FutureBuilder<List<GodModeSubtask>>(
          future: GodModeService.decompose(
              title: title,
              description: description.isEmpty ? title : description),
          builder: (ctx, snap) {
            final subs = snap.data ?? const <GodModeSubtask>[];
            return StatefulBuilder(
              builder: (ctx, setSheet) => ListView(
                controller: scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  Row(children: [
                    Icon(Icons.account_tree_rounded, size: 18, color: _ab),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('Epic-Zerlegung',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(title,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 14),
                  if (snap.connectionState != ConnectionState.done)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: WBLoading(),
                    )
                  else if (subs.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Text(
                          'Keine Teilaufgaben erkannt (KI ausgelastet?).',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 13)),
                    )
                  else ...[
                    for (var i = 0; i < subs.length; i++)
                      CheckboxListTile(
                        value: selected.contains(i),
                        onChanged: (v) => setSheet(() =>
                            v == true ? selected.add(i) : selected.remove(i)),
                        activeColor: _ab,
                        contentPadding: EdgeInsets.zero,
                        title: Text('${i + 1}. ${subs[i].title}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                        subtitle: subs[i].description.isEmpty
                            ? null
                            : Text(subs[i].description,
                                style: const TextStyle(
                                    color: Colors.white54, fontSize: 12)),
                      ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: (_submitting || selected.isEmpty)
                            ? null
                            : () async {
                                final picked =
                                    selected.map((i) => subs[i]).toList();
                                Navigator.of(ctx).pop();
                                await _buildSubtasks(
                                    picked, category, type, source);
                              },
                        icon: const Icon(Icons.rocket_launch_rounded, size: 16),
                        label: Text(
                            '${selected.length} Teilaufgaben bauen lassen'),
                        style: FilledButton.styleFrom(
                          backgroundColor: _a.withValues(alpha: 0.3),
                          foregroundColor: _ab,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _buildSubtasks(List<GodModeSubtask> subs, String category,
      String type, String source) async {
    setState(() => _submitting = true);
    var ok = 0;
    for (final s in subs) {
      final res = await GodModeService.submit(
        category: category,
        type: type,
        title: s.title,
        description: s.description.isEmpty ? s.title : s.description,
        source: source,
      );
      if (res.success) ok++;
    }
    if (!mounted) return;
    setState(() => _submitting = false);
    _snack('$ok/${subs.length} Teilaufgaben angelegt.',
        color: ok > 0 ? Colors.green.shade700 : Colors.red.shade700);
    if (ok > 0) {
      _loadRequests();
      _tc.animateTo(3);
    }
  }

  InputDecoration _editDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white60, fontSize: 12),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: WBInsetBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      );

  Future<void> _openUrl(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  // C: KI-Plan-Vorschau fuer beliebigen Titel/Prompt (vor dem Bauen).
  Future<void> _showPlanRaw(String title, String description) async {
    if (title.isEmpty) {
      _snack('Bitte zuerst einen Titel eingeben.', color: Colors.orange);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        builder: (ctx, scroll) => Padding(
          padding: const EdgeInsets.all(16),
          child: FutureBuilder<String>(
            future: GodModeService.plan(
                title: title,
                description: description.isEmpty ? title : description),
            builder: (ctx, snap) {
              return ListView(
                controller: scroll,
                children: [
                  Row(children: [
                    Icon(Icons.account_tree_rounded, size: 18, color: _ab),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text('Umsetzungsplan (Vorschau)',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  const SizedBox(height: 4),
                  Text(title,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 14),
                  if (snap.connectionState != ConnectionState.done)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: WBLoading(),
                    )
                  else
                    SelectableText(
                      (snap.data ?? '').isEmpty
                          ? 'Kein Plan erhalten -- später erneut.'
                          : snap.data!,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13, height: 1.5),
                    ),
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // C: Titel normalisieren fuer Duplikat-Vergleich.
  String _normTitle(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  // C: aehnlichen, noch offenen Auftrag finden (Token-Ueberlappung >= 60%).
  GodModeRequest? _findSimilarOpen(String title) {
    final a = _normTitle(title);
    if (a.isEmpty) return null;
    final aTokens = a.split(' ').where((w) => w.length > 3).toSet();
    for (final r in _requests) {
      if (!_activeStatuses.contains(r.status)) continue;
      final b = _normTitle(r.title);
      if (b == a) return r;
      final bTokens = b.split(' ').where((w) => w.length > 3).toSet();
      if (aTokens.isEmpty || bTokens.isEmpty) continue;
      final inter = aTokens.intersection(bTokens).length;
      final union = aTokens.union(bTokens).length;
      if (union > 0 && inter / union >= 0.6) return r;
    }
    return null;
  }

  Future<bool?> _confirmDuplicate(BuildContext ctx, GodModeRequest dup) {
    return showDialog<bool>(
      context: ctx,
      builder: (dctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF181512),
        title: const Text('Ähnlicher Auftrag läuft',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        content: Text(
          'Es gibt bereits einen offenen Auftrag:\n\n'
          '"${dup.title}" (${_statusStyle(dup.status).label})\n\n'
          'Trotzdem einen neuen anlegen?',
          style:
              const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dctx, false),
              child: const Text('Abbrechen')),
          FilledButton(
              onPressed: () => Navigator.pop(dctx, true),
              child: const Text('Trotzdem bauen')),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────── build
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      _buildHeader(),
      TabBar(
        controller: _tc,
        isScrollable: true,
        labelColor: _ab,
        unselectedLabelColor: Colors.white38,
        indicatorColor: _ab,
        indicatorSize: TabBarIndicatorSize.label,
        tabs: const [
          Tab(icon: Icon(Icons.forum_rounded, size: 18), text: 'Chat'),
          Tab(
              icon: Icon(Icons.auto_awesome_rounded, size: 18),
              text: 'KI-Ideen'),
          Tab(icon: Icon(Icons.category_rounded, size: 18), text: 'Bereiche'),
          Tab(icon: Icon(Icons.list_alt_rounded, size: 18), text: 'Status'),
          Tab(icon: Icon(Icons.hub_rounded, size: 18), text: 'Repo'),
        ],
      ),
      Expanded(
        child: TabBarView(
          controller: _tc,
          children: [
            _buildChatTab(),
            _buildSuggestTab(),
            _buildTopicsTab(),
            _buildStatusTab(),
            _buildRepoTab(),
          ],
        ),
      ),
    ]);
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_a.withValues(alpha: 0.22), Colors.transparent],
        ),
        border: Border(bottom: BorderSide(color: _a.withValues(alpha: 0.2))),
      ),
      child: Row(children: [
        Icon(Icons.auto_fix_high_rounded, color: _ab, size: 22),
        const SizedBox(width: 10),
        const Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'GOD MODE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.5,
              ),
            ),
            Text(
              'Claude plant, fragt nach, baut und zeigt dir die Vorschau',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: WBBoxDecoration(
            color: _a.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'ROOT ONLY',
            style: TextStyle(
                color: _ab,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2),
          ),
        ),
      ]),
    );
  }

  // ─────────────── Tab 1: Chat ──────────────────────────────────────────────
  Widget _buildChatTab() {
    return Column(children: [
      if (_chat.isNotEmpty)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _clearChat,
            icon: const Icon(Icons.delete_outline_rounded, size: 15),
            label:
                const Text('Verlauf löschen', style: TextStyle(fontSize: 12)),
            style: TextButton.styleFrom(foregroundColor: Colors.white38),
          ),
        ),
      Expanded(
        child: _chat.isEmpty
            ? _buildChatEmpty()
            : ListView.builder(
                controller: _chatScroll,
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                itemCount: _chat.length + (_chatBusy ? 1 : 0),
                itemBuilder: (_, i) {
                  if (i >= _chat.length) return _buildTypingBubble();
                  return _buildChatBubble(_chat[i]);
                },
              ),
      ),
      if (_pendingOrder != null) _buildConfirmCard(_pendingOrder!),
      _buildChatInput(),
    ]);
  }

  Widget _buildChatEmpty() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoBox(
          'Beschreib einfach was du brauchst -- wie ein Chat mit Claude. '
          'Der Assistent stellt Rückfragen, formuliert den Auftrag und fragt '
          'dich um Bestätigung. Erst wenn du "Ja" tippst, wird gebaut.',
        ),
        const SizedBox(height: 18),
        Center(
          child: Icon(Icons.forum_rounded,
              size: 54, color: _a.withValues(alpha: 0.3)),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'z.B. "Die Energie-Welt braucht einen Atem-Timer"\n'
            'oder "Der Login hängt manchmal -- bitte prüfen"',
            textAlign: TextAlign.center,
            style:
                TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildChatBubble(GodModeChatMessage m) {
    final isUser = m.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: WBBoxDecoration(
          color: isUser ? _a.withValues(alpha: 0.30) : const Color(0xFF191613),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isUser ? 14 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 14),
          ),
          border: Border.all(
              color: isUser ? _a.withValues(alpha: 0.4) : Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.auto_fix_high_rounded, size: 12, color: _ab),
                  const SizedBox(width: 5),
                  Text('Assistent',
                      style: TextStyle(
                          color: _ab,
                          fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ]),
              ),
            Text(m.content,
                style: const TextStyle(
                    color: Colors.white, fontSize: 13.5, height: 1.4)),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: WBBoxDecoration(
          color: const Color(0xFF191613),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: _ab)),
          const SizedBox(width: 10),
          const Text('denkt nach ...',
              style: TextStyle(color: Colors.white60, fontSize: 12)),
        ]),
      ),
    );
  }

  Widget _buildConfirmCard(GodModeReadyOrder o) {
    final t = GodModeType.forSlug(o.type);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      padding: const EdgeInsets.all(13),
      decoration: WBBoxDecoration(
        color: _a.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _ab.withValues(alpha: 0.5)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _typeBadge(t),
          const SizedBox(width: 6),
          _miniBadge(GodModeCategory.labelFor(o.category), Colors.white24),
        ]),
        const SizedBox(height: 8),
        Text(o.title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700)),
        if (o.description.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(o.description,
              style: const TextStyle(
                  color: Colors.white60, fontSize: 12.5, height: 1.4)),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _submitting ? null : _declinePendingOrder,
              icon: const Icon(Icons.close_rounded, size: 16),
              label: const Text('Nein, anpassen'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                side: const BorderSide(color: Colors.white24),
                padding: const EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _submitting ? null : _confirmPendingOrder,
              icon: _submitting
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.rocket_launch_rounded, size: 16),
              label: Text(_submitting ? 'Setze ab ...' : 'Ja, bauen'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _a,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 11),
              ),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF110F0D),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_chat.isEmpty) _buildQuickPrompts(),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _chatCtrl,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendChat(),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Auftrag beschreiben ...',
                hintStyle: const TextStyle(color: Colors.white60, fontSize: 13),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Batch2: Screenshot-zu-Auftrag
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _visionBusy ? null : _pickScreenshot,
            child: Padding(
                padding: const EdgeInsets.all(2),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: _visionBusy
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.image_search_rounded,
                          color: Colors.white60, size: 20),
                )),
          ),
          const SizedBox(width: 6),
          // C3: Voice-Input
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggleVoiceInput,
            child: Padding(
                padding: const EdgeInsets.all(2),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _isListening
                        ? Colors.redAccent.withValues(alpha: 0.85)
                        : Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isListening ? Icons.mic : Icons.mic_none_rounded,
                    color: _isListening ? Colors.white : Colors.white60,
                    size: 20,
                  ),
                )),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _chatBusy ? null : _sendChat,
            child: Padding(
                padding: const EdgeInsets.all(2),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _chatBusy ? Colors.white12 : _a,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                      _chatBusy
                          ? Icons.hourglass_empty_rounded
                          : Icons.send_rounded,
                      color: Colors.white,
                      size: 20),
                )),
          ),
        ]),
      ]),
    );
  }

  // C2: Quick-Prompts -- fuellen das Eingabefeld vor (nur wenn Chat leer).
  Widget _buildQuickPrompts() {
    const prompts = <(String, String)>[
      ('🐞 Bug melden', 'Es gibt einen Bug: '),
      ('✨ Neu', 'Neue Funktion: '),
      ('⚡ Performance', 'Performance-Problem: '),
      ('🎨 UI/UX', 'UI/UX verbessern: '),
    ];
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        height: 30,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(bottom: 8),
          children: prompts.map((p) {
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () {
                  _chatCtrl.text = p.$2;
                  _chatCtrl.selection = TextSelection.fromPosition(
                    TextPosition(offset: _chatCtrl.text.length),
                  );
                  setState(() {});
                },
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: WBBoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Text(p.$1,
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 12)),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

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

  // ─────────────── Tab 3: Bereiche ──────────────────────────────────────────
  Widget _buildTopicsTab() {
    return RefreshIndicator(
      color: _ab,
      backgroundColor: const Color(0xFF161311),
      onRefresh: _loadTopics,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _infoBox(
            'Die KI lernt mit der Zeit selbstständig neue App-Bereiche und trägt '
            'sie hier ein. Zu jedem Bereich bekommst du gezielte Vorschläge '
            '(im KI-Ideen-Tab als Filter). Du kannst auch eigene Bereiche anlegen.',
          ),
          const SizedBox(height: 14),
          _card(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel(
                  Icons.add_circle_outline_rounded, 'EIGENEN BEREICH ANLEGEN'),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _topicCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    decoration:
                        _inputDeco('Bereichsname', 'z.B. Audio-Meditationen'),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _addTopic,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _a,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                  child: const Icon(Icons.add_rounded, size: 20),
                ),
              ]),
            ],
          )),
          const SizedBox(height: 16),
          _sectionLabel(Icons.category_rounded, 'BEKANNTE BEREICHE'),
          const SizedBox(height: 10),
          if (_loadingTopics)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: WBLoading(),
            )
          else if (_topics.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Noch keine Bereiche -- generiere KI-Ideen,\ndann lernt die KI automatisch dazu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white60, fontSize: 12.5, height: 1.5),
                ),
              ),
            )
          else
            ..._topics.map(_buildTopicTile),
        ],
      ),
    );
  }

  Widget _buildTopicTile(GodModeTopic t) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.fromLTRB(13, 11, 8, 11),
      decoration: WBBoxDecoration(
        color: const Color(0xFF161311),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(children: [
        Text(t.isAi ? '🧠' : '👤', style: const TextStyle(fontSize: 15)),
        const SizedBox(width: 10),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(
              t.isAi
                  ? 'Selbst gelernt  ·  ${t.hitCount}x vorgeschlagen'
                  : 'Manuell angelegt',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ]),
        ),
        IconButton(
          tooltip: 'Vorschläge zu diesem Bereich',
          icon: Icon(Icons.auto_awesome_rounded, size: 18, color: _ab),
          onPressed: () {
            setState(() => _suggestArea = t.label);
            _tc.animateTo(1);
            _generateSuggestions();
          },
        ),
        IconButton(
          tooltip: 'Archivieren',
          icon: const Icon(Icons.archive_outlined,
              size: 17, color: Colors.white60),
          onPressed: () => _archiveTopic(t),
        ),
        // B1: umbenennen / zusammenfuehren.
        PopupMenuButton<String>(
          tooltip: 'Mehr',
          icon: const Icon(Icons.more_vert_rounded,
              size: 17, color: Colors.white60),
          color: const Color(0xFF201B18),
          onSelected: (v) {
            if (v == 'rename') {
              _renameTopic(t);
            } else if (v == 'merge') {
              _mergeTopic(t);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(
                value: 'rename',
                child: Text('Umbenennen',
                    style: TextStyle(color: Colors.white, fontSize: 13))),
            PopupMenuItem(
                value: 'merge',
                child: Text('Zusammenführen',
                    style: TextStyle(color: Colors.white, fontSize: 13))),
          ],
        ),
      ]),
    );
  }

  Future<void> _addTopic() async {
    final label = _topicCtrl.text.trim();
    if (label.isEmpty) return;
    final ok = await GodModeService.addTopic(label);
    if (!mounted) return;
    if (ok) {
      _topicCtrl.clear();
      _snack('Bereich "$label" angelegt.', color: Colors.green.shade700);
      _loadTopics();
    } else {
      _snack('Konnte Bereich nicht anlegen.', color: Colors.red.shade700);
    }
  }

  Future<void> _archiveTopic(GodModeTopic t) async {
    final ok = await GodModeService.setTopicStatus(t.slug, archived: true);
    if (!mounted) return;
    if (ok) {
      _snack('Bereich archiviert.');
      _loadTopics();
    }
  }

  // B1: Bereich umbenennen.
  Future<void> _renameTopic(GodModeTopic t) async {
    final ctrl = TextEditingController(text: t.label);
    final newLabel = await showDialog<String>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: const Color(0xFF201B18),
        title: const Text('Bereich umbenennen',
            style: TextStyle(color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: _editDecoration('Neuer Name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (newLabel == null || newLabel.isEmpty || newLabel == t.label) return;
    final ok = await GodModeService.renameTopic(t.slug, newLabel);
    if (!mounted) return;
    _snack(ok ? 'Umbenannt in "$newLabel".' : 'Umbenennen fehlgeschlagen.',
        color: ok ? Colors.green.shade700 : Colors.red.shade700);
    if (ok) _loadTopics();
  }

  // B1: Bereich in einen anderen zusammenfuehren.
  Future<void> _mergeTopic(GodModeTopic t) async {
    final others = _topics.where((x) => x.slug != t.slug).toList();
    if (others.isEmpty) {
      _snack('Kein anderer Bereich zum Zusammenführen vorhanden.');
      return;
    }
    final target = await showModalBottomSheet<GodModeTopic>(
      context: context,
      backgroundColor: const Color(0xFF161311),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text('"${t.label}" zusammenführen in ...',
                style: const TextStyle(color: Colors.white, fontSize: 14)),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: others
                  .map((o) => ListTile(
                        title: Text(o.label,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 13)),
                        onTap: () => Navigator.pop(ctx, o),
                      ))
                  .toList(),
            ),
          ),
        ]),
      ),
    );
    if (target == null) return;
    final ok = await GodModeService.mergeTopic(from: t.slug, into: target.slug);
    if (!mounted) return;
    _snack(
        ok
            ? '"${t.label}" -> "${target.label}" zusammengeführt.'
            : 'Zusammenführen fehlgeschlagen.',
        color: ok ? Colors.green.shade700 : Colors.red.shade700);
    if (ok) _loadTopics();
  }

  // ─────────────── Tab 4: Status ────────────────────────────────────────────
  Widget _buildStatusTab() {
    return RefreshIndicator(
      color: _ab,
      backgroundColor: const Color(0xFF161311),
      onRefresh: _loadRequests,
      child: _loadingReqs
          ? const WBListLoading()
          : _requests.isEmpty
              ? Center(
                  child: Text(
                    'Noch keine Aufträge.',
                    style: TextStyle(color: Colors.white60, fontSize: 13),
                  ),
                )
              : Column(children: [
                  _buildRoadmapBar(),
                  _buildStatusListHeader(),
                  _buildReqFilter(),
                  Expanded(
                    child: Builder(builder: (_) {
                      final list = _filteredRequests();
                      if (list.isEmpty) {
                        return Center(
                          child: Text('Kein Auftrag in diesem Filter.',
                              style: TextStyle(
                                  color: Colors.white60, fontSize: 13)),
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                        itemCount: list.length,
                        itemBuilder: (_, i) => _buildRequestTile(list[i]),
                      );
                    }),
                  ),
                ]),
    );
  }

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
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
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

  // ─────────────── Badges + Shared helpers ─────────────────────────────────
  Widget _typeBadge(GodModeType t) {
    final c = Color(t.colorValue);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: WBBoxDecoration(
        color: c.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.withValues(alpha: 0.4)),
      ),
      child: Text('${t.emoji} ${t.label}',
          style:
              TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _miniBadge(String label, Color border) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: WBBoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: border),
        ),
        child: Text(label,
            style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      );

  Widget _linkChip(String label, String? url) => InkWell(
        onTap: () => _openUrl(url),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: WBBoxDecoration(
            color: _a.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.open_in_new_rounded, size: 11, color: _ab),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: _ab, fontSize: 12)),
          ]),
        ),
      );

  _GodModeStatusStyle _statusStyle(String s) => _GodModeStatusStyle(
      werkstattStatusLabel(s), werkstattStatusColor(s, _ab));

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          color: const Color(0xFF161311),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: child,
      );

  Widget _infoBox(String text) => Container(
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          color: _a.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _a.withValues(alpha: 0.2)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline_rounded, color: _ab, size: 16),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: Colors.white60, fontSize: 12.5, height: 1.45))),
        ]),
      );

  Widget _sectionLabel(IconData icon, String text) => Row(children: [
        Icon(icon, color: _ab, size: 15),
        const SizedBox(width: 7),
        Text(text,
            style: TextStyle(
                color: _ab,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.4)),
      ]);

  InputDecoration _inputDeco(String label, String hint) => InputDecoration(
        labelText: label,
        hintText: hint.isEmpty ? null : hint,
        labelStyle: const TextStyle(color: Colors.white54, fontSize: 13),
        hintStyle: const TextStyle(color: Colors.white60, fontSize: 12.5),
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
            borderSide: BorderSide(color: _ab)),
      );
}

/// Plain class fuer Status-Farbe (kein Dart-3-Record -- crasht dart2js).
class _GodModeStatusStyle {
  final String label;
  final Color color;
  const _GodModeStatusStyle(this.label, this.color);
}

/// Werkstatt (v150): ein Ort fuer App-Aenderungen (God Mode, Bereich "Bauen")
/// und Inhalte/Werkzeuge (Modul-Werkstatt). Nur Root-Admin sieht beide.
class _WerkstattTab extends StatelessWidget {
  final Color accent;
  final Color accentBright;
  const _WerkstattTab({required this.accent, required this.accentBright});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(children: [
        Material(
          color: const Color(0xFF0E0C0A),
          child: TabBar(
            indicatorColor: accentBright,
            labelColor: accentBright,
            unselectedLabelColor: Colors.white54,
            labelStyle:
                const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            tabs: const [
              Tab(
                  icon: Icon(Icons.construction_rounded, size: 18),
                  text: 'Bauen'),
              Tab(
                  icon: Icon(Icons.auto_stories_rounded, size: 18),
                  text: 'Inhalte & Werkzeuge'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(children: [
            _GodModeTab(accent: accent, accentBright: accentBright),
            _ModuleWorkshopTab(
                accent: accent, accentBright: accentBright, isRootAdmin: true),
          ]),
        ),
      ]),
    );
  }
}
