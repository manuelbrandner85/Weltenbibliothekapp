import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livekit_client/livekit_client.dart' as lk;

import '../../core/app_navigator_key.dart';
import '../../providers/livekit_call_provider.dart';
import '../../services/calls/call_ai_api.dart';
import '../../services/calls/call_controller.dart';
import '../../services/calls/call_extras.dart';
import '../../services/calls/call_extras_controller.dart';
import '../../services/calls/call_mic_pieces.dart';
import '../../services/calls/call_line.dart';
import '../../services/calls/call_ringer.dart';
import '../../services/calls/call_session.dart';
import '../../services/calls/call_waiting_tone.dart';
import '../../services/calls/livekit_call_media.dart';
import '../../services/livekit_call_service.dart';
import '../../services/storage_service.dart';
import '../../services/upload_auth.dart';
import '../../widgets/livekit_mini_bar.dart';
import '../../widgets/wb/wb_role_badge.dart';
import '../freunde/freunde_teile.dart' show offerVoiceMessage;
import 'call_people_sheet.dart';
import 'call_summary_sheet.dart';

/// The photo behind every call.
const String callBackdrop = 'assets/images/anruf/raum.jpg';

/// Colours of the call screens: ink of a reading room at night, parchment
/// text, gold leaf for what is alive.
class CallStageInk {
  CallStageInk._();
  static const Color night = Color(0xFF0E0B16);
  static const Color gold = Color(0xFFE8C98A);
  static const Color goldDeep = Color(0xFFB8955A);
  static const Color parchment = Color(0xFFF4ECDD);
  static const Color muted = Color(0xFFC9BEA9);
  static const Color faint = Color(0x99C9BEA9);
  static const Color hairline = Color(0x1FFFFFFF);
  static const Color glass = Color(0x99120E1A);
  static const Color end = Color(0xFFD9483B);
  static const Color accept = Color(0xFF3E9E6C);
  static const Color warn = Color(0xFFE6A15A);
}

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

  /// Picture shown instead of a video track (previews only).
  final String? videoStandIn;
  const CallTileData({
    required this.name,
    this.userId,
    this.avatar,
    this.video,
    this.speaking = false,
    this.note,
    this.videoStandIn,
  });

  bool get hasVideo => video != null || videoStandIn != null;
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

  /// Picture shown instead of the own camera (previews only).
  final String? localVideoStandIn;

  /// Loudness 0..1 of the other person (for the ring around the picture).
  final double level;

  /// I hold the call.
  final bool onHold;

  /// The other person holds the call.
  final bool peerOnHold;

  /// 0..3 bars of the own connection, -1 = not known yet.
  final int netBars;

  /// A headset plays the call.
  final bool headset;
  final CallNotice notice;
  final SummaryConsentState summary;

  /// Summary only in a call of two.
  final bool summaryPossible;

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
    this.localVideoStandIn,
    this.level = 0,
    this.onHold = false,
    this.peerOnHold = false,
    this.netBars = -1,
    this.headset = false,
    this.notice = CallNotice.none,
    this.summary = SummaryConsentState.off,
    this.summaryPossible = false,
  });

  bool get ended => phase == CallPhase.ended;
  bool get waiting => phase == CallPhase.starting || phase == CallPhase.ringing;
  bool get talking => phase == CallPhase.talking;
  bool get hasLocalVideo =>
      cameraOn && (localVideo != null || localVideoStandIn != null);

  /// First name for short notices.
  String get firstName {
    final t = title.trim();
    if (t.isEmpty || tiles.length > 1) return 'Die andere Person';
    return t.split(RegExp(r'\s+')).first;
  }
}

/// Opens, runs and shows one call.
class CallScreen extends ConsumerStatefulWidget {
  const CallScreen({super.key, required this.request});
  final CallRequest request;

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

/// Extras live as long as their call, also while its screen is closed.
final Expando<CallExtras> _extrasOf = Expando<CallExtras>('callExtras');

class _CallScreenState extends ConsumerState<CallScreen> {
  CallSession? _session;
  CallExtras? _extras;
  Timer? _clock;
  Timer? _levelTick;
  final ValueNotifier<double> _peerLevel = ValueNotifier<double>(0);
  bool _closing = false;
  String _myName = 'Mitglied';

