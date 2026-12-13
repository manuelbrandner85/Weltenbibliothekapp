// Home remedies by complaint, always with the point at which a doctor helps.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/heilkunde/hausmittel.dart';
import '../../../data/heilkunde/heilkunde_modell.dart';
import '../../../data/heilkunde/pflanzen.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/merk_knopf.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../energie/jahreslauf/jahreslauf_teile.dart';
import 'heilkunde_teile.dart';
import 'pflanzen_screen.dart';

List<HeilPflanze> pflanzenZu(HausmittelThema h) => [
      for (final id in h.pflanzen)
        for (final p in heilPflanzen)
          if (p.id == id) p,
    ];

class HausmittelZeile extends StatelessWidget {
  const HausmittelZeile(this.thema, {super.key});
  final HausmittelThema thema;

  @override
  Widget build(BuildContext context) => JlBildZeile(
        bild: pflanzenZu(thema).first.bild,
        titel: thema.name,
        text: thema.kurz,
        onTap: () => heilGeh(context, HausmittelThemaScreen(thema: thema)),
      );
}

class HausmittelScreen extends StatelessWidget {
  const HausmittelScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Hausmittel',
        children: [
          const Text(
            'Was plagt dich? Bei jedem Thema steht auch, wann du zum Arzt '
            'gehen solltest.',
            style: jlText,
          ),
          const SizedBox(height: 10),
          for (final h in hausmittelThemen) HausmittelZeile(h),
          const HeilHinweis(),
        ],
      );
}

class HausmittelThemaScreen extends StatelessWidget {
  const HausmittelThemaScreen({super.key, required this.thema});
  final HausmittelThema thema;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: thema.name,
        children: [
          Text(thema.kurz, style: jlText),
          MerkKnopf(quelle: 'heilkunde', id: 'hausmittel/${thema.id}'),
          if (thema.notruf.isNotEmpty) HeilWarnung('Notfall', thema.notruf),
          HeilWarnung('Wann zum Arzt', thema.arzt),
          for (final m in thema.mittel) ...[
            WissenTitel(m.name),
            Text(m.soGehtEs, style: jlText),
            const SizedBox(height: 8),
            Text('Achtung: ${m.hinweis}', style: jlSub),
          ],
          const WissenTitel('Pflanzen dazu'),
          for (final p in pflanzenZu(thema)) PflanzenZeile(p),
          const HeilHinweis(),
        ],
      );
}
