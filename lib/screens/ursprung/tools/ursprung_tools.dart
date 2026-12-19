// All tools of Ursprung on one page, grouped like the Materie tools.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/wb/wb_box_decoration.dart';
import '../../materie/tools/osint_tools_hub.dart';
import '../../shared/world_tools_screen.dart';
import '../nature_place_screen.dart';
import '../quantenphysik_screen.dart';
import '../wortlinie_screen.dart';
import 'breath_hold_timer_screen.dart';
import 'breathmaster_screen.dart';
import 'gateway_room_screen.dart';
import 'reality_architect_screen.dart';
import 'rv_trainer_screen.dart';

final kUrsprungTools = <MaterieToolTile>[
  MaterieToolTile(
    'atem',
    Icons.air_rounded,
    'Atem',
    'Ruhig atmen und den Atem anhalten',
    [
      MaterieTool(
        'ursprung_atemmeister',
        'Atemmeister',
        'Vier ruhige Atemrhythmen. Eine Kugel zeigt dir, wann du einatmest, '
            'hältst und ausatmest. Hör auf, wenn dir schwindlig wird.',
        (_) => const BreathmasterScreen(),
      ),
      MaterieTool(
        'ursprung_atem_anhalten',
        'Atem anhalten',
        'Training im Atemanhalten mit Bestzeit und Verlauf. Übe nur sitzend '
            'oder liegend und nie im oder am Wasser.',
        (_) => const BreathHoldTimerScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'gateway',
    Icons.door_sliding_outlined,
    'Bewusstsein',
    'Gateway, Fernwahrnehmung und Vorstellungskraft',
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
      MaterieTool(
        'ursprung_realitaet',
        'Realitäts-Architekt',
        'Du fasst ein Ziel in sechs Schritten in Worte und stellst es dir '
            'genau vor.',
        (_) => const RealityArchitectScreen(),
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
        intro: 'Hier übst du selbst: Atem, Stille, Wahrnehmung und kleine '
            'Versuche. Verwandte Werkzeuge liegen unten als Reiter.',
        tiles: kUrsprungTools,
      );
}
