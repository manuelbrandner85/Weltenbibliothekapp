part of '../livekit_group_call_screen.dart';

// Pulsierender roter Punkt für REC-Indikator
class _BlinkingDot extends StatefulWidget {
  const _BlinkingDot();
  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _anim,
        child: Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: Color(0xFFFF1744),
            shape: BoxShape.circle,
          ),
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// TOP BAR
// ═══════════════════════════════════════════════════════════════════════════

/// The bar at the top of a live, for previews and tests.
@visibleForTesting
Widget liveTopBarPreview(String world, {VoidCallback? onModeration}) => _TopBar(
      roomName: 'wb-$world-live',
      world: world,
      state: LiveKitConnectionState.connected,
      durationNotifier: ValueNotifier<int>(754),
      participantCount: 12,
      audioOnly: false,
      onToggleAudioOnly: () {},
      viewMode: LiveKitViewMode.values.first,
      onToggleViewMode: () {},
      captionsEnabled: false,
      onToggleCaptions: () {},
      soundscapeEnabled: false,
      onToggleSoundscape: () async {},
      heilEnabled: false,
      heilHz: 432,
      onToggleHeil: () async {},
      onSelectHeilHz: (_) async {},
      service: LiveKitCallService(),
      onCoWatch: () {},
      onPeople: () {},
      onModeration: onModeration,
      onTool: (_) {},
      onQuanten: () {},
    );

class _TopBar extends StatelessWidget {
  final String roomName;
  final String world;
  final LiveKitConnectionState state;
  final ValueNotifier<int> durationNotifier;
  final int participantCount;
  final bool audioOnly;
  final VoidCallback onToggleAudioOnly;
  // 🔁 B6: Layout-Toggle (gallery / speaker-view)
  final LiveKitViewMode viewMode;
  final VoidCallback onToggleViewMode;
  // 🎙️ B8: Live-Untertitel
  final bool captionsEnabled;
  final VoidCallback onToggleCaptions;
  // 🎵 B10.1: Soundscape-Atmosphäre
  final bool soundscapeEnabled;
  final Future<void> Function() onToggleSoundscape;
  // 🎵 B10.2: Heilfrequenz (Energie-Welt)
  final bool heilEnabled;
  final int heilHz;
  final Future<void> Function() onToggleHeil;
  final Future<void> Function(int hz) onSelectHeilHz;
  // People, raised hands in order, volume per person.
  final VoidCallback onPeople;
  // Shield for the team and whoever leads; null for everybody else.
  final VoidCallback? onModeration;
  // Shared tools of this world: 'board' (Materie), 'check' (Vorhang),
  // 'read' (Ursprung). Null in worlds without one.
  final void Function(String tool) onTool;
  // Ursprung: the quantum physics page next to reading together.
  final VoidCallback onQuanten;
  // 🎛️ Konsolidiertes Optionen-Sheet — Service + Co-Watch nötig für sekundäre Aktionen
  final LiveKitCallService service;
  final VoidCallback onCoWatch;

  const _TopBar({
    required this.roomName,
    required this.world,
    required this.state,
    required this.durationNotifier,
    required this.participantCount,
    required this.audioOnly,
    required this.onToggleAudioOnly,
    required this.viewMode,
    required this.onToggleViewMode,
    required this.captionsEnabled,
    required this.onToggleCaptions,
    required this.soundscapeEnabled,
    required this.onToggleSoundscape,
    required this.heilEnabled,
    required this.heilHz,
    required this.onToggleHeil,
    required this.onSelectHeilHz,
    required this.service,
    required this.onCoWatch,
    required this.onPeople,
    this.onModeration,
    required this.onTool,
    required this.onQuanten,
  });

