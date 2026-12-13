// Small parts shared by the pages about the Raunächte and the festivals.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/akten/akten_modell.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

const jlGold = Color(0xFFEBBE3A);
const jlText = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const jlSub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

class JlKarte extends StatelessWidget {
  const JlKarte({super.key, required this.children, this.onTap});
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.energie,
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      );
}

/// Heading, text and the sources it rests on.
class JlAbschnitt extends StatelessWidget {
  const JlAbschnitt(this.titel, this.text,
      {super.key, this.quellen = const []});
  final String titel;
  final String text;
  final List<AktenQuelle> quellen;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WissenTitel(titel),
          Text(text, style: jlText),
          if (quellen.isNotEmpty) const SizedBox(height: 6),
          for (final q in quellen) QuelleLink(q.name, q.url),
        ],
      );
}

/// Opens a longer text on demand.
class JlAufklappen extends StatelessWidget {
  const JlAufklappen(this.titel, {super.key, required this.children});
  final String titel;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: Material(
          type: MaterialType.transparency,
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 12),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            iconColor: jlGold,
            collapsedIconColor: Colors.white54,
            title: Text(titel,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w600)),
            children: children,
          ),
        ),
      );
}

/// Row with the small version of a picture from the page server.
class JlBildZeile extends StatelessWidget {
  const JlBildZeile({
    super.key,
    required this.bild,
    required this.titel,
    required this.text,
    required this.onTap,
  });
  final AktenBild bild;
  final String titel;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    '${WBRemoteAsset.pagesBase}/${bild.datei}',
                    width: 72,
                    height: 72,
                    cacheHeight: 256,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: Color(0xFF1A1B1F),
                      child: SizedBox(
                        width: 72,
                        height: 72,
                        child: Icon(Icons.image_outlined,
                            color: Colors.white38, size: 24),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titel,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(text, style: jlSub),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Colors.white38),
              ],
            ),
          ),
        ),
      );
}
