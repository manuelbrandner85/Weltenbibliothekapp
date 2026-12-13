// One festival of the year with its calculated date.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/jahresfeste.dart';
import '../../../services/jahreslauf.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import 'jahreslauf_teile.dart';

/// How the date of a festival comes about.
String festRechnung(Jahresfest f, int jahr) {
  final punkt = sonnenpunkt(jahr, f.grad);
  final wann =
      '${tagText(punkt.toLocal())} $jahr gegen ${ungefaehreUhrzeit(punkt)}';
  if (f.sonnenfest) {
    final was = switch (f.grad) {
      0 || 180 => 'überquert die Sonne den Himmelsäquator. Tag und Nacht sind '
          'dann fast gleich lang.',
      90 => 'steht die Sonne am nördlichsten Punkt ihrer Bahn. Bei uns ist das '
          'der längste Tag des Jahres.',
      _ => 'steht die Sonne am südlichsten Punkt ihrer Bahn. Bei uns ist das '
          'die Zeit der längsten Nacht.',
    };
    return 'Am $wann $was Die Uhrzeit ist berechnet und auf etwa eine '
        'Viertelstunde genau.';
  }
  return 'Gefeiert wird am ${f.tag}. ${monatsnamen[f.monat! - 1]}, so steht es '
      'im alten Kalender. Genau in der Mitte zwischen den beiden Sonnenfesten '
      'steht die Sonne am $wann. Manche feiern deshalb lieber dann.';
}

class JahresfestScreen extends StatelessWidget {
  const JahresfestScreen({super.key, required this.fest, required this.tag});
  final Jahresfest fest;
  final DateTime tag;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: fest.name,
        children: [
          AktenBildKarte(WBWorld.energie, fest.bild),
          Text('${tagText(tag)} ${tag.year}',
              style: const TextStyle(
                  color: jlGold, fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(fest.weitere, style: jlSub),
          const SizedBox(height: 10),
          Text(festRechnung(fest, tag.year), style: jlText),
          JlAbschnitt('Woher es kommt', fest.herkunft),
          JlAbschnitt('Was die Menschen taten', fest.brauch),
          JlAbschnitt('Was davon heute lebt', fest.heute),
          const SizedBox(height: 20),
          JlKarte(children: [
            const Text('Eine kleine Übung',
                style: TextStyle(
                    color: jlGold, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(fest.uebung, style: jlText),
            const SizedBox(height: 12),
            Text(fest.frage, style: jlText.copyWith(color: jlGold)),
          ]),
          const WissenTitel('Quellen'),
          for (final q in fest.quellen) QuelleLink(q.name, q.url),
          const SizedBox(height: 10),
          const Text('Die Übung und die Frage haben wir neu geschrieben.',
              style: jlSub),
        ],
      );
}
