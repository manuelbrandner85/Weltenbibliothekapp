// Heilige Geometrie: the drawn shapes and the step-by-step construction in
// one place. The Merkaba is one of the shapes, with its origin one tap away,
// so it does not need its own page any more.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_tabs.dart';
import 'animated_sacred_geometry_screen.dart';
import 'lernreihen_index_screen.dart';
import 'sacred_geometry_constructor_screen.dart';

class HeiligeGeometrieScreen extends StatelessWidget {
  const HeiligeGeometrieScreen({super.key, this.startReiter = 0});

  /// 0 Formen ansehen, 1 Schritt für Schritt bauen.
  final int startReiter;

  static const reiter = ['Formen ansehen', 'Selbst bauen'];

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: WBWorld.energie,
        backgroundColor: const Color(0xFF070608),
        appBar: WBGlassAppBar(
          title: 'Heilige Geometrie',
          world: WBWorld.energie,
          actions: [
            IconButton(
              tooltip: 'Lernreihe Heilige Geometrie',
              icon: const Icon(Icons.school_outlined, color: Colors.white),
              onPressed: () async {
                final ok = await oeffneLernreihe(context, Lernreihe.geometrie);
                if (!ok && context.mounted) {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const LernreihenIndexScreen()),
                  );
                }
              },
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: WBTabbedView(
              world: WBWorld.energie,
              labels: reiter,
              start: startReiter.clamp(0, reiter.length - 1),
              pages: const [
                AnimatedSacredGeometryScreen(eingebettet: true),
                SacredGeometryConstructorScreen(eingebettet: true),
              ],
            ),
          ),
        ),
      );
}
