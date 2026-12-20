// Everything a person has saved in a world, in one place.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/community_post.dart';
import '../../models/favorite.dart';
import '../../models/knowledge_extended_models.dart';
import '../../services/buecher_service.dart';
import '../../services/community_service.dart';
import '../../services/favorites_service.dart';
import '../../services/merkliste.dart';
import '../../services/unified_knowledge_service.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../materie/kaninchenbau/kaninchenbau_screen.dart';
import '../materie/kaninchenbau/screens/my_investigations_screen.dart';
import '../wissen/buecher/buchseite.dart';
import '../wissen/cinematic_book_reader_screen.dart';
import '../wissen/wissen_ort.dart' show WissenArtikelScreen;
import 'knowledge_reader_mode.dart';

class WorldSavedScreen extends StatelessWidget {
  const WorldSavedScreen({super.key, required this.world});

  final WBWorld world;

  @override
  Widget build(BuildContext context) {
    final cases = world == WBWorld.materie;
    return WBScaffold(
      world: world,
      appBar: WBGlassAppBar(world: world, title: 'Gespeichert'),
      body: WBTabbedView(
        world: world,
        labels: [
          if (cases) 'Fälle',
          'Artikel und Orte',
          'Beiträge',
          'Wissen',
        ],
        pages: [
          if (cases) const MyInvestigationsScreen(embedded: true),
          _SavedList(
            empty: 'Tippe bei einem Artikel, einer Quelle oder einem Ort auf '
                'das Herz. Dann steht der Eintrag hier.',
            load: _favorites,
          ),
          _SavedList(
            empty: 'Tippe bei einem Beitrag auf das Lesezeichen. Dann steht er '
                'hier.',
            load: _posts,
          ),
          _SavedList(
            empty: 'Tippe bei einem Wissenseintrag auf das Herz oder bei '
                'einer Lehre, einer Akte oder einem Symbol auf „Merken“. Dann '
                'steht der Eintrag hier.',
            load: _knowledge,
          ),
        ],
      ),
    );
  }

  static final _uuid = RegExp(r'^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-');

  /// The article behind a favourite. Older ones carry it only as their id.
  static String? _articleId(Favorite f) {
    final id = f.metadata?['article_id'];
    if (id != null) return '$id';
    return f.type == FavoriteType.research && _uuid.hasMatch(f.id)
        ? f.id
        : null;
  }

  Future<List<_Saved>> _favorites() async {
    await FavoritesService.init();
    final list = [...FavoritesService.getAllFavorites()]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return [
      for (final Favorite f in list)
        _Saved(
          title: f.title,
          sub: f.description ?? '',
          open: (context) async {
            final uri = Uri.tryParse(f.url ?? '');
            if (uri != null && uri.hasScheme) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
              return;
            }
            final article = _articleId(f);
            await Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => article == null
                    ? KaninchenbauScreen(initialTopic: f.title)
                    : WissenArtikelScreen(
                        id: article,
                        titel: f.title,
                        welt: '${f.metadata?['world'] ?? world.name}',
                      ),
              ),
            );
          },
          remove: () => FavoritesService.deleteFavorite(f.id),
        ),
    ];
  }

  Future<List<_Saved>> _posts() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${world.name}_bookmarks';
    final ids = prefs.getStringList(key) ?? const [];
    if (ids.isEmpty) return const [];
    final posts = await CommunityService().fetchPostsByIds(
      ids,
      worldType: WorldType.values.byName(world.name),
    );
    return [
      for (final p in posts)
        _Saved(
          title: p.content,
          sub: p.authorUsername,
          open: (context) => _showText(context, p.authorUsername, p.content),
          remove: () async {
            final now = prefs.getStringList(key) ?? const [];
            await prefs.setStringList(
              key,
              [
                for (final id in now)
                  if (id != p.id) id,
              ],
            );
          },
        ),
    ];
  }

  Future<List<_Saved>> _knowledge() async {
    final service = UnifiedKnowledgeService();
    final list = await service.getFavorites(world: world.name);
    final books = await BuecherService.instance.gemerkt(welt: world.name);
    final gemerkt = await Merkliste.inWelt(world.name);
    return [
      for (final (quelle, t) in gemerkt)
        _Saved(
          title: t.titel,
          sub: t.untertitel,
          open: (context) async => t.oeffnen(context),
          remove: () => Merkliste.entferne(quelle, t),
        ),
      for (final b in books)
        _Saved(
          title: b.titel,
          sub: 'Buch von ${b.autor}',
          open: (context) => Navigator.push<void>(
            context,
            MaterialPageRoute(builder: (_) => BuchAnsicht(b)),
          ),
          remove: () => BuecherService.instance.setzeGemerkt(b.id, false),
        ),
      for (final KnowledgeEntry e in list)
        _Saved(
          title: e.title,
          sub: e.description,
          open: (context) => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => e.type == 'book'
                  ? CinematicBookReaderScreen(book: e)
                  : KnowledgeReaderMode(entry: e, world: e.world),
            ),
          ),
          remove: () => service.removeFavorite(e.id),
        ),
    ];
  }

  Future<void> _showText(BuildContext context, String title, String text) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF15161A),
        shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (_) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(kWBMargin, 24, kWBMargin, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                SelectableText(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Saved {
  const _Saved({
    required this.title,
    required this.sub,
    required this.open,
    required this.remove,
  });

  final String title;
  final String sub;
  final Future<void> Function(BuildContext context) open;
  final Future<void> Function() remove;
}

class _SavedList extends StatefulWidget {
  const _SavedList({required this.empty, required this.load});

  final String empty;
  final Future<List<_Saved>> Function() load;

  @override
  State<_SavedList> createState() => _SavedListState();
}

class _SavedListState extends State<_SavedList> {
  List<_Saved>? _items;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.load();
      if (mounted) {
        setState(() {
          _items = items;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _items = const [];
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    if (items == null) return const WBListLoading();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(kWBMargin, 12, kWBMargin, 32),
        children: [
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text(
                _failed
                    ? 'Das konnte gerade nicht geladen werden. Zieh die Seite '
                        'nach unten, um es noch einmal zu versuchen.'
                    : widget.empty,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.45,
                ),
              ),
            ),
          for (final s in items)
            InkWell(
              onTap: () async {
                await s.open(context);
                await _load();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              height: 1.3,
                            ),
                          ),
                          if (s.sub.isNotEmpty)
                            Text(
                              s.sub,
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
                    IconButton(
                      tooltip: 'Nicht mehr speichern',
                      icon: const Icon(Icons.close_rounded,
                          color: Colors.white54),
                      onPressed: () async {
                        await s.remove();
                        await _load();
                      },
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
