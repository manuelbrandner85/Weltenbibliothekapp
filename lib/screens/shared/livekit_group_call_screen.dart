/// 🎥 LIVEKIT GROUP CALL SCREEN — Komplett-Rebuild
///
/// Professionelle Vollbild-UI für LiveKit Audio-/Video-Gruppencalls.
/// Welt-spezifisches Design (Energie = Lila, Materie = Blau).
///
/// Architektur:
///   - `_ParticipantGrid` — responsive Kacheln für alle Teilnehmer
///   - `_ParticipantTile` — Einzelkachel mit Avatar, Mic-State, Sprech-Animation
///   - `_TopBar` — Glassmorphic Overlay: Raum, Timer, Teilnehmerzahl
///   - `_ControlBar` — 5 Aktionsbuttons + Auflegen
///   - `_StatusView` — Connecting / Error / Disconnected State
library;

import '../../services/live_community_service.dart';
import '../../services/live_show_service.dart';
import '../../services/live_stage_service.dart';
import '../../widgets/live/live_assist_panel.dart';
import '../../widgets/live/live_big_picture.dart';
import '../../widgets/live/live_circle_stage.dart';
import '../../widgets/live/live_more_sheet.dart';
import '../../widgets/live/live_stage_panels.dart';
import '../../widgets/live/live_whiteboard.dart';
import '../../widgets/live/live_community_panels.dart';
import '../../widgets/live/live_show_panels.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart' as m show Icon;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:livekit_client/livekit_client.dart' as lk;

import '../../config/wb_design.dart';
import '../../core/responsive.dart';
import '../../providers/livekit_call_provider.dart';
import '../../services/chat/chat_image_pick.dart';
import '../../services/cloudflare_api_service.dart';
import '../../services/cowatch_service.dart';
import '../../services/incall_chat_service.dart';
import '../../services/livekit_call_service.dart';
import '../../services/live_caption_service.dart';
import '../../services/live_room.dart';
import '../../services/live_tools.dart' show isPrivateLive;
import '../../services/live_tools_service.dart';
import '../../services/my_role.dart';
import '../../widgets/moderation/moderation_sheet.dart';
import '../../services/livekit_moderation_service.dart';
import '../../services/pip_service.dart';
import '../../services/soundscape_service.dart';
import '../../core/constants/roles.dart';
import '../../services/storage_service.dart';
import '../../widgets/cowatch_panel.dart';
import '../../widgets/incall_chat_panel.dart';
import '../../widgets/live_caption_overlay.dart';
import '../../widgets/live/live_picture.dart';
import '../../widgets/live/live_stream_header.dart' show liveWorldIcon;
import '../../widgets/live/live_tools_panels.dart';
import '../../widgets/live/live_world_panels.dart';
import '../ursprung/quantenphysik_screen.dart';
import '../../widgets/livekit_invite_sheet.dart';
import '../../widgets/livekit_mini_bar.dart';
import '../../widgets/livekit_reactions_overlay.dart';
import '../../widgets/pip_overlay.dart';
import '../../widgets/wb_cached_image.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_remote_picture.dart';
import '../../widgets/live/wb_call_avatar.dart';
import '../../widgets/wb/wb_role_badge.dart';

part 'livekit_group_call_screen/backgrounds.dart';
part 'livekit_group_call_screen/top_bar.dart';
part 'livekit_group_call_screen/participants.dart';
part 'livekit_group_call_screen/control_bar.dart';
part 'livekit_group_call_screen/status.dart';
part 'livekit_group_call_screen/circle.dart';
part 'livekit_group_call_screen/own_picture.dart';

// Per-Track-Info als Klasse statt Named-Record (dart2js-Bug-Workaround).
class _StripEntry {
  final String id;
  final bool local;
  const _StripEntry({required this.id, required this.local});
}

class _TrackInfo {
  final lk.VideoTrack? video;
  final bool mic;
  final bool hand;
  final String? avatar;
  const _TrackInfo({
    required this.video,
    required this.mic,
    required this.hand,
    required this.avatar,
  });
}

// ═══════════════════════════════════════════════════════════════════════════
// PUBLIC SCREEN WIDGET
// ═══════════════════════════════════════════════════════════════════════════

class LiveKitGroupCallScreen extends ConsumerStatefulWidget {
  final String roomName;
  final String world;
  final String displayName;
  final String? avatarUrl;
  // 🛋️ B5: kommt aus Pre-Join-Lobby.
  final bool audioOnly;
  // Wenn false → stumm beitreten (Zuhörer-Modus), User kann Mic später an/aus schalten.
  final bool initialMicEnabled;

