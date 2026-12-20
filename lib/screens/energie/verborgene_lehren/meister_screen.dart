// Forgotten masters: who they were, why hardly anyone knows them, and their
// own words with the page they stand on.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/verborgene_lehren/meister.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import 'lehr_bausteine.dart';

class MeisterListeScreen extends StatelessWidget {
  const MeisterListeScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: 'Vergessene Meister',
        children: [
          const Text(
            'Frauen und Männer, die Gott ohne Umweg suchten. Viele wurden '
            'verboten, eingesperrt oder getötet. Hier sprechen sie selbst.',
            style: lehrText,
          ),
          for (final g in const [
            meisterChristen,
            meisterSufis,
            meisterIndien,
          ]) ...[
            WissenTitel(g),
            for (final m in meister)
              if (m.woher == g)
                BildZeile(
                  oben: m.wann,
                  titel: m.name,
                  unter: m.kurz,
                  bild: m.bild.datei,
                  onTap: () => Navigator.push<void>(
                    context,
                    MaterialPageRoute(builder: (_) => MeisterScreen(mensch: m)),
                  ),
                ),
          ],
        ],
      );
}

class MeisterScreen extends StatelessWidget {
  const MeisterScreen({super.key, required this.mensch});

  final Meister mensch;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: mensch.name,
        children: [
          Text(mensch.wann,
              style: const TextStyle(color: lehrGold, fontSize: 14)),
          const SizedBox(height: 8),
          Text(mensch.kurz, style: lehrOriginal),
          const SizedBox(height: 14),
          AktenBildKarte(WBWorld.energie, mensch.bild),
          Text(mensch.leben, style: lehrText),
          const SizedBox(height: 16),
          LehrKasten(titel: 'Warum kaum bekannt', text: mensch.warum),
          const WissenTitel('In eigenen Worten'),
          for (final w in mensch.worte)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: WBPanel(
                world: WBWorld.energie,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(w.deutsch, style: lehrOriginal),
                    const SizedBox(height: 10),
                    Text('„${w.original}“',
                        style: lehrText.copyWith(fontStyle: FontStyle.italic)),
                    const SizedBox(height: 8),
                    Text(
                        'Aus: ${w.fund.titel}. Ins heutige Deutsch für die '
                        'App übertragen.',
                        style: lehrSoft),
                    if (w.fund.nurLink)
                      QuelleLink(w.fund.titel, w.fund.url)
                    else
                      OriginalKnopf.fund(w.fund, satz: w.original),
                  ],
                ),
              ),
            ),
          const WissenTitel('Quellen'),
          for (final q in mensch.quellen) QuelleLink(q.name, q.url),
        ],
      );
}
