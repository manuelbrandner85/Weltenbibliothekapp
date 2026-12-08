import 'package:flutter/widgets.dart';

import '../../theme/wb_cinematic_tokens.dart';

/// Former layer of drawn light dots. The pages show real materials now, so
/// nothing floats in front of them any more.
class WBAmbientParticles extends StatelessWidget {
  const WBAmbientParticles({
    super.key,
    this.world = WBWorld.neutral,
    this.count = 40,
    this.maxRadius = 2.5,
    this.speed = 0.3,
  });

  final WBWorld world;
  final int count;
  final double maxRadius;
  final double speed;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
