import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';
// OpenClaw v2.0
import '../../data/buecher/buch_katalog.dart';
import '../../models/knowledge_extended_models.dart';
import '../../services/unified_knowledge_service.dart';
// ⚡ PERFORMANCE HELPER
import '../wissen/buecher/buchseite.dart';
import '../wissen/buecher/einband.dart';
import 'knowledge_reader_mode.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../utils/wb_error_text.dart';
import '../../widgets/wb/wb_world_meta.dart';

/// 🔍 ERWEITERTE SUCHE MIT FILTER & SORTIERUNG
///
/// Features:
/// - Volltext-Suche (Titel, Beschreibung, Tags, Content)
/// - Multi-Category Filter
/// - Sortierung (Neu, Alt, Beliebt, A-Z, Lesezeit)
/// - Suchhistorie (letzte 5 Suchen)
/// - Quick-Filter Pills
class AdvancedSearchDelegate extends SearchDelegate<KnowledgeEntry?> {
  final String world;
  final UnifiedKnowledgeService _knowledgeService = UnifiedKnowledgeService();

  // Filter & Sort State
  final Set<String> _selectedCategories = {};
  String _sortBy =
      'relevance'; // relevance, newest, oldest, popular, az, readtime

  /// Categories/popular terms derived from this world's own entries
  /// (Vorhang/Ursprung have no fixed category set).
  Future<List<KnowledgeEntry>>? _worldEntries;

  AdvancedSearchDelegate({required this.world})
      : super(
          searchFieldLabel: 'Suche in ${wbWorldName(world)}...',
          searchFieldStyle: const TextStyle(fontSize: 16),
        );

  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final worldColor =
        world == 'energie' ? const Color(0xFF895AD9) : wbWorldColor(world);

    return theme.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? Colors.black : Colors.white,
        iconTheme: IconThemeData(color: worldColor),
        titleTextStyle: TextStyle(
          color: isDark ? Colors.white : Colors.black87,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(
          color: Colors.white60,
          fontSize: 16,
        ),
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      // Clear button
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
          tooltip: 'Löschen',
        ),

      // Filter button
      IconButton(
        icon: Badge(
          label: Text('${_selectedCategories.length}'),
          isLabelVisible: _selectedCategories.isNotEmpty,
          child: const Icon(Icons.filter_list),
        ),
        onPressed: () => _showFilterDialog(context),
        tooltip: 'Filter',
      ),

