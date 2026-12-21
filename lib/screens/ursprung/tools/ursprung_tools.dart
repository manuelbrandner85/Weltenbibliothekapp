// All tools of Ursprung on one page, grouped like the Materie tools.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/wb/wb_box_decoration.dart';
import '../../materie/tools/osint_tools_hub.dart';
import '../../shared/world_tools_screen.dart';
import '../nature_place_screen.dart';
import '../quantenphysik_screen.dart';
import '../wortlinie_screen.dart';
import 'gateway_room_screen.dart';
import 'rv_trainer_screen.dart';

final kUrsprungTools = <MaterieToolTile>[
  MaterieToolTile(
    'gateway',
    Icons.door_sliding_outlined,
    'Gateway und Fernwahrnehmung',
    'Zwei Übungen nach Akten der CIA',
    [
      MaterieTool(
        'ursprung_gateway',
        'Gateway-Kammer',
        'Geführte Meditation mit zwei Tönen nach dem Gateway-Bericht der CIA '
            'von 1983. Du wählst Stufe und Dauer. Nimm Kopfhörer.',
        (_) => const GatewayRoomScreen(),
      ),
      MaterieTool(
        'ursprung_fernwahrnehmung',
        'Fernwahrnehmung',
        'Übung nach Ingo Swann: Du beschreibst ein verborgenes Bild und '
            'siehst danach, was es war. Ob es mehr als Zufall ist, ist nicht '
            'belegt.',
        (_) => const RvTrainerScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'assets/live/nature_wald.webp',
    Icons.forest,
    'Naturorte',
    'Wald, Meer, Moor und Höhle hören',
    [
      MaterieTool(
        'ursprung_naturorte',
        'Naturorte',
        'Eine Landschaft mit ihrem echten Klang. Du wählst, nach welcher Zeit '
            'der Ton von selbst ausgeht.',
        (_) => const NaturePlacesScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'sprachen',
    Icons.account_tree_outlined,
    'Ursprungs-Linie',
    'Woher ein Wort kommt',
    [
      MaterieTool(
        'ursprung_wortlinie',
        'Ursprungs-Linie',
        'Gib ein Wort ein. Du siehst Schritt für Schritt, aus welchen Sprachen '
            'es stammt, und wann es zuerst erwähnt wurde. Quellen: Wiktionary, '
            'Wikidata und Wikipedia.',
        (_) => const WortlinieScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'quanten',
    Icons.blur_on_rounded,
    'Quantenphysik',
    'Doppelspalt, Tunneln und Unschärfe ausprobieren',
    [
      MaterieTool(
        'ursprung_quanten',
        'Quantenphysik',
        'Vier Versuche zum Ausprobieren, darunter der Doppelspalt und die '
            'Welle in einem Kasten. Du änderst die Werte und siehst sofort, '
            'was passiert.',
        (_) => const QuantenphysikScreen(),
      ),
    ],
  ),
];

/// The tool page of Ursprung.
class UrsprungToolsScreen extends StatelessWidget {
  const UrsprungToolsScreen({super.key});

  @override
  Widget build(BuildContext context) => WorldToolsScreen(
        world: WBWorld.ursprung,
        intro: 'Hier probierst du selbst aus: Stille, Wahrnehmung, Wörter und '
            'kleine Versuche. Atemübungen findest du in Energie unter Spirit. Verwandte Werkzeuge liegen unten als Reiter.',
        tiles: kUrsprungTools,
      );
}