  @override
  void initState() {
    super.initState();
    LiveKitScreenVisibility.instance.setVisible(true);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _session?.phase == CallPhase.talking) setState(() {});
    });
    _levelTick =
        Timer.periodic(const Duration(milliseconds: 120), (_) => _readLevel());
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  void _readLevel() {
    final s = _session;
    if (!mounted || s == null || s.phase != CallPhase.talking) {
      if (_peerLevel.value != 0) _peerLevel.value = 0;
      return;
    }
    final svc = ref.read(livekitCallServiceProvider);
    final r = svc.room;
    if (r == null || r.remoteParticipants.length != 1) return;
    final p = r.remoteParticipants.values.first;
    _peerLevel.value = p.isSpeaking ? p.audioLevel.clamp(0.0, 1.0) : 0;
  }

  Future<void> _begin() async {
    final ctl = CallController.instance;
    final req = widget.request;
    final storage = StorageService();
    final mp = storage.getMaterieProfile();
    final ep = storage.getEnergieProfile();
    final name = (mp?.username ?? ep?.username ?? '').trim();
    _myName = name.isEmpty ? 'Mitglied' : name;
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
      _turnAway('busy');
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Du bist schon in einem Anruf. Lege zuerst auf.')));
      Navigator.of(context).maybePop();
      return;
    }
    // Started by the call itself: the sign-in may still be on its way.
    if (ctl.me == null) await identityHeaders();
    if (!mounted) {
      _turnAway('decline');
      return;
    }
    final me = ctl.me;
    if (me == null) {
      _turnAway('decline');
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Bitte warte kurz, bis die App verbunden ist.')));
      Navigator.of(context).maybePop();
      return;
    }
    final myAvatar = mp?.avatarUrl ?? ep?.avatarUrl;
    final svc = ref.read(livekitCallServiceProvider);
    // A live room, or the last call that is not quite gone yet: while it is
    // there, joining does nothing and the new call would never connect.
    if (svc.connectionState != LiveKitConnectionState.disconnected) {
      await svc.leaveRoom();
    }
    final s = CallSession(
      api: ctl.api,
      media: LiveKitCallMedia(svc),
      me: me,
      myName: _myName,
      myAvatar: myAvatar,
    );
    ctl.current = s;
    CallLine(s, incomingCallId: req.incomingCallId);
    _attach(s);
    unawaited(CallController.askForRingingScreen());
    if (req.incomingCallId != null) {
      await s.answerIncoming(req.incomingCallId!,
          video: req.video, peerName: req.peerName, peerAvatar: req.peerAvatar);
    } else {
      CallWaitingTone(s);
      await s.startOutgoing(req.targets, video: req.video);
    }
  }

  /// An answered call that cannot start here must not keep the phone busy.
  void _turnAway(String answer) {
    final id = widget.request.incomingCallId;
    if (id == null) return;
    unawaited(CallRinger.ended(id));
    unawaited(CallController.instance.answerQuietly(id, answer));
  }

  void _attach(CallSession s) {
    _session = s;
    var extras = _extrasOf[s];
    final myName = _myName;
    if (extras == null) {
      final svc = ref.read(livekitCallServiceProvider);
      extras = CallExtras(
        session: s,
        link: LiveKitCallLink(svc),
        ai: CallAiApi(),
        pieces: kIsWeb ? null : FlutterSoundMicPieces(),
        onEnded: (x) => _afterCall(x, myName: myName, peerName: s.title),
      )..start();
      _extrasOf[s] = extras;
    }
    _extras = extras;
    s.addListener(_onSession);
    extras.addListener(_onExtras);
    if (mounted) setState(() {});
  }

  void _onExtras() {
    if (mounted) setState(() {});
  }

  void _onSession() {
    final s = _session;
    if (!mounted || s == null) return;
    setState(() {});
    if (s.phase == CallPhase.ended && !_closing) {
      _closing = true;
      HapticFeedback.mediumImpact();
      // Why it did not work needs time to read.
      final ms = s.talkingSince == null ? 3500 : 1600;
      Timer(Duration(milliseconds: ms), () async {
        if (CallController.instance.current == s) {
          CallController.instance.current = null;
        }
        final missed = s.unanswered && s.others.length == 1
            ? s.others.first
            : null;
        s.dispose();
        if (!mounted) return;
        final nav = Navigator.of(context);
        await nav.maybePop();
        if (missed != null && nav.mounted) {
          await offerVoiceMessage(nav.context, missed);
        }
      });
    }
  }

  @override
  void dispose() {
    _clock?.cancel();
    _levelTick?.cancel();
    _peerLevel.dispose();
    _session?.removeListener(_onSession);
    _extras?.removeListener(_onExtras);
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
    final x = _extras;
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
      onHold: x?.hold.on ?? false,
      peerOnHold: x?.peerOnHold ?? false,
      netBars: s.phase == CallPhase.talking ? (x?.netBars ?? -1) : -1,
      headset: x?.headset ?? false,
      notice: x?.notice ?? CallNotice.none,
      summary: x?.consent.state ?? SummaryConsentState.off,
      summaryPossible: x?.summaryPossible ?? false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final svc = ref.watch(livekitCallProvider);
    final s = _session;
    final x = _extras;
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
      level: _peerLevel,
      onHangUp: () => s?.hangUp(),
      onMic: () => s?.toggleMic(),
      onSpeaker: () => x == null ? s?.toggleSpeaker() : x.toggleSpeaker(),
      onCamera: () => s?.toggleCamera(),
      onFlip: () => s?.flipCamera(),
      onAdd: _addPeople,
      onMinimize: () => Navigator.of(context).maybePop(),
      onHold: x == null ? null : () => x.toggleHold(),
      onSummary: x == null ? null : () => x.toggleSummary(),
      onAcceptSummary: x == null ? null : () => x.acceptSummary(),
      onDeclineSummary: x == null ? null : () => x.declineSummary(),
      onUnmuteHint: x == null ? null : () => x.unmuteFromHint(),
      onVideoBack: x == null ? null : () => x.videoBack(),
      onDismissNotice: x == null ? null : () => x.dismissNotice(),
    );
  }
}

