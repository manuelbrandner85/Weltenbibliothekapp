// Plants of visions: rites, effect, risks and the law, without any recipe.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/heilkunde/entheogene.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/merk_knopf.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../energie/jahreslauf/jahreslauf_teile.dart';
import '../../shared/akten/akten_screen.dart';
import 'heilkunde_teile.dart';

class VisionenScreen extends StatelessWidget {
  const VisionenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Pflanzen der Visionen',
        children: [
          const Text(
            'Pflanzen, mit denen Völker seit Jahrtausenden ihre Götter, Ahnen '
            'und Geister suchten: woher sie kommen, was sie bewirken und wie '
            'gefährlich sie sind.',
            style: jlText,
          ),
          const HeilWarnung('Bitte zuerst lesen', visionsHinweis),
          const SizedBox(height: 10),
          for (final p in visionsPflanzen)
            JlBildZeile(
              bild: p.bild,
              titel: p.name,
              text: p.kurz,
              onTap: () => heilGeh(context, VisionsPflanzeScreen(pflanze: p)),
            ),
          const VisionsRegeln(),
          const HeilHinweis(),
        ],
      );
}

/// The five rules that protect anybody who comes near these plants.
class VisionsRegeln extends StatelessWidget {
  const VisionsRegeln({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Was immer gilt',
                style: jlText.copyWith(
                    color: jlGold, fontWeight: FontWeight.w600, fontSize: 18)),
            const SizedBox(height: 8),
            for (final r in visionsGrundregeln)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 9, right: 10),
                      child: CircleAvatar(radius: 3, backgroundColor: jlGold),
                    ),
                    Expanded(child: Text(r, style: jlText)),
                  ],
                ),
              ),
          ],
        ),
      );
}

class VisionsPflanzeScreen extends StatelessWidget {
  const VisionsPflanzeScreen({super.key, required this.pflanze});
  final Visionspflanze pflanze;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: pflanze.name,
        children: [
          AktenBildKarte(WBWorld.ursprung, pflanze.bild),
          Text(pflanze.lat,
              style:
                  jlText.copyWith(color: jlGold, fontStyle: FontStyle.italic)),
          Text(pflanze.herkunft, style: jlSub),
          MerkKnopf(quelle: 'heilkunde', id: 'vision/${pflanze.id}'),
          for (final a in pflanze.geschichte)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(a, style: jlText),
            ),
          JlAbschnitt('Wirkung', pflanze.wirkung),
          HeilWarnung('Gefahren und Schutz', pflanze.risiken),
          JlAbschnitt('Rechtslage in Deutschland', pflanze.recht,
              quellen: pflanze.quellen),
          const VisionsRegeln(),
          const HeilHinweis(),
        ],
      );
}
