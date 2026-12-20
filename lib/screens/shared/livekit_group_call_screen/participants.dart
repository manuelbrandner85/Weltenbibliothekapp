part of '../livekit_group_call_screen.dart';

class _ParticipantGrid extends StatelessWidget {
  final String world;
  final String localName;
  final String? localAvatarUrl;
  final String? localIdentity;
  final List<String> remoteNames;
  final bool micEnabled;
  final bool cameraEnabled;
  final Color accent;
  final lk.VideoTrack? localVideoTrack;
  final Map<String, lk.VideoTrack?> remoteVideoTracks;
  final bool Function(String) remoteMicActive;
  final bool localHandRaised;
  final bool Function(String) remoteHandRaised;
  final String? Function(String) remoteAvatarUrl;
  // 📶 B2: Verbindungs-Qualität-Callback
  final LiveKitParticipantQuality Function(String) qualityFor;
  // 🌌 B3: aktive Sprecher (Identities-Set) für Aura-Glow
  final Set<String> activeSpeakers;
  // 🔦 B11: Spotlight-Callback (identity → für alle pinnen)
  final void Function(String identity)? onSpotlight;
  // 🛡️ Moderation
  final String? roomName;
  final bool isModerator;
  final String moderatorUsername;
  // Bug 3: Kamera-Toggle in Bearbeitung (zeigt Spinner auf lokalem Tile)
  final bool cameraInFlight;

  const _ParticipantGrid({
    required this.world,
    required this.localName,
    required this.localAvatarUrl,
    this.localIdentity,
    required this.remoteNames,
    required this.micEnabled,
    required this.cameraEnabled,
    required this.accent,
    required this.localVideoTrack,
    required this.remoteVideoTracks,
    required this.remoteMicActive,
    required this.localHandRaised,
    required this.remoteHandRaised,
    required this.remoteAvatarUrl,
    required this.qualityFor,
    this.activeSpeakers = const <String>{},
    this.onSpotlight,
    this.roomName,
    this.isModerator = false,
    this.moderatorUsername = '',
    this.cameraInFlight = false,
  });