/// After the call: the summary sheet when both agreed, then the extras go.
void _afterCall(CallExtras extras,
    {required String myName, required String peerName}) {
  if (!extras.summaryWanted) {
    extras.dispose();
    return;
  }
  final work = extras.finish(myName: myName, peerName: peerName);
  work.whenComplete(extras.dispose).ignore();
  // Shown over whatever page is open once the call screen has closed.
  Timer(const Duration(milliseconds: 2200), () {
    final ctx = appNavigatorKey.currentContext;
    if (ctx == null) return;
    unawaited(showCallSummarySheet(ctx, peerName: peerName, work: work));
  });
}

/// The look of a call: a quiet reading room, the person in the middle with a
/// ring of gold light that answers their voice, the buttons on frosted glass.
class CallStageView extends StatefulWidget {
  const CallStageView({
    super.key,
    required this.data,
    this.level,
    this.onHangUp,
    this.onMic,
    this.onSpeaker,
    this.onCamera,
    this.onFlip,
    this.onAdd,
    this.onMinimize,
    this.onHold,
    this.onSummary,
    this.onAcceptSummary,
    this.onDeclineSummary,
    this.onUnmuteHint,
    this.onVideoBack,
    this.onDismissNotice,
  });

  final CallStageData data;

  /// Live loudness of the other person; [CallStageData.level] when null.
  final ValueListenable<double>? level;
  final VoidCallback? onHangUp;
  final VoidCallback? onMic;
  final VoidCallback? onSpeaker;
  final VoidCallback? onCamera;
  final VoidCallback? onFlip;
  final VoidCallback? onAdd;
  final VoidCallback? onMinimize;
  final VoidCallback? onHold;
  final VoidCallback? onSummary;
  final VoidCallback? onAcceptSummary;
  final VoidCallback? onDeclineSummary;
  final VoidCallback? onUnmuteHint;
  final VoidCallback? onVideoBack;
  final VoidCallback? onDismissNotice;

  @override
  State<CallStageView> createState() => _CallStageViewState();
}

class _CallStageViewState extends State<CallStageView> {
  /// Double tap on the small picture: own camera big, the other one small.
  bool _swapped = false;

  CallStageData get data => widget.data;

  Future<void> _more() async {
    final d = data;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF17121F),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _MoreSheet(
        data: d,
        onSummary: widget.onSummary == null
            ? null
            : () {
                Navigator.of(ctx).pop();
                widget.onSummary!();
              },
        onFlip: widget.onFlip == null
            ? null
            : () {
                Navigator.of(ctx).pop();
                widget.onFlip!();
              },
        onAdd: widget.onAdd == null || !d.canAdd
            ? null
            : () {
                Navigator.of(ctx).pop();
                widget.onAdd!();
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = data;
    final remoteVideo = d.tiles.where((t) => t.hasVideo).toList();
    final fullVideo = d.tiles.length == 1 && remoteVideo.length == 1;
    final grid = d.tiles.length > 1;
    final swapped = _swapped && fullVideo && d.hasLocalVideo;
    final bigLocal = swapped;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CallStageInk.night,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (!fullVideo) CallBackdrop(avatar: d.avatar),
            if (fullVideo)
              Positioned.fill(
                child: bigLocal
                    ? _LocalPicture(data: d)
                    : _TilePicture(tile: remoteVideo.first),
              ),
            if (fullVideo) const _VideoShade() else const _Shade(),
            SafeArea(
              child: Column(
                children: [
                  _TopBar(
                    onMinimize: widget.onMinimize,
                    video: d.video,
                    bars: d.netBars,
                  ),
                  Expanded(
                    child: grid
                        ? _TileGrid(tiles: d.tiles, header: d)
                        : fullVideo
                            ? _VideoHeader(data: d)
                            : _Portrait(data: d, level: widget.level),
                  ),
                  _NoticeArea(
                    data: d,
                    onAcceptSummary: widget.onAcceptSummary,
                    onDeclineSummary: widget.onDeclineSummary,
                    onUnmute: widget.onUnmuteHint,
                    onVideoBack: widget.onVideoBack,
                    onDismiss: widget.onDismissNotice,
                    onResume: widget.onHold,
                  ),
                  _Controls(
                    data: d,
                    onHangUp: widget.onHangUp,
                    onMic: widget.onMic,
                    onSpeaker: widget.onSpeaker,
                    onCamera: widget.onCamera,
                    onHold: widget.onHold,
                    onAdd: widget.onAdd,
                    onMore: _more,
                  ),
                ],
              ),
            ),
            if (d.hasLocalVideo || (swapped && fullVideo))
              _SelfTile(
                onDoubleTap: fullVideo
                    ? () => setState(() => _swapped = !_swapped)
                    : null,
                child: bigLocal
                    ? _TilePicture(tile: remoteVideo.first)
                    : _LocalPicture(data: d),
              ),
          ],
        ),
      ),
    );
  }
}

