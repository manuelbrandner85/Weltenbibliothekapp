// The Merkaba, turned by hand, and where its name comes from.

import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_turntable.dart';
import '../../widgets/ursprung/merkaba_herkunft.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_material.dart';
import '../../widgets/restriction_gate.dart';

class MerkabaScreen extends StatelessWidget {
  const MerkabaScreen({super.key});

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBScaffold(
        world: WBWorld.energie,
        appBar: const WBGlassAppBar(world: WBWorld.energie, title: 'Merkaba'),
        body: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: (box.maxHeight * .62).clamp(260, 520).toDouble(),
                  child: const WBTurntableStage(
                    atlas: 'assets/models/turntables/sacred_merkaba.webp',
                    semanticLabel: '3D-Merkaba',
                    accent: Color(0xFFFFD479),
                  ),
                ),
                const MerkabaHerkunft(),
              ],
            ),
          ),
        ),
      );
}
