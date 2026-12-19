// "Sternenkammer": the photo of the observatory, and above it one star for
// every achievement that was unlocked. A tap on a star names the achievement.
// Positions come from the id, so a star always stands at the same place.

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/achievement_service.dart';

/// Place of a star in the sky part of the picture, 0..1 in both axes.
Offset sternOrt(String id) {
  var h = 0;
  for (final c in id.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  final r = math.Random(h);
  return Offset(0.08 + r.nextDouble() * 0.84, 0.06 + r.nextDouble() * 0.5);
}

class SternenkammerScreen extends StatefulWidget {
  const SternenkammerScreen({super.key});

  @override
  State<SternenkammerScreen> createState() => _SternenkammerScreenState();
}

class _SternenkammerScreenState extends State<SternenkammerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _funkeln =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))
        ..repeat();
  Achievement? _gewaehlt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) _funkeln.stop();
  }

  @override
  void dispose() {
    _funkeln.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final service = AchievementService();
    final errungen = service.unlockedAchievements;
    final alle = service.allAchievements.length;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Die Sternenkammer'),
      ),
      extendBodyBehindAppBar: true,
      body: LayoutBuilder(builder: (context, box) {
        return Stack(fit: StackFit.expand, children: [
          Image.asset('assets/images/geheim/sterne.jpg',
              fit: BoxFit.cover,
              semanticLabel: 'Sternwarte mit offener Kuppel'),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x33000000),
                  Color(0xDD000000)
                ],
                stops: [0, 0.5, 1],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _funkeln,
            builder: (context, _) => Stack(children: [
              for (final a in errungen)
                () {
                  final o = sternOrt(a.id);
                  final phase = (o.dx * 7 + o.dy * 3) % 1;
                  final glanz = 0.65 +
                      0.35 * math.sin((_funkeln.value + phase) * math.pi * 2);
                  final gross = a.rarity.index >= 2 ? 16.0 : 11.0;
                  return Positioned(
                    left: o.dx * box.maxWidth - 22,
                    top: o.dy * box.maxHeight - 22,
                    child: Semantics(
                      button: true,
                      label: 'Stern: ${a.name}',
                      child: GestureDetector(
                        onTap: () => setState(() => _gewaehlt = a),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: Container(
                              width: gross,
                              height: gross,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: glanz),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFE7A8)
                                        .withValues(alpha: 0.8 * glanz),
                                    blurRadius: gross * 1.6,
                                    spreadRadius: gross * 0.2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }(),
            ]),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 28,
            child: SafeArea(
              top: false,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(
                  errungen.isEmpty
                      ? 'Noch kein Stern. Jeder Erfolg, den du erringst, '
                          'leuchtet hier auf.'
                      : '${errungen.length} von $alle Erfolgen leuchten an '
                          'deinem Himmel.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16, height: 1.4),
                ),
                if (_gewaehlt != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xCC14110F),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x66E7C77A)),
                    ),
                    child: Column(children: [
                      Text(_gewaehlt!.name,
                          style: const TextStyle(
                              color: Color(0xFFE7C77A),
                              fontSize: 17,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(_gewaehlt!.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14)),
                    ]),
                  ),
                ],
              ]),
            ),
          ),
        ]);
      }),
    );
  }
}
