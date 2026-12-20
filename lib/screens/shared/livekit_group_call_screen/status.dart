part of '../livekit_group_call_screen.dart';

class _StatusView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final bool showSpinner;
  final bool showRetry;
  final VoidCallback? onRetry;

  const _StatusView({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    this.showSpinner = false,
    this.showRetry = false,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon-Kreis
            Container(
              width: 88,
              height: 88,
              decoration: WBCoinDecoration(accent),
              child: Icon(icon, color: WBCoinDecoration.ink, size: 40),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: WbDesign.textTertiary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            if (showSpinner) ...[
              const SizedBox(height: 28),
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(accent),
                ),
              ),
            ],
            if (showRetry && onRetry != null) ...[
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'Erneut versuchen',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(180, 48),
                  shape: WBSlabShape(
                    borderRadius: BorderRadius.circular(WbDesign.radiusMedium),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PULSING DOT
// ═══════════════════════════════════════════════════════════════════════════

class _PulsingDot extends StatefulWidget {
  final Color color;
  final bool pulse;

  const _PulsingDot({required this.color, required this.pulse});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _anim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    if (widget.pulse) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant _PulsingDot old) {
    super.didUpdateWidget(old);
    if (widget.pulse && !_ctrl.isAnimating) _ctrl.repeat();
    if (!widget.pulse && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.reset();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 16,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.pulse)
            AnimatedBuilder(
              animation: _anim,
              builder: (_, __) => Container(
                width: 16 * (0.5 + _anim.value),
                height: 16 * (0.5 + _anim.value),
                decoration: BoxDecoration(
                  color:
                      widget.color.withValues(alpha: 0.35 * (1 - _anim.value)),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: widget.color,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// AUDIO WAVEFORM — 3 animierte Balken (Telegram-Stil) für aktiven Sprecher
// ═══════════════════════════════════════════════════════════════════════════

class _AudioWaveform extends StatelessWidget {
  final Color color;
  final Animation<double> animation;
  final double height;

  const _AudioWaveform({
    required this.color,
    required this.animation,
    this.height = 14,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: AnimatedBuilder(
        animation: animation,
        builder: (_, __) {
          // Phasen-versetzte Werte 0..1 für 3 Balken
          final t = animation.value; // 0.95..1.05 → normalisiere
          final n = ((t - 0.95) / 0.10).clamp(0.0, 1.0); // 0..1
          final h0 = 0.35 + 0.65 * (math.sin(n * math.pi * 2) * 0.5 + 0.5);
          final h1 =
              0.35 + 0.65 * (math.sin(n * math.pi * 2 + 2.1) * 0.5 + 0.5);
          final h2 =
              0.35 + 0.65 * (math.sin(n * math.pi * 2 + 4.2) * 0.5 + 0.5);
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _bar(h0),
              const SizedBox(width: 3),
              _bar(h1),
              const SizedBox(width: 3),
              _bar(h2),
            ],
          );
        },
      ),
    );
  }

  Widget _bar(double heightFactor) {
    return Container(
      width: 3.5,
      height: height * heightFactor,
      decoration: WBBoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// MATERIE AVATAR GLOW — Hexagon-Outline mit Glow
// ═══════════════════════════════════════════════════════════════════════════

class _MaterieAvatarGlow extends CustomPainter {
  final Color accent;

  _MaterieAvatarGlow(this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Hexagon-Pfad
    final path = Path();
    for (int i = 0; i < 6; i++) {
      // -π/2 damit ein Eck oben ist
      final angle = -math.pi / 2 + math.pi / 3 * i;
      final px = center.dx + radius * math.cos(angle);
      final py = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    path.close();

    // Outer Glow
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = accent.withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawPath(path, glowPaint);

    // Crisp Outline
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = accent.withValues(alpha: 0.85);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _MaterieAvatarGlow old) => old.accent != accent;
}

/// 📶 Bundle 2: kleiner farbiger Punkt am Tile (oben rechts) der die
/// Verbindungs-Qualität des Teilnehmers anzeigt — wie bei Discord.
class _QualityDot extends StatelessWidget {
  final LiveKitParticipantQuality quality;
  const _QualityDot({required this.quality});

  Color get _color {
    switch (quality) {
      case LiveKitParticipantQuality.excellent:
        return const Color(0xFF4CAF50); // grün
      case LiveKitParticipantQuality.good:
        return const Color(0xFF8BC34A); // hellgrün
      case LiveKitParticipantQuality.poor:
        return const Color(0xFFFF9800); // orange
      case LiveKitParticipantQuality.lost:
        return const Color(0xFFFF1744); // rot
      case LiveKitParticipantQuality.unknown:
        return Colors.grey;
    }
  }

  String get _tooltip {
    switch (quality) {
      case LiveKitParticipantQuality.excellent:
        return 'Verbindung: ausgezeichnet';
      case LiveKitParticipantQuality.good:
        return 'Verbindung: gut';
      case LiveKitParticipantQuality.poor:
        return 'Verbindung: schlecht';
      case LiveKitParticipantQuality.lost:
        return 'Verbindung verloren';
      case LiveKitParticipantQuality.unknown:
        return 'Verbindung: unbekannt';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: _tooltip,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: _color,
          shape: BoxShape.circle,
          border:
              Border.all(color: Colors.black.withValues(alpha: 0.6), width: 1),
          boxShadow: [
            BoxShadow(
              color: _color.withValues(alpha: 0.6),
              blurRadius: 4,
              spreadRadius: 0.5,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// 🔁 BUNDLE 6: SPEAKER VIEW LAYOUT
// Aktiver/gepinnter Sprecher GROSS oben, andere als kleiner Strip unten.
// ═══════════════════════════════════════════════════════════════════════════

// 🔦 B11: Spotlight-Bottom-Sheet — zeigt "Für alle pinnen" Option
void _showParticipantSheet(
  BuildContext context, {
  required String name,
  required String identity,
  required Color accent,
  void Function(String identity)? onSpotlight,
  String? roomName,
  bool isModerator = false,
  String moderatorUsername = '',
}) {
  Future<void> runModeration(
      LiveKitModerationAction action, String label) async {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(SnackBar(
      content: Text('$label …'),
      duration: const Duration(seconds: 2),
      backgroundColor: const Color(0xFF1A1428),
    ));
    final res = await LiveKitModerationService.moderate(
      roomName: roomName ?? '',
      identity: identity,
      action: action,
      adminUsername: moderatorUsername,
    );
    messenger.showSnackBar(SnackBar(
      content:
          Text(res.ok ? '✅ $label erfolgreich' : '❌ ${res.error ?? 'Fehler'}'),
      backgroundColor: res.ok ? Colors.green.shade800 : Colors.red.shade800,
    ));
  }

  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF0D0D1A),
    shape: const WBSlabShape(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    isScrollControlled: true,
    builder: (_) => SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        )),
                  ),
                  WbUserRoleBadge(
                    identity: identity,
                    padding: const EdgeInsets.only(left: 6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Volume of this voice, only on this phone.
            _VolumeRow(identity: identity, accent: accent),
            // Leading actions, checked again by the worker.
            _LeadActions(
              name: name,
              identity: identity,
              // Admins and moderators keep their own buttons below.
              withModeration:
                  !(isModerator && roomName != null && roomName.isNotEmpty),
            ),
            if (onSpotlight != null)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: accent.withValues(alpha: 0.15),
                  child: Icon(Icons.push_pin_rounded, color: accent),
                ),
                title: const Text(
                  'Für alle pinnen',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Wird für alle Teilnehmer hervorgehoben',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onSpotlight(identity);
                },
              ),
            if (isModerator && roomName != null && roomName.isNotEmpty) ...[
              const Divider(color: Colors.white12, height: 1),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0x33FF8A00),
                  child: Icon(Icons.mic_off_rounded, color: Color(0xFFFF8A00)),
                ),
                title: const Text(
                  'Mikrofon stummschalten',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Das Mikrofon wird für alle ausgeschaltet',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
                ),
                onTap: () => runModeration(
                    LiveKitModerationAction.mute, 'Stummgeschaltet'),
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0x3300C896),
                  child: Icon(Icons.mic_rounded, color: Color(0xFF00C896)),
                ),
                title: const Text(
                  'Stummschaltung aufheben',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Die Person schaltet ihr Mikrofon selbst wieder ein',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
                ),
                onTap: () =>
                    runModeration(LiveKitModerationAction.unmute, 'Aufgehoben'),
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0x33E53935),
                  child: Icon(Icons.person_remove_rounded,
                      color: Color(0xFFE53935)),
                ),
                title: const Text(
                  'Aus Raum entfernen',
                  style: TextStyle(
                      color: Color(0xFFE53935), fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Die Person verlässt das Gespräch',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
                ),
                onTap: () =>
                    runModeration(LiveKitModerationAction.kick, 'Entfernt'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _SpeakerView extends StatelessWidget {
  final String world;
  final String localName;
  final String? localAvatarUrl;
  final String? localIdentity;
  final List<String> remoteNames;
  final bool micEnabled;
  final Color accent;
  final lk.VideoTrack? localVideoTrack;
  final Map<String, lk.VideoTrack?> remoteVideoTracks;
  final bool Function(String) remoteMicActive;
  final bool localHandRaised;
  final bool Function(String) remoteHandRaised;
  final String? Function(String) remoteAvatarUrl;
  final Set<String> activeSpeakers;
  final LiveKitParticipantQuality Function(String) qualityFor;
  final String? pinnedIdentity;
  // 🔦 B11: Spotlight-Callback
  final void Function(String identity)? onSpotlight;
  // 🛡️ Moderation
  final String? roomName;
  final bool isModerator;
  final String moderatorUsername;

  const _SpeakerView({
    required this.world,
    required this.localName,
    required this.localAvatarUrl,
    required this.localIdentity,
    required this.remoteNames,
    required this.micEnabled,
    required this.accent,
    required this.localVideoTrack,
    required this.remoteVideoTracks,
    required this.remoteMicActive,
    required this.localHandRaised,
    required this.remoteHandRaised,
    required this.remoteAvatarUrl,
    required this.activeSpeakers,
    required this.qualityFor,
    required this.pinnedIdentity,
    this.onSpotlight,
    this.roomName,
    this.isModerator = false,
    this.moderatorUsername = '',
  });

  @override
  Widget build(BuildContext context) {
    final remoteIds = remoteVideoTracks.keys.toList();
    String mainId = pinnedIdentity ?? '';
    bool mainIsLocal = mainId == (localIdentity ?? '');
    if (mainId.isEmpty || (!mainIsLocal && !remoteIds.contains(mainId))) {
      if (remoteIds.isNotEmpty) {
        mainId = remoteIds.first;
        mainIsLocal = false;
      } else {
        mainId = localIdentity ?? '';
        mainIsLocal = true;
      }
    }

    final stripIds = <_StripEntry>[];
    if (!mainIsLocal && (localIdentity?.isNotEmpty ?? false)) {
      stripIds.add(_StripEntry(id: localIdentity!, local: true));
    }
    for (final id in remoteIds) {
      if (id != mainId) stripIds.add(_StripEntry(id: id, local: false));
    }

    String mainName;
    bool mainMic;
    bool mainHand;
    String? mainAvatar;
    lk.VideoTrack? mainVideo;
    if (mainIsLocal) {
      mainName = localName;
      mainMic = micEnabled;
      mainHand = localHandRaised;
      mainAvatar = localAvatarUrl;
      mainVideo = localVideoTrack;
    } else {
      final idx = remoteIds.indexOf(mainId);
      mainName =
          (idx >= 0 && idx < remoteNames.length) ? remoteNames[idx] : mainId;
      mainMic = remoteMicActive(mainId);
      mainHand = remoteHandRaised(mainId);
      mainAvatar = remoteAvatarUrl(mainId);
      mainVideo = remoteVideoTracks[mainId];
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        children: [
          Expanded(
            flex: 3,
            child: _ParticipantTile(
              name: mainName,
              isLocal: mainIsLocal,
              micEnabled: mainMic,
              world: world,
              accent: accent,
              isSolo: true,
              videoTrack: mainVideo,
              handRaised: mainHand,
              avatarUrl: mainAvatar,
              avatarKey: mainId.isNotEmpty ? mainId : mainName,
              identity: mainId,
              isActiveSpeaker:
                  mainId.isNotEmpty && activeSpeakers.contains(mainId),
              quality: mainId.isEmpty
                  ? LiveKitParticipantQuality.unknown
                  : qualityFor(mainId),
            ),
          ),
          if (stripIds.isNotEmpty) const SizedBox(height: 10),
          if (stripIds.isNotEmpty)
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: stripIds.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final entry = stripIds[i];
                  final id = entry.id;
                  final isLocal = entry.local;
                  String name;
                  bool mic;
                  bool hand;
                  String? avatar;
                  lk.VideoTrack? video;
                  if (isLocal) {
                    name = localName;
                    mic = micEnabled;
                    hand = localHandRaised;
                    avatar = localAvatarUrl;
                    video = localVideoTrack;
                  } else {
                    final idx = remoteIds.indexOf(id);
                    name = (idx >= 0 && idx < remoteNames.length)
                        ? remoteNames[idx]
                        : id;
                    mic = remoteMicActive(id);
                    hand = remoteHandRaised(id);
                    avatar = remoteAvatarUrl(id);
                    video = remoteVideoTracks[id];
                  }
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
                  return SizedBox(
                    width: 95,
                    child: _ParticipantTile(
                      name: name,
                      isLocal: isLocal,
                      micEnabled: mic,
                      world: world,
                      accent: accent,
                      isSolo: false,
                      videoTrack: video,
                      handRaised: hand,
                      avatarUrl: avatar,
                      avatarKey: id.isNotEmpty ? id : name,
                      identity: id,
                      isActiveSpeaker:
                          id.isNotEmpty && activeSpeakers.contains(id),
                      quality: id.isEmpty
                          ? LiveKitParticipantQuality.unknown
                          : qualityFor(id),
                      onLongPress: spotlight,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Slider for how loud one person sounds on this phone (0 to 200 %).
class _VolumeRow extends ConsumerWidget {
  const _VolumeRow({required this.identity, required this.accent});

  final String identity;
  final Color accent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final svc = ref.watch(livekitCallProvider);
    final v = svc.remoteVolumeOf(identity);
    return Row(
      children: [
        Icon(v <= 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded,
            color: Colors.white70, size: 20),
        Expanded(
          child: Slider(
            value: v.clamp(0.0, 2.0).toDouble(),
            max: 2,
            divisions: 8,
            activeColor: accent,
            label: '${(v * 100).round()} %',
            semanticFormatterCallback: (x) =>
                'Lautstärke ${(x * 100).round()} Prozent',
            onChanged: (x) => svc.setRemoteVolume(identity, x),
          ),
        ),
        SizedBox(
          width: 52,
          child: Text('${(v * 100).round()} %',
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
        ),
      ],
    );
  }
}

/// Own team role as far as it counts in this live: everywhere in the lives
/// of the worlds, in a private room only for the main admin.
String? _liveTeamRole() {
  final me = MyRole.instance;
  if (!me.isTeam) return null;
  return !LiveToolsService.instance.isPrivate || me.isRoot ? me.role : null;
}

/// The card of a person in the live.
void _showLiveModeration(BuildContext context, ModerationPerson person) {
  final tools = LiveToolsService.instance;
  final messenger = ScaffoldMessenger.of(context);
  Future<void> run(LeadAction a, String done) async {
    if (a == LeadAction.kick &&
        await showLeadConfirm(context, person.name, a) == null) {
      return;
    }
    final problem = await tools.lead(a, person.identity);
    messenger.showSnackBar(SnackBar(
      content: Text(problem ?? done),
      behavior: SnackBarBehavior.floating,
    ));
  }

  final role = _liveTeamRole();
  showPersonModeration(
    context,
    role: role,
    person: person,
    mayBlock: role != null,
    actions: [
      ModerationAction(
          icon: Icons.record_voice_over_rounded,
          title: 'Du bist dran',
          run: () => run(LeadAction.turn, '${person.name} ist jetzt dran.')),
      ModerationAction(
          icon: Icons.mic_off_rounded,
          title: 'Stummschalten',
          run: () =>
              run(LeadAction.mute, '${person.name} ist stummgeschaltet.')),
      ModerationAction(
          icon: Icons.mic_rounded,
          title: 'Stummschaltung aufheben',
          run: () =>
              run(LeadAction.unmute, '${person.name} darf wieder sprechen.')),
      ModerationAction(
          icon: Icons.person_remove_rounded,
          title: 'Aus dem Live entfernen',
          danger: true,
          run: () => run(LeadAction.kick, '${person.name} wurde entfernt.')),
    ],
  );
}

/// "Your turn", mute, remove and report for whoever leads the live.
class _LeadActions extends StatelessWidget {
  const _LeadActions({
    required this.name,
    required this.identity,
    required this.withModeration,
  });

  final String name;
  final String identity;
  final bool withModeration;

  @override
  Widget build(BuildContext context) {
    final tools = LiveToolsService.instance;
    if (!tools.canLead) return const SizedBox.shrink();
    final pic = ProviderScope.containerOf(context, listen: false)
        .read(livekitCallServiceProvider)
        .pictureOf(identity);
    const gold = Color(0xFFEBBE3A);
    Future<void> run(LeadAction a, String done) async {
      final messenger = ScaffoldMessenger.of(context);
      var reason = '';
      if (a == LeadAction.kick || a == LeadAction.report) {
        final r = await showLeadConfirm(context, name, a);
        if (r == null) return;
        reason = r;
      }
      if (context.mounted) Navigator.pop(context);
      final err = await tools.lead(a, identity, reason: reason);
      messenger.showSnackBar(SnackBar(
        content: Text(err ?? done),
        behavior: SnackBarBehavior.floating,
      ));
    }

    Widget tile(IconData icon, String title, VoidCallback onTap) => ListTile(
          dense: true,
          leading: Icon(icon, color: gold),
          title: Text(title,
              style: const TextStyle(color: Colors.white, fontSize: 15)),
          onTap: onTap,
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(color: Colors.white12, height: 1),
        if (tools.canShrinkPictures && pic != null)
          pic.small
              ? tile(Icons.zoom_in, 'Bild groß zeigen',
                  () => run(LeadAction.pictureBig, 'Das Bild ist wieder groß.'))
              : tile(Icons.zoom_out, 'Bild klein machen',
                  () => run(LeadAction.pictureSmall, 'Das Bild ist klein.')),
        tile(Icons.record_voice_over_rounded, 'Du bist dran',
            () => run(LeadAction.turn, '$name ist jetzt dran.')),
        if (withModeration) ...[
          tile(Icons.mic_off_rounded, 'Stummschalten',
              () => run(LeadAction.mute, '$name ist stummgeschaltet.')),
          tile(Icons.mic_rounded, 'Stummschaltung aufheben',
              () => run(LeadAction.unmute, '$name darf wieder sprechen.')),
          tile(Icons.person_remove_rounded, 'Aus dem Live entfernen',
              () => run(LeadAction.kick, '$name wurde entfernt.')),
        ],
        if (_liveTeamRole() != null)
          tile(Icons.shield_rounded, 'Person sperren', () {
            final host = Navigator.of(context).context;
            Navigator.pop(context);
            _showLiveModeration(
                host, ModerationPerson(identity: identity, name: name));
          }),
        tile(Icons.flag_outlined, 'Melden',
            () => run(LeadAction.report, 'Danke, die Meldung ist angekommen.')),
        const Divider(color: Colors.white12, height: 1),
      ],
    );
  }
}
