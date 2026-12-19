import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

import '../../providers/livekit_call_provider.dart';
import '../../services/calls/call_controller.dart';
import '../../services/calls/call_ringer.dart';
import '../../services/calls/call_session.dart';
import '../../services/calls/livekit_call_media.dart';
import '../../services/livekit_call_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/livekit_mini_bar.dart';
import '../../widgets/wb/wb_role_badge.dart';
import 'call_people_sheet.dart';

/// The photo behind every call.
const String callBackdrop = 'assets/images/anruf/raum.jpg';

/// "02:05" / "1:02:05".
String callClock(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

/// The line under the name.
String callStatusText(CallSession s, DateTime now) {
  switch (s.phase) {
    case CallPhase.starting:
      return 'Anruf wird aufgebaut …';
    case CallPhase.ringing:
      return 'Klingelt …';
    case CallPhase.connecting:
      return 'Verbinde …';
    case CallPhase.talking:
      final since = s.talkingSince;
      return since == null ? 'Verbunden' : callClock(now.difference(since));
    case CallPhase.ended:
      return s.endText;
  }
}

/// One person on the screen of a group or video call.
class CallTileData {
  final String name;

  /// Profile id or LiveKit identity, only for the role badge.
  final String? userId;
  final String? avatar;
  final lk.VideoTrack? video;
  final bool speaking;

  /// "Klingelt …" for people who were called but are not in yet.
  final String? note;
  const CallTileData({
    required this.name,
    this.userId,
    this.avatar,
    this.video,
    this.speaking = false,
    this.note,
  });
}

/// Everything the call screen shows. Pure data, so previews and tests can
/// draw the screen without a call.
class CallStageData {
  final String title;

  /// Profile id of the one other person in a two-person call, for the
  /// role badge under the name.
  final String? peerId;
  final String? avatar;
  final String status;
  final CallPhase phase;
  final bool video;
  final bool micOn;
  final bool speakerOn;
  final bool cameraOn;
  final bool canAdd;
  final List<CallTileData> tiles;
  final lk.VideoTrack? localVideo;
  const CallStageData({
    required this.title,
    required this.status,
    required this.phase,
    this.peerId,
    this.avatar,
    this.video = false,
    this.micOn = true,
    this.speakerOn = false,
    this.cameraOn = false,
    this.canAdd = true,
    this.tiles = const [],
    this.localVideo,
  });

  bool get ended => phase == CallPhase.ended;
  bool get waiting => phase == CallPhase.starting || phase == CallPhase.ringing;
}

/// Opens, runs and shows one call.
class CallScreen extends ConsumerStatefulWidget {
  const CallScreen({super.key, required this.request});
  final CallRequest request;

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  CallSession? _session;
  Timer? _clock;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    LiveKitScreenVisibility.instance.setVisible(true);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _session?.phase == CallPhase.talking) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  Future<void> _begin() async {
    final ctl = CallController.instance;
    final req = widget.request;
    if (req.resume) {
      final s = ctl.current;
      if (s == null || s.phase == CallPhase.ended) {
        if (mounted) Navigator.of(context).maybePop();
        return;
      }
      _attach(s);
      return;
    }
    if (ctl.current != null && ctl.current!.phase != CallPhase.ended) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Du bist schon in einem Anruf. Lege zuerst auf.')));
      Navigator.of(context).maybePop();
      return;
    }
    final me = ctl.me;
    if (me == null) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Bitte warte kurz, bis die App verbunden ist.')));
      Navigator.of(context).maybePop();
      return;
    }
    final storage = StorageService();
    final mp = storage.getMaterieProfile();
    final ep = storage.getEnergieProfile();
    final name = (mp?.username ?? ep?.username ?? '').trim();
    final myAvatar = mp?.avatarUrl ?? ep?.avatarUrl;
    final svc = ref.read(livekitCallServiceProvider);
    if (svc.isConnected && svc.world != callWorld) {
      await svc.leaveRoom();
    }
    final s = CallSession(
      api: ctl.api,
      media: LiveKitCallMedia(svc),
      me: me,
      myName: name.isEmpty ? 'Mitglied' : name,
      myAvatar: myAvatar,
    );
    ctl.current = s;
    _attach(s);
    unawaited(CallController.askForRingingScreen());
    if (req.incomingCallId != null) {
      await s.answerIncoming(req.incomingCallId!,
          video: req.video, peerName: req.peerName, peerAvatar: req.peerAvatar);
    } else {
      await s.startOutgoing(req.targets, video: req.video);
    }
  }

  void _attach(CallSession s) {
    _session = s;
    s.addListener(_onSession);
    if (mounted) setState(() {});
  }

  void _onSession() {
    final s = _session;
    if (!mounted || s == null) return;
    setState(() {});
    final id = s.call?.id;
    if (s.phase == CallPhase.talking && id != null) {
      unawaited(CallRinger.connected(id));
    }
    if (s.phase == CallPhase.ended && !_closing) {
      _closing = true;
      if (id != null) unawaited(CallRinger.ended(id));
      HapticFeedback.mediumImpact();
      Timer(const Duration(milliseconds: 1600), () {
        if (CallController.instance.current == s) {
          CallController.instance.current = null;
        }
        s.dispose();
        if (mounted) Navigator.of(context).maybePop();
      });
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _session?.removeListener(_onSession);
    LiveKitScreenVisibility.instance.setVisible(false);
    super.dispose();
  }

  Future<void> _addPeople() async {
    final s = _session;
    if (s == null) return;
    final skip = {s.me, ...s.others.map((m) => m.id)};
    final picked = await showCallPeopleSheet(context,
        title: 'Person hinzufügen', exclude: skip);
    if (picked == null || picked.isEmpty) return;
    final msg = await s.addPeople(picked);
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
        content: Text(msg ??
            (picked.length == 1
                ? '${picked.first.name} wird angerufen …'
                : '${picked.length} Personen werden angerufen …'))));
  }

  CallStageData _data(CallSession s, LiveKitCallService svc) {
    final others = s.others;
    final byId = {for (final m in others) m.id: m};
    final tiles = <CallTileData>[];
    final tracks = svc.remoteVideoTracks;
    final names = svc.remoteParticipantNames;
    var i = 0;
    for (final identity in tracks.keys) {
      final id =
          identity.startsWith('anon-') ? identity.substring(5) : identity;
      final m = byId[id];
      tiles.add(CallTileData(
        name: m?.name ?? (i < names.length ? names[i] : 'Mitglied'),
        userId: identity,
        avatar: m?.avatar,
        video: tracks[identity],
        speaking: svc.activeSpeakers.contains(identity),
      ));
      i++;
    }
    for (final m in others.where((m) => m.rings)) {
      tiles.add(CallTileData(
          name: m.name, userId: m.id, avatar: m.avatar, note: 'Klingelt …'));
    }
    final single = others.length == 1 ? others.first : null;
    return CallStageData(
      title: s.title,
      peerId: single?.id,
      avatar:
          single?.avatar ?? (s.outgoing ? null : others.firstOrNull?.avatar),
      status: callStatusText(s, DateTime.now()),
      phase: s.phase,
      video:
          s.video || svc.cameraEnabled || tracks.values.any((t) => t != null),
      micOn: s.media.micOn,
      speakerOn: s.media.speakerOn,
      cameraOn: s.media.cameraOn,
      canAdd: s.phase == CallPhase.talking || s.phase == CallPhase.ringing,
      tiles: tiles,
      localVideo: svc.localVideoTrack,
    );
  }

  @override
  Widget build(BuildContext context) {
    final svc = ref.watch(livekitCallProvider);
    final s = _session;
    final data = s == null
        ? CallStageData(
            title: widget.request.peerName ??
                (widget.request.targets.isNotEmpty
                    ? widget.request.targets.first.name
                    : 'Anruf'),
            avatar: widget.request.peerAvatar ??
                widget.request.targets.firstOrNull?.avatar,
            status: 'Anruf wird aufgebaut …',
            phase: CallPhase.starting,
          )
        : _data(s, svc);
    return CallStageView(
      data: data,
      onHangUp: () => s?.hangUp(),
      onMic: () => s?.toggleMic(),
      onSpeaker: () => s?.toggleSpeaker(),
      onCamera: () => s?.toggleCamera(),
      onFlip: () => s?.flipCamera(),
      onAdd: _addPeople,
      onMinimize: () => Navigator.of(context).maybePop(),
    );
  }
}