/// The room photo, softly out of focus, with the person's picture as a warm
/// haze over it.
class CallBackdrop extends StatelessWidget {
  const CallBackdrop({super.key, this.avatar});
  final String? avatar;

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Image.asset(
              callBackdrop,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: Color(0xFF221A2A)),
            ),
          ),
          if (avatar != null && avatar!.isNotEmpty)
            Opacity(
              opacity: 0.38,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
                child: _picture(avatar!, BoxFit.cover),
              ),
            ),
        ],
      );
}

Widget _picture(String url, BoxFit fit, {double? size}) {
  Widget none(BuildContext _, Object __, StackTrace? ___) =>
      const SizedBox.shrink();
  if (url.startsWith('assets/')) {
    return Image.asset(url,
        fit: fit, width: size, height: size, errorBuilder: none);
  }
  return Image.network(url,
      fit: fit, width: size, height: size, errorBuilder: none);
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
              stops: [0, 0.32, 0.62, 1],
              colors: [
                Color(0xCC0E0B16),
                Color(0x660E0B16),
                Color(0x8C0E0B16),
                Color(0xF50E0B16),
              ],
            ),
          ),
        ),
      );
}

class _VideoShade extends StatelessWidget {
  const _VideoShade();
  @override
  Widget build(BuildContext context) => const IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.18, 0.62, 1],
              colors: [
                Color(0xB30E0B16),
                Color(0x000E0B16),
                Color(0x000E0B16),
                Color(0xCC0E0B16),
              ],
            ),
          ),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar({this.onMinimize, required this.video, required this.bars});
  final VoidCallback? onMinimize;
  final bool video;
  final int bars;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Verkleinern – der Anruf läuft weiter',
              onPressed: onMinimize,
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: CallStageInk.parchment, size: 30),
            ),
            const Spacer(),
            Text(
              video ? 'Videoanruf' : 'Sprachanruf',
              style: const TextStyle(
                  color: CallStageInk.gold,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.2),
            ),
            if (bars >= 0) ...[
              const SizedBox(width: 12),
              NetBars(bars: bars),
            ],
          ],
        ),
      );
}

/// Three small bars for the own connection.
class NetBars extends StatelessWidget {
  const NetBars({super.key, required this.bars});
  final int bars;

  String get _label => switch (bars) {
        3 => 'Verbindung sehr gut',
        2 => 'Verbindung gut',
        1 => 'Verbindung schwach',
        _ => 'Verbindung unterbrochen',
      };

  @override
  Widget build(BuildContext context) {
    final weak = bars <= 1;
    final on = weak ? CallStageInk.warn : CallStageInk.gold;
    return Semantics(
      label: _label,
      child: SizedBox(
        width: 18,
        height: 14,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 1; i <= 3; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: 4,
                height: 4.0 + i * 3.3,
                decoration: BoxDecoration(
                  color: i <= bars ? on : const Color(0x40F4ECDD),
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.data, this.level});
  final CallStageData data;
  final ValueListenable<double>? level;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final held = d.onHold || d.peerOnHold;
    final status = d.peerOnHold && d.talking
        ? 'Wird gehalten'
        : d.onHold
            ? 'Gehalten'
            : d.status;
    return LayoutBuilder(builder: (context, box) {
      final size = (box.maxHeight * 0.3).clamp(112.0, 164.0);
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CallHalo(
                name: d.title,
                url: d.avatar,
                size: size,
                pulse: d.waiting,
                live: d.talking && !held,
                level: level,
                fixedLevel: d.level,
                paused: held,
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Text(
                  d.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: CallStageInk.parchment,
                    fontSize: 30,
                    fontWeight: FontWeight.w500,
                    height: 1.15,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              WbUserRoleBadge(
                identity: d.peerId,
                size: WbRoleBadgeSize.labelled,
                padding: const EdgeInsets.only(top: 10),
              ),
              const SizedBox(height: 8),
              _StatusLine(text: status, ended: d.ended, held: held),
              if (d.summary == SummaryConsentState.on) ...[
                const SizedBox(height: 16),
                const _TranscriptMark(),
              ],
            ],
          ),
        ),
      );
    });
  }
}

/// Small, always visible sign while the summary is agreed: the
/// conversation is written down in the background (never shown live).
class _TranscriptMark extends StatelessWidget {
  const _TranscriptMark();
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Gespräch wird für die Zusammenfassung mitgeschrieben',
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
          decoration: BoxDecoration(
            color: const Color(0x26E8C98A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x40E8C98A)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.notes_rounded, size: 16, color: CallStageInk.gold),
              SizedBox(width: 8),
              Text('Zusammenfassung nach dem Anruf ist an',
                  style: TextStyle(color: CallStageInk.gold, fontSize: 13)),
            ],
          ),
        ),
      );
}