      // Sort button
      PopupMenuButton<String>(
        icon: const Icon(Icons.sort),
        tooltip: 'Sortieren',
        onSelected: (value) {
          _sortBy = value;
          showResults(context);
        },
        itemBuilder: (context) => [
          const PopupMenuItem(value: 'relevance', child: Text('Relevanz')),
          const PopupMenuItem(value: 'newest', child: Text('Neueste')),
          const PopupMenuItem(value: 'oldest', child: Text('Älteste')),
          const PopupMenuItem(value: 'popular', child: Text('Beliebt')),
          const PopupMenuItem(value: 'az', child: Text('🔤 A-Z')),
          const PopupMenuItem(value: 'readtime', child: Text('Lesezeit')),
        ],
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
      tooltip: 'Zurück',
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _loadSearchHistory(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const WBListLoading();
        }

        final history = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quick Category Filters
            if (_selectedCategories.isEmpty) _buildQuickFilters(context),

            // Search History
            if (query.isEmpty && history.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Letzte Suchen',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              ...history.map((term) => ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(term),
                    trailing: IconButton(
                      tooltip: 'Nach oben',
                      icon: const Icon(Icons.arrow_upward, size: 20),
                      onPressed: () {
                        query = term;
                        showResults(context);
                      },
                    ),
                    onTap: () {
                      query = term;
                      showResults(context);
                    },
                  )),
            ],

            // Popular Searches
            if (query.isEmpty && history.isEmpty)
              _buildPopularSearches(context),
          ],
        );
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty && _selectedCategories.isEmpty) {
      return _buildEmptyState(
          context, 'Gib einen Suchbegriff ein oder wähle einen Filter.');
    }

    // Save to history
    if (query.isNotEmpty) {
      _saveSearchHistory(query);
    }

    return FutureBuilder<List<KnowledgeEntry>>(
      future: _performSearch(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const WBListLoading();
        }

        if (snapshot.hasError) {
          return _buildEmptyState(
              context, 'Fehler: ${wbErrorText(snapshot.error)}');
        }

        final results = snapshot.data ?? [];

        // Complete books match by title, author and subject.
        final books = query.trim().isEmpty || _selectedCategories.isNotEmpty
            ? const <Buch>[]
            : buecherDerWelt(world).where((b) => b.passtZu(query)).toList();

        if (results.isEmpty && books.isEmpty) {
          return _buildEmptyState(
            context,
            query.isNotEmpty
                ? 'Keine Ergebnisse für "$query"'
                : 'Keine Einträge in den gewählten Kategorien',
          );
        }

        return Column(
          children: [
            // Result count & active filters
            Container(
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey[900]
                  : Colors.grey[100],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${results.length + books.length} Ergebnisse',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (_selectedCategories.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _selectedCategories.map((cat) {
                        return Chip(
                          label: Text(
                            _getCategoryLabel(cat),
                            style: const TextStyle(fontSize: 14),
                          ),
                          onDeleted: () {
                            _selectedCategories.remove(cat);
                            showResults(context);
                          },
                          deleteIcon: const Icon(Icons.close, size: 16),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),

            // Results list
            Expanded(
              child: ListView.builder(
                itemCount: books.length + results.length,
                itemBuilder: (context, index) {
                  if (index < books.length) {
                    return _buildBookTile(context, books[index]);
                  }
                  return _buildResultTile(
                      context, results[index - books.length]);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Future<List<KnowledgeEntry>> _performSearch() async {
    await _knowledgeService.init();

    // Get all entries for this world
    List<KnowledgeEntry> entries =
        await _knowledgeService.getAllEntries(world: world);

    // Filter by categories
    if (_selectedCategories.isNotEmpty) {
      entries = entries
          .where((e) => _selectedCategories.contains(e.category))
          .toList();
    }

    // Search in text
    if (query.isNotEmpty) {
      final searchLower = query.toLowerCase();
      entries = entries.where((e) {
        final titleMatch = e.title.toLowerCase().contains(searchLower);
        final descMatch = e.description.toLowerCase().contains(searchLower);
        final tagsMatch =
            e.tags.any((tag) => tag.toLowerCase().contains(searchLower));
        final contentMatch = e.fullContent.toLowerCase().contains(searchLower);

        return titleMatch || descMatch || tagsMatch || contentMatch;
      }).toList();
    }

    // Sort
    switch (_sortBy) {
      case 'newest':
        entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'oldest':
        entries.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'popular':
        // TODO: Sort by view count when available
        break;
      case 'az':
        entries.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'readtime':
        entries.sort(
            (a, b) => a.readingTimeMinutes.compareTo(b.readingTimeMinutes));
        break;
      case 'relevance':
      default:
        // Keep search relevance order
        break;
    }

    return entries;
  }

  Widget _buildBookTile(BuildContext context, Buch buch) {
    return ListTile(
      leading: SizedBox(
        width: 40,
        child: Center(child: Einband(buch, breite: 36)),
      ),
      title: Text(
        buch.titel,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        'Ganzes Buch von ${buch.autor}',
        style: TextStyle(fontSize: 14, color: Colors.white60),
      ),
      onTap: () => Navigator.push<void>(
        context,
        MaterialPageRoute(builder: (_) => BuchAnsicht(buch)),
      ),
    );
  }

  Widget _buildResultTile(BuildContext context, KnowledgeEntry entry) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: WBBoxDecoration(
          color: _getCategoryColor(entry.category).withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          _getCategoryIcon(entry.category),
          color: _getCategoryColor(entry.category),
          size: 20,
        ),
      ),
      title: Text(
        entry.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            entry.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white60,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                '${entry.readingTimeMinutes} min',
                style: TextStyle(fontSize: 14, color: Colors.white60),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: WBBoxDecoration(
                  color:
                      _getCategoryColor(entry.category).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _getCategoryLabel(entry.category),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getCategoryColor(entry.category),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => KnowledgeReaderMode(
              entry: entry,
              world: world,
            ),
          ),
        );
      },
    );
  }

  Future<List<KnowledgeEntry>> _loadWorldEntries() {
    return _worldEntries ??= () async {
      await _knowledgeService.init();
      return _knowledgeService.getAllEntries(world: world);
    }();
  }

  /// Filter categories offered for this world.
  Future<List<String>> _categoriesForWorld() async {
    final fixed = fixedSearchCategories(world);
    if (fixed != null) return fixed;
    final entries = await _loadWorldEntries();
    return topSearchTerms(entries.map((e) => e.category), max: 8);
  }

  /// Popular search terms for this world.
  Future<List<String>> _popularForWorld() async {
    final fixed = fixedPopularSearches(world);
    if (fixed != null) return fixed;
    final entries = await _loadWorldEntries();
    return topSearchTerms(entries.expand((e) => e.tags), max: 6);
  }

  Widget _buildQuickFilters(BuildContext context) {
    final fixed = fixedSearchCategories(world);
    if (fixed != null) return _buildQuickFilterChips(context, fixed);
    return FutureBuilder<List<String>>(
      future: _categoriesForWorld(),
      builder: (context, snapshot) {
        final categories = snapshot.data ?? const <String>[];
        if (categories.isEmpty) return const SizedBox.shrink();
        return _buildQuickFilterChips(context, categories);
      },
    );
  }

  Widget _buildQuickFilterChips(BuildContext context, List<String> categories) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick-Filter',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((cat) {
              return FilterChip(
                label: Text(_getCategoryLabel(cat)),
                selected: _selectedCategories.contains(cat),
                onSelected: (selected) {
                  if (selected) {
                    _selectedCategories.add(cat);
                  } else {
                    _selectedCategories.remove(cat);
                  }
                  showResults(context);
                },
                backgroundColor: _getCategoryColor(cat).withValues(alpha: 0.1),
                selectedColor: _getCategoryColor(cat).withValues(alpha: 0.3),
                checkmarkColor: _getCategoryColor(cat),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPopularSearches(BuildContext context) {
    final fixed = fixedPopularSearches(world);
    if (fixed != null) return _buildPopularChips(context, fixed);
    return FutureBuilder<List<String>>(
      future: _popularForWorld(),
      builder: (context, snapshot) {
        final popular = snapshot.data ?? const <String>[];
        if (popular.isEmpty) return const SizedBox.shrink();
        return _buildPopularChips(context, popular);
      },
    );
  }

  Widget _buildPopularChips(BuildContext context, List<String> popular) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Beliebte Suchen',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: popular.map((term) {
              return ActionChip(
                label: Text(term),
                onPressed: () {
                  query = term;
                  showResults(context);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFilterDialog(BuildContext context) async {
    final categories = await _categoriesForWorld();
    if (!context.mounted) return;
    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'In ${wbWorldName(world)} gibt es noch keine Kategorien zum Filtern.'),
        ),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return WBAlertDialog(
              title: const Text('Kategorien filtern'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: categories.map((cat) {
                  return CheckboxListTile(
                    title: Text(_getCategoryLabel(cat)),
                    value: _selectedCategories.contains(cat),
                    onChanged: (selected) {
                      setState(() {
                        if (selected == true) {
                          _selectedCategories.add(cat);
                        } else {
                          _selectedCategories.remove(cat);
                        }
                      });
                    },
                    activeColor: _getCategoryColor(cat),
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _selectedCategories.clear();
                    Navigator.pop(context);
                    showResults(context);
                  },
                  child: const Text('Zurücksetzen'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    showResults(context);
                  },
                  child: const Text('Anwenden'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // History format: "term\x01epoch_ms" — allows age-based eviction.
  // Key changed from v1 (plain strings) to v2 to avoid format collision.
  static const _historyKey = 'advanced_search_history_v2';
  static const _historyMax = 20;
  static const _historyMaxAgeDays = 7;

  Future<List<String>> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_historyKey) ?? <String>[];
    final cutoff = DateTime.now()
        .subtract(const Duration(days: _historyMaxAgeDays))
        .millisecondsSinceEpoch;
    final valid = <String>[];
    for (final entry in raw) {
      final sep = entry.indexOf('\x01');
      if (sep < 0) continue;
      final ts = int.tryParse(entry.substring(sep + 1));
      if (ts == null || ts < cutoff) continue;
      valid.add(entry.substring(0, sep));
    }
    return valid;
  }

  Future<void> _saveSearchHistory(String term) async {
    final t = term.trim();
    if (t.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_historyKey) ?? <String>[];
    final cutoff = DateTime.now()
        .subtract(const Duration(days: _historyMaxAgeDays))
        .millisecondsSinceEpoch;
    final now = DateTime.now().millisecondsSinceEpoch;
    final filtered = raw.where((entry) {
      final sep = entry.indexOf('\x01');
      if (sep < 0) return false;
      if (entry.substring(0, sep).toLowerCase() == t.toLowerCase()) {
        return false; // dedupe
      }
      final ts = int.tryParse(entry.substring(sep + 1));
      return ts != null && ts >= cutoff;
    }).toList();
    filtered.insert(0, '$t\x01$now');
    if (filtered.length > _historyMax) {
      filtered.removeRange(_historyMax, filtered.length);
    }
    await prefs.setStringList(_historyKey, filtered);
  }

  String _getCategoryLabel(String category) => searchCategoryLabel(category);

  Color _getCategoryColor(String category) {
    const colors = {
      'conspiracy': Color(0xFFE53935),
      'research': Color(0xFF0086FC),
      'forbiddenKnowledge': Color(0xFF7316AC),
      'ancientWisdom': Color(0xFFFFB300),
      'meditation': Color(0xFF895AD9),
      'astrology': Color(0xFFCE31E8),
      'energyWork': Color(0xFF22BAAC),
      'consciousness': Color(0xFF29B6F6),
    };
    return colors[category] ?? wbWorldColor(world);
  }

  IconData _getCategoryIcon(String category) {
    const icons = {
      'conspiracy': Icons.visibility_off,
      'research': Icons.science,
      'forbiddenKnowledge': Icons.lock,
      'ancientWisdom': Icons.auto_stories,
      'meditation': Icons.self_improvement,
      'astrology': Icons.star,
      'energyWork': Icons.energy_savings_leaf,
      'consciousness': Icons.psychology,
    };
    return icons[category] ?? Icons.article;
  }
}

/// Fixed filter categories of Materie/Energie; `null` means the categories
/// are taken from the world's own entries (Vorhang, Ursprung).
List<String>? fixedSearchCategories(String world) => switch (world) {
      'materie' => const [
          'conspiracy',
          'research',
          'forbiddenKnowledge',
          'ancientWisdom'
        ],
      'energie' => const [
          'meditation',
          'astrology',
          'energyWork',
          'consciousness'
        ],
      _ => null,
    };

/// Fixed popular searches of Materie/Energie; `null` means the terms are
/// taken from the most frequent tags of the world's entries.
List<String>? fixedPopularSearches(String world) => switch (world) {
      'materie' => const ['MK-Ultra', '9/11', 'JFK', 'Fluorid', 'CIA'],
      'energie' => const [
          'Meditation',
          'Chakra',
          'Astrologie',
          'Kundalini',
          'Reiki'
        ],
      _ => null,
    };

/// Most frequent non-empty values (case-insensitive dedupe, first spelling
/// wins), ordered by count and then alphabetically.
List<String> topSearchTerms(Iterable<String> values, {int max = 6}) {
  final counts = <String, int>{};
  final spelling = <String, String>{};
  for (final raw in values) {
    final v = raw.trim();
    if (v.isEmpty) continue;
    final key = v.toLowerCase();
    spelling.putIfAbsent(key, () => v);
    counts[key] = (counts[key] ?? 0) + 1;
  }
  final keys = counts.keys.toList()
    ..sort((a, b) {
      final n = counts[b]!.compareTo(counts[a]!);
      return n != 0 ? n : a.compareTo(b);
    });
  return [for (final k in keys.take(max)) spelling[k]!];
}

/// German label of a knowledge category id (the data uses both spellings).
String searchCategoryLabel(String category) => switch (category) {
      'conspiracy' => 'Verborgene Hintergründe',
      'research' => 'Forschung',
      'forbiddenKnowledge' || 'forbidden_knowledge' => 'Verbotenes Wissen',
      'ancientWisdom' || 'ancient_wisdom' => 'Alte Weisheit',
      'meditation' => 'Meditation',
      'astrology' => 'Astrologie',
      'energyWork' || 'energy_work' => 'Energie-Arbeit',
      'consciousness' => 'Bewusstsein',
      'books' => 'Buchvorstellungen',
      'crystals' => 'Kristalle',
      'power' => 'Macht',
      'secret' => 'Geheimwissen',
      'strategy' => 'Strategie',
      'shadow' => 'Schatten',
      'indigenous' => 'Naturvölker',
      'cosmology' => 'Kosmologie',
      'ancient' => 'Urgeschichte',
      _ => category,
    };