/// The look of a call: photo of a quiet reading room, the person in the
/// middle, round buttons at the bottom.
class CallStageView extends StatelessWidget {
  const CallStageView({
    super.key,
    required this.data,
    this.onHangUp,
    this.onMic,
    this.onSpeaker,
    this.onCamera,
    this.onFlip,
    this.onAdd,
    this.onMinimize,
  });

  final CallStageData data;
  final VoidCallback? onHangUp;
  final VoidCallback? onMic;
  final VoidCallback? onSpeaker;
  final VoidCallback? onCamera;
  final VoidCallback? onFlip;
  final VoidCallback? onAdd;
  final VoidCallback? onMinimize;

  static const Color _ink = Color(0xFF0E0B16);
  static const Color _gold = Color(0xFFE8C98A);

  @override
  Widget build(BuildContext context) {
    final videoTile = data.tiles.where((t) => t.video != null).toList();
    final fullVideo = data.tiles.length == 1 && videoTile.length == 1;
    final grid = data.tiles.length > 1;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _ink,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _Backdrop(),
            if (data.avatar != null && !fullVideo)
              _AvatarHaze(url: data.avatar!),
            if (fullVideo)
              Positioned.fill(
                child: lk.VideoTrackRenderer(videoTile.first.video!,
                    fit: lk.VideoViewFit.cover),
              ),
            const _Shade(),
            SafeArea(
              child: Column(
                children: [
                  _TopBar(onMinimize: onMinimize, video: data.video),
                  Expanded(
                    child: grid
                        ? _TileGrid(tiles: data.tiles, header: data)
                        : fullVideo
                            ? _VideoHeader(data: data)
                            : _Portrait(data: data),
                  ),
                  _Controls(
                    data: data,
                    onHangUp: onHangUp,
                    onMic: onMic,
                    onSpeaker: onSpeaker,
                    onCamera: onCamera,
                    onFlip: onFlip,
                    onAdd: onAdd,
                  ),
                ],
              ),
            ),
            if (data.localVideo != null && data.cameraOn)
              Positioned(
                right: 16,
                top: MediaQuery.paddingOf(context).top + 64,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 104,
                    height: 150,
                    child: lk.VideoTrackRenderer(data.localVideo!,
                        fit: lk.VideoViewFit.cover),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop();
  @override
  Widget build(BuildContext context) => Image.asset(
        callBackdrop,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF2A2033), Color(0xFF0E0B16)],
            ),
          ),
        ),
      );
}

