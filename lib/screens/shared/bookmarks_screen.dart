import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import '../../services/bookmark_service.dart';
import '../bookmark_collections_screen.dart'; // 📁 L5
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';
import 'package:intl/intl.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// 🔖 BOOKMARKS SCREEN
///
/// Features:
/// - Alle gespeicherten Bookmarks anzeigen
/// - Kategorien-Filter (All, Recherche, Narratives)
/// - Suche in Bookmarks
/// - Lösch-Funktion
/// - Export/Import
/// - Statistiken

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final BookmarkService _bookmarkService = BookmarkService();
  List<Bookmark> _bookmarks = [];
  List<Bookmark> _filteredBookmarks = [];
  String _searchQuery = '';
  String? _selectedCategory;
  bool _isLoading = true;

  final List<String> _categories = ['All', 'Recherche', 'Narratives', 'Andere'];

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);

    try {
      final bookmarks = await _bookmarkService.getAllBookmarks();
      setState(() {
        _bookmarks = bookmarks;
        _filteredBookmarks = bookmarks;
        _isLoading = false;
      });

      if (kDebugMode) {
        debugPrint('📚 Bookmarks: Loaded ${bookmarks.length} bookmarks');
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (kDebugMode) {
        debugPrint('❌ Bookmarks: Error loading - $e');
      }
    }
  }

  void _filterBookmarks() {
    setState(() {
      _filteredBookmarks = _bookmarks.where((bookmark) {
        // Search filter
        final matchesSearch = _searchQuery.isEmpty ||
            bookmark.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (bookmark.description
                    ?.toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ??
                false);

        // Category filter
        final matchesCategory = _selectedCategory == null ||
            _selectedCategory == 'All' ||
            bookmark.category == _selectedCategory;

        return matchesSearch && matchesCategory;
      }).toList();

      // Sort by date (newest first)
      _filteredBookmarks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    });
  }

  Future<void> _deleteBookmark(String id) async {
    try {
      await _bookmarkService.deleteBookmark(id);
      await _loadBookmarks();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bookmark gelöscht'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Löschen. Bitte erneut versuchen.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _exportBookmarks() async {
    try {
      final exported = await _bookmarkService.exportBookmarks();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'Kopieren',
              onPressed: () async {
                final text = exported
                    .map((b) => '${b['title'] ?? ''}\n${b['url'] ?? ''}')
                    .join('\n\n');
                await Clipboard.setData(ClipboardData(text: text));
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export fehlgeschlagen. Bitte erneut versuchen.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF000004),
      appBar: WBGlassAppBar(
        title: 'Bookmarks',
        world: WBWorld.neutral,
        actions: [
          // 📁 L5: Collections/Ordner-Manager
          IconButton(
            icon:
                const Icon(Icons.folder_special_outlined, color: Colors.white),
            tooltip: 'Sammlungen',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const BookmarkCollectionsScreen(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.analytics_outlined, color: Colors.white),
            onPressed: () => _showStatistics(),
            tooltip: 'Statistiken',
          ),
          IconButton(
            icon: const Icon(Icons.file_download_outlined, color: Colors.white),
            onPressed: _exportBookmarks,
            tooltip: 'Export',
          ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: WBBoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0D0A1A),
                    Color(0xFF050310),
                    Color(0xFF000004)
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: IgnorePointer(child: WBVignette())),
          Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Bookmarks durchsuchen...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Leeren',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() => _searchQuery = '');
                              _filterBookmarks();
                            },
                          )
                        : null,
                    border: WBInsetBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                    _filterBookmarks();
                  },
                ),
              ),

              // Category Filter Chips
              SizedBox(
                height: 50,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = _selectedCategory == category ||
                        (_selectedCategory == null && category == 'All');

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = selected
                                ? (category == 'All' ? null : category)
                                : null;
                          });
                          _filterBookmarks();
                        },
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Bookmarks List
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const WBLoading();
    }

    if (_filteredBookmarks.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredBookmarks.length,
      itemBuilder: (context, index) {
        return _buildBookmarkCard(_filteredBookmarks[index]);
      },
    );
  }

  Widget _buildEmptyState() {
    final isFiltered = _searchQuery.isNotEmpty || _selectedCategory != null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isFiltered ? Icons.search_off : Icons.bookmark_border,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              isFiltered
                  ? 'Keine passenden Bookmarks gefunden'
                  : 'Noch keine Bookmarks',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isFiltered
                  ? 'Versuche eine andere Suche oder lösche den Filter.'
                  : 'Speichere interessante Recherchen mit dem Lesezeichen-Symbol — sie erscheinen dann hier.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], height: 1.4),
            ),
            if (isFiltered) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _selectedCategory = null;
                  });
                },
                icon: const Icon(Icons.clear, size: 18),
                label: const Text('Filter zurücksetzen'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBookmarkCard(Bookmark bookmark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // Navigate to bookmark content
          if (bookmark.url.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Öffne: ${bookmark.title}')),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Category Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: WBBoxDecoration(
                      color: _getCategoryColor(bookmark.category),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      bookmark.category,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Delete Button
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () => _deleteBookmark(bookmark.id),
                    tooltip: 'Löschen',
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Title
              Text(
                bookmark.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              // Description
              if (bookmark.description != null) ...[
                const SizedBox(height: 4),
                Text(
                  bookmark.description!,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],

              const SizedBox(height: 8),

              // Footer
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('dd.MM.yyyy HH:mm').format(bookmark.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String? category) {
    switch (category) {
      case 'Recherche':
        return Colors.blue;
      case 'Narratives':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _showStatistics() {
    final stats = _bookmarkService.getStatistics();

    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        title: const Text('📊 Bookmark Statistiken'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatRow('Gesamt', stats['total'].toString()),
            _buildStatRow(
                'Recherche', stats['byCategory']['Recherche'].toString()),
            _buildStatRow(
                'Narratives', stats['byCategory']['Narratives'].toString()),
            _buildStatRow('Andere', stats['byCategory']['Andere'].toString()),
            const Divider(),
            _buildStatRow('Heute hinzugefügt', stats['addedToday'].toString()),
            _buildStatRow('Diese Woche', stats['addedThisWeek'].toString()),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Schließen'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