class _VideoHeader extends StatelessWidget {
  const _VideoHeader({required this.data});
  final CallStageData data;
  @override
  Widget build(BuildContext context) {
    final held = data.onHold || data.peerOnHold;
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 148, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: CallStageInk.parchment,
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    shadows: [
                      Shadow(blurRadius: 12, color: Color(0x99000000))
                    ])),
            const SizedBox(height: 4),
            _StatusLine(
                text: data.peerOnHold
                    ? 'Wird gehalten'
                    : data.onHold
                        ? 'Gehalten'
                        : data.status,
                ended: data.ended,
                held: held,
                alignStart: true),
          ],
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.text,
    required this.ended,
    this.held = false,
    this.alignStart = false,
  });
  final String text;
  final bool ended;
  final bool held;
  final bool alignStart;
  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: alignStart ? 0 : 32),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (held) ...[
                const Icon(Icons.pause_rounded,
                    size: 18, color: CallStageInk.gold),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  text,
                  textAlign: alignStart ? TextAlign.start : TextAlign.center,
                  style: TextStyle(
                    color: ended
                        ? const Color(0xFFF2B3A6)
                        : held
                            ? CallStageInk.gold
                            : CallStageInk.muted,
                    fontSize: 16,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

/// The person's picture in a ring of gold light. Ringing: soft waves go
/// out. Talking: the ring grows and brightens with the voice.
class CallHalo extends StatefulWidget {
  const CallHalo({
    super.key,
    required this.name,
    required this.url,
    required this.size,
    this.pulse = false,
    this.live = false,
    this.level,
    this.fixedLevel = 0,
    this.paused = false,
  });
  final String name;
  final String? url;
  final double size;

  /// Ringing waves.
  final bool pulse;

  /// The ring answers the voice.
  final bool live;
  final ValueListenable<double>? level;
  final double fixedLevel;

  /// On hold: the ring rests, a pause sign sits on the picture.
  final bool paused;

  @override
  State<CallHalo> createState() => _CallHaloState();
}

class _CallHaloState extends State<CallHalo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    // Created here, never lazily: a first use in dispose() would fail.
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400));
    if (widget.pulse) _c.repeat();
  }

  @override
  void didUpdateWidget(covariant CallHalo old) {
    super.didUpdateWidget(old);
    if (widget.pulse && !_c.isAnimating) _c.repeat();
    if (!widget.pulse && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _ring(double level) {
    final s = widget.size;
    final l = widget.live ? level.clamp(0.0, 1.0) : 0.0;
    // Speech levels are small numbers; lift them so a normal voice shows.
    final shown = l <= 0 ? 0.0 : (0.25 + 0.75 * (l * 2.2).clamp(0.0, 1.0));
    final grow = 1.0 + 0.16 * shown;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: shown),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      builder: (_, v, __) => Stack(
        alignment: Alignment.center,
        children: [
          // Soft light only outside the picture: a radial fade that starts
          // at its edge, so nothing muddy shows behind it.
          Container(
            width: s * 1.6,
            height: s * 1.6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  CallStageInk.gold.withValues(alpha: 0),
                  CallStageInk.gold.withValues(alpha: 0),
                  CallStageInk.gold.withValues(alpha: 0.05 + 0.30 * v),
                  CallStageInk.gold.withValues(alpha: 0),
                ],
                stops: [0, 0.6, 0.66 + 0.04 * v, 1],
              ),
            ),
          ),
          // The ring itself.
          Container(
            width: s * (1.04 + 0.12 * v) + 10,
            height: s * (1.04 + 0.12 * v) + 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: CallStageInk.gold.withValues(alpha: 0.28 + 0.62 * v),
                width: 1.5 + 1.5 * v,
              ),
            ),
          ),
          SizedBox(width: s * grow, height: s * grow),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final avatar = Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: widget.paused ? 0.55 : 1,
          child: CallAvatar(name: widget.name, url: widget.url, size: size),
        ),
        if (widget.paused)
          Container(
            width: size * 0.36,
            height: size * 0.36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xCC0E0B16),
              border: Border.all(color: const Color(0x66E8C98A)),
            ),
            child: Icon(Icons.pause_rounded,
                color: CallStageInk.gold, size: size * 0.2),
          ),
      ],
    );
    final lvl = widget.level;
    return SizedBox(
      width: size * 1.7,
      height: size * 1.7,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.pulse && !reduce)
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) => Stack(
                alignment: Alignment.center,
                children: [
                  for (final phase in const [0.0, 0.5])
                    Builder(builder: (_) {
                      final t = (_c.value + phase) % 1.0;
                      final e = Curves.easeOut.transform(t);
                      return Container(
                        width: size * (1.02 + 0.6 * e),
                        height: size * (1.02 + 0.6 * e),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: CallStageInk.gold
                                .withValues(alpha: 0.5 * (1 - t)),
                            width: 1.5,
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          if (!widget.pulse)
            lvl == null
                ? _ring(widget.fixedLevel)
                : ValueListenableBuilder<double>(
                    valueListenable: lvl,
                    builder: (_, v, __) => _ring(v),
                  ),
          avatar,
        ],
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
                fontWeight: FontWeight.w500)),
      ),
    );
    final u = url;
    Widget fail(BuildContext _, Object __, StackTrace? ___) => fallback;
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
        child: u == null || u.isEmpty
            ? fallback
            : u.startsWith('assets/')
                ? Image.asset(u,
                    fit: BoxFit.cover,
                    width: size,
                    height: size,
                    errorBuilder: fail)
                : Image.network(u,
                    fit: BoxFit.cover,
                    width: size,
                    height: size,
                    errorBuilder: fail),
      ),
    );
  }
}

