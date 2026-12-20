// One page with all tools of a world, grouped like the Materie tools: a row
// per group, and the related tools of a group are tabs of the opened page.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_photo_tile.dart';
import '../materie/tools/osint_tools_hub.dart';

/// Photo of a group: a path in assets, or a name in assets/images/tools
/// without the world.
String worldToolPhoto(WBWorld world, String photo) =>
    photo.startsWith('assets/') ? photo : wbToolPhoto('${world.name}_$photo');

/// Opens the group of [tiles] that holds the tool [id] on that tab.
void openWorldTool(
  BuildContext context,
  WBWorld world,
  List<MaterieToolTile> tiles,
  String id,
) {
  final tile = tiles.firstWhere((t) => t.tools.any((x) => x.id == id));
  Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => MaterieToolHost(tile: tile, tool: id, world: world),
    ),
  );
}

class WorldToolsScreen extends StatelessWidget {
  const WorldToolsScreen({
    super.key,
    required this.world,
    required this.intro,
    required this.tiles,
    this.title = 'Werkzeuge',
    this.einheit = 'Werkzeuge',
    this.footer,
  });

  final WBWorld world;

  /// One or two sentences above the groups.
  final String intro;
  final List<MaterieToolTile> tiles;
  final String title;

  /// What the tools of a group are called, as in "3 Werkzeuge".
  final String einheit;

  /// Below the groups, for example the way to a related page.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: world,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(world: world, title: title),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Text(
                intro,
                style: const TextStyle(
                    color: Color(0xFFC4BCBC), fontSize: 14, height: 1.4),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverList.builder(
              itemCount: tiles.length,
              itemBuilder: (context, i) {
                final t = tiles[i];
                return WBPhotoRow(
                  photo: worldToolPhoto(world, t.photo),
                  icon: t.icon,
                  label: t.label,
                  sub: t.tools.length < 2
                      ? t.sub
                      : '${t.sub} · ${t.tools.length} $einheit',
                  onTap: () =>
                      openWorldTool(context, world, tiles, t.tools.first.id),
                );
              },
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
                20, 8, 20, 32 + MediaQuery.paddingOf(context).bottom),
            sliver: SliverToBoxAdapter(child: footer),
          ),
        ],
      ),
    );
  }
}
