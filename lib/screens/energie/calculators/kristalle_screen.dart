// Kristalle: one place for all crystal tools, in three tabs.
//
// „Stein finden“ holds the finder, the combiner and the birth stone,
// „Sammlung“ the own stones, „Foto“ the photo check. The old screens stay
// as they are and are only shown without their own title bar. The lexicon
// of all stones opens from the title bar.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_tabs.dart';
import 'birthstone_matcher_screen.dart';
import 'crystal_combiner_screen.dart';
import 'crystal_finder_screen.dart';
import 'crystal_photo_id_screen.dart';
import 'my_crystals_screen.dart';
import 'new_spirit_tool_screens.dart' show CrystalDatabaseScreen;

class KristalleScreen extends StatefulWidget {
  const KristalleScreen({super.key, this.startReiter = 0});

  /// 0 Stein finden, 1 Sammlung, 2 Foto.
  final int startReiter;

  @override
  State<KristalleScreen> createState() => _KristalleScreenState();
}

class _KristalleScreenState extends State<KristalleScreen> {
  static const reiter = ['Stein finden', 'Sammlung', 'Foto'];

  @override
  Widget build(BuildContext context) {
    final start = widget.startReiter.clamp(0, reiter.length - 1);
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      appBar: WBGlassAppBar(
        title: 'Kristalle',
        world: WBWorld.energie,
        actions: [
          IconButton(
            tooltip: 'Alle Steine im Lexikon',
            icon: const Icon(Icons.menu_book_outlined, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CrystalDatabaseScreen()),
            ),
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
            start: start,
            pages: const [
              _SteinFinden(),
              MyCrystalsScreen(eingebettet: true),
              CrystalPhotoIdScreen(eingebettet: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Finder, combiner and birth stone: three ways to the right stone.
class _SteinFinden extends StatelessWidget {
  const _SteinFinden();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(top: 8),
        child: WBTabbedView(
          world: WBWorld.energie,
          labels: ['Nach Wunsch', 'Zwei Steine', 'Geburtsstein'],
          pages: [
            CrystalFinderScreen(eingebettet: true),
            CrystalCombinerScreen(eingebettet: true),
            BirthstoneMatcherScreen(eingebettet: true),
          ],
        ),
      );
}