/// The person's picture, strongly blurred, as a warm glow over the room.
class _AvatarHaze extends StatelessWidget {
  const _AvatarHaze({required this.url});
  final String url;
  @override
  Widget build(BuildContext context) => Opacity(
        opacity: 0.45,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Image.network(url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink()),
        ),
      );
}

class _Shade extends StatelessWidget {
  const _Shade();
  @override
  Widget build(BuildContext context) => const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.35, 0.7, 1],
              colors: [
                Color(0xB30E0B16),
                Color(0x330E0B16),
                Color(0x660E0B16),
                Color(0xF20E0B16),
              ],
            ),
          ),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar({this.onMinimize, required this.video});
  final VoidCallback? onMinimize;
  final bool video;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Verkleinern – der Anruf läuft weiter',
              onPressed: onMinimize,
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: Colors.white, size: 30),
            ),
            const Spacer(),
            Icon(video ? Icons.videocam_rounded : Icons.phone_in_talk_rounded,
                color: CallStageView._gold, size: 16),
            const SizedBox(width: 6),
            Text(
              video ? 'Videoanruf' : 'Sprachanruf',
              style: const TextStyle(
                  color: CallStageView._gold,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4),
            ),
          ],
        ),
      );
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.data});
  final CallStageData data;
  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulsingAvatar(
                  name: data.title,
                  url: data.avatar,
                  pulse: data.waiting,
                  size: 148),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  data.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
              ),
              WbUserRoleBadge(
                identity: data.peerId,
                size: WbRoleBadgeSize.labelled,
                padding: const EdgeInsets.only(top: 10),
              ),
              const SizedBox(height: 10),
              _StatusLine(data: data),
            ],
          ),
        ),
      );
}

