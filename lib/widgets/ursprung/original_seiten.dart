// Original pages of a file, folded away until the reader wants to see them.

import '../../data/akten/akten_modell.dart';
import '../../screens/shared/akten/akten_screen.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_material.dart';

class OriginalSeiten extends StatelessWidget {
  const OriginalSeiten({
    super.key,
    required this.titel,
    required this.bilder,
    this.text = '',
    this.offen = false,
    this.world = WBWorld.ursprung,
  });

  final String titel;
  final String text;
  final List<AktenBild> bilder;

  /// Unfolded from the start.
  final bool offen;
  final WBWorld world;

  @override
  Widget build(BuildContext context) {
    if (bilder.isEmpty) return const SizedBox.shrink();
    return Material(
      type: MaterialType.transparency,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: offen,
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(top: 4),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          iconColor: const Color(0xFFEBBE3A),
          collapsedIconColor: Colors.white54,
          title: Text(titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w600)),
          children: [
            if (text.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(text,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 15, height: 1.5)),
              ),
            for (final b in bilder) AktenBildKarte(world, b),
          ],
        ),
      ),
    );
  }
}
