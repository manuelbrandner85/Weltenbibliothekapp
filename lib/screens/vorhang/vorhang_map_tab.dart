// Vorhang map: centres of power with search, countries and links.

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/vorhang_power_centers.dart';
import '../../widgets/karten/karten_tab.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../materie/tools/osint_tools_hub.dart';

class VorhangMapTab extends StatelessWidget {
  const VorhangMapTab({super.key, this.start});

  /// Name of the place to open first.
  final String? start;

  @override
  Widget build(BuildContext context) => KartenTab(
        world: WBWorld.vorhang,
        titel: 'Machtzentren',
        orte: allVorhangCenters,
        farbe: const Color(0xFFFFDE66),
        flaeche: const Color(0xFF0F0809),
        punkteTitel: 'Zahlen und Eigentümer',
        leuteTitel: 'Personen',
        start: start,
        onNetz: (context, ort) =>
            openMaterieTool(context, 'netz', query: ort.name),
        kategorien: const [
          KartenKategorie('thinktank', 'Denkfabriken und Politik', Icons.groups,
              Color(0xFFFFDE66)),
          KartenKategorie(
              'finance', 'Geld', Icons.account_balance, Color(0xFFFFB300)),
          KartenKategorie(
              'media', 'Medien', Icons.newspaper, Color(0xFFE57368)),
          KartenKategorie('intel', 'Geheimdienste und Militär', Icons.shield,
              Color(0xFF90A4AE)),
          KartenKategorie(
              'secret', 'Bünde und Orden', Icons.lock, Color(0xFFA98BE0)),
          KartenKategorie('tech', 'Technik und Stiftungen', Icons.hub_rounded,
              Color(0xFF6FA8FF)),
          KartenKategorie(
              'edu', 'Hochschulen', Icons.school, Color(0xFF6FBF73)),
          KartenKategorie(
              'religion', 'Religion', Icons.church, Color(0xFFFFA84D)),
        ],
      );
}

/// The map of power as a page of its own, reached from Materie.
class MachtkarteScreen extends StatelessWidget {
  const MachtkarteScreen({super.key, this.start});
  final String? start;

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: WBWorld.vorhang,
        fullWidth: true,
        backgroundColor: Colors.black,
        appBar: AppBar(
          flexibleSpace: const WBAppBarWall(),
          backgroundColor: Colors.black,
          title: const Text('Machtkarte'),
        ),
        body: VorhangMapTab(start: start),
      );
}
