part of '../livekit_group_call_screen.dart';

/// Globaler ValueNotifier für Spatial-Audio-Toggle (UI-State, kein setState im Screen).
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

class _SpatialNotifier extends ValueNotifier<bool> {
  _SpatialNotifier._() : super(AudioFeedbackService.instance.spatialEnabled);
  static final instance = _SpatialNotifier._();
}

// ═══════════════════════════════════════════════════════════════════════════
// TOP BAR
// ═══════════════════════════════════════════════════════════════════════════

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
  final VoidCallback onToggleSoundscape;
  // 🎵 B10.2: Heilfrequenz (Energie-Welt)
  final bool heilEnabled;
  final int heilHz;
  final VoidCallback onToggleHeil;
  final void Function(int hz) onSelectHeilHz;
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

  String _roomDisplayName(String r) {
    final parts = r.split('-');
    if (parts.length >= 3) {
      final last = parts.skip(2).join(' ');
      return last.isNotEmpty
          ? '${last[0].toUpperCase()}${last.substring(1)}'
          : r;
    }
    return r;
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
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(
                top:
                    BorderSide(color: accent.withValues(alpha: 0.25), width: 1),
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
                        'Weitere Optionen',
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
                        const _MoreSectionHeader('Teilen'),
                        // Einladen (Live-Call-Invite: Push + Link)
                        _MoreOptionTile(
                          icon: Icons.person_add_alt_1_rounded,
                          title: 'Einladen',
                          subtitle: 'Andere in diesen Live-Call holen',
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
                          title: 'Co-Watch',
                          subtitle: CoWatchService.instance.active
                              ? 'YouTube-Video läuft — Tippen zum Verwalten'
                              : 'YouTube-Video gemeinsam anschauen',
                          active: CoWatchService.instance.active,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onCoWatch();
                          },
                        ),
                        // Aufnahme
                        ValueListenableBuilder<RecordingState>(
                          valueListenable:
                              RecordingService.instance.stateNotifier,
                          builder: (_, recState, __) {
                            final isRec = recState == RecordingState.recording;
                            final isBusy =
                                recState == RecordingState.starting ||
                                    recState == RecordingState.stopping;
                            return _MoreOptionTile(
                              icon: isRec
                                  ? Icons.stop_circle_rounded
                                  : Icons.fiber_manual_record_rounded,
                              title: isRec
                                  ? 'Aufnahme stoppen'
                                  : 'Aufnahme starten',
                              subtitle: isRec
                                  ? 'Laufende Aufnahme beenden'
                                  : isBusy
                                      ? 'Bitte warten…'
                                      : 'Gesprächsaufnahme starten (MP4)',
                              active: isRec,
                              accent: const Color(0xFFFF1744),
                              onTap: () {
                                if (isBusy) return;
                                Navigator.pop(ctx);
                                if (isRec) {
                                  RecordingService.instance.stopRecording();
                                } else {
                                  RecordingService.instance
                                      .startRecording(roomName);
                                }
                              },
                            );
                          },
                        ),
                        // ── Anzeige ───────────────────────────────────────
                        const _MoreSectionHeader('Anzeige'),
                        // Ansicht wechseln (Gallery ↔ Speaker)
                        _MoreOptionTile(
                          icon: viewMode == LiveKitViewMode.speaker
                              ? Icons.grid_view_rounded
                              : Icons.account_box_rounded,
                          title: viewMode == LiveKitViewMode.speaker
                              ? 'Rasteransicht'
                              : 'Sprecheransicht',
                          subtitle: viewMode == LiveKitViewMode.speaker
                              ? 'Alle Teilnehmer als gleichgroße Kacheln'
                              : 'Aktiven Sprecher groß hervorheben',
                          active: viewMode == LiveKitViewMode.speaker,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onToggleViewMode();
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
                        // Audio-Only-Modus (Kamera aus → Anzeige-Aspekt)
                        _MoreOptionTile(
                          icon: audioOnly
                              ? Icons.headset_rounded
                              : Icons.headset_outlined,
                          title: 'Nur Audio',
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
                        // ── Audio ─────────────────────────────────────────
                        const _MoreSectionHeader('Audio'),
                        // Atmosphäre (Hintergrund-Sound)
                        _MoreOptionTile(
                          icon: soundscapeEnabled
                              ? Icons.graphic_eq_rounded
                              : Icons.music_note_rounded,
                          title: 'Atmosphäre',
                          subtitle: soundscapeEnabled
                              ? 'Hintergrund-Sound läuft — Tippen zum Stoppen'
                              : 'Beruhigender Hintergrund-Sound für den Call',
                          active: soundscapeEnabled,
                          accent: accent,
                          onTap: () {
                            Navigator.pop(ctx);
                            onToggleSoundscape();
                          },
                        ),
                        // Heilfrequenz (nur Energie-Welt)
                        if (world == 'energie')
                          _MoreOptionTile(
                            icon: Icons.self_improvement_rounded,
                            title: heilEnabled
                                ? 'Heilfrequenz: $heilHz Hz'
                                : 'Heilfrequenz',
                            subtitle: heilEnabled
                                ? 'Frequenz läuft — Tippen zum Wechseln oder Stoppen'
                                : 'Solfeggio-Frequenzen (174–963 Hz) zur Stimmung',
                            active: heilEnabled,
                            accent: accent,
                            onTap: () {
                              Navigator.pop(ctx);
                              _showHeilfrequenzPicker(context);
                            },
                          ),
                        // 🎨 B10.6: Raumstimmung
                        Builder(builder: (ctx2) {
                          final theme =
                              AudioFeedbackService.instance.currentTheme;
                          return _MoreOptionTile(
                            icon: theme.icon,
                            title: 'Raumstimmung: ${theme.label}',
                            subtitle:
                                'Hintergrund-Atmosphäre des Anrufs anpassen',
                            active: theme != RoomTheme.standard,
                            accent: accent,
                            onTap: () {
                              Navigator.pop(ctx);
                              _showRaumstimmungPicker(context);
                            },
                          );
                        }),
                        // 🔊 B10.8: Spatial Audio (Sprecher-Ducking)
                        ValueListenableBuilder<bool>(
                          valueListenable: _SpatialNotifier.instance,
                          builder: (_, spatialOn, __) => _MoreOptionTile(
                            icon: spatialOn
                                ? Icons.surround_sound_rounded
                                : Icons.surround_sound_outlined,
                            title: 'Spatial Audio',
                            subtitle: spatialOn
                                ? 'Aktiv — Sprecher im Fokus, andere leiser'
                                : 'Aktiver Sprecher wird hervorgehoben',
                            active: spatialOn,
                            accent: accent,
                            onTap: () {
                              Navigator.pop(ctx);
                              AudioFeedbackService.instance.toggleSpatial();
                              _SpatialNotifier.instance.value =
                                  AudioFeedbackService.instance.spatialEnabled;
                            },
                          ),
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

  void _showRaumstimmungPicker(BuildContext context) {
    final accent = WbDesign.accent(world);
    final themes =
        RoomTheme.values.where((th) => th.availableFor(world)).toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: WBBoxDecoration(
                color: WbDesign.surface(world).withValues(alpha: 0.96),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                border: Border(
                  top: BorderSide(
                      color: accent.withValues(alpha: 0.25), width: 1),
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
                        Icon(Icons.palette_outlined, color: accent, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          'Raumstimmung',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...themes.map((theme) {
                    final isCurrent =
                        AudioFeedbackService.instance.currentTheme == theme;
                    return InkWell(
                      onTap: () {
                        AudioFeedbackService.instance.setTheme(theme);
                        setModalState(() {});
                        Navigator.pop(ctx);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 3),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: WBBoxDecoration(
                          color: isCurrent
                              ? accent.withValues(alpha: 0.18)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCurrent
                                ? accent.withValues(alpha: 0.40)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: WBBoxDecoration(
                                color: isCurrent
                                    ? accent.withValues(alpha: 0.20)
                                    : Colors.white.withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(theme.icon,
                                  color: isCurrent
                                      ? accent
                                      : WbDesign.textTertiary,
                                  size: 20),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    theme.label,
                                    style: TextStyle(
                                      color: isCurrent ? accent : Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    theme.description,
                                    style: TextStyle(
                                      color: WbDesign.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isCurrent)
                              Icon(Icons.check_circle_rounded,
                                  color: accent, size: 18),
                          ],
                        ),
                      ),
                    );
                  }),
                  SizedBox(height: MediaQuery.of(ctx).padding.bottom + 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showHeilfrequenzPicker(BuildContext context) {
    final accent = WbDesign.accent(world);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: WBBoxDecoration(
              color: WbDesign.surface(world).withValues(alpha: 0.95),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              border: Border(
                top:
                    BorderSide(color: accent.withValues(alpha: 0.25), width: 1),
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
                      Icon(Icons.self_improvement_rounded,
                          color: accent, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Heilfrequenz wählen',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      if (heilEnabled)
                        TextButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            onToggleHeil();
                          },
                          child: Text('Aus',
                              style: TextStyle(
                                  color: WbDesign.textTertiary, fontSize: 13)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: kHeilfrequenzen.length,
                    itemBuilder: (_, i) {
                      final entry = kHeilfrequenzen[i];
                      final isSelected = heilEnabled && entry.hz == heilHz;
                      return InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          onSelectHeilHz(entry.hz);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: WBBoxDecoration(
                            color: isSelected
                                ? accent.withValues(alpha: 0.18)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? accent.withValues(alpha: 0.40)
                                  : WbDesign.borderMedium
                                      .withValues(alpha: 0.0),
                              width: isSelected ? 1 : 0,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  entry.label,
                                  style: TextStyle(
                                    color: isSelected ? accent : Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  entry.description,
                                  style: TextStyle(
                                    color: WbDesign.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(Icons.volume_up_rounded,
                                    color: accent, size: 16),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: MediaQuery.of(ctx).padding.bottom + 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(world);
    final isMaterie = world == 'materie';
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
              // weiter via FlutterBackground-Service.
              IconButton(
                tooltip: 'Minimieren -- Anruf laeuft weiter',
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
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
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
                    switch (world) {
                      'materie' => Icons.hexagon_rounded,
                      'vorhang' => Icons.nights_stay_rounded,
                      'ursprung' => Icons.eco_rounded,
                      _ => Icons.auto_awesome_rounded,
                    },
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
                            _roomDisplayName(roomName),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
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
                            switch (world) {
                              'materie' => 'Weltenbibliothek · Materie',
                              'vorhang' => 'Weltenbibliothek · Vorhang',
                              'ursprung' => 'Weltenbibliothek · Ursprung',
                              _ => 'Weltenbibliothek · Energie',
                            },
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: accent.withValues(alpha: 0.85),
                              fontSize: 10,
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
                        Builder(builder: (_) {
                          final staticLabel = _staticStateLabel();
                          final labelStyle = TextStyle(
                            color: state == LiveKitConnectionState.connected
                                ? const Color(0xFF4CAF50)
                                : WbDesign.textTertiary,
                            fontSize: 10,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            fontWeight: FontWeight.w600,
                          );
                          if (staticLabel != null) {
                            return Text(staticLabel, style: labelStyle);
                          }
                          // Bundle 4.5: NUR die Sekundenanzeige rebuildet
                          // pro Tick, nicht der ganze Screen.
                          return ValueListenableBuilder<int>(
                            valueListenable: durationNotifier,
                            builder: (_, secs, __) =>
                                Text(_formatDuration(secs), style: labelStyle),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              // 🔴 Recording-Indikator
              ValueListenableBuilder<RecordingState>(
                valueListenable: RecordingService.instance.stateNotifier,
                builder: (_, recState, __) {
                  if (recState != RecordingState.recording) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: WBBoxDecoration(
                      color: const Color(0xFFFF1744).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(WbDesign.radiusPill),
                      border: Border.all(
                          color:
                              const Color(0xFFFF1744).withValues(alpha: 0.5)),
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
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              // Teilnehmer-Badge
              if (participantCount > 0)
                Container(
                  margin: const EdgeInsets.only(right: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: WBBoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(WbDesign.radiusPill),
                    border: Border.all(color: accent.withValues(alpha: 0.25)),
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
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              // ⋮ Alle sekundären Optionen (Ansicht, Hand, Bildschirm, Aufnahme,
              // Reaktion, Co-Watch, Untertitel, Atmosphäre, Heilfrequenz, etc.)
              Builder(
                  builder: (ctx) => _TopBarBtn(
                        icon: Icons.more_vert_rounded,
                        label: 'Mehr',
                        active: soundscapeEnabled ||
                            heilEnabled ||
                            captionsEnabled ||
                            service.handRaised ||
                            service.screenShareEnabled,
                        accent: accent,
                        onTap: () => _showMoreOptions(ctx),
                      )),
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

  const _TopBarBtn({
    required this.icon,
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 19,
              color: active ? accent : WbDesign.textTertiary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: active ? accent : WbDesign.textTertiary,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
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
              child: Icon(icon,
                  size: 22, color: active ? accent : WbDesign.textTertiary),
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
                      fontSize: 12,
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
          label.toUpperCase(),
          style: TextStyle(
            color: WbDesign.textTertiary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PARTICIPANT GRID
// ═══════════════════════════════════════════════════════════════════════════
