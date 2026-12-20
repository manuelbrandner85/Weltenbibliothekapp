// The tools of Vorhang, grouped like the Materie tools: what checks something
// stands on the page "Werkzeuge", what one practises on the page "Übungen".
// Each tool is on one of the two pages only, and each page links the other.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../materie/tools/osint_tools_hub.dart';
import '../../shared/world_tools_screen.dart';
import '../bilder_luegen_screen.dart';
import '../gespraech_screen.dart';
import '../manipulation_detector_screen.dart';
import '../quellen_muster_screen.dart';
import '../see_through_screen.dart';
import '../verhandlung_screen.dart';
import '../versuche_screen.dart';
import 'koerpersprache_decoder_screen.dart';

/// Page "Werkzeuge": checking texts, people and pictures.
final kVorhangPruefen = <MaterieToolTile>[
  MaterieToolTile(
    'detektor',
    Icons.manage_search_rounded,
    'Texte prüfen',
    'Druckmittel in Texten und Quellen erkennen',
    [
      MaterieTool(
        'vorhang_detektor',
        'Manipulations-Detektor',
        'Füge einen Text ein, zum Beispiel eine Werbung, eine Rede oder eine '
            'Nachricht. Die App zeigt, welche Druckmittel darin stecken, und '
            'markiert die Stellen. Ein Treffer ist ein Hinweis, kein Urteil.',
        (_) => const ManipulationDetectorScreen(),
      ),
      MaterieTool(
        'vorhang_quellen',
        'Muster der Quellen',
        'Zeigt, welche Druckmittel in geprüften Texten einer Quelle oft '
            'vorkommen. Eine Quelle erscheint erst, wenn drei verschiedene '
            'Leser Texte von ihr geprüft haben.',
        (_) => const QuellenMusterScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'koerpersprache',
    Icons.accessibility_new_rounded,
    'Menschen lesen',
    'Körpersprache mit Bild und Quiz',
    [
      MaterieTool(
        'vorhang_koerpersprache',
        'Körpersprache',
        'Zeichen mit Bild: was sie bedeuten können, was sie nicht beweisen '
            'und wie sie in anderen Ländern verstanden werden. Dazu ein '
            'kleines Bilderquiz.',
        (_) => const KoerperspracheDecoderScreen(),
      ),
    ],
  ),
];

/// Page "Übungen": try it yourself.
final kVorhangUebungen = <MaterieToolTile>[
  MaterieToolTile(
    'assets/live/scene_schuld.webp',
    Icons.forum_outlined,
    'Gespräche üben',
    'Antworten, Verhandeln und Tricks im Alltag',
    [
      MaterieTool(
        'vorhang_gespraeche',
        'Gespräche durchspielen',
        'Du bist in einem schwierigen Gespräch und wählst deine Antwort. '
            'Danach siehst du, wie es weitergeht und welcher Trick im Spiel '
            'war.',
        (_) => const GespraecheScreen(),
      ),
      MaterieTool(
        'vorhang_verhandeln',
        'Verhandeln üben',
        'Übe eine Verhandlung Runde für Runde, etwa um Gehalt, Miete oder ein '
            'gebrauchtes Auto. Du kannst auch gleich frei mit der KI '
            'verhandeln.',
        (_) => const VerhandlungenScreen(),
      ),
      MaterieTool(
        'vorhang_durchschaut',
        'Durchschaut?',
        'Kurze Szenen aus dem Alltag. Du findest den Trick, der darin '
            'steckt, und bekommst danach eine gute Antwort darauf.',
        (_) => const SeeThroughScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'assets/live/scene_gruppe.webp',
    Icons.groups,
    'Versuche zum Mitmachen',
    'Milgram, Asch und andere',
    [
      MaterieTool(
        'vorhang_versuche',
        'Versuche',
        'Milgram, Asch, die Zuschauer und Stanford Schritt für Schritt. Du '
            'entscheidest zuerst selbst und liest danach, was damals '
            'herauskam. Nichts wird gespeichert oder gesendet.',
        (_) => const VersucheScreen(),
      ),
    ],
  ),
  MaterieToolTile(
    'decoder',
    Icons.photo_library_outlined,
    'Bilder prüfen',
    'Wenn Bilder lügen',
    [
      MaterieTool(
        'vorhang_bilder',
        'Wenn Bilder lügen',
        'Finde, was an echten Fotos aus der Geschichte verändert wurde. '
            'Danach fünf Prüfschritte für Bilder von heute.',
        (_) => const BilderLuegenScreen(),
      ),
    ],
  ),
];

/// Everything of both pages, each tool once.
final kVorhangTools = <MaterieToolTile>[
  ...kVorhangPruefen,
  ...kVorhangUebungen,
];

/// The tool page of Vorhang.
class VorhangToolsScreen extends StatelessWidget {
  const VorhangToolsScreen({super.key});

  @override
  Widget build(BuildContext context) => WorldToolsScreen(
        world: WBWorld.vorhang,
        intro: 'Prüfe Texte, Quellen und Körpersprache. Verwandte Werkzeuge '
            'liegen unten als Reiter.',
        tiles: kVorhangPruefen,
        footer: WBLinkRow(
          accent: const Color(0xFFEBBE3A),
          link: WBTodayLink(
            icon: Icons.forum_outlined,
            label: 'Zu den Übungen',
            sub: 'Gespräche, Verhandeln, Versuche und Bilder',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const VorhangUebungenScreen()),
            ),
          ),
        ),
      );
}

/// All exercises of Vorhang on one page, with an own tile on the start page.
class VorhangUebungenScreen extends StatelessWidget {
  const VorhangUebungenScreen({super.key});

  @override
  Widget build(BuildContext context) => WorldToolsScreen(
        world: WBWorld.vorhang,
        title: 'Übungen',
        einheit: 'Übungen',
        intro: 'Hier probierst du selbst aus, wie Tricks und Druckmittel '
            'wirken. Du kannst nichts falsch machen.',
        tiles: kVorhangUebungen,
        footer: WBLinkRow(
          accent: const Color(0xFFEBBE3A),
          link: WBTodayLink(
            icon: Icons.manage_search_rounded,
            label: 'Zu den Werkzeugen',
            sub: 'Texte, Quellen und Körpersprache prüfen',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const VorhangToolsScreen()),
            ),
          ),
        ),
      );
}
