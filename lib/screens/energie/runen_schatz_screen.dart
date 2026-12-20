// Finds with runes, the old rune poem and Odin's rune song.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/rune_sentences.dart';
import '../../data/runen_bilder.dart';
import '../../data/runen_gedicht.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_result_scene.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';
import '../../widgets/restriction_gate.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _klein = TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);

const _futhark = 'ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ';

class RunenSchatzScreen extends StatelessWidget {
  const RunenSchatzScreen({super.key});

  Widget _wort(String wort, String erklaerung) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text.rich(
          TextSpan(children: [
            TextSpan(
                text: '$wort  ',
                style:
                    const TextStyle(color: _gold, fontWeight: FontWeight.w700)),
            TextSpan(text: erklaerung),
          ]),
          style: _text,
        ),
      );

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final namen = runeSentences.keys.toList();
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF080609),
      appBar: const WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Runen: Funde und Lieder',
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          WBPanel(
            world: WBWorld.energie,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Runen sind zuerst eine Schrift. Menschen ritzten sie in '
                  'Stein, Knochen, Holz und Gold, oft nur ihren Namen. Aus den '
                  'ersten Jahrhunderten gibt es keine Anleitung, wie man mit '
                  'Runen die Zukunft befragt. Das heutige Orakel mit einer '
                  'Deutung je Rune ist im 20. Jahrhundert entstanden und '
                  'greift auf die alten Namen und Gedichte zurück.',
                  style: _text,
                ),
                const SizedBox(height: 14),
                _wort('Galdr',
                    'ist das altnordische Wort für einen gesungenen Zauber.'),
                _wort(
                    'Binderune',
                    'nennt man zwei oder mehr Runen, die sich einen Stab '
                        'teilen.'),
                _wort('Wyrd',
                    'ist das altenglische Wort für das, was einem geschieht.'),
              ],
            ),
          ),
          if (runenFunde.isNotEmpty) ...[
            const WissenTitel('Echte Funde'),
            for (final b in runenFunde)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: AktenBildKarte(WBWorld.energie, b),
              ),
          ],
          const WissenTitel('Das altenglische Runengedicht'),
          const Text(
            'Zu jeder Rune gehört darin eine Strophe, für 29 englische Runen. '
            'Die Handschrift verbrannte 1731, erhalten ist ein Druck von '
            '1705. Das Gedicht ist christlich geprägt und viele Jahrhunderte '
            'jünger als die ersten Runen. Die Namen des älteren Alphabets, '
            'wie Fehu oder Ansuz, haben Forscher daraus und aus nordischen '
            'Gedichten erschlossen. Die Übersetzung ist unsere eigene.',
            style: _klein,
          ),
          const SizedBox(height: 10),
          const AktenBildKarte(WBWorld.energie, runenGedichtBild),
          const SizedBox(height: 14),
          for (var i = 0; i < namen.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: WBPanel(
                world: WBWorld.energie,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WBRuneStone(_futhark.substring(i, i + 1), height: 64),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(namen[i],
                              style: const TextStyle(
                                  color: _gold,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          RunenStrophe(namen[i]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const QuelleLink('Text des Gedichts bei Wikisource', runenGedichtUrl),
          const WissenTitel('Odins Runenlied'),
          const Text(
            'In der Edda erzählt Odin, wie er die Runen fand. Neun Nächte '
            'hängt er verwundet am Baum, ohne Brot und ohne Met. Karl Simrock '
            'übersetzte das Lied 1851, seine Schreibweise ist erhalten.',
            style: _klein,
          ),
          const SizedBox(height: 10),
          const AktenBildKarte(WBWorld.energie, odinAmBaumBild),
          const SizedBox(height: 14),
          const WBPanel(
            world: WBWorld.energie,
            child: SizedBox(
              width: double.infinity,
              child: Text(odinsRunenlied,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.6,
                      fontStyle: FontStyle.italic)),
            ),
          ),
          const QuelleLink('Das ganze Lied bei Wikisource', runenliedUrl),
        ],
      ),
    );
  }
}

/// Verse of one rune, with a note where the sources disagree.
class RunenStrophe extends StatelessWidget {
  const RunenStrophe(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final v = runenVerse[name]!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(v.vers,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.5,
                fontStyle: FontStyle.italic)),
        if (v.hinweis.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(v.hinweis, style: _klein),
        ],
      ],
    );
  }
}
