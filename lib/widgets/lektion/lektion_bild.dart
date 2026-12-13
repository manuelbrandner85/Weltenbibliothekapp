// Original photo or document above a lesson, with author and licence.

import '../../data/lektion_bilder.dart';
import '../../screens/shared/akten/akten_screen.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_material.dart';

class LektionBild extends StatelessWidget {
  const LektionBild({super.key, required this.world, required this.code});

  final WBWorld world;
  final String code;

  @override
  Widget build(BuildContext context) {
    final bild = lektionBilder[code];
    return bild == null
        ? const SizedBox.shrink()
        : AktenBildKarte(world, bild);
  }
}
