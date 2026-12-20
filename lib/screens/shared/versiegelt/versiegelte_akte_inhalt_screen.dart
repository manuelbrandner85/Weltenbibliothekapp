// An opened file: what is told, what is proven, the originals and how the
// puzzle worked out.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/versiegelt/versiegelte_akte.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../wissen/eine_ebene_tiefer_screen.dart' show OriginalKarte;
import '../akten/akten_screen.dart';

const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _sub = TextStyle(color: Color(0xFFB9B6BE), fontSize: 14, height: 1.4);

class VersiegelteAkteInhaltScreen extends StatelessWidget {
  const VersiegelteAkteInhaltScreen({
    super.key,
    required this.world,
    required this.akte,
  });

  final WBWorld world;
  final VersiegelteAkte akte;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: world,
        title: 'Akte ${akte.zeichen}',
        children: [
          Text(akte.titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  height: 1.3,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(akte.zeit, style: _sub),
          const SizedBox(height: 14),
          Text(akte.kurz, style: _text),
          const SizedBox(height: 18),
          AktenBildKarte(world, akte.raetselBilder.first),
          const WissenTitel('Was erzählt wird'),
          Text(akte.erzaehlt, style: _text),
          const SizedBox(height: 20),
          const WissenTitel('Was belegt ist'),
          Text(akte.belegt, style: _text),
          for (final a in akte.abschnitte) ...[
            const SizedBox(height: 22),
            WissenTitel(a.titel),
            Text(a.text, style: _text),
            if (a.bilder.isNotEmpty) const SizedBox(height: 14),
            for (final b in a.bilder) AktenBildKarte(world, b),
          ],
          const SizedBox(height: 26),
          WissenTitel(
              akte.originale.length == 1 ? 'Das Original' : 'Die Originale'),
          const SizedBox(height: 4),
          for (final w in akte.originale) OriginalKarte(world: world, werk: w),
          const SizedBox(height: 10),
          const WissenTitel('So löst sich das Rätsel'),
          Text(akte.aufloesung, style: _text),
          const SizedBox(height: 22),
          const WissenTitel('Selbst nachlesen'),
          for (final q in akte.quellen) QuelleLink(q.name, q.url),
        ],
      );
}
