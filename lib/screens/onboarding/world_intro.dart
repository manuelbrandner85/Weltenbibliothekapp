// First visit of a world: one photographed page with what is particular to
// this world and its bottom bar. Replaces the older hint box and slides, so a
// world introduces itself exactly once.

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/intro_content.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_remote_picture.dart';

const _gold = Color(0xFFDDB43C);

class WorldIntro {
  WorldIntro._();

  static String _key(WBWorld w) => 'world_intro_v1_${w.name}';

  /// Shows the intro of [world] once. Readers who saw the older slides of
  /// this world are not shown it again.
  static Future<void> maybeShow(BuildContext context, WBWorld world) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_key(world)) ?? false) return;
      await prefs.setBool(_key(world), true);
      if (prefs.getBool('onboarding_completed_${world.name}') ?? false) return;
      if (!context.mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => WorldIntroScreen(world: world),
      ));
    } catch (_) {
      // Never block a world over its intro.
    }
  }
}

class WorldIntroScreen extends StatelessWidget {
  const WorldIntroScreen({super.key, required this.world});
  final WBWorld world;

  @override
  Widget build(BuildContext context) {
    final c = worldIntros[world]!;
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF0B0A09),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 300,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  WBRemotePicture(
                    worldPhoto(world),
                    width: double.infinity,
                    height: 300,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.2),
                    fallback: Container(color: const Color(0xFF1B1A18)),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x220B0A09), Color(0xFF0B0A09)],
                        stops: [0.4, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 22,
                    right: 22,
                    bottom: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('DEIN ERSTER BESUCH',
                            style: TextStyle(
                                color: _gold,
                                fontSize: 13,
                                letterSpacing: 1.6,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text(c.title,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(22, 6, 22, 24 + pad.bottom),
            sliver: SliverList.list(
              children: [
                Text(c.lead,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 16.5, height: 1.5)),
                const SizedBox(height: 20),
                const _Heading('Das findest du hier'),
                for (final h in c.highlights)
                  _Row(
                      icon: h.icon,
                      title: h.title,
                      body: h.body,
                      photoSize: 40),
                const SizedBox(height: 4),
                _Row(
                  icon: Icons.psychology_outlined,
                  title: 'Dein Mentor',
                  body: c.mentor,
                  photoSize: 40,
                ),
                const SizedBox(height: 14),
                const _Heading('Die Leiste unten'),
                for (final t in worldTabs(c))
                  _Row(icon: t.$1, title: t.$2, body: t.$3, photoSize: 0),
                const SizedBox(height: 18),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: Colors.black,
                    minimumSize: const Size.fromHeight(54),
                  ),
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text('${c.title} betreten',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text,
            style: const TextStyle(
                color: _gold, fontSize: 15, fontWeight: FontWeight.w600)),
      );
}

/// A highlight (photographed object, 40 px) or a tab (plain glyph).
class _Row extends StatelessWidget {
  const _Row(
      {required this.icon,
      required this.title,
      required this.body,
      required this.photoSize});
  final IconData icon;
  final String title;
  final String body;
  final double photoSize;

  @override
  Widget build(BuildContext context) {
    final tab = photoSize == 0;
    return Padding(
      padding: EdgeInsets.only(bottom: tab ? 8 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 44,
            child:
                Icon(icon, size: tab ? 18 : photoSize, color: Colors.white70),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: tab
                ? Text.rich(
                    TextSpan(children: [
                      TextSpan(
                          text: '$title  ',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                      TextSpan(
                          text: body,
                          style: const TextStyle(color: Colors.white60)),
                    ]),
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(body,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14.5,
                              height: 1.4)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
