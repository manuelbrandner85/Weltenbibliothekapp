import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/akten/akten_modell.dart';
import '../../data/buecher/buch_katalog.dart';
import '../../data/vier_linsen.dart';
import '../../data/vorhang/mappen.dart';
import '../../models/knowledge_extended_models.dart';
import '../../services/archive_video_service.dart';
import '../../services/buecher_service.dart';
import '../../services/cross_world_topics_service.dart';
import '../../services/unified_knowledge_service.dart';
import '../../utils/wb_network_image.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_kit.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_remote_picture.dart';
import '../../widgets/wb/wb_tabs.dart';
import '../../widgets/welten/pages_bild.dart';
import '../wissen/buecher/buchseite.dart';
import '../wissen/buecher/einband.dart';
import '../wissen/buecher/regal.dart';
import '../wissen/cinematic_book_reader_screen.dart';
import '../wissen/wissen_screen.dart';
import 'advanced_search_delegate.dart';
import 'akten/akten_screen.dart';
import 'knowledge_reader_mode.dart';
import 'mediathek_screen.dart';
import 'vier_linsen_screen.dart';
import '../wissensraum/wr_raeume.dart';

const _heading = TextStyle(
  color: Colors.white,
  fontSize: 20,
  fontWeight: FontWeight.w600,
);
const _body = TextStyle(color: Colors.white, fontSize: 16, height: 1.3);
const _note = TextStyle(color: Colors.white60, fontSize: 14, height: 1.3);

/// Complete books, articles and practices of a world.
class UnifiedKnowledgeTab extends StatefulWidget {
  final String world;
  const UnifiedKnowledgeTab({super.key, required this.world});

  @override
  State<UnifiedKnowledgeTab> createState() => _UnifiedKnowledgeTabState();
}

