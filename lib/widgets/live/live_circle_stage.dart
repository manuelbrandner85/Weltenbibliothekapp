// Circle stage of a live room: the person in focus large in the middle, the
// other people on the stage on an arc around them, the audience on a floor
// that runs back into the room (nearer seats larger and brighter). Every
// face sits in a circle with a calm light ring that grows with the voice.
// When the focus changes, the seats glide to their new places.
//
// Only shows what it is given (faces are widgets), so the same stage works
// with live video, profile pictures, statue figures and in tests.
library;

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import '../wb/wb_role_badge.dart';

class StageSeat {
  const StageSeat({
    required this.identity,
    required this.name,
    required this.face,
    this.onStage = false,
    this.isLeader = false,
    this.isLocal = false,
    this.speaking = false,
    this.level = 0,
    this.micOn = false,
    this.hand = false,
    this.weak = false,
    this.thanks = 0,
  });

  final String identity;
  final String name;

  /// Fills a square; the stage clips it to a circle.
  final Widget face;
  final bool onStage;
  final bool isLeader;
  final bool isLocal;
  final bool speaking;

  /// Loudness 0..1 from LiveKit.
  final double level;
  final bool micOn;
  final bool hand;
  final bool weak;
  final int thanks;
}

/// Focus plus up to four guests.
const maxStageSeats = 5;

/// Where each seat goes. Pure, so it can be tested without pictures.
class StageSlot {
  const StageSlot(this.center, this.size, this.depth);
  final Offset center;
  final double size;

  /// 0 = front, 1 = back of the room (dimmer, smaller).
  final double depth;
}

/// Places [stage] (focus first) and [audience] in a box of [size].
List<StageSlot> layoutStage(Size size, int stage, int audience) {
  final out = <StageSlot>[];
  final w = size.width;
  final h = size.height;
  if (w <= 0 || h <= 0) return out;
  final hasAudience = audience > 0;
  // Stage part: upper 62 % with audience, else the whole height.
  final stageH = hasAudience ? h * 0.62 : h;
  final focusD = math.min(w * 0.46, stageH * 0.56).clamp(60.0, 360.0);
  final others = math.min(stage - 1, 4);
  // Guests sit beside the focus and in a row below its name, never on it.
  final d = others <= 0
      ? 0.0
      : math
          .min(focusD * 0.52, w / 2 - focusD / 2 - 10)
          .clamp(36.0, 200.0)
          .toDouble();
  final lowRow = others == 1 || others >= 3;
  final focusY = lowRow
      ? math.max(focusD / 2 + 8, stageH * 0.30)
      : stageH * (others > 0 ? 0.42 : 0.5);
  final focusC = Offset(w / 2, focusY);
  if (stage > 0) out.add(StageSlot(focusC, focusD, 0));
  if (others > 0) {
    // Name under the focus takes about 30 px.
    final lowY =
        math.min(focusC.dy + focusD / 2 + 36 + d / 2, stageH - d / 2 - 30);
    final sideX = math.min(focusD / 2 + d / 2 + 10, w / 2 - d / 2);
    final sideY = focusC.dy + focusD * 0.12;
    Offset side(int dir) => Offset(w / 2 + dir * sideX, sideY);
    final spots = switch (others) {
      1 => [Offset(w / 2, lowY)],
      2 => [side(-1), side(1)],
      3 => [side(-1), side(1), Offset(w / 2, lowY)],
      _ => [
          side(-1),
          side(1),
          Offset(w / 2 - d * 0.65, lowY),
          Offset(w / 2 + d * 0.65, lowY),
        ],
    };
    for (final c in spots) {
      out.add(StageSlot(c, d, 0));
    }
  }
  if (!hasAudience) return out;
  // Audience: rows on a floor that runs back, front row nearest.
  final floorTop = stageH + 6;
  final floorH = h - floorTop;
  var placed = 0;
  var row = 0;
  while (placed < audience) {
    final depth = (row / 3).clamp(0.0, 1.0).toDouble();
    final d = (54.0 - row * 9).clamp(30.0, 54.0).toDouble();
    final perRow = math.max(1, ((w - 24) / (d + 10)).floor() - row);
    final n = math.min(perRow, audience - placed);
    final y = h - 8 - d / 2 - row * (d * 0.86);
    if (y - d / 2 < floorTop - 2) {
      // No room left: the rest shares the back row (counted in "+N").
      break;
    }
    final span = n * (d + 10) - 10;
    final x0 = (w - span) / 2 + d / 2;
    for (var i = 0; i < n; i++) {
      out.add(StageSlot(Offset(x0 + i * (d + 10), y), d, depth));
    }
    placed += n;
    row++;
    if (floorH <= 0) break;
  }
  return out;
}

class LiveCircleStage extends StatefulWidget {
  const LiveCircleStage({
    super.key,
    required this.seats,
    required this.world,
    this.focus,
    this.onTap,
    this.onLongPress,
  });

  final List<StageSeat> seats;
  final String world;

  /// Identity in focus; null = first one speaking on the stage.
  final String? focus;
  final void Function(StageSeat seat)? onTap;
  final void Function(StageSeat seat)? onLongPress;