  /// Map: index → (videoTrack, micActive, handRaised, avatarUrl)
  /// index 0 = local, 1+ = remote
  /// dart2js-Bug-Workaround: Klasse statt Named-Record.
  _TrackInfo _trackInfoFor(int index) {
    if (index == 0) {
      return _TrackInfo(
        video: localVideoTrack,
        mic: micEnabled,
        hand: localHandRaised,
        avatar: localAvatarUrl,
      );
    }
    final identities = remoteVideoTracks.keys.toList();
    final i = index - 1;
    if (i >= identities.length) {
      return const _TrackInfo(
          video: null, mic: false, hand: false, avatar: null);
    }
    final id = identities[i];
    return _TrackInfo(
      video: remoteVideoTracks[id],
      mic: remoteMicActive(id),
      hand: remoteHandRaised(id),
      avatar: remoteAvatarUrl(id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allNames = [localName, ...remoteNames];
    final count = allNames.length;

    if (count == 1) {
      final info = _trackInfoFor(0);
      final id = localIdentity ?? '';
      return Padding(
        padding: const EdgeInsets.all(20),
        child: _ParticipantTile(
          name: allNames[0],
          isLocal: true,
          micEnabled: info.mic,
          world: world,
          accent: accent,
          isSolo: true,
          videoTrack: info.video,
          handRaised: info.hand,
          avatarUrl: info.avatar,
          avatarKey: id.isNotEmpty ? id : allNames[0],
          identity: id,
          isActiveSpeaker: id.isNotEmpty && activeSpeakers.contains(id),
          quality:
              id.isEmpty ? LiveKitParticipantQuality.unknown : qualityFor(id),
          cameraInFlight: cameraInFlight && cameraEnabled && info.video == null,
        ),
      );
    }

    // Responsive Spalten: Tablets duerfen mehr Kacheln pro Reihe zeigen,
    // Telefone bleiben bei max. 2-3 Spalten damit die Kacheln gross genug
    // bleiben (sonst clippen Name + Mic-Badge).
    final int crossCount = context.isTablet
        ? (count <= 2 ? 2 : (count <= 6 ? 3 : 4))
        : (count <= 2 ? 2 : (count <= 4 ? 2 : 3));
    // childAspectRatio: schmalere Bildschirme bekommen hoehere Kacheln
    // (kleinerer Ratio = mehr vertikaler Platz) damit Avatar, Name und
    // Mic-Badge nicht ueberlaufen. Tablets duerfen quadratischer sein.
    final double tileAspect =
        context.isSmallPhone ? 0.74 : (context.isTablet ? 0.92 : 0.85);
    // Identity-Lookup für Quality + Active-Speaker-Check
    final identitiesSorted = remoteVideoTracks.keys.toList();
    final tiles = List.generate(count, (i) {
      final isLocal = i == 0;
      final info = _trackInfoFor(i);
      final id = isLocal
          ? (localIdentity ?? '')
          : (i - 1 < identitiesSorted.length ? identitiesSorted[i - 1] : '');
      final name = allNames[i];
      // 🔦 B11: Long-Press nur für Remote-Teilnehmer (lokaler pinnt sich nicht selbst)
      // Everyone may open it: volume per person is for all.
      final spotlight = (!isLocal && id.isNotEmpty)
          ? () => _showParticipantSheet(
                context,
                name: name,
                identity: id,
                accent: accent,
                onSpotlight: onSpotlight,
                roomName: roomName,
                isModerator: isModerator,
                moderatorUsername: moderatorUsername,
              )
          : null;
      // B3: Identity-Key sorgt für stable Element-Tracking im Grid;
      // TweenAnimationBuilder fadet Tile beim ersten Auftreten sanft ein.
      return TweenAnimationBuilder<double>(
        key: ValueKey('tile-${id.isEmpty ? 'local' : id}'),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
        builder: (_, t, child) => Opacity(
          opacity: t,
          child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
        ),
        child: _ParticipantTile(
          name: name,
          isLocal: isLocal,
          micEnabled: info.mic,
          world: world,
          accent: accent,
          isSolo: false,
          videoTrack: info.video,
          handRaised: info.hand,
          avatarUrl: info.avatar,
          avatarKey: id.isNotEmpty ? id : name,
          identity: id,
          isActiveSpeaker: id.isNotEmpty && activeSpeakers.contains(id),
          quality:
              id.isEmpty ? LiveKitParticipantQuality.unknown : qualityFor(id),
          onLongPress: spotlight,
          cameraInFlight:
              isLocal && cameraInFlight && cameraEnabled && info.video == null,
        ),
      );
    });

    // Bundle 5.3: childAspectRatio explizit + scrollbar wenn mehr als
    // crossCount × 3 Tiles. Vorher: NeverScrollable + shrinkWrap → bei
    // ≥6 Teilnehmern Overflow-Stripes, kein Scroll.
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: GridView.count(
        crossAxisCount: crossCount,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: tileAspect, // responsiv (siehe oben)
        physics: const ClampingScrollPhysics(),
        shrinkWrap: true,
        children: tiles,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PARTICIPANT TILE
// ═══════════════════════════════════════════════════════════════════════════

class _ParticipantTile extends StatefulWidget {
  final String name;
  final bool isLocal;
  final bool micEnabled;
  final String world;
  final Color accent;
  final bool isSolo;
  final lk.VideoTrack? videoTrack;
  final bool handRaised;
  final String? avatarUrl;
  // Who this is (identity, else name): picks the same figure every time.
  final String avatarKey;
  // Server-signed LiveKit identity, '' when unknown. Only this picks the
  // role badge -- never the name, which people choose themselves.
  final String identity;
  // 📶 B2: Verbindungs-Qualität (für farbigen Punkt oben rechts)
  final LiveKitParticipantQuality quality;
  // 🌌 B3: aktiver Sprecher → animierte Aura um's Tile
  final bool isActiveSpeaker;
  // 🔦 B11: Long-Press → Spotlight-Aktion
  final VoidCallback? onLongPress;
  // Bug 3: Kamera-Ladeindikator — true wenn Kamera gerade eingeschaltet wird
  final bool cameraInFlight;

  const _ParticipantTile({
    required this.name,
    required this.isLocal,
    required this.micEnabled,
    required this.world,
    required this.accent,
    required this.isSolo,
    this.videoTrack,
    this.handRaised = false,
    this.avatarUrl,
    this.avatarKey = '',
    this.identity = '',
    this.quality = LiveKitParticipantQuality.unknown,
    this.isActiveSpeaker = false,
    this.onLongPress,
    this.cameraInFlight = false,
  });

  @override
  State<_ParticipantTile> createState() => _ParticipantTileState();
}

class _ParticipantTileState extends State<_ParticipantTile>
    with SingleTickerProviderStateMixin {
  /// Statue figure asset, number from the call service (read here so the
  /// tile needs no extra plumbing; the service rebuilds the grid on changes).
  /// Without a shared number a neutral figure is picked.
  String _figureAsset(BuildContext context) {
    int? n;
    try {
      n = ProviderScope.containerOf(context, listen: false)
          .read(livekitCallServiceProvider)
          .figureOf(widget.avatarKey);
    } catch (_) {}
    return n != null
        ? wbCallFigureAsset(widget.world, n)
        : wbCallAvatarAsset(widget.world, widget.avatarKey);
  }

  /// Picture this person shows instead of the profile picture.
  String? get _shownPicture {
    try {
      return ProviderScope.containerOf(context, listen: false)
          .read(livekitCallServiceProvider)
          .pictureOf(widget.identity)
          ?.url;
    } catch (_) {
      return null;
    }
  }

  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    if (widget.micEnabled || widget.isActiveSpeaker) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _ParticipantTile old) {
    super.didUpdateWidget(old);
    // 🌌 Bundle 3: Animation läuft wenn micEnabled ODER isActiveSpeaker
    // (Aura-Glow nutzt _pulseAnim auch).
    final shouldAnimate = widget.micEnabled || widget.isActiveSpeaker;
    if (shouldAnimate && !_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    } else if (!shouldAnimate && _pulseCtrl.isAnimating) {
      // Bundle 5.9: animateTo(0) macht 1-Frame-Animation, flackert bei
      // schnellem Mic-Toggle. Sofort auf 0 setzen via .value.
      _pulseCtrl.stop();
      _pulseCtrl.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _initials(widget.name);
    final avatarSize = widget.isSolo ? 110.0 : 64.0;
    final fontSize = widget.isSolo ? 40.0 : 24.0;
    final isMaterie = widget.world == 'materie';
    final shown = _shownPicture;
    // A shown picture fills the tile like a video does.
    final hasVideo = widget.videoTrack != null || shown != null;

    Widget tileBody = _buildTileBody(
        context, initials, avatarSize, fontSize, isMaterie, hasVideo, shown);

    // Bug 3: spinner overlay while local camera is turning on (no video yet)
    if (widget.isLocal && widget.cameraInFlight && !hasVideo) {
      tileBody = Stack(
        fit: StackFit.expand,
        children: [
          tileBody,
          const ColoredBox(
            color: Color(0x66000000),
            child: WBLoading(),
          ),
        ],
      );
    }

    // 📶 B2: Quality-Punkt overlay oben rechts auf das Tile
    final tileWithQuality = Stack(
      children: [
        tileBody,
        if (widget.quality != LiveKitParticipantQuality.unknown)
          Positioned(
            top: 8,
            right: 8,
            child: _QualityDot(quality: widget.quality),
          ),
      ],
    );

    // 🌌 F1-Fix: Aura als separates Stack-Overlay HINTER dem Tile zeichnen,
    // sodass die 60fps-Animation NICHT den Video-Subtree neu rendert (Flicker-Fix).
    // Das Tile selbst ist in RepaintBoundary isoliert.
    final isolatedTile = RepaintBoundary(child: tileWithQuality);

    // Always same Stack tree -> VideoTrackRenderer stays mounted when
    // isActiveSpeaker changes (prevents blank-frame flicker on speaking start).
    final c1 = liveColors(widget.world).first;
    final c2 = liveColors(widget.world).last;
    final result = Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedOpacity(
                opacity: widget.isActiveSpeaker ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: AnimatedBuilder(
                  animation: _pulseAnim,
                  builder: (_, __) {
                    final t = _pulseAnim.value;
                    final auraColor = Color.lerp(c1, c2, t) ?? widget.accent;
                    return DecoratedBox(
                      decoration: WBBoxDecoration(
                        borderRadius:
                            BorderRadius.circular(WbDesign.radiusCard + 4),
                        boxShadow: [
                          BoxShadow(
                            color: auraColor.withValues(alpha: 0.55),
                            blurRadius: 16 + (t * 8),
                            spreadRadius: 2 + (t * 2),
                          ),
                          BoxShadow(
                            color: auraColor.withValues(alpha: 0.18),
                            blurRadius: 32 + (t * 16),
                            spreadRadius: 6 + (t * 4),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        isolatedTile,
      ],
    );

    // 🔦 B11: Long-Press wrappen wenn Callback vorhanden
    if (widget.onLongPress != null) {
      return GestureDetector(onLongPress: widget.onLongPress, child: result);
    }
    return result;
  }

  Widget _buildTileBody(
      BuildContext context,
      String initials,
      double avatarSize,
      double fontSize,
      bool isMaterie,
      bool hasVideo,
      String? shown) {
    // B1 Glassmorphism: ClipRRect + BackdropFilter für echten Glaseffekt
    // (nur ohne Video — Video füllt sowieso die ganze Tile).
    final inner = Container(
      decoration: WBBoxDecoration(
        gradient: hasVideo
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  WbDesign.surface(widget.world).withValues(alpha: 0.55),
                  WbDesign.surface(widget.world).withValues(alpha: 0.32),
                ],
              ),
        borderRadius: BorderRadius.circular(WbDesign.radiusCard),
        border: Border.all(
          color: widget.micEnabled
              ? widget.accent.withValues(alpha: 0.40)
              : WbDesign.borderSubtle,
          width: widget.micEnabled ? 1.5 : 1,
        ),
        boxShadow: widget.micEnabled
            ? [
                BoxShadow(
                  color: widget.accent.withValues(alpha: 0.10),
                  blurRadius: 12,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: hasVideo
          ? _buildVideoView(shown)
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Avatar mit Sprech-Glow — welt-spezifisch (B2: kein Scale-Puls mehr,
                // stattdessen Waveform-Balken unter dem Avatar)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Welt-spezifischer Glow-Ring (Hexagon für Materie, mehrlagiger Halo für Energie)
                    if (widget.micEnabled)
                      isMaterie
                          ? CustomPaint(
                              size: Size(avatarSize + 24, avatarSize + 24),
                              painter: _MaterieAvatarGlow(widget.accent),
                            )
                          : SizedBox(
                              width: avatarSize + 28,
                              height: avatarSize + 28,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Doppelter Halo für Energie-Aura-Effekt
                                  Container(
                                    width: avatarSize + 24,
                                    height: avatarSize + 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: widget.accent
                                              .withValues(alpha: 0.45),
                                          blurRadius: 24,
                                          spreadRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: avatarSize + 12,
                                    height: avatarSize + 12,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: widget.accent
                                              .withValues(alpha: 0.30),
                                          blurRadius: 12,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    // Avatar — Profilbild bevorzugt, Initialen als Fallback
                    Container(
                      width: avatarSize,
                      height: avatarSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: WbDesign.hero(widget.world),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: (widget.avatarUrl != null &&
                              widget.avatarUrl!.isNotEmpty)
                          // PERF-FIX (#3): Avatar im Call cachen.
                          ? WbCachedImage(
                              widget.avatarUrl!,
                              fit: BoxFit.cover,
                              width: avatarSize,
                              height: avatarSize,
                              errorWidget: Center(
                                child: Text(
                                  initials,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: fontSize,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            )
                          // Kein Profilbild: eine von zwoelf fotografierten
                          // Statuen der Welt, fest je Person. Beim Sprechen
                          // wird sie heller, der Lichtring kommt von aussen.
                          : AnimatedOpacity(
                              duration: const Duration(milliseconds: 250),
                              opacity: widget.isActiveSpeaker ? 1 : 0.82,
                              child: WBRemotePicture(
                                _figureAsset(context),
                                width: avatarSize,
                                height: avatarSize,
                                fallback: Center(
                                  child: Text(
                                    initials,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: fontSize,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                    // Hand-Raised-Badge oben rechts
                    if (widget.handRaised)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFB300),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x66FFB300),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text('✋', style: TextStyle(fontSize: 14)),
                          ),
                        ),
                      ),
                  ],
                ),
                // B2: Audio-Waveform unter dem Avatar (3 Balken, animiert wenn Sprecher aktiv)
                if (widget.isActiveSpeaker)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _AudioWaveform(
                      color: widget.accent,
                      animation: _pulseAnim,
                      height: widget.isSolo ? 18 : 12,
                    ),
                  ),
                const SizedBox(height: 10),
                // Name
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          () {
                            final n = widget.name.trim();
                            if (widget.isLocal) {
                              return n.isEmpty ? 'Du' : '$n (Du)';
                            }
                            return n.isEmpty ? 'Mitglied' : n;
                          }(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: widget.isSolo ? 16 : 12,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      WbUserRoleBadge(
                        identity: widget.identity,
                        size: widget.isSolo
                            ? WbRoleBadgeSize.compact
                            : WbRoleBadgeSize.icon,
                        iconSize: 18,
                        padding: const EdgeInsets.only(left: 5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                // Mic-Status Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: WBBoxDecoration(
                    color: widget.micEnabled
                        ? widget.accent.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(WbDesign.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        widget.micEnabled
                            ? Icons.mic_rounded
                            : Icons.mic_off_rounded,
                        size: 11,
                        color: widget.micEnabled
                            ? widget.accent
                            : WbDesign.textTertiary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        widget.micEnabled ? 'Mikrofon an' : 'Stummgeschaltet',
                        style: TextStyle(
                          color: widget.micEnabled
                              ? widget.accent
                              : WbDesign.textTertiary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );

    if (hasVideo) return inner;
    // B1: Glassmorphism — Avatar-Tile mit BackdropFilter.blur (10sigma)
    return ClipRRect(
      borderRadius: BorderRadius.circular(WbDesign.radiusCard),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: inner,
      ),
    );
  }

  /// Video-View Layout -- cinema-style with vignette, accent ring, DU badge.
  Widget _buildVideoView(String? shown) {
    final nameLabel = () {
      final n = widget.name.trim();
      if (widget.isLocal) return n.isEmpty ? 'Du' : '$n (Du)';
      return n.isEmpty ? 'Mitglied' : n;
    }();

    return ClipRRect(
      borderRadius: BorderRadius.circular(WbDesign.radiusCard),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video track isolated from surrounding repaints.
          RepaintBoundary(
            child: shown != null
                ? WbCachedImage(shown, fit: BoxFit.cover)
                : lk.VideoTrackRenderer(
                    widget.videoTrack!,
                    fit: lk.VideoViewFit.cover,
                    mirrorMode: widget.isLocal
                        ? lk.VideoViewMirrorMode.mirror
                        : lk.VideoViewMirrorMode.off,
                  ),
          ),
          // Cinematic vignette (dark corners, film-like depth).
          IgnorePointer(
            child: DecoratedBox(
              decoration: WBBoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.0,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.22),
                  ],
                ),
              ),
            ),
          ),
          // Speaking: animated accent border ring.
          if (widget.isActiveSpeaker)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _pulseAnim,
                    builder: (_, __) => DecoratedBox(
                      decoration: WBBoxDecoration(
                        borderRadius:
                            BorderRadius.circular(WbDesign.radiusCard),
                        border: Border.all(
                          color: widget.accent.withValues(
                            alpha: 0.55 + (_pulseAnim.value - 0.95) * 4,
                          ),
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Top-left: LOCAL badge when camera is own stream.
          if (widget.isLocal)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: WBBoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'DU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
          // Bottom gradient + name + mic badge.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 8),
              decoration: WBBoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.80),
                  ],
                ),
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.micEnabled
                          ? widget.accent.withValues(alpha: 0.25)
                          : Colors.white.withValues(alpha: 0.10),
                    ),
                    child: Icon(
                      widget.micEnabled
                          ? Icons.mic_rounded
                          : Icons.mic_off_rounded,
                      size: 12,
                      color: widget.micEnabled ? widget.accent : Colors.white54,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      nameLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        shadows: [
                          Shadow(color: Colors.black54, blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
                  WbUserRoleBadge(
                    identity: widget.identity,
                    size: widget.isSolo
                        ? WbRoleBadgeSize.compact
                        : WbRoleBadgeSize.icon,
                    iconSize: 18,
                    padding: const EdgeInsets.only(left: 4),
                  ),
                  if (widget.handRaised)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Text('✋', style: TextStyle(fontSize: 14)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// CONTROL BAR
// ═══════════════════════════════════════════════════════════════════════════

/// Ring around somebody who is speaking.
List<Color> liveColors(String world) => switch (world) {
      'materie' => const [Color(0xFFE53935), Color(0xFF2979FF)],
      'energie' => const [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
      _ => [WbDesign.accent(world), WbDesign.surface(world)],
    };
