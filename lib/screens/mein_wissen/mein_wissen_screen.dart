// "Mein Wissen": the personal library. One door to the ten personal parts
// of Weltenbibliothek 7.0 (points 38 to 47). Everything personal stays on
// this phone unless the person shares it in a research room or lets it move
// along with the account.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'entdecken_screen.dart';
import 'forschungsraeume_screen.dart';
import 'fuer_dich_screen.dart';
import 'lesebegleiter_screen.dart';
import 'mein_weg_screen.dart';
import 'mw_teile.dart';
import 'ohne_internet_screen.dart';
import 'themen_wache_screen.dart';
import 'tresor_screen.dart';
import 'weltblick_screen.dart';
import 'zeitreise_screen.dart';

class MeinWissenTeil {
  const MeinWissenTeil(this.foto, this.icon, this.name, this.satz, this.seite);
  final String foto;
  final IconData icon;
  final String name;
  final String satz;
  final Widget Function() seite;
}

final meinWissenTeile = <MeinWissenTeil>[
  MeinWissenTeil(wbToolPhoto('ursprung_entdecken'), Icons.explore, 'Mein Weg',
      'Wo du in den vier Welten stehst', () => const MeinWegScreen()),
  MeinWissenTeil(wbToolPhoto('ursprung_lernen'), Icons.auto_awesome_rounded,
      'Für dich', 'Vorschläge mit Begründung', () => const FuerDichScreen()),
  MeinWissenTeil(wbToolPhoto('ursprung_planet'), Icons.travel_explore_rounded,
      'Entdecken', 'Was zwei Welten verbindet', () => const EntdeckenScreen()),
  MeinWissenTeil(
      wbToolPhoto('ursprung_zeitleiste'),
      Icons.history_edu,
      'Zeitreise',
      'Eine Zeit, alle vier Welten',
      () => const ZeitreiseScreen()),
  MeinWissenTeil(
      wbToolPhoto('ursprung_sterne'),
      Icons.public_rounded,
      'Weltblick',
      'Erde und Himmel gerade jetzt',
      () => const WeltblickScreen()),
  MeinWissenTeil(
      wbToolPhoto('materie_recherche'),
      Icons.visibility_rounded,
      'Themen beobachten',
      'Nachricht bei Neuem in der Bibliothek',
      () => const ThemenWacheScreen()),
  MeinWissenTeil(
      wbToolPhoto('materie_schreibtisch'),
      Icons.groups,
      'Forschungsräume',
      'Gemeinsam an einem Thema',
      () => const ForschungsraeumeScreen()),
  MeinWissenTeil(
      wbToolPhoto('vorhang_lernen'),
      Icons.auto_stories_rounded,
      'Lesebegleiter',
      'Lesen mit Erklärung und Lernkarten',
      () => const LesebegleiterScreen()),
  MeinWissenTeil(
      wbToolPhoto('materie_lesezeichen'),
      Icons.lock_outline_rounded,
      'Wissenstresor',
      'Stellen, Notizen, Gemerktes',
      () => const TresorScreen()),
  MeinWissenTeil(
      wbToolPhoto('materie_frei_lesen'),
      Icons.cloud_off_rounded,
      'Ohne Internet',
      'Bücher auf dem Handy',
      () => const OhneInternetScreen()),
];

class MeinWissenScreen extends StatelessWidget {
  const MeinWissenScreen({super.key});

  void _oeffne(BuildContext context, MeinWissenTeil t) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => t.seite()));

  @override
  Widget build(BuildContext context) {
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Mein Wissen',
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 16 / 8,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(wbToolPhoto('intro_halle'),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const ColoredBox(color: mwKarte)),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00000000), Color(0xD9000000)],
                    ),
                  ),
                ),
                const Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Deine eigene Bibliothek',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              shadows: [
                                Shadow(color: Color(0xE6000000), blurRadius: 6)
                              ])),
                      SizedBox(height: 4),
                      Text(
                          'Was du liest, merkst und lernst, an einem Ort. '
                          'Nur du siehst es.',
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, box) {
          const abstand = 12.0;
          final spalten = box.maxWidth >= 640 ? 3 : 2;
          final breite = (box.maxWidth - abstand * (spalten - 1)) / spalten;
          return Wrap(
            spacing: abstand,
            runSpacing: abstand,
            children: [
              for (final t in meinWissenTeile)
                SizedBox(
                  width: breite,
                  height: breite * 1.05,
                  child: WBPhotoTile(
                    photo: t.foto,
                    world: WBWorld.neutral,
                    icon: t.icon,
                    label: t.name,
                    sub: t.satz,
                    onTap: () => _oeffne(context, t),
                  ),
                ),
            ],
          );
        }),
      ],
    );
  }
}
