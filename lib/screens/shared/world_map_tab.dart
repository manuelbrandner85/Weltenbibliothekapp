import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../widgets/wb/wb_box_decoration.dart';
import 'unified_world_map_screen.dart';

/// Map of a world with the way to the map of all four worlds above it.
class WorldMapTab extends StatelessWidget {
  const WorldMapTab({super.key, required this.world, required this.child});

  final WBWorld world;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextButton.icon(
              icon: const Icon(Icons.layers_outlined, size: 20),
              label: const Text('Alle vier Welten'),
              style: TextButton.styleFrom(
                foregroundColor: context.wb.palette(world).primary,
              ),
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => UnifiedWorldMapScreen(world: world.name),
                ),
              ),
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
