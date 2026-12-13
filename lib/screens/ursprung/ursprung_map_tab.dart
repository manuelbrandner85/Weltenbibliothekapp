// Ursprung map: old places, living traditions and research into the mind.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/ursprung_research_sites.dart';
import '../../widgets/karten/karten_tab.dart';
import '../../widgets/wb/wb_box_decoration.dart';

class UrsprungMapTab extends StatelessWidget {
  const UrsprungMapTab({super.key});

  @override
  Widget build(BuildContext context) => const KartenTab(
        world: WBWorld.ursprung,
        titel: 'Orte des Ursprungs',
        orte: allUrsprungSites,
        farbe: Color(0xFF00E9BB),
        flaeche: Color(0xFF0E0A08),
        punkteTitel: 'Was dort gefunden wurde',
        leuteTitel: 'Forscher und Zeugen',
        kategorien: [
          KartenKategorie('archaeology', 'Alte Bauten', Icons.account_balance,
              Color(0xFFD0A88F)),
          KartenKategorie('tradition', 'Völker und Überlieferung',
              Icons.local_fire_department, Color(0xFFFFCA28)),
          KartenKategorie('consciousness', 'Bewusstsein und Klang',
              Icons.psychology, Color(0xFF00E9BB)),
          KartenKategorie(
              'rv', 'Fernwahrnehmung', Icons.remove_red_eye, Color(0xFFD98BE8)),
          KartenKategorie(
              'ufo', 'Ufos und Rätselhaftes', Icons.flight, Color(0xFF7FC4FF)),
        ],
      );
}
