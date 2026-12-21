// Two ways of the world Ursprung: "Alte Kulturen" with everything about lost
// cities, old writings and forgotten knowledge, and "Bewusstsein".

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/akten/bewusstsein.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../energie/ausbau/geistversuche_screen.dart';
import '../shared/akten/akten_screen.dart';
import 'alte_texte_screen.dart';
import 'tools/gateway_room_screen.dart';
import 'tools/rv_trainer_screen.dart';
import 'ursprung_timeline_screen.dart';
import 'vergessen/vergessen_screen.dart';

void _geh(BuildContext context, Widget seite) => Navigator.push<void>(
    context, MaterialPageRoute<void>(builder: (_) => seite));

class AlteKulturenScreen extends StatelessWidget {
  const AlteKulturenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBWayList(
        world: WBWorld.ursprung,
        title: 'Alte Kulturen',
        ways: (context) => [
          WBWay(
            photo: wbToolPhoto('ursprung_zeitleiste'),
            icon: Icons.timeline_rounded,
            label: 'Zeitleiste',
            sub: 'Die Ursprünge der Menschheit',
            onTap: () => _geh(context, const UrsprungTimelineScreen()),
          ),
          WBWay(
            photo: 'assets/hall/wide.webp',
            icon: Icons.history_edu,
            label: 'Alte Texte im Original',
            sub: 'Urtext und Übersetzung, Wort für Wort',
            onTap: () => _geh(context, const AlteTexteScreen()),
          ),
          WBWay(
            photo: 'assets/live/library.webp',
            icon: Icons.auto_stories_outlined,
            label: 'Vergessenes Wissen',
            sub: 'Verbotene Bücher, Keilschrift, rätselhafte Geräte',
            onTap: () => _geh(context, const VergessenesWissenScreen()),
          ),
          WBWay(
            photo: 'assets/live/nature_meer.webp',
            icon: Icons.waves,
            label: 'Versunkene Zeiten',
            sub: 'Versunkene Orte und der Himmel der Steinzeit',
            onTap: () => _geh(context, const VersunkeneZeitenScreen()),
          ),
          for (final b in aktenAlteKulturen)
            WBWay(
              photo: b.foto,
              icon: Icons.article_outlined,
              label: b.titel,
              sub: b.kurz,
              onTap: () => _geh(context,
                  AktenBereichScreen(world: WBWorld.ursprung, bereich: b)),
            ),
        ],
      );
}

class BewusstseinScreen extends StatelessWidget {
  const BewusstseinScreen({super.key});

  @override
  Widget build(BuildContext context) => WBWayList(
        world: WBWorld.ursprung,
        title: 'Bewusstsein',
        ways: (context) => [
          WBWay(
            photo: bewusstseinBereich.foto,
            icon: Icons.psychology_outlined,
            label: 'Was ist wirklich?',
            sub: bewusstseinBereich.kurz,
            onTap: () => _geh(
                context,
                const AktenBereichScreen(
                    world: WBWorld.ursprung, bereich: bewusstseinBereich)),
          ),
          WBWay(
            photo: 'pages:energie/geistversuche/kopf.webp',
            icon: Icons.psychology,
            label: 'Geheime Versuche mit dem Geist',
            sub: 'CIA-Akten lesen und selbst testen',
            onTap: () => _geh(context, const GeistversucheScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('ursprung_gateway'),
            icon: Icons.blur_on,
            label: 'Gateway-Kammer',
            sub: 'Geführte Meditation mit zwei Tönen',
            onTap: () => _geh(context, const GatewayRoomScreen()),
          ),
          WBWay(
            photo: wbToolPhoto('ursprung_rv'),
            icon: Icons.remove_red_eye,
            label: 'Fernwahrnehmung',
            sub: 'Verborgene Bilder erspüren',
            onTap: () => _geh(context, const RvTrainerScreen()),
          ),
        ],
      );
}