class _VideoHeader extends StatelessWidget {
  const _VideoHeader({required this.data});
  final CallStageData data;
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 140, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              _StatusLine(data: data, alignStart: true),
            ],
          ),
        ),
      );
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.data, this.alignStart = false});
  final CallStageData data;
  final bool alignStart;
  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: alignStart ? 0 : 32),
          child: Text(
            data.status,
            textAlign: alignStart ? TextAlign.start : TextAlign.center,
            style: TextStyle(
              color: data.ended
                  ? const Color(0xFFFFB4A8)
                  : const Color(0xE6FFFFFF),
              fontSize: 17,
              fontFeatures: const [FontFeature.tabularFigures()],
              letterSpacing: 0.3,
            ),
          ),
        ),
      );
}

class _PulsingAvatar extends StatefulWidget {
  const _PulsingAvatar(
      {required this.name,
      required this.url,
      required this.pulse,
      required this.size});
  final String name;
  final String? url;
  final bool pulse;
  final double size;
  @override
  State<_PulsingAvatar> createState() => _PulsingAvatarState();
}

class _PulsingAvatarState extends State<_PulsingAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant _PulsingAvatar old) {
    super.didUpdateWidget(old);
    if (widget.pulse && !_c.isAnimating) _c.repeat();
    if (!widget.pulse && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SizedBox(
      width: size * 1.6,
      height: size * 1.6,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Stack(
          alignment: Alignment.center,
          children: [
            if (widget.pulse && !reduce)
              for (final phase in const [0.0, 0.5])
                Builder(builder: (_) {
                  final t = (_c.value + phase) % 1.0;
                  return Container(
                    width: size * (1 + 0.55 * t),
                    height: size * (1 + 0.55 * t),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: CallStageView._gold
                            .withValues(alpha: 0.55 * (1 - t)),
                        width: 2,
                      ),
                    ),
                  );
                }),
            child!,
          ],
        ),
        child: CallAvatar(name: widget.name, url: widget.url, size: size),
      ),
    );
  }
}

/// Round picture of a person, or their first letter on warm leather.
class CallAvatar extends StatelessWidget {
  const CallAvatar({super.key, required this.name, this.url, this.size = 48});
  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    final fallback = DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFF8A6A45), Color(0xFF4A3424), Color(0xFF2A1C14)],
        ),
      ),
      child: Center(
        child: Text(letter,
            style: TextStyle(
                color: const Color(0xFFF3E3C3),
                fontSize: size * 0.42,
                fontWeight: FontWeight.w700)),
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x66E8C98A), width: 1.5),
        boxShadow: const [
          BoxShadow(
              color: Color(0x80000000), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: ClipOval(
        child: url == null || url!.isEmpty
            ? fallback
            : Image.network(url!,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (_, __, ___) => fallback),
      ),
    );
  }
}