  const LiveKitGroupCallScreen({
    super.key,
    required this.roomName,
    required this.world,
    required this.displayName,
    this.avatarUrl,
    this.audioOnly = false,
    this.initialMicEnabled = true,
  });

  @override
  ConsumerState<LiveKitGroupCallScreen> createState() =>
      _LiveKitGroupCallScreenState();
}

class _LiveKitGroupCallScreenState extends ConsumerState<LiveKitGroupCallScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  bool _hasJoined = false;
  String? _lastShownError;
  bool _isLeaving = false;
  bool _captionsEnabled = false;
  // 🎵 B10.1/B10.2: Soundscape + Heilfrequenz
  bool _soundscapeEnabled = false;
  bool _heilEnabled = false;
  int _heilHz = 432;
  // 📺 B10.4: Co-Watch
  bool _coWatchVisible = false;
  String? _coWatchVideoId;
  // True wenn DIESER Client das Co-Watch gestartet hat (steuert Play/Pause/Seek
  // für alle). Remote-Teilnehmer folgen nur — sonst entstünde eine Sync-Schleife.
  bool _coWatchIsHost = false;
  StreamSubscription<CoWatchEvent>? _coWatchSub;
  // 💬 In-Call-Chat
  bool _chatVisible = false;
  // Open shared tool panel: 'people', 'board', 'poll', 'fakten', 'check',
  // 'breath', 'read', 'captions' or null. Built only while open.
  String? _toolPanel;
  // Hints put away in this live.
  final Set<String> _hintsAway = {};
  // 📺 B10.3: PiP
  bool _pipActive = false;
  StreamSubscription<bool>? _pipSub;
  late final AnimationController _bgController;
  late final Animation<double> _bgAnimation;

  // 🛡️ Moderation: lokale Rolle aus dem persistierten Profil; wir trauen ihr
  // hier nur für die UI (Buttons ein-/ausblenden) — der Worker re-validiert
  // serverseitig gegen profiles.role bevor er irgendwas an LiveKit absetzt.
  bool _isModerator = false;
  String _moderatorUsername = '';

  void _onRole() {
    if (mounted) setState(_resolveModeratorRole);
  }

  /// Own rights and everybody in the live; a tap opens the person.
  void _openModeration() {
    final tools = LiveToolsService.instance;
    showModerationOverview(
      context,
      role: _liveTeamRole(),
      live: true,
      people: [
        for (final p in tools.people)
          if (p.identity != tools.localIdentity)
            ModerationPerson(
                identity: p.identity,
                name: p.name,
                note: p.handUp ? 'Hand oben' : ''),
      ],
      onPerson: (p) => _showLiveModeration(context, p),
    );
  }

  void _resolveModeratorRole() {
    final storage = StorageService();
    final m = storage.getMaterieProfile();
    final e = storage.getEnergieProfile();
    // Same source as the dashboard. In a private room the place in that
    // room counts (LiveToolsService), not the team role.
    _isModerator = AppRoles.canModerateVoice(MyRole.instance.role) &&
        !isPrivateLive(widget.roomName);
    LiveToolsService.instance.isAdmin = _isModerator;
    LiveStageService.instance.isAdmin = _isModerator;
    _moderatorUsername = (m?.username ?? e?.username ?? '').trim();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resolveModeratorRole();
    MyRole.instance.addListener(_onRole);
    unawaited(MyRole.instance.refresh());
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    _bgAnimation = CurvedAnimation(
      parent: _bgController,
      curve: Curves.easeInOut,
    );

    // Mini-Bar wird ausgeblendet solange dieser Screen sichtbar ist
    LiveKitScreenVisibility.instance.setVisible(true);

    WidgetsBinding.instance.addPostFrameCallback((_) => _join());

    // 📺 B10.3: PiP-Modus-Wechsel lauschen
    _pipSub = PipService.instance.onPipModeChanged.listen((active) {
      if (!mounted) return;
      setState(() => _pipActive = active);
      // The small picture shows the room: pictures must run.
      if (active) {
        unawaited(
            ref.read(livekitCallServiceProvider).setBackgroundSaving(false));
      }
    });

    // 📺 B10.4: CoWatch-Events vom Remote empfangen
    _coWatchSub = CoWatchService.instance.eventStream.listen((event) {
      if (!mounted) return;
      if (event.action == CoWatchAction.load && event.videoId != null) {
        // Host = der Client, dessen Identity das Load-Event ausgelöst hat.
        // Bei lokalem Start ist fromIdentity == localIdentity (oder 'local').
        final local = CoWatchService.instance.localIdentity;
        final isHost = event.fromIdentity == 'local' ||
            (local != null && event.fromIdentity == local);
        setState(() {
          _coWatchVideoId = event.videoId;
          _coWatchVisible = true;
          _coWatchIsHost = isHost;
        });
      } else if (event.action == CoWatchAction.close) {
        setState(() {
          _coWatchVisible = false;
          _coWatchVideoId = null;
        });
      }
    });
  }

  @override
  void dispose() {
    MyRole.instance.removeListener(_onRole);
    WidgetsBinding.instance.removeObserver(this);
    _pipSub?.cancel();
    _coWatchSub?.cancel();
    LiveKitScreenVisibility.instance.setVisible(false);
    _bgController.dispose();
    SoundscapeService.instance.stopAll();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Bei paused/hidden NICHT disconnecten — der Live-Dienst (LiveCallService) hält den Anruf.
    // Bei resumed: Hintergrund-Animationen wieder starten falls gestoppt.
    final svc = ref.read(livekitCallServiceProvider);
    if (state == AppLifecycleState.resumed) {
      if (!_bgController.isAnimating) _bgController.repeat(reverse: true);
      unawaited(svc.setBackgroundSaving(false));
    } else if (state == AppLifecycleState.paused && !_pipActive) {
      // Only the sound runs on: remote pictures pause until the app is seen.
      unawaited(svc.setBackgroundSaving(true));
    }
  }

  Future<void> _join() async {
    if (_hasJoined) return;
    final svc = ref.read(livekitCallServiceProvider);
    try {
      await svc.joinRoom(
        roomName: widget.roomName,
        world: widget.world,
        displayName: widget.displayName,
        avatarUrl: widget.avatarUrl,
        audioOnly: widget.audioOnly,
        initialMicEnabled: widget.initialMicEnabled,
      );
      if (mounted) setState(() => _hasJoined = true);
    } catch (e) {
      debugPrint('❌ LiveKit _join() fehlgeschlagen: $e');
      // _StatusView(error) wird jetzt angezeigt — svc.errorMessage ist gesetzt.
      // Kein Auto-Pop: User sieht den Fehler + "Erneut versuchen"-Button.
      if (mounted) setState(() {});
    }
  }

  Future<void> _leaveAndPop() async {
    if (_isLeaving) return;
    setState(() => _isLeaving = true);
    final svc = ref.read(livekitCallServiceProvider);
    await SoundscapeService.instance.stopAll();
    await svc.leaveRoom();
    if (mounted) Navigator.of(context).pop();
  }

  Future<bool> _confirmLeave() async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: WBAlertDialog(
          backgroundColor: WbDesign.surface(widget.world),
          shape: WBSlabShape(
            borderRadius: BorderRadius.circular(WbDesign.radiusLarge),
            side: BorderSide(color: WbDesign.borderMedium),
          ),
          title: const Text(
            'Anruf beenden?',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          content: Text(
            'Möchtest du den laufenden Anruf wirklich verlassen?',
            style: TextStyle(color: WbDesign.textSecondary, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                'Abbrechen',
                style: TextStyle(color: WbDesign.textTertiary),
              ),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              icon: const Icon(Icons.call_end_rounded, size: 16),
              label: const Text('Verlassen'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF1744),
                foregroundColor: Colors.white,
                shape: WBSlabShape(
                  borderRadius: BorderRadius.circular(WbDesign.radiusMedium),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final svc = ref.watch(livekitCallProvider);
    final state = svc.connectionState;
    final accent = WbDesign.accent(widget.world);
    final bg = WbDesign.background(widget.world);

    // Errors die WÄHREND eines aktiven Anrufs auftreten (Mic-Toggle, Kamera, etc.)
    // werden nicht durch _StatusView angezeigt — hier per SnackBar nachreichen.
    final err = svc.errorMessage;
    if (err != null &&
        err != _lastShownError &&
        state == LiveKitConnectionState.connected) {
      _lastShownError = err;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(err),
            backgroundColor: const Color(0xFFFF1744),
            duration: const Duration(seconds: 4),
          ),
        );
      });
    }

    // 📺 B10.3: Im PiP-Modus nur minimale UI anzeigen
    if (_pipActive) {
      return PipOverlay(
        world: widget.world,
        localName: widget.displayName,
        localAvatarUrl: widget.avatarUrl,
        service: svc,
      );
    }

    final topBar = _TopBar(
      roomName: widget.roomName,
      world: widget.world,
      state: state,
      // Bundle 4.5: Notifier statt Wert übergeben — TopBar
      // rebuildet nur die Sekunden-Zelle, nicht den ganzen
      // Screen pro Sekunde.
      durationNotifier: svc.durationNotifier,
      participantCount: svc.totalParticipantCount,
      audioOnly: svc.audioOnlyMode,
      onToggleAudioOnly: () => svc.toggleAudioOnlyMode(),
      viewMode: svc.viewMode,
      onToggleViewMode: () => svc.toggleViewMode(),
      captionsEnabled: _captionsEnabled,
      onToggleCaptions: () async {
        final nowOn = await LiveCaptionService.instance.toggle();
        if (mounted) setState(() => _captionsEnabled = nowOn);
      },
      // 🎵 B10.1: Soundscape-Atmosphäre
      soundscapeEnabled: _soundscapeEnabled,
      onToggleSoundscape: () async {
        final nowOn = await SoundscapeService.instance
            .toggleSoundscape(widget.world);
        if (mounted) setState(() => _soundscapeEnabled = nowOn);
      },
      // 🎵 B10.2: Heilfrequenz (nur Energie)
      heilEnabled: _heilEnabled,
      heilHz: _heilHz,
      onToggleHeil: () async {
        final nowOn =
            await SoundscapeService.instance.toggleHeilfrequenz();
        if (mounted) setState(() => _heilEnabled = nowOn);
      },
      onPeople: () => _openTool('people'),
      onModeration:
          _isModerator || LiveToolsService.instance.canLead
              ? _openModeration
              : null,
      onTool: _openTool,
      onQuanten: () => Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => const QuantenphysikScreen(),
        ),
      ),
      onSelectHeilHz: (hz) async {
        setState(() => _heilHz = hz);
        await SoundscapeService.instance.toggleHeilfrequenz(hz: hz);
        if (mounted) setState(() => _heilEnabled = true);
      },
      service: svc,
      onCoWatch: () async {
        final url = await showCoWatchInputDialog(
          context,
          widget.world,
        );
        if (url == null || !mounted) return;
        await CoWatchService.instance.loadVideo(url);
        final vid = CoWatchService.instance.currentVideoId;
        if (vid == null) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Video konnte nicht erkannt werden. Bitte gültigen YouTube-Link verwenden.',
                ),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          return;
        }
        setState(() {
          _coWatchVideoId = vid;
          _coWatchVisible = true;
          _coWatchIsHost = true;
        });
      },
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        // Back-Taste -> Mini-Bar uebernimmt, Stream bleibt aktiv.
        // der Live-Dienst haelt den Foreground-Service am Leben,
        // LiveKitScreenVisibility wird in dispose() auf false gesetzt,
        // Mini-Bar erscheint oben im Stack. User kann frei in alle 4
        // Welten navigieren + weiter reden + zuhoeren.
        //
        // Vorher: confirmLeave-Dialog + leaveRoom() -> Stream droppte
        // jedesmal beim Back-Press. Das war der Bug aus dem User-Feedback
        // "kann man nicht durch die gesamte App steuern ohne dass live
        // abbricht".
        //
        // Auflegen passiert NUR ueber die expliziten "End-Call"-Buttons
        // (Vollbild-Screen + Mini-Bar Hangup-Icon).
        if (mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: bg,
        body: AnimatedBuilder(
          animation: _bgAnimation,
          builder: (_, child) => Stack(
            fit: StackFit.expand,
            children: [
              // Fixed picture of the world behind the room.
              RepaintBoundary(child: _RoomBackground(world: widget.world)),
              child!,
              // 💖 Bundle 4: Floating-Reactions-Overlay liegt ÜBER allem
              // (Body + ControlBar) damit Emojis durchgängig nach oben
              // floaten können. IgnorePointer schützt Touch-Events.
              LiveKitReactionsOverlay(reactions: svc.reactionsStream),
              // 🎙️ B8: Caption-Overlay (liegt über allem, unter Reactions)
              if (_captionsEnabled)
                LiveCaptionOverlay(service: LiveCaptionService.instance),
              // 📺 B10.4: Co-Watch-Panel (schwebend, 55% Höhe)
              if (_coWatchVisible && _coWatchVideoId != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 112 + MediaQuery.paddingOf(context).bottom,
                  height: MediaQuery.of(context).size.height * 0.55,
                  child: CoWatchPanel(
                    videoId: _coWatchVideoId!,
                    world: widget.world,
                    isHost: _coWatchIsHost,
                    service: CoWatchService.instance,
                    onClose: () => setState(() {
                      _coWatchVisible = false;
                    }),
                  ),
                ),
              // 💬 In-Call-Chat-Panel (schwebend über ControlBar)
              if (_chatVisible)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 112 + MediaQuery.paddingOf(context).bottom,
                  height: MediaQuery.of(context).size.height * 0.52,
                  child: InCallChatPanel(
                    world: widget.world,
                    service: InCallChatService.instance,
                    onClose: () => setState(() => _chatVisible = false),
                  ),
                ),
              // Shared tools: people and hands, board, check, reading.
              if (_toolPanel != null &&
                  state == LiveKitConnectionState.connected)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 112 + MediaQuery.paddingOf(context).bottom,
                  height: MediaQuery.of(context).size.height * 0.62,
                  child: _buildToolPanel(svc),
                ),
            ],
          ),
          child: SafeArea(
            child: Column(
              children: [
                topBar,
                if (state == LiveKitConnectionState.connected) ...[
                  LiveNetNotice(
                    weak: svc.netWeak,
                    autoAudioOnly: svc.autoAudioOnly,
                    recovered: svc.netRecovered,
                    onPictureBack: svc.leaveAutoAudioOnly,
                    onKeep: svc.keepAudioOnly,
                  ),
                  LiveHandStrip(
                    tools: LiveToolsService.instance,
                    onOpen: () => _openTool('people'),
                  ),
                  LiveShowOverlay(
                    show: LiveShowService.instance,
                    world: widget.world,
                    onOpenQuiz: () => _openTool('quiz'),
                  ),
                  LiveGoalBar(
                    community: LiveCommunityService.instance,
                    world: widget.world,
                    onOpen: () => _openTool('mitmachen'),
                  ),
                  LiveStageStrip(
                    stage: LiveStageService.instance,
                    world: widget.world,
                    onOpen: () => _openTool('regie'),
                  ),
                  LiveStageCards(
                    stage: LiveStageService.instance,
                    world: widget.world,
                    onFollow: _followTo,
                    onOpenTour: () => _openTool('tour'),
                  ),
                ],
                Expanded(child: _buildBody(state, svc, accent)),
                if (state == LiveKitConnectionState.connected &&
                    !_chatVisible &&
                    !_coWatchVisible &&
                    _toolPanel == null)
                  _hint(svc, topBar),
                _ControlBar(
                  world: widget.world,
                  roomName: widget.roomName,
                  service: svc,
                  onToggleChat: () {
                    setState(() {
                      _chatVisible = !_chatVisible;
                      if (_chatVisible) {
                        InCallChatService.instance.markAllRead();
                      }
                    });
                  },
                  chatVisible: _chatVisible,
                  moreActive: topBar.moreActive,
                  onMore: () => unawaited(topBar.openMore(context)),
                  onLeave: () async {
                    if (await _confirmLeave()) await _leaveAndPop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The one thing that helps most right now, above the buttons.
  Widget _hint(LiveKitCallService svc, _TopBar bar) => ListenableBuilder(
        listenable: LiveToolsService.instance,
        builder: (context, _) {
          final tools = LiveToolsService.instance;
          var question = '';
          for (final p in tools.polls) {
            if (!p.closed &&
                p.byIdentity != tools.localIdentity &&
                tools.myVote(p) == null) {
              question = p.question;
              break;
            }
          }
          final hint = liveHint(
            people: svc.totalParticipantCount,
            handRaised: svc.handRaised,
            micOn: svc.micEnabled,
            leads: tools.isLeader,
            mayInvite: !isPrivateLive(widget.roomName),
            openPoll: question,
            putAway: _hintsAway,
          );
          if (hint == null) return const SizedBox.shrink();
          return LiveHintBar(
            hint: hint,
            world: widget.world,
            onPutAway: () => setState(() => _hintsAway.add(hint.key)),
            onTap: () => switch (hint.kind) {
              LiveHintKind.poll => _openTool('poll'),
              LiveHintKind.alone => bar.invite(context),
              LiveHintKind.handUp ||
              LiveHintKind.raiseHand =>
                svc.toggleHandRaised(),
            },
          );
        },
      );

  /// Leaves this live and opens the live of [world] (forward card).
  Future<void> _followTo(String world) async {
    final svc = ref.read(livekitCallServiceProvider);
    LiveStageService.instance.dismissForward();
    final nav = Navigator.of(context);
    await SoundscapeService.instance.stopAll();
    await svc.leaveRoom();
    if (!mounted) return;
    nav.pushReplacement(MaterialPageRoute<void>(
      builder: (_) => LiveKitGroupCallScreen(
        roomName: liveRoomName(world),
        world: world,
        displayName: widget.displayName,
        avatarUrl: widget.avatarUrl,
        audioOnly: widget.audioOnly,
        initialMicEnabled: false,
      ),
    ));
  }

  LiveHealth _health(LiveKitCallService svc) {
    final grade = svc.netWeak
        ? 'schwach'
        : svc.connectionState == LiveKitConnectionState.connected
            ? 'gut'
            : 'unbekannt';
    var weak = 0;
    for (final id in svc.remoteVideoTracks.keys) {
      final q = svc.connectionQualityFor(id);
      if (q == LiveKitParticipantQuality.poor ||
          q == LiveKitParticipantQuality.lost) {
        weak++;
      }
    }
    return LiveHealth(
      ownGrade: grade,
      weakCount: weak,
      people: svc.totalParticipantCount,
      audioOnly: svc.audioOnlyMode,
      reconnects: svc.reconnectCount,
    );
  }

  void _openTool(String tool) {
    if (tool == 'kamera') {
      _showCameraSheet(
          context, ref.read(livekitCallServiceProvider), widget.world);
      return;
    }
    setState(() {
      _toolPanel = _toolPanel == tool ? null : tool;
      if (_toolPanel != null) {
        _chatVisible = false;
        _coWatchVisible = false;
      }
    });
  }

  Widget _buildToolPanel(LiveKitCallService svc) {
    final tools = LiveToolsService.instance;
    void close() => setState(() => _toolPanel = null);
    return switch (_toolPanel) {
      'poll' => LivePanelFrame(
          world: widget.world,
          icon: Icons.how_to_vote_outlined,
          title: 'Umfragen',
          onClose: close,
          child: LiveBoardPanel(
            tools: tools,
            world: widget.world,
            sources: false,
          ),
        ),
      'fragen' => LivePanelFrame(
          world: widget.world,
          icon: Icons.forum_rounded,
          title: 'Fragerunde',
          onClose: close,
          child: LiveQuestionsPanel(
              show: LiveShowService.instance, world: widget.world),
        ),
      'quiz' => LivePanelFrame(
          world: widget.world,
          icon: Icons.emoji_events_rounded,
          title: 'Live-Quiz',
          onClose: close,
          child: LiveQuizPanel(
              show: LiveShowService.instance, world: widget.world),
        ),
      'mitmachen' => LivePanelFrame(
          world: widget.world,
          icon: Icons.leaderboard_rounded,
          title: 'Mitmachen',
          onClose: close,
          child: LiveCommunityPanel(
              community: LiveCommunityService.instance, world: widget.world),
        ),
      'fakten' => LivePanelFrame(
          world: widget.world,
          icon: Icons.fact_check_rounded,
          title: 'Faktencheck',
          onClose: close,
          child: LiveFactPanel(stage: LiveStageService.instance),
        ),
      'breath' => LivePanelFrame(
          world: widget.world,
          icon: Icons.self_improvement_rounded,
          title: 'Gemeinsam atmen',
          onClose: close,
          child: LiveBreathPanel(
            world: widget.world,
            heilOn: _heilEnabled,
            heilHz: _heilHz,
            onSelectHz: (hz) async {
              final sound = SoundscapeService.instance;
              // Choosing the running tone again keeps it on.
              if (sound.heilEnabled && sound.heilHz == hz) return;
              setState(() => _heilHz = hz);
              final on = await sound.toggleHeilfrequenz(hz: hz);
              if (mounted) setState(() => _heilEnabled = on);
            },
            onStopHz: () async {
              await SoundscapeService.instance.stopHeilfrequenz();
              if (mounted) setState(() => _heilEnabled = false);
            },
          ),
        ),
      'captions' => LivePanelFrame(
          world: widget.world,
          icon: Icons.closed_caption_rounded,
          title: 'Untertitel',
          onClose: close,
          child: LiveTranscriptPanel(
            world: widget.world,
            transcript: LiveCaptionService.instance.transcript,
            localIdentity: LiveCaptionService.instance.localIdentity,
            canLead: tools.canLead && !tools.isPrivate,
            isPrivate: tools.isPrivate,
          ),
        ),
      'regie' => LivePanelFrame(
          world: widget.world,
          icon: Icons.tune_rounded,
          title: 'Regieraum',
          onClose: close,
          child: LiveControlRoom(
            stage: LiveStageService.instance,
            world: widget.world,
            people: tools.people,
            health: _health(svc),
            onOpenTool: _openTool,
          ),
        ),
      'tour' => LivePanelFrame(
          world: widget.world,
          icon: Icons.map_rounded,
          title: 'Rundgang',
          onClose: close,
          child: LiveTourPanel(
              stage: LiveStageService.instance, world: widget.world),
        ),
      'tafel' => LivePanelFrame(
          world: widget.world,
          icon: Icons.draw,
          title: 'Gemeinsame Tafel',
          onClose: close,
          child: LiveWhiteboard(
              stage: LiveStageService.instance, world: widget.world),
        ),
      'ki' => LivePanelFrame(
          world: widget.world,
          icon: Icons.smart_toy_rounded,
          title: 'KI-Hilfe',
          onClose: close,
          child: LiveAssistPanel(
            transcript: LiveCaptionService.instance.transcript,
            world: widget.world,
          ),
        ),
      'board' => LivePanelFrame(
          world: widget.world,
          icon: Icons.how_to_vote_outlined,
          title: 'Recherche-Tafel',
          onClose: close,
          child: LiveBoardPanel(tools: tools, world: widget.world),
        ),
      'check' => LivePanelFrame(
          world: widget.world,
          icon: Icons.shield_outlined,
          title: 'Gemeinsam prüfen',
          onClose: close,
          child: LiveCheckPanel(tools: tools, world: widget.world),
        ),
      'read' => LivePanelFrame(
          world: widget.world,
          icon: Icons.menu_book_rounded,
          title: 'Gemeinsam lesen',
          onClose: close,
          child: LiveReadingPanel(tools: tools, world: widget.world),
        ),
      _ => LivePanelFrame(
          world: widget.world,
          icon: Icons.people_rounded,
          title: 'Leute und Handzeichen',
          onClose: close,
          child: LivePeopleList(
            tools: tools,
            world: widget.world,
            volumeOf: svc.remoteVolumeOf,
            onVolume: (id, v) => svc.setRemoteVolume(id, v),
            qualityWeak: (id) {
              final q = svc.connectionQualityFor(id);
              return q == LiveKitParticipantQuality.poor ||
                  q == LiveKitParticipantQuality.lost;
            },
          ),
        ),
    };
  }

  Widget _buildBody(
    LiveKitConnectionState state,
    LiveKitCallService svc,
    Color accent,
  ) {
    switch (state) {
      case LiveKitConnectionState.connecting:
      case LiveKitConnectionState.reconnecting:
        // L8: Sichtbarer Auto-Reconnect-State mit Retry-Counter
        final attempt = svc.reconnectAttempt;
        final isAutoReconnect = svc.isAutoReconnecting && attempt > 0;
        final title = isAutoReconnect
            ? 'Verbindung wird wiederhergestellt … (Versuch $attempt/5)'
            : state == LiveKitConnectionState.reconnecting
                ? 'Verbindung wird wiederhergestellt …'
                : 'Verbinde mit dem Anruf …';
        return _StatusView(
          icon: Icons.cell_tower_rounded,
          title: title,
          subtitle: liveTitle(widget.roomName, widget.world),
          accent: accent,
          showSpinner: true,
        );
      case LiveKitConnectionState.error:
        return _StatusView(
          icon: Icons.error_outline_rounded,
          title: 'Verbindung fehlgeschlagen',
          subtitle: svc.errorMessage ?? 'Unbekannter Fehler.',
          accent: const Color(0xFFFF1744),
          showRetry: true,
          onRetry: () async {
            // 🛑 Bundle 3.7: leaveRoom() vor _join() verhindert Doppel-
            // Connection (z.B. bei laufendem Reconnect-Versuch im Service).
            await svc.leaveRoom();
            if (!mounted) return;
            setState(() => _hasJoined = false);
            _join();
          },
        );
      case LiveKitConnectionState.disconnected:
        if (!_hasJoined) {
          return _StatusView(
            icon: Icons.cell_tower_rounded,
            title: 'Verbinde …',
            subtitle: liveTitle(widget.roomName, widget.world),
            accent: accent,
            showSpinner: true,
          );
        }
        return _StatusView(
          icon: Icons.call_end_rounded,
          title: 'Verbindung getrennt',
          subtitle:
              'Der Anruf wurde beendet oder die Verbindung\nwurde unterbrochen.',
          accent: WbDesign.textTertiary,
          showRetry: true,
          onRetry: () async {
            await svc.leaveRoom();
            if (!mounted) return;
            setState(() => _hasJoined = false);
            _join();
          },
        );
      case LiveKitConnectionState.connected:
        // 🌌 Bundle 3: ValueListenableBuilder auf speakersNotifier.
        // 🔁 Bundle 6: viewMode entscheidet ob Gallery oder Speaker-View.
        // 💖 Doppel-Tipp auf die Teilnehmer-Flaeche -> Herz-Reaktion (wie
        // Instagram/TikTok Live). Einzel-Taps gehen weiterhin an die Tiles.
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onDoubleTap: () => svc.sendReaction('❤️'),
          child: _withBigPicture(
              svc,
              ValueListenableBuilder<Set<String>>(
                valueListenable: svc.speakersNotifier,
                builder: (_, speakers, __) {
                  if (svc.viewMode == LiveKitViewMode.circle) {
                    return _CircleView(
                      svc: svc,
                      world: widget.world,
                      localName: widget.displayName,
                      localAvatarUrl: widget.avatarUrl,
                      speakers: speakers,
                      accent: accent,
                      isModerator: _isModerator,
                      moderatorUsername: _moderatorUsername,
                      roomName: widget.roomName,
                    );
                  }
                  if (svc.viewMode == LiveKitViewMode.speaker) {
                    return _SpeakerView(
                      world: widget.world,
                      localName: widget.displayName,
                      localAvatarUrl: widget.avatarUrl,
                      localIdentity: svc.room?.localParticipant?.identity,
                      remoteNames: svc.remoteParticipantNames,
                      micEnabled: svc.micEnabled,
                      accent: accent,
                      localVideoTrack: svc.localVideoTrack,
                      remoteVideoTracks: svc.remoteVideoTracks,
                      remoteMicActive: svc.isRemoteMicActive,
                      localHandRaised: svc.handRaised,
                      remoteHandRaised: svc.isRemoteHandRaised,
                      remoteAvatarUrl: svc.remoteAvatarUrl,
                      activeSpeakers: speakers,
                      qualityFor: svc.connectionQualityFor,
                      pinnedIdentity: svc.pinnedIdentity,
                      onSpotlight: (id) => svc.sendSpotlight(id),
                      roomName: widget.roomName,
                      isModerator: _isModerator,
                      moderatorUsername: _moderatorUsername,
                    );
                  }
                  return _ParticipantGrid(
                    world: widget.world,
                    localName: widget.displayName,
                    localAvatarUrl: widget.avatarUrl,
                    localIdentity: svc.room?.localParticipant?.identity,
                    remoteNames: svc.remoteParticipantNames,
                    micEnabled: svc.micEnabled,
                    cameraEnabled: svc.cameraEnabled,
                    accent: accent,
                    localVideoTrack: svc.localVideoTrack,
                    remoteVideoTracks: svc.remoteVideoTracks,
                    remoteMicActive: svc.isRemoteMicActive,
                    localHandRaised: svc.handRaised,
                    remoteHandRaised: svc.isRemoteHandRaised,
                    remoteAvatarUrl: svc.remoteAvatarUrl,
                    activeSpeakers: speakers,
                    qualityFor: svc.connectionQualityFor,
                    onSpotlight: (id) => svc.sendSpotlight(id),
                    roomName: widget.roomName,
                    isModerator: _isModerator,
                    moderatorUsername: _moderatorUsername,
                    cameraInFlight: svc.cameraToggleInFlight,
                  );
                },
              )),
        );
    }
  }

  /// A picture somebody shows lies large over everybody. The people stay
  /// mounted below, so their video does not restart afterwards.
  Widget _withBigPicture(LiveKitCallService svc, Widget people) {
    final pic = svc.bigPicture;
    final me = svc.room?.localParticipant?.identity;
    final tools = LiveToolsService.instance;
    return Stack(
      fit: StackFit.expand,
      children: [
        people,
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: pic == null
              ? const SizedBox.shrink()
              : LiveBigPicture(
                  key: ValueKey(pic.id),
                  url: pic.url,
                  name: pic.name,
                  own: pic.identity == me,
                  onStop: svc.stopPicture,
                  onShrink: tools.canShrinkPictures
                      ? () => _shrinkPicture(pic.identity)
                      : null,
                ),
        ),
      ],
    );
  }

  Future<void> _shrinkPicture(String identity) async {
    final problem =
        await LiveToolsService.instance.lead(LeadAction.pictureSmall, identity);
    if (problem == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(problem),
      behavior: SnackBarBehavior.floating,
    ));
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ANIMATED BACKGROUND — Welt-spezifisches Pattern
// ═══════════════════════════════════════════════════════════════════════════

/// Control bar alone, for the preview pictures in test_shots (no room, so
/// every button shows its "not connected" state).
@visibleForTesting
class LiveMorePreview extends StatelessWidget {
  const LiveMorePreview({super.key, this.world = 'energie'});
  final String world;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: Align(
          alignment: Alignment.bottomCenter,
          child: LiveMoreSheet(
            world: world,
            actions: (liveTopBarPreview(world) as _TopBar)._actions(context),
            reactions: liveReactions[world] ?? kMaterieReactions,
            onReaction: (_) {},
            recent: const ['quiz', 'klang'],
          ),
        ),
      );
}

/// The control bar alone, for pictures and tests.
@visibleForTesting
class LiveControlBarPreview extends StatelessWidget {
  const LiveControlBarPreview({super.key, this.world = 'energie'});
  final String world;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomCenter,
        child: _ControlBar(
          world: world,
          roomName: 'Vorschau',
          service: LiveKitCallService(),
          onToggleChat: () {},
          chatVisible: false,
          onMore: () {},
          moreActive: false,
          onLeave: () {},
        ),
      );
}
