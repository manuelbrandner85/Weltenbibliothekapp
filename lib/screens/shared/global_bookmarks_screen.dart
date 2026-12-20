// "Zuletzt gelesen": books and knowledge entries of all four worlds that were
// opened on this phone. What was saved is on its own page, see
// gespeichert_screen.dart ('/global_bookmarks' leads there).

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import '../../data/buecher/buch_katalog.dart';
import '../../models/knowledge_extended_models.dart';
import '../../services/buecher_service.dart';
import '../../services/unified_knowledge_service.dart';
import 'knowledge_reader_mode.dart';
import '../wissen/buecher/buchseite.dart';
import '../wissen/buecher/einband.dart';
import '../wissen/cinematic_book_reader_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

class GlobalBookmarksScreen extends StatefulWidget {
  const GlobalBookmarksScreen({super.key});

  @override
  State<GlobalBookmarksScreen> createState() => _GlobalBookmarksScreenState();
}

class _GlobalBookmarksScreenState extends State<GlobalBookmarksScreen> {
  final _svc = UnifiedKnowledgeService();
  List<KnowledgeEntry> _history = const [];
  List<BuchStand> _readBooks = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final hist = await _svc.getReadEntries();
      final readBooks = await BuecherService.instance.zuletzt();
      if (!mounted) return;
      setState(() {
        _history = hist;
        _readBooks = readBooks;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openEntry(KnowledgeEntry entry) async {
    await _svc.incrementViewCount(entry.id);
    if (!mounted) return;
    final isBook = entry.type == 'book';
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isBook
            ? CinematicBookReaderScreen(book: entry)
            : KnowledgeReaderMode(entry: entry, world: entry.world),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF080606),
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(),
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Zuletzt gelesen'),
      ),
      body: _loading
          ? const WBListLoading()
          : _buildList(
              _history,
              books: [
                for (final s in _readBooks)
                  if (buchMitId(s.id) case final Buch b)
                    _bookCard(b, '${s.prozent} gelesen'),
              ],
              emptyIcon: Icons.history_rounded,
              emptyText: 'Noch nichts gelesen.\n'
                  'Geöffnete Inhalte erscheinen hier.',
            ),
    );
  }

  Widget _buildList(
    List<KnowledgeEntry> items, {
    required List<Widget> books,
    required IconData emptyIcon,
    required String emptyText,
  }) {
    if (items.isEmpty && books.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(emptyIcon, size: 48, color: Colors.white24),
              const SizedBox(height: 16),
              Text(
                emptyText,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white60, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: books.length + items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        if (i < books.length) return books[i];
        final entry = items[i - books.length];
        return _EntryCard(entry: entry, onTap: () => _openEntry(entry));
      },
    );
  }

  Widget _bookCard(Buch b, String note) {
    return MergeSemantics(
      child: InkWell(
        onTap: () async {
          await Navigator.push<void>(
            context,
            MaterialPageRoute(builder: (_) => BuchAnsicht(b)),
          );
          await _load();
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            color: WbDesign.surface(b.welt),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: WbDesign.accent(b.welt).withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            children: [
              Einband(b, breite: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.titel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Buch, $note',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white24),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final KnowledgeEntry entry;
  final VoidCallback onTap;

  const _EntryCard({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(entry.world);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          color: WbDesign.surface(entry.world),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            // World accent rail + type icon.
            Container(
              width: 44,
              height: 44,
              decoration: WBBoxDecoration(
                color: accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_typeIcon(entry.type), color: accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _miniBadge(_worldLabel(entry.world), accent),
                      const SizedBox(width: 6),
                      if (entry.readingTimeMinutes > 0)
                        Text(
                          '${entry.readingTimeMinutes} Min',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white24),
          ],
        ),
      ),
    );
  }

  Widget _miniBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: WBBoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'book':
        return Icons.menu_book_rounded;
      case 'video':
        return Icons.play_circle_outline_rounded;
      case 'practice':
        return Icons.self_improvement_rounded;
      case 'research':
        return Icons.science_outlined;
      default:
        return Icons.article_outlined;
    }
  }

  String _worldLabel(String world) {
    switch (world) {
      case 'materie':
        return 'Materie';
      case 'energie':
        return 'Energie';
      case 'vorhang':
        return 'Vorhang';
      case 'ursprung':
        return 'Ursprung';
      default:
        return world;
    }
  }
}