class _UnifiedKnowledgeTabState extends State<UnifiedKnowledgeTab>
    with SingleTickerProviderStateMixin {
  static const _all = 'Alle';
  static const _books = 'Bücher';

  /// Entries about a book, not the book itself.
  static const _reviews = 'Buchvorstellungen';

  final _svc = UnifiedKnowledgeService();

  List<KnowledgeEntry> _entries = [];
  List<KnowledgeEntry> _saved = [];
  List<KnowledgeEntry> _read = [];
  List<KnowledgeEntry> _forYou = [];
  List<CrossWorldTopic> _topics = [];
  List<ArchiveVideo> _videos = [];
  bool _loading = true;
  String _category = _all;
  int _tab = 0;
  List<Buch> _savedBooks = const [];
  List<BuchStand> _readBooks = const [];

  /// Vorhang shows its files here, next to its articles.
  late final List<AktenBereich> _akten = widget.world == 'vorhang'
      ? const [vorhangMappen, ...aktenVorhang]
      : const [];

  late final int _bookCount = buecherDerWelt(widget.world).length;

  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  )..repeat();

  WBWorld get _world => WBWorld.values.firstWhere(
        (w) => w.name == widget.world,
        orElse: () => WBWorld.energie,
      );

  @override
  void initState() {
    super.initState();
    _load();
    _loadOnline();
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  Future<void> _refresh() => Future.wait([_load(), _loadOnline()]);

  /// What lies on the device, works without internet.
  Future<void> _load() async {
    try {
      final entries = await _svc.getAllEntries(world: widget.world);
      final saved = await _svc.getFavorites(world: widget.world);
      final read = await _svc.getReadEntries(world: widget.world);
      final forYou = await _svc.getRecommendations(widget.world, limit: 12);
      final savedBooks =
          await BuecherService.instance.gemerkt(welt: widget.world);
      final readBooks =
          await BuecherService.instance.zuletzt(welt: widget.world);
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _saved = saved;
        _read = read;
        _forYou = forYou;
        _savedBooks = savedBooks;
        _readBooks = readBooks;
      });
    } catch (e) {
      debugPrint('knowledge: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadOnline() async {
    try {
      await _svc.syncOnlineArticles(widget.world);
      if (mounted) await _load();
    } catch (e) {
      debugPrint('knowledge articles: $e');
    }
    try {
      final topics = await CrossWorldTopicsService.instance.fetch();
      if (mounted) setState(() => _topics = topics);
    } catch (e) {
      debugPrint('knowledge topics: $e');
    }
    try {
      final videos = await ArchiveVideoService.instance
          .fetchLatest(world: widget.world, limit: 8);
      if (mounted) setState(() => _videos = videos);
    } catch (e) {
      debugPrint('knowledge videos: $e');
    }
  }

  /// What the team published lately, newest first.
  List<KnowledgeEntry> get _fresh {
    final all = _entries
        .where((e) => UnifiedKnowledgeService.istOnlineArtikel(e.id))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return all.take(5).toList();
  }

  /// Only categories that have entries.
  List<String> get _categories {
    final count = <String, int>{};
    for (final e in _entries) {
      final label = _categoryLabel(e.category);
      if (label != _reviews) count[label] = (count[label] ?? 0) + 1;
    }
    final labels = count.keys.toList()
      ..sort((a, b) {
        final n = count[b]!.compareTo(count[a]!);
        return n != 0 ? n : a.compareTo(b);
      });
    return [
      _all,
      if (_bookCount > 0) _books,
      for (final b in _akten) b.titel,
      ...labels,
      if (_entries.any(_isReview)) _reviews,
    ];
  }

  static bool _isReview(KnowledgeEntry e) =>
      e.type == 'book' || _categoryLabel(e.category) == _reviews;

  List<KnowledgeEntry> get _filtered => switch (_category) {
        _all => _entries,
        _books => const [],
        _reviews => _entries.where(_isReview).toList(),
        _ => _entries
            .where((e) => _categoryLabel(e.category) == _category)
            .toList(),
      };

  Future<void> _push(Widget page) => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );

  Future<void> _open(KnowledgeEntry entry) async {
    await _svc.incrementViewCount(entry.id);
    if (!mounted) return;
    await _push(
      entry.type == 'book'
          ? CinematicBookReaderScreen(book: entry)
          : KnowledgeReaderMode(entry: entry, world: widget.world),
    );
    if (mounted) await _load();
  }

  Future<void> _toggleSaved(KnowledgeEntry entry) async {
    HapticFeedback.selectionClick();
    if (_saved.any((e) => e.id == entry.id)) {
      await _svc.removeFavorite(entry.id);
    } else {
      await _svc.addFavorite(entry.id);
    }
    final saved = await _svc.getFavorites(world: widget.world);
    if (mounted) setState(() => _saved = saved);
  }

  Future<void> _search() async {
    await showSearch(
      context: context,
      delegate: AdvancedSearchDelegate(world: widget.world),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const WBListLoading();
    return Material(
      color: wbPageTone(_world),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: WBTabs(
              world: _world,
              labels: [
                'Entdecken',
                'Gespeichert',
                'Verlauf',
                // Recommendations are made from the entries of a world.
                if (_entries.isNotEmpty) 'Für dich',
              ],
              selected: _tab,
              onSelected: (i) => setState(() => _tab = i),
            ),
          ),
          Expanded(
            child: switch (_tab) {
              0 => _explore(),
              1 => _list(
                  _saved,
                  [for (final b in _savedBooks) _bookRow(b, b.autor)],
                  'Noch nichts gespeichert. Tippe bei einem Eintrag auf das '
                  'Lesezeichen.',
                ),
              2 => _list(
                  _read,
                  [
                    for (final s in _readBooks)
                      if (buchMitId(s.id) case final Buch b)
                        _bookRow(b, '${s.prozent} gelesen'),
                  ],
                  'Noch nichts gelesen. Was du liest, steht dann hier.',
                ),
              _ => _list(
                  _forYou,
                  const [],
                  'Noch keine Empfehlungen. Sie kommen, sobald du ein paar '
                  'Einträge gelesen hast.',
                ),
            },
          ),
        ],
      ),
    );
  }

  Widget _header() {
    // Shelves of a real library behind the title, darkened for the text;
    // the slow light of the world drifts over them.
    return Stack(children: [
      Positioned.fill(
        child: LayoutBuilder(
          builder: (_, box) => WBRemotePicture(
            'assets/live/library.webp',
            width: box.maxWidth,
            height: box.maxHeight,
            fit: BoxFit.cover,
            alignment: const Alignment(0, 0.45),
            fallback: const SizedBox.shrink(),
          ),
        ),
      ),
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xB3000000), Color(0xE6000000)],
            ),
          ),
        ),
      ),
      _headerContent(),
    ]);
  }

  Widget _headerContent() {
    return CustomPaint(
      painter: _AmbientPainter(_ambient, context.wb.palette(_world).primary),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Wissen', style: _heading),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (_bookCount > 0) '$_bookCount Bücher',
                      if (_entries.isNotEmpty) '${_entries.length} Einträge',
                      if (_akten.isNotEmpty)
                        '${_akten.fold(0, (n, b) => n + b.themen.length)} '
                            'Akten',
                      '${_read.length + _readBooks.length} gelesen',
                      '${_saved.length + _savedBooks.length} gespeichert',
                    ].join(', '),
                    style: _note,
                  ),
                ],
              ),
            ),
            // Questions in plain words, answered from all four worlds with
            // the passages they come from.
            TextButton.icon(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => WissenScreen(welt: widget.world),
                ),
              ),
              icon: Icon(
                Icons.manage_search_rounded,
                color: context.wb.palette(_world).primary,
              ),
              label: Text(
                'Frag die Bibliothek',
                style: TextStyle(
                  color: context.wb.palette(_world).primary,
                  fontSize: 14,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Wissen durchsuchen',
              onPressed: _search,
              icon: Icon(
                Icons.search,
                color: context.wb.palette(_world).primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice(String label, bool selected, VoidCallback onTap) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          height: 44,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(right: 20),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? context.wb.palette(_world).primary
                  : Colors.white60,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _filters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 20),
      child: Row(
        children: [
          for (final c in _categories)
            _choice(c, c == _category, () => setState(() => _category = c)),
        ],
      ),
    );
  }

  Widget _section(String label, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 12, 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: _heading)),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _explore() {
    final items = _filtered;
    final start = _category == _all;
    final best = start
        ? _entries.where((e) => e.rating >= 4).take(3).toList()
        : const <KnowledgeEntry>[];
    final fresh = start ? _fresh : const <KnowledgeEntry>[];
    return RefreshIndicator(
      onRefresh: _refresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // A world with nothing but books needs no choice.
          if (_categories.length > 2) SliverToBoxAdapter(child: _filters()),
          if (fresh.isNotEmpty) ...[
            SliverToBoxAdapter(child: _section('Neue Artikel')),
            SliverList.list(children: fresh.map(_row).toList()),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
          ],
          if (_bookCount > 0 && (start || _category == _books))
            SliverToBoxAdapter(
              child: BuecherBereich(welt: widget.world, onZurueck: _load),
            ),
          for (final b in _akten)
            if (start || _category == b.titel) ...[
              SliverToBoxAdapter(child: _section(b.titel)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.list(
                  children: [
                    for (final t in start ? b.themen.take(3) : b.themen)
                      AktenThemaZeile(_world, t),
                    if (start && b.themen.length > 3)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => setState(() => _category = b.titel),
                          child: Text(
                            'Alle ${b.themen.length} ansehen',
                            style: TextStyle(
                              color: context.wb.palette(_world).primary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          if (best.isNotEmpty) ...[
            SliverToBoxAdapter(child: _section('Empfohlen')),
            SliverList.list(children: best.map(_row).toList()),
          ],
          if (start && _topics.isNotEmpty) ...[
            SliverToBoxAdapter(child: _section('Vier Blickwinkel')),
            SliverToBoxAdapter(child: _topicRow()),
          ],
          // Weltenbibliothek 7.0: the knowledge rooms across all worlds.
          if (start) ...[
            SliverToBoxAdapter(child: _section('Wissensräume')),
            SliverToBoxAdapter(
                child: WrRaeumeReihe(welt: widget.world, world: _world)),
          ],
          if (start && _videos.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _section(
                'Videos',
                trailing: TextButton(
                  onPressed: () => _push(MediathekScreen(world: widget.world)),
                  child: Text(
                    'Alle ansehen',
                    style: TextStyle(
                      color: context.wb.palette(_world).primary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _videoRow()),
          ],
          if (items.isNotEmpty)
            SliverToBoxAdapter(
              child: _section(start ? 'Alle Einträge' : _category),
            ),
          if (items.isEmpty && _bookCount == 0)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Hier gibt es noch keine Einträge.', style: _note),
              ),
            ),
          SliverList.builder(
            itemCount: items.length,
            itemBuilder: (_, i) => _row(items[i]),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }

  Widget _topicRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final t in _topics)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: SizedBox(
                  width: 200,
                  child: WBPanel(
                    world: _world,
                    padding: const EdgeInsets.all(16),
                    onTap: () => _push(VierLinsenScreen(topic: t)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (linseZu(t.slug)?.bild case final bild?)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child:
                                  PagesBild(bild.datei, width: 168, height: 96),
                            ),
                          ),
                        Text(t.title, style: _body),
                        const SizedBox(height: 4),
                        const Text('Ein Thema, vier Sichtweisen', style: _note),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _videoRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final v in _videos)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => _push(
                    ArchivVideoScreen(
                      video: v,
                      primary: context.wb.palette(_world).primary,
                    ),
                  ),
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 200,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image(
                            image: wbNetworkImage(v.effectiveThumbnail),
                            width: 200,
                            height: 112,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(
                              width: 200,
                              height: 112,
                              child: ColoredBox(
                                color: Color(0xFF1A1B1F),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  color: Colors.white54,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          v.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _list(List<KnowledgeEntry> items, List<Widget> books, String empty) {
    if (items.isEmpty && books.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(empty, textAlign: TextAlign.center, style: _note),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 40),
      itemCount: books.length + items.length,
      itemBuilder: (_, i) =>
          i < books.length ? books[i] : _row(items[i - books.length]),
    );
  }

  Widget _bookRow(Buch b, String note) => MergeSemantics(
        child: InkWell(
          onTap: () async {
            await _push(BuchAnsicht(b));
            if (mounted) await _load();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Row(
              children: [
                Einband(b, breite: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(b.titel, style: _body),
                      const SizedBox(height: 2),
                      Text('Buch, $note', style: _note),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _row(KnowledgeEntry e) {
    final saved = _saved.any((s) => s.id == e.id);
    final type = _typeLabel(e.type);
    final category = _categoryLabel(e.category);
    return InkWell(
      onTap: () => _open(e),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 8, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.title, style: _body),
                  const SizedBox(height: 2),
                  Text(
                    [
                      type,
                      if (category != _reviews) category,
                      if (e.readingTimeMinutes > 0)
                        '${e.readingTimeMinutes} Min.',
                    ].join(', '),
                    style: _note,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: saved ? 'Nicht mehr merken' : 'Merken',
              onPressed: () => _toggleSaved(e),
              icon: Icon(
                saved ? Icons.bookmark : Icons.bookmark_border,
                color:
                    saved ? context.wb.palette(_world).primary : Colors.white38,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft light that drifts slowly behind the heading.
class _AmbientPainter extends CustomPainter {
  _AmbientPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final t = progress.value * math.pi * 2;
    for (var i = 0; i < 2; i++) {
      final center = Offset(
        size.width * (0.25 + i * 0.5 + math.sin(t + i * 1.2) * 0.08),
        size.height * (0.1 + math.cos(t + i * 0.8) * 0.15),
      );
      final area = Rect.fromCircle(center: center, radius: 110);
      canvas.drawCircle(
        center,
        110,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0)],
          ).createShader(area),
      );
    }
  }

  @override
  bool shouldRepaint(_AmbientPainter old) => old.color != color;
}

/// The data uses both spellings.
String _categoryLabel(String category) => switch (category) {
      'conspiracy' => 'Verborgene Hintergründe',
      'ancientWisdom' || 'ancient_wisdom' => 'Alte Weisheit',
      'forbiddenKnowledge' || 'forbidden_knowledge' => 'Verbotenes Wissen',
      'books' => 'Buchvorstellungen',
      'research' => 'Forschung',
      'meditation' => 'Meditation',
      'astrology' => 'Astrologie',
      'crystals' => 'Kristalle',
      'consciousness' => 'Bewusstsein',
      'energyWork' || 'energy_work' => 'Energiearbeit',
      'power' => 'Macht',
      'secret' => 'Geheimwissen',
      'strategy' => 'Strategie',
      'shadow' => 'Schatten',
      'indigenous' => 'Naturvölker',
      'cosmology' => 'Kosmologie',
      'ancient' => 'Urgeschichte',
      _ => category,
    };

String _typeLabel(String type) => switch (type) {
      'book' => 'Buchvorstellung',
      'article' => 'Artikel',
      'video' => 'Video',
      'practice' => 'Übung',
      'research' => 'Forschung',
      _ => 'Wissen',
    };
