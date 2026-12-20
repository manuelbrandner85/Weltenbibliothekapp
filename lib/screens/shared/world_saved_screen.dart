// Saved things of one world. Since all worlds share one page, this is that
// page with the world already chosen.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../gespeichert/gespeichert_screen.dart';

class WorldSavedScreen extends StatelessWidget {
  const WorldSavedScreen({super.key, required this.world});

  final WBWorld world;

  @override
  Widget build(BuildContext context) => GespeichertScreen(
      welt: world == WBWorld.neutral ? null : world.name);
}