class _TilePicture extends StatelessWidget {
  const _TilePicture({required this.tile});
  final CallTileData tile;
  @override
  Widget build(BuildContext context) {
    final v = tile.video;
    if (v != null) {
      return lk.VideoTrackRenderer(v, fit: lk.VideoViewFit.cover);
    }
    final s = tile.videoStandIn;
    if (s != null) return _picture(s, BoxFit.cover);
    return const ColoredBox(color: Color(0xFF1A1424));
  }
}

class _LocalPicture extends StatelessWidget {
  const _LocalPicture({required this.data});
  final CallStageData data;
  @override
  Widget build(BuildContext context) {
    final v = data.localVideo;
    if (v != null) {
      return lk.VideoTrackRenderer(v,
          fit: lk.VideoViewFit.cover,
          mirrorMode: lk.VideoViewMirrorMode.mirror);
    }
    final s = data.localVideoStandIn;
    if (s != null) return _picture(s, BoxFit.cover);
    return const ColoredBox(color: Color(0xFF1A1424));
  }
}

/// The own picture: can be dragged and snaps into the nearest corner.
class _SelfTile extends StatefulWidget {
  const _SelfTile({required this.child, this.onDoubleTap});
  final Widget child;
  final VoidCallback? onDoubleTap;

  @override
  State<_SelfTile> createState() => _SelfTileState();
}

class _SelfTileState extends State<_SelfTile> {
  static const double _w = 108;
  static const double _h = 152;
  static const double _m = 16;

  /// 0 top left, 1 top right, 2 bottom left, 3 bottom right.
  int _corner = 1;
  Offset? _drag;

  Offset _cornerPos(int c, Size area, EdgeInsets pad) {
    final left = _m;
    final right = area.width - _w - _m;
    final top = pad.top + 60;
    // Above the frosted button bar.
    final bottom = area.height - pad.bottom - 268 - _h;
    return Offset(c.isEven ? left : right, c < 2 ? top : bottom);
  }