  @override
  State<LiveCircleStage> createState() => _LiveCircleStageState();
}

class _LiveCircleStageState extends State<LiveCircleStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  /// Stage first (focus at the front), then the audience: speakers and
  /// raised hands come forward so nobody waiting is hidden at the back.
  (List<StageSeat>, List<StageSeat>) _order() {
    final seats = widget.seats;
    var stage = seats.where((s) => s.onStage).toList();
    var audience = seats.where((s) => !s.onStage).toList();
    if (stage.isEmpty && audience.isNotEmpty) {
      stage = [audience.first];
      audience = audience.sublist(1);
    }
    String? focusId = widget.focus;
    if (focusId == null || !stage.any((s) => s.identity == focusId)) {
      final speaking = stage.where((s) => s.speaking).toList();
      focusId = speaking.isNotEmpty
          ? speaking.first.identity
          : stage
              .firstWhere((s) => s.isLeader, orElse: () => stage.first)
              .identity;
    }
    int rank(StageSeat s) => s.speaking ? 0 : (s.hand ? 1 : (s.micOn ? 2 : 3));
    stage.sort((a, b) {
      if (a.identity == focusId) return -1;
      if (b.identity == focusId) return 1;
      if (a.isLeader != b.isLeader) return a.isLeader ? -1 : 1;
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.identity.compareTo(b.identity);
    });
    // The stage holds the focus and four more; in an open round the others
    // sit in the front rows (they may still speak).
    if (stage.length > maxStageSeats) {
      audience = [...stage.sublist(maxStageSeats), ...audience];
      stage = stage.sublist(0, maxStageSeats);
    }
    // Stable order (sort is not stable): rank, then identity.
    audience.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.identity.compareTo(b.identity);
    });
    return (stage, audience);
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(widget.world);
    final order = _order();
    final stage = order.$1;
    final audience = order.$2;
    return LayoutBuilder(builder: (context, box) {
      final size = Size(box.maxWidth, box.maxHeight);
      final slots = layoutStage(size, stage.length, audience.length);
      final all = [...stage, ...audience];
      final shown = math.min(slots.length, all.length);
      final hidden = all.length - shown;
      final children = <Widget>[
        // Floor of the room: a soft light pool, nearer = brighter.
        if (audience.isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                  painter: _FloorPainter(accent, size.height * 0.62)),
            ),
          ),
      ];
      // Back seats first, so nearer ones lie on top.
      final idx = List.generate(shown, (i) => i)
        ..sort((a, b) => slots[b].depth.compareTo(slots[a].depth));
      for (final i in idx) {
        final seat = all[i];
        final slot = slots[i];
        children.add(AnimatedPositioned(
          key: ValueKey('seat-${seat.identity}'),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
          left: slot.center.dx - slot.size / 2,
          top: slot.center.dy - slot.size / 2,
          width: slot.size,
          height: slot.size + (i < stage.length ? 30 : 0),
          child: _Seat(
            seat: seat,
            size: slot.size,
            depth: slot.depth,
            accent: accent,
            breath: _breath,
            focus: i == 0,
            showName: i < stage.length,
            onTap: widget.onTap == null ? null : () => widget.onTap!(seat),
            onLongPress: widget.onLongPress == null
                ? null
                : () => widget.onLongPress!(seat),
          ),
        ));
      }
      if (hidden > 0) {
        children.add(Positioned(
          right: 12,
          bottom: 10,
          child: Semantics(
            label: '$hidden weitere hören zu',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: accent.withValues(alpha: 0.4)),
              ),
              child: Text('+$hidden',
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
            ),
          ),
        ));
      }
      return Stack(clipBehavior: Clip.none, children: children);
    });
  }
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.seat,
    required this.size,
    required this.depth,
    required this.accent,
    required this.breath,
    required this.focus,
    required this.showName,
    this.onTap,
    this.onLongPress,
  });

  final StageSeat seat;
  final double size;
  final double depth;
  final Color accent;
  final Animation<double> breath;
  final bool focus;
  final bool showName;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final name = seat.isLocal
        ? (seat.name.isEmpty ? 'Du' : '${seat.name} (Du)')
        : (seat.name.isEmpty ? 'Mitglied' : seat.name);
    final state = [
      if (seat.isLeader) 'leitet',
      if (seat.onStage && !seat.isLeader) 'auf der Bühne',
      if (seat.speaking) 'spricht',
      if (seat.hand) 'Hand gehoben',
      if (!seat.micOn) 'Mikrofon aus',
      if (seat.weak) 'schwache Verbindung',
    ].join(', ');
    final ring = size * (focus ? 0.035 : 0.05);
    final face = Padding(
      padding: EdgeInsets.all(ring + 2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            // Contact shadow: the circle stands in the room.
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: size * 0.16,
              offset: Offset(0, size * 0.06),
            ),
          ],
        ),
        child: ClipOval(child: SizedBox.expand(child: seat.face)),
      ),
    );
    Widget body = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: breath,
                builder: (_, __) => CustomPaint(
                  painter: _GlowRing(
                    color: accent,
                    level: seat.speaking ? seat.level.clamp(0.15, 1.0) : 0,
                    breath: breath.value,
                    width: ring,
                    leader: seat.isLeader,
                    calm: !seat.micOn,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: face),
          if (seat.hand)
            Positioned(
              right: 0,
              top: 0,
              child: _Badge(
                  icon: Icons.front_hand_rounded,
                  color: const Color(0xFFFFB300),
                  size: math.max(22, size * 0.2)),
            ),
          if (!seat.micOn && size >= 44)
            Positioned(
              right: size * 0.04,
              bottom: size * 0.04,
              child: _Badge(
                  icon: Icons.mic_off_rounded,
                  color: Colors.black.withValues(alpha: 0.7),
                  size: math.max(20, size * 0.17)),
            ),
          if (seat.thanks > 0 && size >= 44)
            Positioned(
              left: 0,
              top: 0,
              child: _Count(count: seat.thanks, accent: accent),
            ),
          // Role from profiles by the signed identity (crown, shield ...).
          if (size >= 36)
            Positioned(
              left: size * 0.02,
              bottom: size * 0.02,
              child: WbUserRoleBadge(
                identity: seat.identity,
                size: WbRoleBadgeSize.icon,
                iconSize: math.max(20, size * 0.2),
              ),
            ),
        ],
      ),
    );
    // Seats further back are a little dimmer, like in a real room.
    if (depth > 0) {
      body = Opacity(opacity: (1 - depth * 0.35).clamp(0.5, 1.0), child: body);
    }
    return Semantics(
      button: onTap != null,
      label: state.isEmpty ? name : '$name, $state',
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            body,
            if (showName)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: PlainText(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: focus ? 16 : 14,
                    fontWeight:
                        seat.isLeader ? FontWeight.w600 : FontWeight.w400,
                    shadows: const [Shadow(color: Colors.black, blurRadius: 6)],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.color, required this.size});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border:
              Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1),
        ),
        child: Icon(icon, size: size * 0.6, color: Colors.white),
      );
}

