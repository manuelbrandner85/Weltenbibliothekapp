// One place of any world map as a full page.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/energie_kraftorte.dart';
import '../../data/karten_modell.dart';
import '../../data/materie_locations.dart';
import '../../data/ursprung_research_sites.dart';
import '../../data/vorhang_power_centers.dart';
import '../wb/wb_box_decoration.dart';
import '../wb/wb_world_home.dart';
import '../welten/wissen_bausteine.dart';
import 'karten_bausteine.dart';
import 'karten_tab.dart';

/// Finds a place by world and name. Earlier names work too.
KartenOrt? kartenOrtFinden(String welt, String name) {
  switch (welt) {
    case 'materie':
      for (final m in allMaterieLocations) {
        if (m.name == name) {
          return KartenOrt(
            name: m.name,
            badge: '',
            founded: m.description,
            description: m.detailedInfo,
            category: '',
            land: '',
            lat: m.position.latitude,
            lng: m.position.longitude,
            quellen: m.sources,
            videos: m.videoUrls,
            akten: m.akten,
            auch: m.auch,
            imageUrl: m.imageUrls.isEmpty ? null : m.imageUrls.first,
          );
        }
      }
      return null;
    case 'energie':
      for (final e in allEnergieLocations) {
        if (e.name == name || e.alteNamen.contains(name)) {
          return KartenOrt(
            name: e.name,
            badge: '',
            founded: e.description,
            description: e.detailedInfo,
            category: '',
            land: '',
            lat: e.position.latitude,
            lng: e.position.longitude,
            quellen: e.sources,
            videos: e.videoUrls,
            akten: e.akten,
            auch: e.auch,
            alteNamen: e.alteNamen,
            imageUrl: e.imageUrls.isEmpty ? null : e.imageUrls.first,
          );
        }
      }
      return null;
    default:
      final orte = welt == 'vorhang' ? allVorhangCenters : allUrsprungSites;
      for (final o in orte) {
        if (o.name == name || o.alteNamen.contains(name)) return o;
      }
      return null;
  }
}

void kartenOrtOeffnen(BuildContext context, String welt, String name) {
  final ort = kartenOrtFinden(welt, name);
  if (ort == null) return;
  Navigator.push<void>(
    context,
    MaterialPageRoute(builder: (_) => KartenOrtSeite(welt: welt, ort: ort)),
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
