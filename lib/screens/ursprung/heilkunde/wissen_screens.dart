// Healing traditions of the peoples, and natural food through the year.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/heilkunde/ernaehrung.dart';
import '../../../data/heilkunde/heilkunde_modell.dart';
import '../../../data/heilkunde/traditionen.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/merk_knopf.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../energie/jahreslauf/jahreslauf_teile.dart';
import '../../shared/akten/akten_screen.dart';
import 'heilkunde_teile.dart';

class TraditionenScreen extends StatelessWidget {
  const TraditionenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Heilkunde der Völker',
        children: [
          const Text(
            'Wie Menschen zu verschiedenen Zeiten und an verschiedenen Orten '
            'Kranke versorgt haben.',
            style: jlText,
          ),
          const SizedBox(height: 10),
          for (final t in heiltraditionen)
            JlBildZeile(
              bild: t.bild,
              titel: t.name,
              text: t.zeit,
              onTap: () => heilGeh(context, TraditionScreen(tradition: t)),
            ),
          const HeilHinweis(),
        ],
      );
}

class TraditionScreen extends StatelessWidget {
  const TraditionScreen({super.key, required this.tradition});
  final Heiltradition tradition;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: tradition.name,
        children: [
          AktenBildKarte(WBWorld.ursprung, tradition.bild),
          Text(tradition.ort, style: jlText.copyWith(color: jlGold)),
          Text(tradition.zeit, style: jlSub),
          MerkKnopf(quelle: 'heilkunde', id: 'tradition/${tradition.id}'),
          for (final a in tradition.text)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(a, style: jlText),
            ),
          JlAbschnitt('Heute', tradition.heute, quellen: tradition.quellen),
          const HeilHinweis(),
        ],
      );
}

class ErnaehrungScreen extends StatefulWidget {
  const ErnaehrungScreen({super.key});

  @override
  State<ErnaehrungScreen> createState() => _ErnaehrungScreenState();
}

class _ErnaehrungScreenState extends State<ErnaehrungScreen> {
  int _monat = DateTime.now().month;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Natürlich essen',
        children: [
          const Text(
            'Einfache Lebensmittel, alte Küchenkniffe und zu jedem Thema '
            'etwas zum Ausprobieren.',
            style: jlText,
          ),
          const SizedBox(height: 10),
          for (final e in ernaehrungThemen)
            JlBildZeile(
              bild: e.bild,
              titel: e.name,
              text: e.kurz,
              onTap: () => heilGeh(context, ErnaehrungThemaScreen(thema: e)),
            ),
          const WissenTitel('Was gerade reif ist'),
          HeilAuswahl<int>(
            werte: {
              for (var m = 1; m <= 12; m++) m: monatsnamen[m - 1],
            },
            gewaehlt: _monat,
            onWahl: (m) => setState(() => _monat = m),
          ),
          const SizedBox(height: 12),
          Text(saisonKalender[_monat]!.join(', '), style: jlText),
          const HeilHinweis(),
        ],
      );
}

class ErnaehrungThemaScreen extends StatelessWidget {
  const ErnaehrungThemaScreen({super.key, required this.thema});
  final ErnaehrungThema thema;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: thema.name,
        children: [
          AktenBildKarte(WBWorld.ursprung, thema.bild),
          Text(thema.kurz, style: jlText.copyWith(color: jlGold)),
          MerkKnopf(quelle: 'heilkunde', id: 'ernaehrung/${thema.id}'),
          for (final a in thema.text)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(a, style: jlText),
            ),
          JlAbschnitt('Probier es aus', thema.probier),
          HeilWarnung('Achtung', thema.achtung),
          const HeilHinweis(),
        ],
      );
}