class _Count extends StatelessWidget {
  const _Count({required this.count, required this.accent});
  final int count;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: accent.withValues(alpha: 0.7)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.volunteer_activism, size: 12, color: accent),
          const SizedBox(width: 3),
          Text('$count',
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ]),
      );
}

/// Light ring around a face: a thin calm line at rest, a soft glow that
/// breathes slowly and grows with the voice while someone speaks.
class _GlowRing extends CustomPainter {
  _GlowRing({
    required this.color,
    required this.level,
    required this.breath,
    required this.width,
    required this.leader,
    required this.calm,
  });

  final Color color;
  final double level;
  final double breath;
  final double width;
  final bool leader;
  final bool calm;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - width / 2;
    if (r <= 0) return;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, width * 0.45)
      ..color = (leader ? const Color(0xFFEBBE3A) : color)
          .withValues(alpha: calm ? 0.28 : 0.55);
    canvas.drawCircle(c, r, base);
    if (level <= 0) return;
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * (1.2 + level * 1.6)
      ..maskFilter =
          MaskFilter.blur(BlurStyle.normal, width * (1.5 + level * 2.5))
      ..color = color.withValues(alpha: 0.35 + 0.35 * level + 0.1 * breath);
    canvas.drawCircle(c, r, glow);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * 0.8
      ..shader = SweepGradient(
        colors: [
          color.withValues(alpha: 0.95),
          Colors.white.withValues(alpha: 0.85),
          color.withValues(alpha: 0.95),
        ],
        transform: GradientRotation(breath * math.pi * 2),
      ).createShader(Rect.fromCircle(center: c, radius: r));
    canvas.drawCircle(c, r, line);
  }

  @override
  bool shouldRepaint(covariant _GlowRing old) =>
      old.level != level ||
      old.breath != breath ||
      old.color != color ||
      old.calm != calm ||
      old.leader != leader;
}

/// Soft light on the floor in front of the stage.
class _FloorPainter extends CustomPainter {
  _FloorPainter(this.color, this.top);
  final Color color;
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(-size.width * 0.2, top - 10, size.width * 1.2,
        size.height + size.height * 0.25);
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.6),
        radius: 0.9,
        colors: [
          color.withValues(alpha: 0.10),
          color.withValues(alpha: 0.03),
          Colors.transparent,
        ],
        stops: const [0, 0.55, 1],
      ).createShader(rect);
    canvas.drawOval(rect, paint);
    // The stage edge: a fine line of light.
    final edge = Paint()
      ..shader = LinearGradient(colors: [
        Colors.transparent,
        color.withValues(alpha: 0.45),
        Colors.transparent,
      ]).createShader(Rect.fromLTWH(0, top, size.width, 1))
      ..strokeWidth = 1;
    canvas.drawLine(
        Offset(size.width * 0.08, top), Offset(size.width * 0.92, top), edge);
  }

  @override
  bool shouldRepaint(covariant _FloorPainter old) =>
      old.color != color || old.top != top;
}
