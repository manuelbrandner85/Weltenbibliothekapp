// "Verstehen": the big subjects of the world Materie, explained step by step.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/erklaert/erklaert_katalog.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../research/timeline_screen.dart';
import '../shared/erklaert/erklaert_screen.dart';

class VerstehenScreen extends StatelessWidget {
  const VerstehenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.materie,
        title: 'Verstehen',
        children: [
          for (final b in verstehenBereiche)
            WBPhotoRow(
              photo: b.foto,
              icon: Icons.menu_book_rounded,
              label: b.titel,
              sub: b.kurz,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                    builder: (_) => ErklaertBereichScreen(
                        world: WBWorld.materie, bereich: b)),
              ),
            ),
          WBPhotoRow(
            photo: wbToolPhoto('vorhang_leaks'),
            icon: Icons.timeline_rounded,
            label: 'Zeitleiste der Enthüllungen',
            sub: 'Wie Geheimes ans Licht kam',
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const ResearchTimelineScreen()),
            ),
          ),
        ],
      );
}