  @override
  Widget build(BuildContext context) {
    final area = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final pos = _drag ?? _cornerPos(_corner, area, pad);
    return AnimatedPositioned(
      duration:
          _drag == null ? const Duration(milliseconds: 260) : Duration.zero,
      curve: Curves.easeOutCubic,
      left: pos.dx,
      top: pos.dy,
      width: _w,
      height: _h,
      child: Semantics(
        label: 'Eigenes Bild. Ziehen zum Verschieben, doppelt tippen zum '
            'Tauschen.',
        child: GestureDetector(
          onDoubleTap: widget.onDoubleTap,
          onPanStart: (_) => setState(() => _drag = pos),
          onPanUpdate: (u) => setState(() {
            final p = (_drag ?? pos) + u.delta;
            _drag = Offset(
              p.dx.clamp(0.0, area.width - _w),
              p.dy.clamp(pad.top, area.height - _h - pad.bottom),
            );
          }),
          onPanEnd: (_) => setState(() {
            final p = _drag ?? pos;
            final cx = p.dx + _w / 2;
            final cy = p.dy + _h / 2;
            _corner =
                (cy > area.height / 2 ? 2 : 0) + (cx > area.width / 2 ? 1 : 0);
            _drag = null;
            HapticFeedback.selectionClick();
          }),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0x59E8C98A), width: 1),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x73000000),
                    blurRadius: 20,
                    offset: Offset(0, 8)),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: widget.child,
            ),
          ),
        ),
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
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
            child: Column(
              children: [
                Text(header.title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: CallStageInk.parchment,
                        fontSize: 20,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                _StatusLine(
                    text: header.onHold ? 'Gehalten' : header.status,
                    ended: header.ended,
                    held: header.onHold),
              ],
            ),
          ),
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              crossAxisCount: tiles.length <= 2 ? 1 : 2,
              childAspectRatio: tiles.length <= 2 ? 1.6 : 0.82,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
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
            color: tile.speaking ? CallStageInk.gold : const Color(0x26E8C98A),
            width: tile.speaking ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (tile.hasVideo)
              _TilePicture(tile: tile)
            else
              Center(
                child: Opacity(
                  opacity: tile.note == null ? 1 : 0.6,
                  child:
                      CallAvatar(name: tile.name, url: tile.avatar, size: 76),
                ),
              ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 10,
              child: Row(
                children: [
                  Flexible(
                    child: Text(tile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: CallStageInk.parchment,
                            fontWeight: FontWeight.w500,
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
                    const SizedBox(width: 8),
                    Text(tile.note!,
                        style: const TextStyle(
                            color: CallStageInk.gold, fontSize: 12)),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

/// One notice above the buttons: muted while speaking, weak network, the
/// network back, a question about the summary, or the own hold.
class _NoticeArea extends StatelessWidget {
  const _NoticeArea({
    required this.data,
    this.onAcceptSummary,
    this.onDeclineSummary,
    this.onUnmute,
    this.onVideoBack,
    this.onDismiss,
    this.onResume,
  });
  final CallStageData data;
  final VoidCallback? onAcceptSummary;
  final VoidCallback? onDeclineSummary;
  final VoidCallback? onUnmute;
  final VoidCallback? onVideoBack;
  final VoidCallback? onDismiss;
  final VoidCallback? onResume;

  @override
  Widget build(BuildContext context) {
    final d = data;
    Widget? card;
    if (d.ended) {
      card = null;
    } else if (d.onHold) {
      card = CallNoticeCard(
        icon: Icons.pause_rounded,
        text: '${d.firstName} hört dich nicht. Dein Mikrofon und deine Kamera '
            'sind aus.',
        action: 'Fortsetzen',
        onAction: onResume,
      );
    } else {
      switch (d.notice) {
        case CallNotice.muted:
          card = CallNoticeCard(
            icon: Icons.mic_off_rounded,
            text: 'Du bist stumm',
            action: 'Ton an',
            onAction: onUnmute,
            onClose: onDismiss,
          );
        case CallNotice.netVideoOff:
          card = CallNoticeCard(
            icon: Icons.wifi_off_rounded,
            tone: CallStageInk.warn,
            text: 'Schwaches Netz. Dein Video ist aus, der Ton läuft weiter.',
            action: 'OK',
            onAction: onDismiss,
          );
        case CallNotice.netRecovered:
          card = CallNoticeCard(
            icon: Icons.wifi_rounded,
            text: 'Das Netz ist wieder gut.',
            action: 'Video an',
            onAction: onVideoBack,
            onClose: onDismiss,
          );
        case CallNotice.summaryAsk:
          card = CallNoticeCard(
            icon: Icons.notes_rounded,
            text: '${d.firstName} möchte nach dem Anruf eine Zusammenfassung. '
                'Dafür schreibt eine KI im Internet euer Gespräch mit. '
                'Ton und Text speichern wir auf keinem Server.',
            action: 'Zustimmen',
            onAction: onAcceptSummary,
            secondary: 'Nein danke',
            onSecondary: onDeclineSummary,
          );
        case CallNotice.none:
          if (d.summary == SummaryConsentState.waitingForPeer) {
            card = CallNoticeCard(
              icon: Icons.hourglass_top,
              text: 'Warte auf ${d.firstName}: Zusammenfassung nach dem Anruf',
            );
          } else if (d.summary == SummaryConsentState.declined) {
            card = CallNoticeCard(
              icon: Icons.notes_rounded,
              text: '${d.firstName} möchte keine Zusammenfassung.',
              action: 'OK',
              onAction: onDismiss,
            );
          }
      }
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SlideTransition(
          position:
              Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(a),
          child: child,
        ),
      ),
      child: card == null
          ? const SizedBox(key: ValueKey('none'), height: 0)
          : Padding(
              key: ValueKey('${d.notice}${d.onHold}${d.summary}'),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: card,
            ),
    );
  }
}

/// A frosted notice with one clear action.
class CallNoticeCard extends StatelessWidget {
  const CallNoticeCard({
    super.key,
    required this.icon,
    required this.text,
    this.action,
    this.onAction,
    this.secondary,
    this.onSecondary,
    this.onClose,
    this.tone = CallStageInk.gold,
  });
  final IconData icon;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final String? secondary;
  final VoidCallback? onSecondary;
  final VoidCallback? onClose;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final long = secondary != null || text.length > 60;
    final buttons = <Widget>[
      if (secondary != null)
        TextButton(
          onPressed: onSecondary,
          style: TextButton.styleFrom(foregroundColor: CallStageInk.muted),
          child: Text(secondary!),
        ),
      if (action != null)
        FilledButton(
          onPressed: onAction,
          style: FilledButton.styleFrom(
            backgroundColor: CallStageInk.parchment,
            foregroundColor: CallStageInk.night,
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          child: Text(action!),
        ),
    ];
    return Semantics(
      liveRegion: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              decoration: BoxDecoration(
                color: const Color(0xB3181220),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: CallStageInk.hairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 20, color: tone),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(text,
                            style: const TextStyle(
                                color: CallStageInk.parchment,
                                fontSize: 14.5,
                                height: 1.35)),
                      ),
                      if (!long) ...[
                        const SizedBox(width: 8),
                        ...buttons,
                      ],
                      if (onClose != null)
                        IconButton(
                          tooltip: 'Schließen',
                          onPressed: onClose,
                          icon: const Icon(Icons.close_rounded,
                              size: 18, color: CallStageInk.faint),
                        )
                      else if (!long)
                        const SizedBox(width: 8),
                    ],
                  ),
                  if (long && buttons.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, right: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          for (final b in buttons) ...[
                            const SizedBox(width: 8),
                            b,
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.data,
    this.onHangUp,
    this.onMic,
    this.onSpeaker,
    this.onCamera,
    this.onHold,
    this.onAdd,
    this.onMore,
  });
  final CallStageData data;
  final VoidCallback? onHangUp;
  final VoidCallback? onMic;
  final VoidCallback? onSpeaker;
  final VoidCallback? onCamera;
  final VoidCallback? onHold;
  final VoidCallback? onAdd;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final off = d.ended;
    final held = d.onHold;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 20, 8, 20),
              decoration: BoxDecoration(
                color: CallStageInk.glass,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: CallStageInk.hairline),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      CallRoundButton(
                        icon: d.headset
                            ? Icons.headset_rounded
                            : Icons.volume_up_rounded,
                        label: d.headset ? 'Kopfhörer' : 'Lautsprecher',
                        on: d.speakerOn,
                        enabled: !off,
                        onTap: onSpeaker,
                      ),
                      CallRoundButton(
                        icon: d.cameraOn
                            ? Icons.videocam_rounded
                            : Icons.videocam_off_rounded,
                        label: 'Video',
                        on: d.cameraOn,
                        enabled: !off && !held,
                        onTap: onCamera,
                      ),
                      CallRoundButton(
                        icon:
                            d.micOn ? Icons.mic_rounded : Icons.mic_off_rounded,
                        label: d.micOn ? 'Stumm' : 'Ton an',
                        on: !d.micOn,
                        enabled: !off && !held,
                        onTap: onMic,
                      ),
                      CallRoundButton(
                        icon: held
                            ? Icons.play_arrow_rounded
                            : Icons.pause_rounded,
                        label: held ? 'Fortsetzen' : 'Halten',
                        on: held,
                        enabled: !off && d.talking,
                        onTap: onHold,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      CallRoundButton(
                        icon: Icons.person_add_alt_1_rounded,
                        label: 'Hinzufügen',
                        on: false,
                        small: true,
                        enabled: !off && d.canAdd,
                        onTap: onAdd,
                      ),
                      Semantics(
                        button: true,
                        label: 'Auflegen',
                        child: Material(
                          color: CallStageInk.end,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: off ? null : onHangUp,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 200),
                              opacity: off ? 0.4 : 1,
                              child: const SizedBox(
                                width: 72,
                                height: 72,
                                child: Icon(Icons.call_end_rounded,
                                    color: Colors.white, size: 32),
                              ),
                            ),
                          ),
                        ),
                      ),
                      CallRoundButton(
                        icon: Icons.more_horiz_rounded,
                        label: 'Mehr',
                        on: d.summary == SummaryConsentState.on,
                        small: true,
                        enabled: !off,
                        onTap: onMore,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round button with its name under it.
class CallRoundButton extends StatelessWidget {
  const CallRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.on,
    this.onTap,
    this.small = false,
    this.enabled = true,
  });
  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback? onTap;
  final bool small;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final d = small ? 52.0 : 60.0;
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      enabled: enabled,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.38,
        child: SizedBox(
          width: 80,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: on ? CallStageInk.parchment : const Color(0x1FFFFFFF),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: enabled ? onTap : null,
                  child: SizedBox(
                    width: d,
                    height: d,
                    child: Icon(icon,
                        color: on ? CallStageInk.night : CallStageInk.parchment,
                        size: small ? 22 : 26),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: CallStageInk.muted, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Mehr": summary after the call, switching the camera, adding people.
class _MoreSheet extends StatelessWidget {
  const _MoreSheet({
    required this.data,
    this.onSummary,
    this.onFlip,
    this.onAdd,
  });
  final CallStageData data;
  final VoidCallback? onSummary;
  final VoidCallback? onFlip;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final sum = d.summary;
    final sumOn = sum == SummaryConsentState.on ||
        sum == SummaryConsentState.waitingForPeer;
    final sumText = !d.summaryPossible
        ? 'Nur in einem Anruf zu zweit'
        : switch (sum) {
            SummaryConsentState.on =>
              'Ist an. Nach dem Auflegen bekommt ihr beide eine Notiz.',
            SummaryConsentState.waitingForPeer =>
              'Warte auf die Zustimmung von ${d.firstName}',
            SummaryConsentState.peerAsks =>
              '${d.firstName} hat gefragt. Tippe, um zuzustimmen.',
            _ => 'Nur wenn ${d.firstName} auch zustimmt. Eine KI im '
                'Internet schreibt mit, wir speichern nichts auf einem Server.',
          };
    const titleStyle = TextStyle(color: CallStageInk.parchment, fontSize: 16);
    const subStyle =
        TextStyle(color: CallStageInk.muted, fontSize: 13, height: 1.3);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0x40F4ECDD),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              value: sumOn,
              onChanged: d.summaryPossible && d.talking && onSummary != null
                  ? (_) => onSummary!()
                  : null,
              activeColor: CallStageInk.night,
              activeTrackColor: CallStageInk.gold,
              secondary:
                  const Icon(Icons.notes_rounded, color: CallStageInk.gold),
              title: const Text('Zusammenfassung nach dem Anruf',
                  style: titleStyle),
              subtitle: Text(sumText, style: subStyle),
            ),
            if (d.cameraOn)
              ListTile(
                leading: const Icon(Icons.cameraswitch_rounded,
                    color: CallStageInk.parchment),
                title: const Text('Kamera wechseln', style: titleStyle),
                onTap: onFlip,
              ),
            if (onAdd != null)
              ListTile(
                leading: const Icon(Icons.person_add_alt_1_rounded,
                    color: CallStageInk.parchment),
                title: const Text('Person hinzufügen', style: titleStyle),
                onTap: onAdd,
              ),
          ],
        ),
      ),
    );
  }
}
