// Sterbende Sprachen: hear a language, see how many people speak it and learn
// one thing that only it knows.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/ursprung/vergessen/sprachen.dart';
import '../../../widgets/cinematic/wb_remote_asset.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/original_ton.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../planet/voelker_screen.dart';
import 'fund_teile.dart';

class SterbendeSprachenScreen extends StatelessWidget {
  const SterbendeSprachenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Sterbende Sprachen',
        children: [
          const Text(
              'Echte Stimmen aus Sprachen, die kaum noch jemand spricht. '
              'Manche werden gerade zurückgeholt.',
              style: fundText),
          for (final s in sterbendeSprachen) SprachBlock(s),
          const WissenTitel('Mehr Völker und Wörter'),
          WBLinkRow(
            accent: fundAkzent(context),
            link: WBTodayLink(
              icon: Icons.record_voice_over,
              label: 'Völker der Erde',
              sub: 'Ihre Geschichten, Wörter und ihr Wissen',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => const IndigenousLanguagesScreen()),
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
              'Alle Aufnahmen sind Ausschnitte von höchstens gut einer '
              'Minute, in der Lautstärke angeglichen. Die ganze Aufnahme '
              'steht hinter der Quelle. Sprecherzahlen sind Schätzungen oder '
              'Zählungen aus dem genannten Jahr.',
              style: fundLeise),
        ],
      );
}

class SprachBlock extends StatelessWidget {
  const SprachBlock(this.s, {super.key});
  final SterbendeSprache s;

  @override
  Widget build(BuildContext context) {
    final akzent = fundAkzent(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      WissenTitel(s.name),
      Text(s.ort, style: TextStyle(color: akzent, fontSize: 15)),
      Text(s.sprecher, style: fundLeise),
      const SizedBox(height: 8),
      OriginalTon(
        titel: s.tonText,
        ton: '${WBRemoteAsset.pagesBase}/${s.ton}',
        herkunft: s.urheber,
        url: s.tonQuelle,
        lizenz: s.lizenz,
      ),
      const SizedBox(height: 8),
      if (s.wort.isNotEmpty) ...[
        Text(s.wort,
            style: TextStyle(
                color: akzent, fontSize: 20, fontWeight: FontWeight.w600)),
        Text(s.bedeutung, style: fundText),
        const SizedBox(height: 8),
      ],
      Text(s.text, style: fundText),
      QuelleLink('Wikipedia', s.wiki),
      QuelleLink('Glottolog', s.glottolog),
    ]);
  }
}
