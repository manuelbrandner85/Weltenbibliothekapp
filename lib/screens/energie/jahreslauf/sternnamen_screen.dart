// Where planets and weekdays got their names, with three old star maps.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/sternnamen.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import 'jahreslauf_teile.dart';

class SternnamenScreen extends StatelessWidget {
  const SternnamenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: 'Namen am Himmel',
        children: [
          const Text(sternnamenEinleitung, style: jlText),
          const WissenTitel('Sieben Planeten, sieben Wochentage'),
          for (final w in wandelsterne) ...[
            JlKarte(children: [
              Text('${w.name} und ${w.tag}',
                  style: const TextStyle(
                      color: jlGold,
                      fontSize: 18,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text('In Rom: ${w.gott}', style: jlSub),
              Text('In Babylon: ${w.babylon}', style: jlSub),
              const SizedBox(height: 8),
              Text(w.tagText, style: jlText),
            ]),
            const SizedBox(height: 10),
          ],
          const JlAbschnitt(
              'Warum die Woche diese Reihenfolge hat', wochenfolgeText),
          const JlAbschnitt('Die drei fernen Planeten', ferneplanetenText,
              quellen: sternnamenQuellen),
          const WissenTitel('Alte Karten des Himmels'),
          for (final k in sternkarten) ...[
            JlAbschnitt(k.titel, k.text),
            const SizedBox(height: 12),
            AktenBildKarte(WBWorld.energie, k.bild),
            for (final q in k.quellen) QuelleLink(q.name, q.url),
          ],
        ],
      );
}
