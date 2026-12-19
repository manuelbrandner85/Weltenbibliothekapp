// 4-Quadrant World-Switcher-Pill für die AppBar in Welt-Screens.
//
// Erlaubt schnelles Springen zwischen Materie/Energie/Vorhang/Ursprung
// ohne den Umweg übers Portal. Aktuelle Welt = großer farbiger Punkt mit
// vollem Namen, andere drei = kleinerer Punkt mit gut lesbarem Kurznamen.
// Tap auf eine andere Welt =
// pushReplacement auf den entsprechenden Wrapper.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../animations/world_transition_video.dart';
import '../screens/energie_world_wrapper.dart';
import '../screens/materie_world_wrapper.dart';
import '../screens/ursprung/ursprung_world_wrapper.dart';
import '../screens/vorhang/vorhang_world_wrapper.dart';
import '../services/haptic_service.dart';

class WorldSwitcherPill extends StatelessWidget {
  final String currentWorld;

  const WorldSwitcherPill({super.key, required this.currentWorld});

  static const _worlds = [
    ('materie', Color(0xFF1970FF), Icons.public),
    ('energie', Color(0xFF9E38FF), Icons.auto_awesome),
    ('vorhang', Color(0xFFEBBE3A), Icons.psychology),
    ('ursprung', Color(0xFF00E9BB), Icons.all_inclusive),
  ];

  /// Replaces the page on top of [navigator] by the world [to].
  static void open(
    NavigatorState navigator, {
    required String from,
    required String to,
  }) {
    if (to == from) return;
    Widget screen;
    switch (to) {
      case 'materie':
        screen = const MaterieWorldWrapper();
        break;
      case 'energie':
        screen = const EnergieWorldWrapper();
        break;
      case 'vorhang':
        screen = const VorhangWorldWrapper();
        break;
      case 'ursprung':
        screen = const UrsprungWorldWrapper();
        break;
      default:
        return;
    }
    HapticService.mediumImpact();
    // Cinematic transition: WorldTransitionVideo zeigt einen Portal-Effekt
    // in den Ziel-Welt-Farben bevor der Wrapper geladen wird. PushReplacement
    // damit der Stack nicht wächst beim mehrfachen Hin- und Her-Springen.
    navigator.pushReplacement(
      MaterialPageRoute(
        builder: (_) => WorldTransitionVideo(
            targetScreen: screen, targetWorld: to, fromWorld: from),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _worlds.map((w) {
          final isCurrent = w.$1 == currentWorld;
          return _WorldDot(
            world: w.$1,
            color: w.$2,
            icon: w.$3,
            isCurrent: isCurrent,
            onTap: () =>
                open(Navigator.of(context), from: currentWorld, to: w.$1),
          );
        }).toList(),
      ),
    );
  }
}

// Short display names for the other worlds in the pill.
const Map<String, String> _worldShortNames = {
  'materie': 'Mat.',
  'energie': 'En.',
  'vorhang': 'Vor.',
  'ursprung': 'Ur.',
};

/// Label under a world dot: the world the user is in carries its full name,
/// the other three a short one so the pill still fits the head bar.
String worldPillLabel(String world, {required bool isCurrent}) {
  if (world.isEmpty) return world;
  if (isCurrent) return world[0].toUpperCase() + world.substring(1);
  return _worldShortNames[world] ?? world;
}

/// Font size of the current world's name and of the other names.
const double kWorldPillCurrentFontSize = 10.5;
const double kWorldPillOtherFontSize = 10;

class _WorldDot extends StatelessWidget {
  final String world;
  final Color color;
  final IconData icon;
  final bool isCurrent;
  final VoidCallback onTap;

  const _WorldDot({
    required this.world,
    required this.color,
    required this.icon,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = worldPillLabel(world, isCurrent: isCurrent);
    // Lighter tint of the world color keeps the hue but reads clearly on the
    // dark glass (the pure blue of Materie is too dim for small text).
    final labelColor = Color.lerp(color, Colors.white, 0.3)!;
    return Tooltip(
      message: world[0].toUpperCase() + world.substring(1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: isCurrent ? 26 : 22,
                height: isCurrent ? 26 : 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurrent
                      ? color.withValues(alpha: 0.85)
                      : color.withValues(alpha: 0.22),
                  border: Border.all(
                    color: isCurrent ? color : color.withValues(alpha: 0.6),
                    width: isCurrent ? 1.5 : 1,
                  ),
                  boxShadow: isCurrent
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.55),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  icon,
                  size: isCurrent ? 14 : 12,
                  color: isCurrent ? Colors.white : labelColor,
                ),
              ),
              const SizedBox(height: 2),
              // World name label below the dot for discoverability.
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: GoogleFonts.inter(
                  fontSize: isCurrent
                      ? kWorldPillCurrentFontSize
                      : kWorldPillOtherFontSize,
                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                  color: isCurrent
                      ? labelColor
                      : Colors.white.withValues(alpha: 0.78),
                  letterSpacing: 0,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
