// "Quervergleich": one search in twelve sources at once, with foldable
// sections and the last searches.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/cross_reference_service.dart';
import '../../services/free_api_service.dart';
import '../../services/research_timeline_service.dart';
import '../../services/streak_tracking_service.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_ambient_particles.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../../widgets/wb/wb_kit.dart';
import '../../widgets/restriction_gate.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class CrossReferenceScreen extends StatefulWidget {
  const CrossReferenceScreen({super.key, this.query});

  /// Searched right away.
  final String? query;

  @override
  State<CrossReferenceScreen> createState() => _CrossReferenceScreenState();
}

class _CrossReferenceScreenState extends State<CrossReferenceScreen> {
  static const _kHistoryKey = 'cross_ref_history_v1';
  static const _accent = Color(0xFF1970FF);

  final _searchCtrl = TextEditingController();
  CrossReferenceResult? _result;
  bool _loading = false;
  bool _failed = false;

  /// The newest search; answers of earlier ones are dropped.
  int _run = 0;
  String _filter = 'all';
  List<String> _history = [];
  // Collapsed sections per source.
  final Set<String> _collapsed = {};

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('cross_reference');
    _loadHistory();
    final q = widget.query?.trim() ?? '';
    if (q.isNotEmpty) {
      _searchCtrl.text = q;
      _search(q);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_kHistoryKey) ?? const <String>[];
    if (mounted) setState(() => _history = raw);
  }

  Future<void> _saveHistory(String query) async {
    if (query.trim().isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final list = [..._history];
    list.remove(query);
    list.insert(0, query);
    while (list.length > 20) {
      list.removeLast();
    }
    await prefs.setStringList(_kHistoryKey, list);
    if (mounted) setState(() => _history = list);
  }

  Future<void> _search(String text) async {
    final query = text.trim();
    if (query.isEmpty) return;
    final run = ++_run;
    setState(() {
      _loading = true;
      _failed = false;
      _result = null;
      _filter = 'all';
    });
    try {
      final res = await CrossReferenceService.instance.searchAll(query);
      if (!mounted || run != _run) return;
      setState(() {
        _result = res;
        _loading = false;
      });
      await _saveHistory(query);
    } catch (_) {
      if (!mounted || run != _run) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await kannOeffnen(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF080706),
      extendBodyBehindAppBar: true,
      appBar: const WBGlassAppBar(
        title: 'Quervergleich',
        world: WBWorld.materie,
      ),
      body: Stack(
        children: [
          const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.materie, count: 22),
          ),
          const WBVignette(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
              child: Column(
                children: [
                  _searchField(),
                  if (_history.isNotEmpty && _result == null && !_loading)
                    _historyChips(),
                  if (_result != null) _filtersRow(),
                  const SizedBox(height: 8),
                  Expanded(child: _body()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return Container(
      decoration: WBBoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withValues(alpha: 0.4)),
      ),
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Thema, zum Beispiel Watergate',
          hintStyle: const TextStyle(color: Colors.white60, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: _accent),
          suffixIcon: IconButton(
            tooltip: 'Suchen',
            icon: const Icon(Icons.arrow_forward_rounded, color: _accent),
            onPressed: () {
              FocusScope.of(context).unfocus();
              _search(_searchCtrl.text);
            },
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
        textInputAction: TextInputAction.search,
        onSubmitted: _search,
      ),
    );
  }

  Widget _historyChips() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: _history.take(8).map((q) {
          return GestureDetector(
            onTap: () {
              _searchCtrl.text = q;
              _search(q);
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.history_rounded,
                    color: Colors.white38,
                    size: 13,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      q,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _filtersRow() {
    final r = _result!;
    final filters = <(String, String, int)>[
      ('all', 'Alle', r.totalCount),
      ('wiki', 'Wiki', r.wikidataEntries.length + r.wikipediaArticles.length),
      (
        'study',
        'Studien',
        r.openAlexWorks.length +
            r.pubmedStudies.length +
            r.crossRefWorks.length +
            r.semanticScholarPapers.length,
      ),
      ('preprint', 'Vorabdrucke', r.arxivPapers.length),
      (
        'news',
        'Nachrichten',
        r.gdeltArticles.length + r.guardianArticles.length,
      ),
      ('archive', 'Archiv', r.timelineEvents.length + r.archiveDocs.length),
      ('books', 'Bücher', r.openLibraryBooks.length),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final sel = _filter == f.$1;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => setState(() => _filter = f.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  constraints: const BoxConstraints(minHeight: 48),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: WBBoxDecoration(
                    color: sel
                        ? _accent.withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color:
                          sel ? _accent : Colors.white.withValues(alpha: 0.12),
                      width: sel ? 1.4 : 1,
                    ),
                  ),
                  child: Text(
                    '${f.$2} (${f.$3})',
                    style: TextStyle(
                      color: sel ? Colors.white : Colors.white70,
                      fontSize: 14,
                      fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: _accent),
            SizedBox(height: 14),
            Text(
              'Suche in zwölf Quellen …',
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),
          ],
        ),
      );
    }
    if (_failed) {
      return SingleChildScrollView(
        child: WBErrorState(
          title: 'Die Suche hat gerade nicht geklappt',
          onRetry: () => _search(_searchCtrl.text),
        ),
      );
    }
    if (_result == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.travel_explore_rounded,
                size: 80,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              const SizedBox(height: 16),
              const Text(
                'Ein Thema, zwölf Quellen auf einmal: Lexikon, Studien, '
                'Nachrichten, Archive und Bücher. So siehst du, wer darüber '
                'schreibt und wer nicht. Viele Treffer sind noch kein Beweis.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ),
      );
    }
    final r = _result!;
    if (r.isEmpty) {
      return Center(
        child: Text(
          r.failedSources > 0
              ? 'Keine Treffer. ${r.failedSources} von 12 Quellen sind gerade '
                  'nicht erreichbar.\nBitte später noch einmal suchen.'
              : 'Keine Treffer.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white60),
        ),
      );
    }
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            '${r.totalCount} Treffer aus ${12 - r.failedSources} Quellen'
            '${r.failedSources > 0 ? ' (${r.failedSources} gerade nicht erreichbar)' : ''}',
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
        ),
        if (_includesSection('wiki') && r.wikidataEntries.isNotEmpty)
          _section(
            'Wikidata',
            '🌐',
            r.wikidataEntries.length,
            'wiki',
            () => r.wikidataEntries.map(_wikidataTile).toList(),
          ),
        if (_includesSection('wiki') && r.wikipediaArticles.isNotEmpty)
          _section(
            'Wikipedia',
            '📖',
            r.wikipediaArticles.length,
            'wikipedia',
            () => r.wikipediaArticles.map(_wikipediaTile).toList(),
          ),
        if (_includesSection('study') && r.openAlexWorks.isNotEmpty)
          _section(
            'OpenAlex (Studien)',
            '📚',
            r.openAlexWorks.length,
            'openalex',
            () => r.openAlexWorks.map(_openAlexTile).toList(),
          ),
        if (_includesSection('study') && r.pubmedStudies.isNotEmpty)
          _section(
            'PubMed',
            '🧬',
            r.pubmedStudies.length,
            'pubmed',
            () => r.pubmedStudies.map(_pubmedTile).toList(),
          ),
        if (_includesSection('study') && r.crossRefWorks.isNotEmpty)
          _section(
            'CrossRef',
            '📖',
            r.crossRefWorks.length,
            'crossref',
            () => r.crossRefWorks.map(_crossRefTile).toList(),
          ),
        if (_includesSection('preprint') && r.arxivPapers.isNotEmpty)
          _section(
            'arXiv (Vorabdrucke)',
            '🔬',
            r.arxivPapers.length,
            'arxiv',
            () => r.arxivPapers.map(_arxivTile).toList(),
          ),
        if (_includesSection('news') && r.guardianArticles.isNotEmpty)
          _section(
            'The Guardian',
            '📰',
            r.guardianArticles.length,
            'guardian',
            () => r.guardianArticles.map(_guardianTile).toList(),
          ),
        if (_includesSection('news') && r.gdeltArticles.isNotEmpty)
          _section(
            'GDELT (Weltpresse)',
            '🌍',
            r.gdeltArticles.length,
            'gdelt',
            () => r.gdeltArticles.map(_gdeltTile).toList(),
          ),
        if (_includesSection('archive') && r.timelineEvents.isNotEmpty)
          _section(
            'Eigenes Archiv',
            '🗄️',
            r.timelineEvents.length,
            'archive',
            () => r.timelineEvents.map(_timelineTile).toList(),
          ),
        if (_includesSection('archive') && r.archiveDocs.isNotEmpty)
          _section(
            'Internet Archive',
            '🏛️',
            r.archiveDocs.length,
            'internet-archive',
            () => r.archiveDocs.map(_archiveDocTile).toList(),
          ),
        if (_includesSection('study') && r.semanticScholarPapers.isNotEmpty)
          _section(
            'Semantic Scholar',
            '🎓',
            r.semanticScholarPapers.length,
            'semantic-scholar',
            () => r.semanticScholarPapers.map(_semanticScholarTile).toList(),
          ),
        if (_includesSection('books') && r.openLibraryBooks.isNotEmpty)
          _section(
            'Open Library (Bücher)',
            '📕',
            r.openLibraryBooks.length,
            'open-library',
            () => r.openLibraryBooks.map(_openLibraryTile).toList(),
          ),
        const SizedBox(height: 30),
      ],
    );
  }

  /// [type] is the filter a section belongs to.
  bool _includesSection(String type) => _filter == 'all' || _filter == type;

  Widget _section(
    String title,
    String emoji,
    int count,
    String key,
    List<Widget> Function() builder,
  ) {
    final collapsed = _collapsed.contains(key);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: WBBoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _accent.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            ListTile(
              dense: true,
              leading: WBEmojiIcon(emoji, size: 20),
              title: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: WBBoxDecoration(
                      color: _accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: Color(0xFFFF8A80),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    collapsed ? Icons.expand_more : Icons.expand_less,
                    color: Colors.white60,
                  ),
                ],
              ),
              onTap: () => setState(() {
                if (collapsed) {
                  _collapsed.remove(key);
                } else {
                  _collapsed.add(key);
                }
              }),
            ),
            if (!collapsed)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
                child: Column(children: builder()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _baseResultTile({
    required String title,
    required String subtitle,
    required String body,
    String? url,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: url == null ? null : () => _openUrl(url),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: WBBoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF1970FF).withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
              ],
              if (body.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _wikidataTile(WikidataEntry e) => _baseResultTile(
        title: e.label,
        subtitle: e.id,
        body: e.description ?? '',
        url: e.url,
      );

  Widget _timelineTile(TimelineEventV2 e) => _baseResultTile(
        title: e.title,
        subtitle: '${e.dateDisplay} · ${e.category}',
        body: e.description,
        url: e.sources.isNotEmpty ? e.sources.first : null,
      );

  Widget _openAlexTile(OpenAlexWork w) => _baseResultTile(
        title: w.title,
        subtitle: '${w.year ?? ''} · ${w.authors.take(2).join(", ")}',
        body: w.abstract,
        url: w.openAccessUrl ?? w.id,
      );

  Widget _pubmedTile(PubMedStudy s) => _baseResultTile(
        title: s.title,
        subtitle: '${s.source ?? "PubMed"} · ${s.pubDate ?? ""}',
        body: s.authors.join(', '),
        url: s.pubmedUrl,
      );

  Widget _crossRefTile(CrossRefWork w) => _baseResultTile(
        title: w.title,
        subtitle: '${w.year ?? ''} · ${w.publisher}',
        body: '${w.citedBy}-mal zitiert',
        url: 'https://doi.org/${w.doi}',
      );

  Widget _guardianTile(GuardianArticle a) => _baseResultTile(
        title: a.webTitle,
        subtitle: '${a.sectionName ?? ""} · ${a.webPublicationDate ?? ""}',
        body: a.trailText ?? '',
        url: a.webUrl,
      );

  Widget _gdeltTile(GdeltArticle a) => _baseResultTile(
        title: a.title,
        subtitle: '${a.domain} · ${a.seendate}',
        body: '',
        url: a.url,
      );

  Widget _wikipediaTile(WikiSearchEntry e) => _baseResultTile(
        title: e.title,
        subtitle: 'Wikipedia ${e.lang.toUpperCase()}',
        body: e.snippet,
        url: e.url,
      );

  Widget _arxivTile(ArxivEntry e) => _baseResultTile(
        title: e.title,
        subtitle: '${e.published} · ${e.authorsDisplay}',
        body: e.summary,
        url: e.url,
      );

  Widget _archiveDocTile(InternetArchiveDoc d) => _baseResultTile(
        title: d.title.isNotEmpty ? d.title : d.identifier,
        subtitle: '${d.mediatypeLabel}${d.date != null ? " · ${d.date}" : ""}',
        body: d.description ?? '',
        url: d.url,
      );

  Widget _semanticScholarTile(SemanticScholarPaper p) => _baseResultTile(
        title: p.title,
        subtitle:
            '${p.year != null ? "${p.year} · " : ""}${p.authorsDisplay} · ${p.citationCount}-mal zitiert',
        body: p.abstract,
        url: p.pdfUrl ?? p.url,
      );

  Widget _openLibraryTile(OpenLibraryBook b) => _baseResultTile(
        title: b.title,
        subtitle:
            '${b.authors.take(2).join(", ")}${b.firstPublishYear != null ? " · ${b.firstPublishYear}" : ""}',
        body: b.pageCount != null ? '${b.pageCount} Seiten' : '',
        url: b.url,
      );
}
