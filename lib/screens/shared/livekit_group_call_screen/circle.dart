part of '../livekit_group_call_screen.dart';

// ═══════════════════════════════════════════════════════════════════════════
// CIRCLE STAGE VIEW — the room's own look (LiveCircleStage)
// ═══════════════════════════════════════════════════════════════════════════

class _CircleView extends StatefulWidget {
  const _CircleView({
    required this.svc,
    required this.world,
    required this.localName,
    required this.localAvatarUrl,
    required this.speakers,
    required this.accent,
    required this.isModerator,
    required this.moderatorUsername,
    required this.roomName,
  });

  final LiveKitCallService svc;
  final String world;
  final String localName;
  final String? localAvatarUrl;
  final Set<String> speakers;
  final Color accent;
  final bool isModerator;
  final String moderatorUsername;
  final String roomName;

  @override
  State<_CircleView> createState() => _CircleViewState();
}

class _CircleViewState extends State<_CircleView> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _syncTick();
  }

  @override
  void didUpdateWidget(covariant _CircleView old) {
    super.didUpdateWidget(old);
    _syncTick();
  }

  /// While someone speaks, the light rings follow the voice a few times a
  /// second; in silence nothing ticks.
  void _syncTick() {
    if (widget.speakers.isEmpty) {
      _tick?.cancel();
      _tick = null;
    } else {
      _tick ??= Timer.periodic(const Duration(milliseconds: 160), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Widget _face(String identity, lk.VideoTrack? video, String? avatar,
      {bool local = false}) {
    // A shown picture stands in for camera and profile picture.
    final shown = widget.svc.pictureOf(identity);
    if (shown != null) return WbCachedImage(shown.url, fit: BoxFit.cover);
    if (video != null) {
      return lk.VideoTrackRenderer(
        video,
        fit: lk.VideoViewFit.cover,
        mirrorMode:
            local ? lk.VideoViewMirrorMode.mirror : lk.VideoViewMirrorMode.off,
      );
    }
    final n = widget.svc.figureOf(identity);
    final figure = n != null
        ? wbCallFigureAsset(widget.world, n)
        : wbCallAvatarAsset(widget.world, identity);
    final statue = LayoutBuilder(
      builder: (_, box) => WBRemotePicture(
        figure,
        width: box.maxWidth,
        height: box.maxHeight,
        fit: BoxFit.cover,
        fallback: DecoratedBox(
          decoration: BoxDecoration(gradient: WbDesign.hero(widget.world)),
        ),
      ),
    );
    if (avatar == null || avatar.isEmpty) return statue;
    return WbCachedImage(avatar, fit: BoxFit.cover, errorWidget: statue);
  }

  @override
  Widget build(BuildContext context) {
    final svc = widget.svc;
    final stage = LiveStageService.instance;
    final tools = LiveToolsService.instance;
    return ListenableBuilder(
      listenable: stage,
      builder: (context, _) {
        final s = stage.stage;
        final leader = tools.leader;
        final me = svc.room?.localParticipant?.identity ?? '';
        final seats = <StageSeat>[];
        bool onStage(String id) =>
            s.open || id == leader || s.guests.contains(id);
        if (me.isNotEmpty) {
          seats.add(StageSeat(
            identity: me,
            name: widget.localName,
            face: _face(me, svc.localVideoTrack, widget.localAvatarUrl,
                local: true),
            isLocal: true,
            onStage: onStage(me),
            isLeader: me == leader,
            speaking: widget.speakers.contains(me),
            level: svc.audioLevelOf(me),
            micOn: svc.micEnabled,
            hand: svc.handRaised,
            thanks: stage.thanksFor(me),
          ));
        }
        final names = svc.remoteParticipantNames;
        final tracks = svc.remoteVideoTracks;
        var i = 0;
        for (final id in tracks.keys) {
          final q = svc.connectionQualityFor(id);
          seats.add(StageSeat(
            identity: id,
            name: i < names.length ? names[i] : 'Mitglied',
            face: _face(id, tracks[id], svc.remoteAvatarUrl(id)),
            onStage: onStage(id),
            isLeader: id == leader,
            speaking: widget.speakers.contains(id),
            level: svc.audioLevelOf(id),
            micOn: svc.isRemoteMicActive(id),
            hand: svc.isRemoteHandRaised(id),
            weak: q == LiveKitParticipantQuality.poor ||
                q == LiveKitParticipantQuality.lost,
            thanks: stage.thanksFor(id),
          ));
          i++;
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
          child: LiveCircleStage(
            seats: seats,
            world: widget.world,
            focus: svc.pinnedIdentity,
            onTap: (seat) {
              if (seat.isLocal) return;
              showThanksSheet(context,
                  stage: stage,
                  identity: seat.identity,
                  name: seat.name.isEmpty ? 'Mitglied' : seat.name,
                  world: widget.world);
            },
            onLongPress: (seat) {
              if (seat.isLocal) return;
              _showParticipantSheet(
                context,
                name: seat.name,
                identity: seat.identity,
                accent: widget.accent,
                onSpotlight: (id) => svc.sendSpotlight(id),
                roomName: widget.roomName,
                isModerator: widget.isModerator,
                moderatorUsername: widget.moderatorUsername,
              );
            },
          ),
        );
      },
    );
  }
}

/// Camera zoom and light, for the person who sends a picture.
Future<void> _showCameraSheet(
    BuildContext context, LiveKitCallService svc, String world) {
  final accent = WbDesign.accent(world);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: WbDesign.surface(world),
    builder: (ctx) => ListenableBuilder(
      listenable: svc,
      builder: (ctx, _) {
        void say(String? m) {
          if (m == null) return;
          ScaffoldMessenger.maybeOf(context)
              ?.showSnackBar(SnackBar(content: Text(m)));
        }

        final on = svc.cameraEnabled;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kamera',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
                if (!on)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('Schalte zuerst unten die Kamera ein.',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75))),
                  ),
                const SizedBox(height: 10),
                Row(children: [
                  const Icon(Icons.zoom_out, color: Colors.white70),
                  Expanded(
                    child: Slider(
                      value: svc.cameraZoom,
                      min: 1,
                      max: 4,
                      divisions: 12,
                      label: '${svc.cameraZoom.toStringAsFixed(1)}x',
                      activeColor: accent,
                      onChanged: on
                          ? (v) async => say(await svc.setCameraZoom(v))
                          : null,
                    ),
                  ),
                  const Icon(Icons.zoom_in, color: Colors.white70),
                ]),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        minimumSize: const Size(48, 48)),
                    onPressed: on ? () => svc.switchCamera() : null,
                    icon: const Icon(Icons.cameraswitch_rounded),
                    label: const Text('Kamera wechseln'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: svc.torchOn ? accent : Colors.white,
                        minimumSize: const Size(48, 48)),
                    onPressed:
                        on ? () async => say(await svc.toggleTorch()) : null,
                    icon: Icon(
                        svc.torchOn ? Icons.flash_on_rounded : Icons.flash_off),
                    label: Text(svc.torchOn ? 'Licht aus' : 'Licht an'),
                  ),
                ]),
              ],
            ),
          ),
        );
      },
    ),
  );
}
