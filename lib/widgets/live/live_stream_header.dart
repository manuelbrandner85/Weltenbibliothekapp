// Head of the live room of a world: world sign, LIVE sign, who is there,
// countdown to the next date and the buttons. Only shows what it is given,
// so the same head works in all four worlds and in tests.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/live_room.dart' show liveRoomLabel, worldNames;
import '../../services/live_schedule_service.dart';
import '../../services/world_today.dart' show dayAndTime;
import 'compact_icon_button.dart';
import 'live_picture.dart';

/// Sign of a world, the same in the live head and in the live room.
IconData liveWorldIcon(String world) => switch (world) {
      'materie' => Icons.hexagon_rounded,
      'vorhang' => Icons.nights_stay_rounded,
      'ursprung' => Icons.eco_rounded,
      _ => Icons.auto_awesome_rounded,
    };

/// Who is in the room, in one short line.
String livePresentText(List<String> present) {
  if (present.isEmpty) return 'Gerade ist niemand live.';
  final names = present.take(3).join(', ');
  final more = present.length - 3;
  return more > 0 ? 'Live: $names und $more weitere' : 'Live: $names';
}

class LiveStreamHeader extends StatelessWidget {
  const LiveStreamHeader({
    super.key,
    required this.world,
    required this.accent,
    required this.present,
    required this.next,
    required this.now,
    required this.onJoin,
    required this.onDates,
    this.onReplays,
    this.compact = false,
  });

  final String world;
  final Color accent;

  /// Names of the people in the room now.
  final List<String> present;

  /// Next planned talk, if any.
  final LiveSchedule? next;
  final DateTime now;
  final VoidCallback onJoin;
  final VoidCallback onDates;

  /// Opens the recordings. Null hides the link: there is nothing to show
  /// until real recordings exist for this world.
  final VoidCallback? onReplays;

  /// One slim line while somebody writes, so the chat keeps its room.
  final bool compact;

  bool get live => present.isNotEmpty;

  Widget _joinButton() => LiveTooltip(
        world: world,
        excludeFromSemantics: true,
        message: live
            ? 'Dem laufenden Gespräch beitreten'
            : 'Selbst ein Live-Gespräch beginnen',
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.black,
            // 36 px visible, padded to a 48 px touch target.
            minimumSize: Size(64, compact ? 32 : LiveControlSizes.visual),
            padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 14),
            tapTargetSize: MaterialTapTargetSize.padded,
            visualDensity: VisualDensity.standard,
            textStyle: compact
                ? const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)
                : null,
          ),
          onPressed: onJoin,
          child: Semantics(
            label: live ? 'Live beitreten' : 'Live starten',
            excludeSemantics: true,
            child: Text(live ? 'Beitreten' : 'Live starten'),
          ),
        ),
      );

  Widget _slim() => Container(
        color: Colors.black.withValues(alpha: 0.55),
        padding: const EdgeInsets.only(left: 16, right: 12),
        child: Row(
          children: [
            if (live) ...[const LiveSign(), const SizedBox(width: 8)],
            Expanded(
              child: PlainText(
                live ? present.join(', ') : liveRoomLabel(world),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
            const SizedBox(width: 8),
            _joinButton(),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (compact) return _slim();
    const small = TextStyle(color: Colors.white, fontSize: 14);
    final link = TextButton.styleFrom(
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      // 36 px visible, padded to a 48 px touch target.
      minimumSize: const Size(44, LiveControlSizes.visual),
      tapTargetSize: MaterialTapTargetSize.padded,
      alignment: Alignment.centerLeft,
    );
    final date = next;
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(child: LivePicture.room(world, shade: 0.6)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Semantics(
                      label: 'Welt ${worldNames[world] ?? world}',
                      child: Container(
                        width: LiveControlSizes.visual,
                        height: LiveControlSizes.visual,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.55),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.8),
                            width: LiveControlSizes.border,
                          ),
                        ),
                        child: Icon(
                          liveWorldIcon(world),
                          color: accent,
                          // World emblem, not a control: keeps its art.
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  liveRoomLabel(world),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (live) ...[
                                const SizedBox(width: 8),
                                const LiveSign(),
                              ],
                            ],
                          ),
                          PlainText(
                            livePresentText(present),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: small,
                          ),
                          if (!live && date != null)
                            Semantics(
                              liveRegion: true,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.timer_outlined,
                                    size: 16,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      startsInText(date.when, now),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: accent,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _joinButton(),
                  ],
                ),
                Wrap(
                  spacing: 16,
                  children: [
                    LiveTooltip(
                      world: world,
                      excludeFromSemantics: true,
                      message: 'Geplante Gespräche ansehen oder eins planen',
                      child: TextButton(
                        style: link,
                        onPressed: onDates,
                        child: Semantics(
                          label: date == null
                              ? 'Termin planen'
                              : 'Termine ansehen. Nächster Termin: '
                                  '${date.topic}, ${dayAndTime(date.when, now)}',
                          excludeSemantics: true,
                          child: PlainText(
                            date == null
                                ? 'Termin planen'
                                : 'Nächster Termin: ${dayAndTime(date.when, now)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    if (onReplays != null)
                      LiveTooltip(
                        world: world,
                        excludeFromSemantics: true,
                        message: 'Frühere Gespräche nachschauen',
                        child: TextButton(
                          style: link,
                          onPressed: onReplays,
                          child: const Text('Aufzeichnungen ansehen'),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The LIVE sign: pulsing red dot and white text on a dark ground.
class LiveSign extends StatefulWidget {
  const LiveSign({super.key});

  @override
  State<LiveSign> createState() => _LiveSignState();
}

class _LiveSignState extends State<LiveSign>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Jetzt live',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: WBBoxDecoration(
            color: Colors.black.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE53935), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: Tween(begin: 0.45, end: 1.0).animate(_pulse),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFFF3B30),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'LIVE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      );
}
