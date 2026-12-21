// One place of any world map as a full page.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/karten_modell.dart';
import '../../data/karten_umzug.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_world_home.dart';
import '../welten/wissen_bausteine.dart';
import 'karten_bausteine.dart';
import 'karten_tab.dart';
import 'karten_welten.dart';

/// Finds a place by world and name. Earlier names work too, and places that
/// moved to another map are found under their old world.
KartenOrt? kartenOrtFinden(String welt, String name) {
  for (final o in kartenOrteDerWelt(welt)) {
    if (o.name == name || o.alteNamen.contains(name)) return o;
  }
  final heute = kartenUmzug['$welt|$name'];
  if (heute == null) return null;
  final i = heute.indexOf('|');
  return kartenOrtFinden(heute.substring(0, i), heute.substring(i + 1));
}

void kartenOrtOeffnen(BuildContext context, String welt, String name) {
  final ort = kartenOrtFinden(welt, name);
  if (ort == null) return;
  final heute = kartenOrtHeute(welt, name).split('|').first;
  Navigator.push<void>(
    context,
    MaterialPageRoute(builder: (_) => KartenOrtSeite(welt: heute, ort: ort)),
  );
}

class KartenOrtSeite extends StatelessWidget {
  const KartenOrtSeite({super.key, required this.welt, required this.ort});
  final String welt;
  final KartenOrt ort;

  @override
  Widget build(BuildContext context) {
    final world = WBWorld.values.byName(welt);
    final farbe = context.wb.palette(world).primary;
    return WBSubPage(
      world: world,
      title: ort.name,
      children: [
        KartenOrtText(
          ort: ort,
          world: world,
          farbe: farbe,
          punkteTitel: 'Was dazu bekannt ist',
          leuteTitel: 'Personen',
        ),
        const WissenTitel('Videos'),
        KartenVideos(ids: ort.videos, suche: ort.name, farbe: farbe),
      ],
    );
  }
}