  static String _formatDuration(int s) {
    final h = s ~/ 3600;
    final m = (s % 3600 ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$sec' : '$m:$sec';
  }

  Color _dotColor() {
    switch (state) {
      case LiveKitConnectionState.connected:
        return const Color(0xFF4CAF50);
      case LiveKitConnectionState.reconnecting:
      case LiveKitConnectionState.connecting:
        return const Color(0xFFFFB300);
      case LiveKitConnectionState.error:
        return const Color(0xFFFF1744);
      case LiveKitConnectionState.disconnected:
        return WbDesign.textTertiary;
    }
  }

  /// Liefert das nicht-zeit-abhängige State-Label oder null wenn der
  /// Caller eine Live-Sekunden-Anzeige rendern soll.
  String? _staticStateLabel() {
    switch (state) {
      case LiveKitConnectionState.connected:
        return null; // wird via ValueListenableBuilder gerendert
      case LiveKitConnectionState.connecting:
        return 'Verbinde …';
      case LiveKitConnectionState.reconnecting:
        return 'Wiederverbinde …';
      case LiveKitConnectionState.error:
        return 'Fehler';
      case LiveKitConnectionState.disconnected:
        return 'Nicht verbunden';
    }
  }

  void _showMoreOptions(BuildContext context) {
    final accent = WbDesign.accent(world);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            decoration: WBBoxDecoration(
              color: WbDesign.surface(world).withValues(alpha: 0.96),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              border: Border(
                top: BorderSide(
                  color: accent.withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: WBBoxDecoration(
                    color: WbDesign.textTertiary.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Icon(Icons.tune_rounded, color: accent, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Mehr',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // ── Aktionen während des Anrufs ──────────────────────────────
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ── Teilen ────────────────────────────────────────
                        // ── Gemeinsam (per world) ─────────────────────────
                        const _MoreSectionHeader('Gemeinsam'),
                        for (final tool in _showTools)
                          _MoreOptionTile(
                            icon: tool.$2,
                            title: tool.$3,
                            subtitle: tool.$4,
                            active: false,
                            accent: accent,
                            onTap: () {
                              Navigator.pop(ctx);
                              onTool(tool.$1);
                            },
                          ),
                        for (final tool in _worldTools())
                          _MoreOptionTile(
                            icon: tool.$2,
                            title: tool.$3,
                            subtitle: tool.$4,
                            active: false,
                            accent: accent,
                            onTap: () {
                              Navigator.pop(ctx);
                              onTool(tool.$1);
                            },
                          ),
                        if (world == 'ursprung')
                          _MoreOptionTile(
                            icon: Icons.science_outlined,
                            title: 'Quantenphysik ansehen',
                            subtitle: 'Bilder und Versuche zum Mitdenken, '
                                'das Gespräch läuft weiter',
                            active: false,
                            accent: accent,
                            onTap: () {
                              Navigator.pop(ctx);
                              onQuanten();
                            },
                          ),
                        if (world != 'ursprung')
                          _MoreOptionTile(
                            icon: Icons.menu_book_rounded,
                            title: 'Gemeinsam lesen',
                            subtitle: 'Ein ganzes Buch aus dem Regal, alle '
                                'sehen dieselbe Stelle',
                            active: false,
                            accent: accent,
                            onTap: () {
                              Navigator.pop(ctx);
                              onTool('read');
                            },
                          ),
                        const _MoreSectionHeader('Teilen'),
                        _MoreOptionTile(
                          icon: Icons.image,
                          title: 'Eigenes Bild zeigen',
                          subtitle: 'Aus der Galerie oder als neues Foto, '
                              'groß für alle',
                          active: service.ownPicture != null,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            _showOwnPictureSheet(context, service, world);
                          },
                        ),
                        // Einladen (Live-Call-Invite: Push + Link). Into a
                        // private room the owner invites in the room itself.
                        if (!isPrivateLive(roomName))
                          _MoreOptionTile(
                            icon: Icons.person_add_alt_1_rounded,
                            title: 'Einladen',
                            subtitle: 'Andere in dieses Gespräch holen',
                            active: false,
                            accent: accent,
                            onTap: () {
                              Navigator.pop(ctx);
                              showLivekitInviteSheet(
                                context,
                                roomName: roomName,
                                world: world,
                                fromName: service.localDisplayName ?? 'Jemand',
                                accent: accent,
                              );
                            },
                          ),
                        // People and raised hands
                        _MoreOptionTile(
                          icon: Icons.people_rounded,
                          title: 'Leute und Handzeichen',
                          subtitle:
                              'Reihenfolge, Lautstärke je Person, Leitung',
                          active: false,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onPeople();
                          },
                        ),
                        // Reaktion senden
                        _MoreOptionTile(
                          icon: Icons.emoji_emotions_outlined,
                          title: 'Reaktion',
                          subtitle: 'Emoji-Reaktion an alle senden',
                          active: false,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            _showReactionsPicker(context, world, service);
                          },
                        ),
                        // Hand heben entfernt — jetzt eigener Direkt-Button in
                        // der Control-Bar (kein Duplikat im Sheet).
                        // Bildschirm teilen
                        _MoreOptionTile(
                          icon: service.screenShareEnabled
                              ? Icons.stop_screen_share_rounded
                              : Icons.present_to_all_rounded,
                          title: service.screenShareEnabled
                              ? 'Teilen stoppen'
                              : 'Bildschirm teilen',
                          subtitle: service.screenShareEnabled
                              ? 'Bildschirmübertragung beenden'
                              : 'Deinen Bildschirm für alle sichtbar machen',
                          active: service.screenShareEnabled,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            service.toggleScreenShare();
                          },
                        ),
                        // Kamera drehen entfernt — jetzt per Long-Press auf
                        // dem Kamera-Button in der Control-Bar (kein Duplikat).
                        // Co-Watch
                        _MoreOptionTile(
                          icon: Icons.tv_rounded,
                          title: 'Zusammen Video schauen',
                          subtitle: CoWatchService.instance.active
                              ? 'YouTube-Video läuft — Tippen zum Verwalten'
                              : 'Ein YouTube-Video für alle gleichzeitig',
                          active: CoWatchService.instance.active,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onCoWatch();
                          },
                        ),
                        // Recording and streaming out live in the control
                        // room: only the leader starts them, checked by the
                        // server.
                        if (LiveStageService.instance.canLead)
                          _MoreOptionTile(
                            icon: Icons.tune_rounded,
                            title: 'Regieraum',
                            subtitle: 'Talkshow oder Veranstaltung, Gäste, '
                                'Aufnahme, Mitsenden, Technik',
                            active: false,
                            accent: accent,
                            onTap: () {
                              Navigator.pop(ctx);
                              onTool('regie');
                            },
                          ),
                        // ── Anzeige ───────────────────────────────────────
                        const _MoreSectionHeader('Anzeige'),
                        // Ansicht wechseln (Gallery ↔ Speaker)
                        _MoreOptionTile(
                          // Cycles circle stage -> speaker -> grid.
                          icon: switch (viewMode) {
                            LiveKitViewMode.circle => Icons.account_box_rounded,
                            LiveKitViewMode.speaker => Icons.grid_view_rounded,
                            LiveKitViewMode.gallery =>
                              Icons.blur_circular_rounded,
                          },
                          title: switch (viewMode) {
                            LiveKitViewMode.circle => 'Sprecheransicht',
                            LiveKitViewMode.speaker => 'Rasteransicht',
                            LiveKitViewMode.gallery => 'Bühne im Kreis',
                          },
                          subtitle: switch (viewMode) {
                            LiveKitViewMode.circle =>
                              'Wer spricht, groß im Bild',
                            LiveKitViewMode.speaker =>
                              'Alle als gleich große Kacheln',
                            LiveKitViewMode.gallery =>
                              'Bühne in der Mitte, Publikum davor',
                          },
                          active: false,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onToggleViewMode();
                          },
                        ),
                        _MoreOptionTile(
                          icon: Icons.videocam_rounded,
                          title: 'Kamera: Zoom und Licht',
                          subtitle: 'Näher heran, Licht der Rückkamera',
                          active: service.torchOn,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onTool('kamera');
                          },
                        ),
                        // Untertitel
                        _MoreOptionTile(
                          icon: captionsEnabled
                              ? Icons.closed_caption_rounded
                              : Icons.closed_caption_disabled_rounded,
                          title: 'Untertitel',
                          subtitle: captionsEnabled
                              ? 'Gesprochenes wird als Text eingeblendet'
                              : 'Live-Untertitel für diesen Anruf aktivieren',
                          active: captionsEnabled,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onToggleCaptions();
                          },
                        ),
                        // Subtitles of this talk: read, correct, share.
                        _MoreOptionTile(
                          icon: Icons.edit_note_rounded,
                          title: 'Untertitel ansehen',
                          subtitle: 'Alles Gesagte nachlesen und eigene '
                              'Zeilen korrigieren',
                          active: false,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onTool('captions');
                          },
                        ),
                        // Audio-Only-Modus (Kamera aus → Anzeige-Aspekt)
                        _MoreOptionTile(
                          icon: audioOnly
                              ? Icons.headset_rounded
                              : Icons.headset_outlined,
                          title: 'Nur Ton',
                          subtitle: audioOnly
                              ? 'Kamera deaktiviert — spart Akku und Daten'
                              : 'Kamera ausschalten für mehr Akku-Laufzeit',
                          active: audioOnly,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onToggleAudioOnly();
                          },
                        ),
                        // ── Klang ─────────────────────────────────────────
                        // One entry: background sound and, in Energie, the
                        // healing frequency. Who speaks is always highlighted;
                        // every world has its own fixed background picture.
                        const _MoreSectionHeader('Klang'),
                        _MoreOptionTile(
                          icon: soundscapeEnabled || heilEnabled
                              ? Icons.graphic_eq_rounded
                              : Icons.music_note_rounded,
                          title: 'Klang',
                          subtitle: _klangLabel(),
                          active: soundscapeEnabled || heilEnabled,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            _showKlangSheet(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: MediaQuery.of(ctx).padding.bottom + 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Show tools of every world (questions and quiz).
  static const _showTools = [
    (
      'fragen',
      Icons.forum_rounded,
      'Fragerunde',
      'Fragen stellen; wer leitet, blendet sie für alle ein',
    ),
    (
      'quiz',
      Icons.emoji_events_rounded,
      'Live-Quiz',
      'Quizfrage mit Zeitlimit und Punkten',
    ),
    (
      'mitmachen',
      Icons.leaderboard_rounded,
      'Mitmachen',
      'Gemeinsames Ziel, Treuestufe und Rangliste',
    ),
    (
      'tafel',
      Icons.draw,
      'Gemeinsame Tafel',
      'Zeichnen und erklären, alle sehen mit',
    ),
    (
      'ki',
      Icons.smart_toy_rounded,
      'KI-Hilfe',
      'Zusammenfassung, Fragen zum Gespräch, Untertitel übersetzen',
    ),
    (
      'tour',
      Icons.map_rounded,
      'Rundgang',
      'Spukorte, Mythen-Karte und Zeitstrahl gemeinsam ansehen',
    ),
  ];

  /// (tool, icon, title, subtitle) of the shared tools of this world.
  List<(String, IconData, String, String)> _worldTools() => switch (world) {
        'materie' => const [
            (
              'board',
              Icons.how_to_vote_outlined,
              'Recherche-Tafel und Abstimmung',
              'Quellen teilen und kurz abstimmen',
            ),
            (
              'fakten',
              Icons.fact_check_rounded,
              'Faktencheck',
              'Was veröffentlichte Faktenchecks zu einer Aussage sagen',
            ),
          ],
        'vorhang' => const [
            (
              'check',
              Icons.shield_outlined,
              'Gemeinsam prüfen',
              'Einen Text auf Druckmittel prüfen, alle sehen das Ergebnis',
            ),
          ],
        'ursprung' => const [
            (
              'read',
              Icons.menu_book_rounded,
              'Gemeinsam lesen',
              'Einer liest vor, alle sehen dieselbe Stelle',
            ),
          ],
        _ => const [
            (
              'breath',
              Icons.self_improvement_rounded,
              'Gemeinsam atmen',
              'Ein ruhiger Atemtakt für alle, auf Wunsch mit Heil-Frequenz',
            ),
          ],
      };

  String _klangLabel() {
    final parts = [
      if (soundscapeEnabled) 'Hintergrundklang',
      if (heilEnabled) 'Heil-Frequenz $heilHz Hz',
    ];
    if (parts.isNotEmpty) return '${parts.join(' und ')} läuft';
    return world == 'energie'
        ? 'Hintergrundklang oder Heil-Frequenz'
        : 'Ruhiges Geräusch im Hintergrund';
  }

  /// One sheet for all sound: background sound in every world, and in
  /// Energie the healing frequency. Both can run, each can be switched off.
  void _showKlangSheet(BuildContext context) {
    final accent = WbDesign.accent(world);
    final sound = SoundscapeService.instance;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final bgOn = sound.soundscapeEnabled;
          final heilOn = sound.heilEnabled;
          final hz = sound.heilHz;
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.8,
                ),
                decoration: WBBoxDecoration(
                  color: WbDesign.surface(world).withValues(alpha: 0.96),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: accent.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: WBBoxDecoration(
                        color: WbDesign.textTertiary.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Icon(
                            Icons.graphic_eq_rounded,
                            color: accent,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'Klang',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          SwitchListTile(
                            value: bgOn,
                            activeColor: accent,
                            title: const Text(
                              'Hintergrundklang',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              'Ruhiges Geräusch, passend zur Welt. '
                              'Nur du hörst es.',
                              style: TextStyle(
                                color: WbDesign.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            onChanged: (_) async {
                              await onToggleSoundscape();
                              setSheet(() {});
                            },
                          ),
                          if (world == 'energie') ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    heilOn
                                        ? 'Heil-Frequenz: $hz Hz'
                                        : 'Heil-Frequenz',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (heilOn)
                                  TextButton(
                                    onPressed: () async {
                                      await onToggleHeil();
                                      setSheet(() {});
                                    },
                                    child: Text(
                                      'Aus',
                                      style: TextStyle(
                                        color: WbDesign.textTertiary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            for (final entry in kHeilfrequenzen)
                              InkWell(
                                onTap: () async {
                                  await onSelectHeilHz(entry.hz);
                                  setSheet(() {});
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 3,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: WBBoxDecoration(
                                    color: heilOn && entry.hz == hz
                                        ? accent.withValues(alpha: 0.18)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 60,
                                        child: Text(
                                          entry.label,
                                          style: TextStyle(
                                            color: heilOn && entry.hz == hz
                                                ? accent
                                                : Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          entry.description,
                                          style: TextStyle(
                                            color: WbDesign.textSecondary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      if (heilOn && entry.hz == hz)
                                        Icon(
                                          Icons.volume_up_rounded,
                                          color: accent,
                                          size: 16,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(ctx).padding.bottom + 12),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(world);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          decoration: BoxDecoration(
            // Welt-spezifischer Top-Gradient
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                WbDesign.surface(world).withValues(alpha: 0.92),
                WbDesign.surface(world).withValues(alpha: 0.78),
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: accent.withValues(alpha: 0.20),
                width: 0.8,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Minimieren-Button: schickt den Call-Screen in den
              // Hintergrund, Mini-Bar uebernimmt. Stream + Audio laufen
              // weiter über den Live-Dienst.
              IconButton(
                tooltip: 'Minimieren -- Anruf läuft weiter',
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                padding: EdgeInsets.zero,
              ),
              const SizedBox(width: 4),
              // Welt-Icon mit Aura
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: WbDesign.hero(world),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.45),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    liveWorldIcon(world),
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Raum-Info — mit Welt-Branding
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            liveTitle(roomName, world),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Status-Dot direkt am Raumnamen
                        _PulsingDot(
                          color: _dotColor(),
                          pulse: state == LiveKitConnectionState.connecting ||
                              state == LiveKitConnectionState.reconnecting,
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    // Welt-Branding-Zeile
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            isPrivateLive(roomName)
                                ? 'Privater Raum · ${worldNames[world] ?? ''}'
                                : switch (world) {
                                    'materie' => 'Weltenbibliothek · Materie',
                                    'vorhang' => 'Weltenbibliothek · Vorhang',
                                    'ursprung' => 'Weltenbibliothek · Ursprung',
                                    _ => 'Weltenbibliothek · Energie',
                                  },
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: accent.withValues(alpha: 0.85),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                            color: WbDesign.textTertiary.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Builder(
                          builder: (_) {
                            final staticLabel = _staticStateLabel();
                            final labelStyle = TextStyle(
                              color: state == LiveKitConnectionState.connected
                                  ? const Color(0xFF4CAF50)
                                  : WbDesign.textTertiary,
                              fontSize: 12,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              fontWeight: FontWeight.w600,
                            );
                            if (staticLabel != null) {
                              return Text(staticLabel, style: labelStyle);
                            }
                            // Bundle 4.5: NUR die Sekundenanzeige rebuildet
                            // pro Tick, nicht der ganze Screen.
                            return ValueListenableBuilder<int>(
                              valueListenable: durationNotifier,
                              builder: (_, secs, __) => Text(
                                _formatDuration(secs),
                                style: labelStyle,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // 🔴 Recording-Indikator
              ListenableBuilder(
                listenable: LiveStageService.instance,
                builder: (_, __) {
                  if (!service.roomRecording &&
                      !LiveStageService.instance.recording) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: WBBoxDecoration(
                      color: const Color(0xFFFF1744).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(WbDesign.radiusPill),
                      border: Border.all(
                        color: const Color(0xFFFF1744).withValues(alpha: 0.5),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _BlinkingDot(),
                        SizedBox(width: 5),
                        Text(
                          'REC',
                          style: TextStyle(
                            color: Color(0xFFFF1744),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              // Teilnehmer-Badge: opens people and raised hands.
              if (participantCount > 0)
                Semantics(
                  button: true,
                  label: '$participantCount im Raum, Leute ansehen',
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onPeople,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      alignment: Alignment.center,
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: WBBoxDecoration(
                        color: accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(
                          WbDesign.radiusPill,
                        ),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.people_rounded, size: 13, color: accent),
                          const SizedBox(width: 4),
                          Text(
                            '$participantCount',
                            style: TextStyle(
                              color: accent,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (onModeration != null)
                _TopBarBtn(
                  icon: Icons.shield_rounded,
                  label: 'Rechte',
                  semanticLabel: 'Moderation öffnen',
                  active: false,
                  accent: const Color(0xFFEBBE3A),
                  onTap: onModeration!,
                ),
              // ⋮ Alle sekundären Optionen (Ansicht, Hand, Bildschirm, Aufnahme,
              // Reaktion, Co-Watch, Untertitel, Atmosphäre, Heilfrequenz, etc.)
              Builder(
                builder: (ctx) => _TopBarBtn(
                  icon: Icons.more_vert_rounded,
                  label: 'Mehr',
                  semanticLabel: 'Mehr Werkzeuge öffnen',
                  active: soundscapeEnabled ||
                      heilEnabled ||
                      captionsEnabled ||
                      service.handRaised ||
                      service.screenShareEnabled,
                  accent: accent,
                  onTap: () => _showMoreOptions(ctx),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── TopBar-Hilfselemente ────────────────────────────────────────────────────

/// Kleiner Icon-Button mit sichtbarem Text-Label darunter für die TopBar.
class _TopBarBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color accent;
  final VoidCallback onTap;
  final String? semanticLabel;

  const _TopBarBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    // Brighter than textTertiary so the label stays readable (WCAG AA).
    final color = active ? accent : WbDesign.textSecondary;
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 19, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zeile in der "Mehr Optionen"-BottomSheet mit Icon, Titel, Beschreibung.
class _MoreOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  const _MoreOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: WBBoxDecoration(
                color: active
                    ? accent.withValues(alpha: 0.18)
                    : WbDesign.borderMedium.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 22,
                color: active ? accent : WbDesign.textTertiary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: active ? accent : Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: WbDesign.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            if (active)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kleiner Abschnitts-Header im "Weitere Optionen"-Sheet, um die vielen
/// Aktionen in kurze Gruppen (Teilen / Anzeige / Audio) zu bündeln und so die
/// kognitive Last zu senken.
class _MoreSectionHeader extends StatelessWidget {
  final String label;
  const _MoreSectionHeader(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: TextStyle(
            color: WbDesign.textTertiary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PARTICIPANT GRID
// ═══════════════════════════════════════════════════════════════════════════
