// Ursprung map: old places, living traditions and research into the mind.
// Uses the shared world map (KartenTab) like Materie and Energie: search,
// filters, place pages, live pins on long press and the files of Ursprung.

import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/versunkene_welten.dart';
import '../../data/ursprung_research_sites.dart';
import '../../widgets/karten/karten_tab.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../shared/akten/akten_screen.dart';
import 'ursprung_timeline_screen.dart';

/// Filters of the Ursprung map.
const ursprungKategorien = [
  KartenKategorie(
      'archaeology', 'Alte Bauten', Icons.account_balance, Color(0xFFD0A88F)),
  KartenKategorie('tradition', 'Völker und Überlieferung',
      Icons.local_fire_department, Color(0xFFFFCA28)),
  KartenKategorie('consciousness', 'Bewusstsein und Klang', Icons.psychology,
      Color(0xFF00E9BB)),
  KartenKategorie(
      'rv', 'Fernwahrnehmung', Icons.remove_red_eye, Color(0xFFD98BE8)),
  KartenKategorie(
      'ufo', 'Ufos und Rätselhaftes', Icons.flight, Color(0xFF7FC4FF)),
];

class UrsprungMapTab extends StatelessWidget {
  const UrsprungMapTab({super.key, this.start, this.vorschau = false});

  /// Name of the place to open first.
  final String? start;

  /// Preview pictures: no network, no map tiles, no live pins.
  final bool vorschau;

  static const farbe = Color(0xFF00E9BB);
  static const flaeche = Color(0xFF0E0A08);

  @override
  Widget build(BuildContext context) {
    ActionChip chip(IconData icon, String label, Widget Function() seite) =>
        ActionChip(
          avatar: Icon(icon, size: 18, color: Colors.white),
          label: Text(label),
          onPressed: () => Navigator.push<void>(
            context,
            MaterialPageRoute(builder: (_) => seite()),
          ),
          backgroundColor: flaeche.withValues(alpha: 0.9),
          labelStyle: const TextStyle(color: Colors.white, fontSize: 14),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
        );
    return WBScaffold(
      fullWidth: true,
      world: WBWorld.ursprung,
      backgroundColor: const Color(0xFF070606),
      body: KartenTab(
        world: WBWorld.ursprung,
        titel: 'Orte des Ursprungs',
        orte: allUrsprungSites,
        kategorien: ursprungKategorien,
        farbe: farbe,
        flaeche: flaeche,
        punkteTitel: 'Was dort gefunden wurde',
        leuteTitel: 'Forscher und Zeugen',
        start: start,
        startMitte: const LatLng(35, 20),
        startZoom: 2.6,
        livePins: !vorschau,
        netzLaden: !vorschau,
        kacheln: !vorschau,
        suchHinweis: 'Ort, Volk oder Rätsel',
        kopfZusatz: [
          chip(
            Icons.folder_open,
            'Akten: ${versunkeneWeltenBereich.titel}',
            () => const AktenBereichScreen(
                world: WBWorld.ursprung, bereich: versunkeneWeltenBereich),
          ),
          chip(
            Icons.timeline_rounded,
            'Zeitleiste der Menschheit',
            () => const UrsprungTimelineScreen(),
          ),
        ],
      ),
    );
  }
}
