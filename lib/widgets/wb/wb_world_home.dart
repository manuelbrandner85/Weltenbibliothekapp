// Start page shared by the four worlds: the photo of the world only at the top,
// one card for today and the four ways into the world.

import 'package:weltenbibliothek/widgets/wb/wb_wide.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/modul_intros.dart';
import '../../screens/materie/kaninchenbau/kaninchenbau_screen.dart';
import '../../services/modul_intro_service.dart';
import '../../services/storage_service.dart';
import '../cinematic/wb_adaptive_backdrop.dart';
import '../cinematic/wb_glass_app_bar.dart';
import '../wissen/mentor_begleiter.dart';
import 'wb_box_decoration.dart';
import 'wb_gold_rahmen.dart';
import 'wb_modul_intro.dart';
import 'wb_panel.dart';
import 'wb_photo_tile.dart';

/// Side margin of every page.
const double kWBMargin = 20;

/// One entry: big photo on the start page, small photo in a list.
class WBWay {
  const WBWay({
    required this.photo,
    required this.icon,
    required this.label,
    required this.sub,
    required this.onTap,
    this.gold = false,
  });

  final String photo;
  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;

  /// Golden frame for the one thing that is exclusive.
  final bool gold;
}

/// Row of the card "Heute".
class WBTodayLink {
  const WBTodayLink({
    required this.icon,
    required this.label,
    required this.sub,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;
}

String wbGreeting([DateTime? now]) {
  final h = (now ?? DateTime.now()).hour;
  if (h < 5 || h >= 22) return 'Gute Nacht';
  if (h < 11) return 'Guten Morgen';
  if (h < 18) return 'Guten Tag';
  return 'Guten Abend';
}

class WBWorldHome extends StatefulWidget {
  const WBWorldHome({
    super.key,
    required this.world,
    required this.searchHint,
    required this.todayTitle,
    required this.todayText,
    required this.links,
    required this.ways,
    required this.onRefresh,
    this.notice,
  });

  final WBWorld world;
  final String searchHint;
  final String todayTitle;
  final String todayText;
  final List<WBTodayLink> links;

  /// Exactly four.
  final List<WBWay> ways;
  final Future<void> Function() onRefresh;

  /// Shown above the card, for example when the connection is missing.
  final String? notice;

  @override
  State<WBWorldHome> createState() => _WBWorldHomeState();
}

class _WBWorldHomeState extends State<WBWorldHome> {
  final _search = TextEditingController();
  String _name = '';

  @override
  void initState() {
    super.initState();
    _loadName();
    ModulIntroService.instance.precacheWorld(widget.world.name);
  }

  /// Opens a way or link, then its intro on top the first time.
  void _open(String label, VoidCallback onTap) {
    onTap();
    WbModulIntro.show(context, modulIntroWayId(widget.world.name, label));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadName() async {
    try {
      final energie = await StorageService().loadEnergieProfile();
      final materie = StorageService().getMaterieProfile();
      final name = [
        energie?.firstName,
        materie?.name,
        materie?.username,
        energie?.username,
      ].firstWhere((n) => n != null && n.trim().isNotEmpty, orElse: () => '');
      if (mounted) setState(() => _name = name!.trim());
    } catch (_) {
      // The greeting works without a name.
    }
  }

  void _submit() {
    final q = _search.text.trim();
    _search.clear();
    FocusScope.of(context).unfocus();
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => q.isEmpty
            ? const KaninchenbauScreen()
            : KaninchenbauScreen(initialTopic: q),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(widget.world).primary;
    final ways = widget.ways;
    final perRow = wbIsWide(context) ? 4 : 2;
    return Material(
      color: wbPageTone(widget.world),
      child: RefreshIndicator(
        color: accent,
        onRefresh: widget.onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            bottom: 40 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            _header(accent),
            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: wbSide(context, kWBMargin)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.notice != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        widget.notice!,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  // The world's mentor walks along: where the user was last
                  // and the next best thing, said calmly.
                  MentorBereich(world: widget.world),
                  const SizedBox(height: 16),
                  _today(accent),
                  const SizedBox(height: 28),
                  // Two per row, on a wide window four. A last one alone is wide.
                  for (var i = 0; i < ways.length; i += perRow) ...[
                    if (i > 0) const SizedBox(height: 14),
                    Row(
                      children: [
                        for (var k = i;
                            k < i + perRow && k < ways.length;
                            k++) ...[
                          if (k > i) const SizedBox(width: 14),
                          Expanded(child: _tile(ways[k])),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(WBWay w) {
    final tile = WBPhotoTile(
      photo: w.photo,
      world: widget.world,
      icon: w.icon,
      label: w.label,
      sub: w.sub,
      onTap: () => _open(w.label, w.onTap),
    );
    return SizedBox(
      height: wbIsWide(context) ? 220 : 172,
      child: w.gold ? WBGoldRahmen(child: tile) : tile,
    );
  }

  Widget _header(Color accent) {
    final name = widget.world.name;
    final tone = wbPageTone(widget.world);
    return SizedBox(
      height: wbIsWide(context) ? 420 : 300,
      child: Stack(
        fit: StackFit.expand,
        children: [
          WbAdaptiveBackdrop(
            fallbackImage: 'assets/backdrops/world_$name.webp',
            remoteStill: 'assets/worlds/wt_$name.webp',
            videoAsset: 'assets/worlds/wt_load_$name.mp4',
            voidColor: tone,
            overlayGradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                tone.withValues(alpha: 0.15),
                tone.withValues(alpha: 0.35),
                tone.withValues(alpha: 0.85),
                tone,
              ],
              stops: const [0, 0.4, 0.78, 1],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              wbSide(context, kWBMargin),
              0,
              wbSide(context, kWBMargin),
              24,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _name.isEmpty ? wbGreeting() : '${wbGreeting()}, $_name',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    shadows: [Shadow(color: Color(0xB3000000), blurRadius: 10)],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _submit(),
                  cursorColor: accent,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: widget.searchHint,
                    hintStyle: const TextStyle(
                      color: Colors.white60,
                      fontSize: 16,
                    ),
                    filled: true,
                    fillColor: const Color(0x99000000),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: IconButton(
                      tooltip: 'Recherche starten',
                      icon: Icon(Icons.search_rounded, color: accent),
                      onPressed: _submit,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _today(Color accent) {
    return WBPanel(
      world: widget.world,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Heute',
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            widget.todayTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              height: 1.25,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.todayText.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              widget.todayText,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 10),
          for (final l in widget.links) ...[
            const Divider(height: 1, color: Color(0x14FFFFFF)),
            WBLinkRow(
              link: WBTodayLink(
                icon: l.icon,
                label: l.label,
                sub: l.sub,
                onTap: () => _open(l.label, l.onTap),
              ),
              accent: accent,
            ),
          ],
        ],
      ),
    );
  }
}

class WBLinkRow extends StatelessWidget {
  const WBLinkRow({super.key, required this.link, required this.accent});

  final WBTodayLink link;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: link.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(link.icon, color: accent, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      link.label,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Text(
                      link.sub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quiet page below a start page.
class WBSubPage extends StatelessWidget {
  const WBSubPage({
    super.key,
    required this.world,
    required this.title,
    required this.children,
    this.onRefresh,
    this.grund,
  });

  final WBWorld world;
  final String title;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  /// Lies behind the list, for a golden room with its own wall.
  final Widget? grund;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        kWBMargin,
        12,
        kWBMargin,
        32 + MediaQuery.paddingOf(context).bottom,
      ),
      children: children,
    );
    final body = onRefresh == null
        ? list
        : RefreshIndicator(onRefresh: onRefresh!, child: list);
    final wand = grund;
    return WBScaffold(
      world: world,
      appBar: WBGlassAppBar(world: world, title: title),
      body: wand == null
          ? body
          : Stack(children: [
              Positioned.fill(child: wand),
              Positioned.fill(
                  child: Theme(data: wbGoldThema(context), child: body)),
            ]),
    );
  }
}

/// Page with a list of ways, each with small photo, name and one sentence.
class WBWayList extends StatelessWidget {
  const WBWayList({
    super.key,
    required this.world,
    required this.title,
    required this.ways,
  });

  final WBWorld world;
  final String title;
  final List<WBWay> Function(BuildContext context) ways;

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: world,
        title: title,
        children: [
          for (final w in ways(context))
            WBPhotoRow(
              photo: w.photo,
              icon: w.icon,
              label: w.label,
              sub: w.sub,
              onTap: () {
                w.onTap();
                WbModulIntro.show(
                    context, modulIntroWayId(world.name, w.label));
              },
            ),
        ],
      );
}