class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.tiles, required this.header});
  final List<CallTileData> tiles;
  final CallStageData header;
  @override
  Widget build(BuildContext context) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
            child: Column(
              children: [
                Text(header.title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                _StatusLine(data: header),
              ],
            ),
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              crossAxisCount: tiles.length <= 2 ? 1 : 2,
              childAspectRatio: tiles.length <= 2 ? 1.6 : 0.82,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [for (final t in tiles) _Tile(tile: t)],
            ),
          ),
        ],
      );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.tile});
  final CallTileData tile;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: const Color(0x991A1424),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: tile.speaking
                ? const Color(0xFF3DDC84)
                : const Color(0x33E8C98A),
            width: tile.speaking ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (tile.video != null)
              lk.VideoTrackRenderer(tile.video!, fit: lk.VideoViewFit.cover)
            else
              Center(
                child: Opacity(
                  opacity: tile.note == null ? 1 : 0.6,
                  child:
                      CallAvatar(name: tile.name, url: tile.avatar, size: 76),
                ),
              ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 8,
              child: Row(
                children: [
                  Flexible(
                    child: Text(tile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            shadows: [
                              Shadow(blurRadius: 6, color: Colors.black)
                            ])),
                  ),
                  WbUserRoleBadge(
                    identity: tile.userId,
                    size: WbRoleBadgeSize.icon,
                    iconSize: 20,
                    padding: const EdgeInsets.only(left: 6),
                  ),
                  if (tile.note != null) ...[
                    const SizedBox(width: 6),
                    Text(tile.note!,
                        style: const TextStyle(
                            color: Color(0xFFE8C98A), fontSize: 12)),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.data,
    this.onHangUp,
    this.onMic,
    this.onSpeaker,
    this.onCamera,
    this.onFlip,
    this.onAdd,
  });
  final CallStageData data;
  final VoidCallback? onHangUp;
  final VoidCallback? onMic;
  final VoidCallback? onSpeaker;
  final VoidCallback? onCamera;
  final VoidCallback? onFlip;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final off = data.ended;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
            decoration: BoxDecoration(
              color: const Color(0x66120E1A),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0x26FFFFFF)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _RoundButton(
                      icon: Icons.volume_up_rounded,
                      label: 'Lautsprecher',
                      on: data.speakerOn,
                      onTap: off ? null : onSpeaker,
                    ),
                    _RoundButton(
                      icon: data.cameraOn
                          ? Icons.videocam_rounded
                          : Icons.videocam_off_rounded,
                      label: 'Video',
                      on: data.cameraOn,
                      onTap: off ? null : onCamera,
                    ),
                    _RoundButton(
                      icon: data.micOn
                          ? Icons.mic_rounded
                          : Icons.mic_off_rounded,
                      label: data.micOn ? 'Stumm' : 'Ton an',
                      on: !data.micOn,
                      onTap: off ? null : onMic,
                    ),
                    _RoundButton(
                      icon: Icons.person_add_alt_1_rounded,
                      label: 'Hinzufügen',
                      on: false,
                      onTap: off || !data.canAdd ? null : onAdd,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Semantics(
                  button: true,
                  label: 'Auflegen',
                  child: GestureDetector(
                    onTap: off ? null : onHangUp,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: off ? 0.4 : 1,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFF5A4F), Color(0xFFD3261C)],
                          ),
                          boxShadow: [
                            BoxShadow(
                                color: Color(0x80D3261C),
                                blurRadius: 22,
                                offset: Offset(0, 8)),
                          ],
                        ),
                        child: const Icon(Icons.call_end,
                            color: Colors.white, size: 34),
                      ),
                    ),
                  ),
                ),
                if (data.cameraOn) ...[
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: off ? null : onFlip,
                    icon: const Icon(Icons.cameraswitch_rounded,
                        color: Colors.white70, size: 18),
                    label: const Text('Kamera wechseln',
                        style: TextStyle(color: Colors.white70)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton(
      {required this.icon, required this.label, required this.on, this.onTap});
  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Opacity(
          opacity: enabled ? 1 : 0.38,
          child: SizedBox(
            width: 76,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? Colors.white : const Color(0x33FFFFFF),
                  ),
                  child: Icon(icon,
                      color: on ? const Color(0xFF1A1424) : Colors.white,
                      size: 26),
                ),
                const SizedBox(height: 6),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
