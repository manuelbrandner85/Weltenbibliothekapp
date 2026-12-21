// Start page of the area Heilkunde.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/heilmethoden.dart';
import '../../../data/heilkunde/alltag.dart';
import '../../../data/heilkunde/entheogene.dart';
import '../../../data/heilkunde/ernaehrung.dart';
import '../../../data/heilkunde/hausmittel.dart';
import '../../../data/heilkunde/heilkunde_modell.dart';
import '../../../data/heilkunde/pflanzen.dart';
import '../../../data/heilkunde/traditionen.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../energie/ausbau/heilmethoden_screen.dart';
import '../../energie/jahreslauf/jahreslauf_teile.dart';
import 'hausapotheke_screen.dart';
import 'hausmittel_screen.dart';
import 'heilkunde_teile.dart';
import 'pflanzen_screen.dart';
import 'studien_screen.dart';
import 'tagesplan_screen.dart';
import 'visionen_screen.dart';
import 'wissen_screens.dart';

class HeilkundeScreen extends StatelessWidget {
  const HeilkundeScreen({super.key});

  HeilPflanze _pflanze(String id) => heilPflanzen.firstWhere((p) => p.id == id);

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Heilkunde',
        children: [
          const Text(
            'Altes Wissen über Pflanzen, Hausmittel und einen gesunden Alltag.',
            style: jlText,
          ),
          const SizedBox(height: 10),
          JlBildZeile(
            bild: _pflanze('kamille').bild,
            titel: 'Heilpflanzen',
            text: '${heilPflanzen.length} Pflanzen erkennen und richtig nutzen',
            onTap: () => heilGeh(context, const PflanzenScreen()),
          ),
          JlBildZeile(
            bild: _pflanze('holunder').bild,
            titel: 'Kräuter-Jahr',
            text: 'Was du im ${monatsnamen[DateTime.now().month - 1]} '
                'draußen findest',
            onTap: () => heilGeh(context, const KraeuterJahrScreen()),
          ),
          JlBildZeile(
            bild: pflanzenZu(hausmittelThemen.first).first.bild,
            titel: 'Hausmittel',
            text: '${hausmittelThemen.length} Beschwerden, und wann du zum '
                'Arzt gehst',
            onTap: () => heilGeh(context, const HausmittelScreen()),
          ),
          JlBildZeile(
            bild: heiltraditionen.first.bild,
            titel: 'Heilkunde der Völker',
            text: 'Vom alten Ägypten bis Australien',
            onTap: () => heilGeh(context, const TraditionenScreen()),
          ),
          JlBildZeile(
            bild: visionsPflanzen.first.bild,
            titel: 'Pflanzen der Visionen',
            text: '${visionsPflanzen.length} Pflanzen der Schamanen: Rituale, '
                'Wirkung, Gefahren',
            onTap: () => heilGeh(context, const VisionenScreen()),
          ),
          JlBildZeile(
            bild: heilmethodenBild,
            titel: 'Unterdrückte Heilmethoden',
            text: '${heilFaelle.length} Akten von Tesla bis Hamer, beide '
                'Versionen',
            onTap: () => heilGeh(context, const HeilmethodenScreen()),
          ),
          JlBildZeile(
            bild: ernaehrungThemen.first.bild,
            titel: 'Natürlich essen',
            text: 'Einfache Küche und was gerade reif ist',
            onTap: () => heilGeh(context, const ErnaehrungScreen()),
          ),
          JlBildZeile(
            bild: tagesplanBild,
            titel: 'Mein Tagesplan',
            text: 'Kleine Gewohnheiten zum Abhaken',
            onTap: () => heilGeh(context, const TagesplanScreen()),
          ),
          JlBildZeile(
            bild: apothekeBild,
            titel: 'Hausapotheke',
            text: 'Was du im Haus haben solltest',
            onTap: () => heilGeh(context, const HausapothekeScreen()),
          ),
          JlBildZeile(
            bild: studienBild,
            titel: 'Studien',
            text: 'Die neuesten Forschungsarbeiten zu jeder Pflanze',
            onTap: () => heilGeh(context, const StudienScreen()),
          ),
          const HeilHinweis(),
        ],
      );
}
