// Materie map: historical events, power and surveillance. Uses the shared
// world map (KartenTab) with the Materie colours and categories, the files
// "Geheime Orte", live pins on long press and the earlier bookmarks.

import 'package:latlong2/latlong.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/geheime_orte.dart';
import '../../widgets/karten/karten_menue.dart';
import '../../widgets/karten/karten_tab.dart';
import '../../widgets/karten/karten_welten.dart';
import '../shared/akten/akten_screen.dart';

class MaterieKarteTabPro extends StatelessWidget {
  const MaterieKarteTabPro({super.key, this.start});

  /// Name of the place to open first.
  final String? start;

  static const farbe = Color(0xFF2979FF);
  static const flaeche = Color(0xFF0F1011);

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      fullWidth: true,
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      body: KartenTab(
        world: WBWorld.materie,
        titel: 'Weltgeschichte und Macht',
        orte: materieOrte,
        kategorien: materieKategorien,
        farbe: farbe,
        flaeche: flaeche,
        punkteTitel: 'Wichtige Punkte',
        leuteTitel: 'Beteiligte',
        start: start,
        startMitte: const LatLng(50, 10),
        startZoom: 4,
        livePins: true,
        suchHinweis: 'Ort, Ereignis oder Stichwort',
        // Bookmarks made before the shared map used "map_<name>".
        alteMerkIds: (o) => ['map_${o.name}'],
        mehrWerkzeuge: [
          KartenWerkzeug(
            icon: Icons.folder_open,
            label: 'Akten',
            hilfe: 'Akten: ${geheimeOrteBereich.titel}',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => const AktenBereichScreen(
                    world: WBWorld.materie, bereich: geheimeOrteBereich),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
