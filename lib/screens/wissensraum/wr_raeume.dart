// The knowledge rooms of Weltenbibliothek 7.0 (items 28-30, 32-37) and the
// row that opens them on the knowledge tab of every world. The rooms of
// the current world come first.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../widgets/wb/wb_panel.dart';
import '../materie/kaninchenbau/kaninchenbau_screen.dart';
import 'archiv_menschheit_screen.dart';
import 'geschichtsbuch_screen.dart';
import 'kb_spuren_screen.dart';
import 'rat_der_vier_screen.dart';
import 'universum_screen.dart';
import 'vier_welten_screen.dart';
import 'wahrheitslabor_screen.dart';
import 'weltbibliothek_screen.dart';
import 'wr_stil.dart';

class WissensRaum {
  const WissensRaum({
    required this.id,
    required this.titel,
    required this.kurz,
    required this.foto,
    required this.welten,
    required this.seite,
    this.worte = const [],
  });

  final String id;
  final String titel;
  final String kurz;
  final String foto;

  /// Worlds it belongs to most; empty for all.
  final List<String> welten;
  final Widget Function() seite;

  /// Extra words for the app search.
  final List<String> worte;
}

final wissensRaeume = <WissensRaum>[
  WissensRaum(
    id: 'vier-welten',
    titel: 'Vier Welten',
    kurz: 'Ein Thema in allen vier Welten nebeneinander',
    foto: 'assets/images/tools/intro_halle.webp',
    welten: const [],
    seite: () => const VierWeltenScreen(),
    worte: const ['vergleich', 'blickwinkel', 'querverbindung'],
  ),
  WissensRaum(
    id: 'universum',
    titel: 'Wissensuniversum',
    kurz: 'Wandere von Stern zu Stern durch alles Wissen',
    foto: 'assets/images/tools/materie_netz.webp',
    welten: const [],
    seite: () => const UniversumScreen(),
    worte: const ['netz', 'graph', 'verbindungen', 'sterne'],
  ),
  WissensRaum(
    id: 'rat',
    titel: 'Rat der vier Mentoren',
    kurz: 'Eine Frage, vier Antworten mit Fundstellen',
    foto: 'assets/images/tools/intro_neu.webp',
    welten: const [],
    seite: () => const RatDerVierScreen(),
    worte: const [
      'mentor',
      'ki',
      'frage',
      'forscher',
      'heiler',
      'stratege',
      'alchemist'
    ],
  ),
  WissensRaum(
    id: 'spuren',
    titel: 'Meine Spuren',
    kurz: 'Kaninchenbau mit allen Abzweigungen',
    foto: 'assets/images/tools/materie_hase.webp',
    welten: const ['materie'],
    seite: () => const _SpurenUndBau(),
    worte: const ['kaninchenbau', 'recherche', 'spurbaum', 'pfad'],
  ),
  WissensRaum(
    id: 'wahrheitslabor',
    titel: 'Wahrheitslabor',
    kurz: 'Eine Behauptung in fünf Schritten prüfen',
    foto: 'assets/images/tools/materie_medien.webp',
    welten: const ['materie', 'vorhang'],
    seite: () => const WahrheitslaborScreen(),
    worte: const ['faktencheck', 'behauptung', 'medien', 'quelle', 'prüfen'],
  ),
  WissensRaum(
    id: 'geschichtsbuch',
    titel: 'Geschichtsbuch',
    kurz: 'Neun Kapitel vom Urknall bis heute',
    foto: 'assets/images/tools/ursprung_zeitleiste.webp',
    welten: const ['ursprung', 'materie'],
    seite: () => const GeschichtsbuchScreen(),
    worte: const [
      'geschichte',
      'epochen',
      'antike',
      'mittelalter',
      'zeitalter'
    ],
  ),
  WissensRaum(
    id: 'archiv',
    titel: 'Archiv der Menschheit',
    kurz: 'Gemeinfreie Originale aus jeder Zeit',
    foto: 'assets/images/tools/materie_freie_kultur.webp',
    welten: const ['ursprung', 'materie'],
    seite: () => const ArchivMenschheitScreen(),
    worte: const [
      'gemeinfrei',
      'original',
      'commons',
      'internet archive',
      'gutenberg'
    ],
  ),
  WissensRaum(
    id: 'weltbibliothek',
    titel: 'Spirituelle Weltbibliothek',
    kurz: 'Heilige Schriften der Welt, frei zu lesen',
    foto: 'assets/images/tools/vorhang_lernen.webp',
    welten: const ['energie', 'ursprung'],
    seite: () => const WeltbibliothekScreen(),
    worte: const [
      'heilige schriften',
      'religion',
      'veden',
      'koran',
      'bibel',
      'tao',
      'buddha'
    ],
  ),
];

/// Saved trails first, from there into the rabbit hole.
class _SpurenUndBau extends StatelessWidget {
  const _SpurenUndBau();

  @override
  Widget build(BuildContext context) => KbSpurenScreen(
        graben: (wahl) => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => KaninchenbauScreen(
              initialTopic: wahl.knoten.thema,
              spur: wahl.spur..gehe(wahl.knoten.id),
            ),
          ),
        ),
      );
}

/// The rooms in the order for [welt].
List<WissensRaum> raeumeFuer(String welt) => [
      for (final r in wissensRaeume)
        if (r.welten.contains(welt)) r,
      for (final r in wissensRaeume)
        if (!r.welten.contains(welt)) r,
    ];

class WrRaeumeReihe extends StatelessWidget {
  const WrRaeumeReihe({super.key, required this.welt, required this.world});
  final String welt;
  final WBWorld world;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final r in raeumeFuer(welt))
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SizedBox(
                    width: 200,
                    child: WBPanel(
                      world: world,
                      padding: const EdgeInsets.all(12),
                      onTap: () => wrOeffne<void>(context, r.seite()),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(r.foto,
                                width: 176,
                                height: 92,
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                                errorBuilder: (_, __, ___) =>
                                    const SizedBox(height: 92)),
                          ),
                          const SizedBox(height: 10),
                          Text(r.titel,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(r.kurz, style: wrLeise),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}
