import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/wb_empty_text.dart';
import 'kaninchenbau/services/kb_result.dart';
import 'kaninchenbau/widgets/kb_result_list.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

/// Kritische Gesundheits-Recherche — Materie-Welt (Rot)
/// Tab 1: OpenFDA Nebenwirkungen
/// Tab 2: Zurückgezogene Studien (CrossRef Retraction)
/// Tab 3: Pharma → Arzt Geldflüsse (Suchlink zu CMS Open Payments)
class CriticalHealthScreen extends StatefulWidget {
  final String roomId;

  const CriticalHealthScreen({super.key, this.roomId = 'gesundheit'});

  @override
  State<CriticalHealthScreen> createState() => _CriticalHealthScreenState();
}

class _CriticalHealthScreenState extends State<CriticalHealthScreen>
    with SingleTickerProviderStateMixin {
  // ─── Theme ───────────────────────────────────────────────────────────────
  static const Color _accent = Color(0xFF1970FF);
  static const Color _bgDark = Color(0xFF070708);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _surface = Color(0xFF0B0C0D);
  static const Color _surfaceLight = Color(0xFF121315);
  static const Color _textPrimary = Colors.white;
  static const Color _textMuted = Color(0xFF9E9E9E);

  late final TabController _tabCtrl;

  // ─── Tab 1: OpenFDA ──────────────────────────────────────────────────────
  final _fdaSearchCtrl = TextEditingController(text: 'Ozempic');
  String _fdaQuery = 'Ozempic';
  List<_FdaReaction> _fdaResults = [];
  bool _fdaLoading = false;
  String? _fdaError;
  int? _fdaTotalReports;

  // ─── Tab 2: Retracted Studies ────────────────────────────────────────────
  final _retractSearchCtrl = TextEditingController(text: 'Ozempic');
  String _retractQuery = 'Ozempic';
  List<_RetractedPaper> _retractResults = [];
  int? _retractTotal;
  bool _retractLoading = false;
  String? _retractError;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _fetchFda();
    _fetchRetractions();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _fdaSearchCtrl.dispose();
    _retractSearchCtrl.dispose();
    super.dispose();
  }

  // ─── API: OpenFDA ─────────────────────────────────────────────────────────
  Future<void> _fetchFda([String? query]) async {
    final q = query ?? _fdaQuery;
    setState(() {
      _fdaLoading = true;
      _fdaError = null;
      _fdaResults = [];
      _fdaTotalReports = null;
    });
    try {
      final encoded = Uri.encodeComponent('"$q"');
      final url = Uri.parse(
        'https://api.fda.gov/drug/event.json'
        '?search=patient.drug.medicinalproduct:$encoded'
        '&count=patient.reaction.reactionmeddrapt.exact'
        '&limit=100',
      );
      final res = await http.get(url).timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final rawResults = (data['results'] as List?) ?? [];
        // Die Zählabfrage nennt keine Gesamtzahl der Meldungen.
        int? total;
        try {
          final info =
              await kbGetJson(Uri.parse('https://api.fda.gov/drug/event.json'
                      '?search=patient.drug.medicinalproduct:$encoded&limit=1'))
                  as Map;
          total = kbInt(((info['meta'] as Map?)?['results'] as Map?)?['total']);
        } catch (e) {
          if (kDebugMode) debugPrint('FDA total: $e');
        }
        final reactions = rawResults.map((e) {
          final m = e as Map<String, dynamic>;
          return _FdaReaction(
            term: (m['term'] as String?) ?? 'Unbekannt',
            count: (m['count'] as num?)?.toInt() ?? 0,
          );
        }).toList();
        if (mounted && q == _fdaQuery) {
          setState(() {
            _fdaResults = reactions;
            _fdaTotalReports = total;
            _fdaLoading = false;
          });
        }
      } else if (res.statusCode == 404) {
        if (mounted) {
          setState(() {
            _fdaLoading = false;
          });
        }
      } else {
        throw Exception('HTTP ${res.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('FDA error: $e');
      if (mounted) {
        setState(() {
          _fdaError =
              'Die Meldungen laden gerade nicht. Bitte prüf dein Internet.';
          _fdaLoading = false;
        });
      }
    }
  }

  // ─── API: CrossRef Retractions ────────────────────────────────────────────
  Future<void> _fetchRetractions([String? query]) async {
    final q = query ?? _retractQuery;
    setState(() {
      _retractLoading = true;
      _retractError = null;
      _retractResults = [];
    });
    try {
      final url = Uri.parse(
        'https://api.crossref.org/works'
        '?query=${Uri.encodeComponent(q)}'
        '&filter=update-type:retraction'
        '&rows=100'
        '&mailto=app@weltenbibliothek.de',
      );
      final res = await http.get(
        url,
        headers: {
          'User-Agent':
              'WeltenbibliothekApp/1.0 (+https://weltenbibliothek-web.pages.dev)'
        },
      ).timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final items = ((data['message'] as Map?)?['items'] as List?) ?? [];
        final papers = items.map((e) {
          final m = e as Map<String, dynamic>;
          final titleList = m['title'] as List?;
          final title = (titleList?.isNotEmpty == true)
              ? titleList!.first as String
              : 'Kein Titel';
          final authorList = (m['author'] as List?) ?? [];
          final authors = authorList
              .map(
                  (a) => (a as Map<String, dynamic>)['family'] as String? ?? '')
              .where((s) => s.isNotEmpty)
              .join(', ');
          final dateParts = ((m['published-print'] ?? m['issued'])
              as Map?)?['date-parts'] as List?;
          final year = (dateParts?.isNotEmpty == true &&
                  (dateParts!.first as List).isNotEmpty)
              ? (dateParts.first as List).first?.toString() ?? ''
              : '';
          final doi = (m['DOI'] as String?) ?? '';
          final publisher = (m['publisher'] as String?) ?? '';
          return _RetractedPaper(
            title: title,
            authors: authors.isEmpty ? 'Unbekannte Autoren' : authors,
            year: year,
            doi: doi,
            publisher: publisher,
          );
        }).toList();
        if (mounted && q == _retractQuery) {
          setState(() {
            _retractResults = papers;
            _retractTotal = kbInt((data['message'] as Map?)?['total-results']);
            _retractLoading = false;
          });
        }
      } else {
        throw Exception('HTTP ${res.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('CrossRef retraction error: $e');
      if (mounted) {
        setState(() {
          _retractError =
              'Die Studien laden gerade nicht. Bitte prüf dein Internet.';
          _retractLoading = false;
        });
      }
    }
  }

  // ─── URL launcher ─────────────────────────────────────────────────────────
  Future<void> _launchDoi(String doi) async {
    if (doi.isEmpty) return;
    final uri = Uri.parse('https://doi.org/$doi');
    try {
      if (await kannOeffnen(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('launch DOI error: $e');
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: const Color(0xFF070808),
      appBar: WBGlassAppBar(
        world: WBWorld.materie,
        titleWidget: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: WBBoxDecoration(
                world: WBWorld.materie,
                color: _accent.withAlpha(30),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _accent.withAlpha(80)),
              ),
              child: const Icon(Icons.health_and_safety,
                  color: Color(0xFF1970FF), size: 18),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                'Arzneimittel prüfen',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: _accent,
          indicatorWeight: 2.5,
          labelColor: _accent,
          unselectedLabelColor: _textMuted,
          labelStyle:
              const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontSize: 14),
          tabs: const [
            Tab(text: 'Gemeldet', icon: Icon(Icons.warning_amber, size: 16)),
            Tab(
                text: 'Studien',
                icon: Icon(Icons.remove_circle_outline, size: 16)),
            Tab(text: 'Zahlungen', icon: Icon(Icons.attach_money, size: 16)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _FdaTab(
            accent: _accent,
            bg: _bg(context),
            surface: _surface,
            surfaceLight: _surfaceLight,
            textPrimary: _textPrimary,
            textMuted: _textMuted,
            searchCtrl: _fdaSearchCtrl,
            results: _fdaResults,
            loading: _fdaLoading,
            error: _fdaError,
            totalReports: _fdaTotalReports,
            query: _fdaQuery,
            onSearch: (q) {
              setState(() => _fdaQuery = q);
              _fetchFda(q);
            },
          ),
          _RetractTab(
            accent: _accent,
            bg: _bg(context),
            surface: _surface,
            surfaceLight: _surfaceLight,
            textPrimary: _textPrimary,
            textMuted: _textMuted,
            searchCtrl: _retractSearchCtrl,
            results: _retractResults,
            total: _retractTotal,
            loading: _retractLoading,
            error: _retractError,
            query: _retractQuery,
            onSearch: (q) {
              setState(() => _retractQuery = q);
              _fetchRetractions(q);
            },
            onLaunchDoi: _launchDoi,
          ),
          _CmsTab(accent: _accent, bg: _bg(context), surface: _surface),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// DATA MODELS
// ═══════════════════════════════════════════════════════════════════════════════

class _FdaReaction {
  final String term;
  final int count;
  _FdaReaction({required this.term, required this.count});
}

class _RetractedPaper {
  final String title;
  final String authors;
  final String year;
  final String doi;
  final String publisher;
  _RetractedPaper({
    required this.title,
    required this.authors,
    required this.year,
    required this.doi,
    required this.publisher,
  });
}

// ═══════════════════════════════════════════════════════════════════════════════
// TAB 1: OpenFDA Nebenwirkungen
// ═══════════════════════════════════════════════════════════════════════════════

class _FdaTab extends StatelessWidget {
  final Color accent;
  final Color bg;
  final Color surface;
  final Color surfaceLight;
  final Color textPrimary;
  final Color textMuted;
  final TextEditingController searchCtrl;
  final List<_FdaReaction> results;
  final bool loading;
  final String? error;
  final int? totalReports;
  final String query;
  final void Function(String) onSearch;

  const _FdaTab({
    required this.accent,
    required this.bg,
    required this.surface,
    required this.surfaceLight,
    required this.textPrimary,
    required this.textMuted,
    required this.searchCtrl,
    required this.results,
    required this.loading,
    required this.error,
    required this.totalReports,
    required this.query,
    required this.onSearch,
  });

  // Einstufung nach Häufigkeit der Meldungen, nicht nach Schwere.
  Color _severityColor(int index) {
    if (index < 3) return const Color(0xFFE53935); // top 3 = rot
    if (index < 6) return const Color(0xFFFF9800); // nächste 3 = orange
    return const Color(0xFFFFEB3B); // rest = gelb
  }

  String _severityLabel(int index) {
    if (index < 3) return 'TOP 3';
    if (index < 6) return 'TOP 6';
    return 'GEMELDET';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bg,
      child: Column(
        children: [
          // Search bar
          Container(
            color: surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchCtrl,
                    style: TextStyle(color: textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Medikament suchen',
                      hintStyle: TextStyle(color: textMuted, fontSize: 14),
                      prefixIcon:
                          Icon(Icons.search, color: textMuted, size: 20),
                      filled: true,
                      fillColor: surfaceLight,
                      border: WBInsetBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                    ),
                    onSubmitted: onSearch,
                    textInputAction: TextInputAction.search,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSearch(searchCtrl.text.trim()),
                  child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: WBBoxDecoration(
                          world: WBWorld.materie,
                          color: accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.search,
                            color: Colors.white, size: 20),
                      )),
                ),
              ],
            ),
          ),
          // Stats banner
          if (!loading && results.isNotEmpty)
            Container(
              width: double.infinity,
              color: accent.withAlpha(25),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.bar_chart, color: accent, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${totalReports == null ? 'Meldungen' : '$totalReports Meldungen'} zu "$query". Eine Meldung belegt '
                      'keinen ursächlichen Zusammenhang.',
                      style: TextStyle(
                        color: accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Info source
          Container(
            width: double.infinity,
            color: surfaceLight,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              'Quelle: Meldesystem der US-Behörde FDA',
              style: TextStyle(color: textMuted, fontSize: 14),
            ),
          ),
          // Content
          Expanded(
            child: loading
                ? const WBLoading(world: WBWorld.materie)
                : error != null
                    ? _ErrorCard(
                        message: error!,
                        accent: accent,
                        surface: surface,
                        onRetry: () => onSearch(query))
                    : results.isEmpty
                        ? _EmptyState(
                            message:
                                'Keine Nebenwirkungen gefunden.\nAnderes Medikament eingeben.',
                            accent: accent,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: results.length,
                            itemBuilder: (ctx, i) {
                              final r = results[i];
                              final maxCount =
                                  results.isNotEmpty ? results.first.count : 1;
                              final barFraction = maxCount > 0
                                  ? (r.count / maxCount).clamp(0.0, 1.0)
                                  : 0.0;
                              final sColor = _severityColor(i);
                              final sLabel = _severityLabel(i);
                              return _FdaReactionCard(
                                reaction: r,
                                index: i,
                                barFraction: barFraction,
                                severityColor: sColor,
                                severityLabel: sLabel,
                                surface: surface,
                                surfaceLight: surfaceLight,
                                textPrimary: textPrimary,
                                textMuted: textMuted,
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class _FdaReactionCard extends StatelessWidget {
  final _FdaReaction reaction;
  final int index;
  final double barFraction;
  final Color severityColor;
  final String severityLabel;
  final Color surface;
  final Color surfaceLight;
  final Color textPrimary;
  final Color textMuted;

  const _FdaReactionCard({
    required this.reaction,
    required this.index,
    required this.barFraction,
    required this.severityColor,
    required this.severityLabel,
    required this.surface,
    required this.surfaceLight,
    required this.textPrimary,
    required this.textMuted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        color: surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: severityColor.withAlpha(50),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: rank + name + severity chip
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: WBCoinDecoration(severityColor),
                alignment: Alignment.center,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: WBCoinDecoration.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _capitalize(reaction.term),
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Severity chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: WBBoxDecoration(
                  world: WBWorld.materie,
                  color: severityColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(5),
                  border:
                      Border.all(color: severityColor.withAlpha(100), width: 1),
                ),
                child: Text(
                  severityLabel,
                  style: TextStyle(
                    color: severityColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Bar chart row
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Stack(
                    children: [
                      // Background
                      Container(
                        height: 8,
                        color: surfaceLight,
                      ),
                      // Fill
                      FractionallySizedBox(
                        widthFactor: barFraction,
                        child: Container(
                          height: 8,
                          decoration: WBBoxDecoration(
                            world: WBWorld.materie,
                            color: severityColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                _formatCount(reaction.count),
                style: TextStyle(
                  color: severityColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                ' Meldungen',
                style: TextStyle(color: textMuted, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1).toLowerCase();
  }

  String _formatCount(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// TAB 2: Zurückgezogene Studien
// ═══════════════════════════════════════════════════════════════════════════════

class _RetractTab extends StatelessWidget {
  final Color accent;
  final Color bg;
  final Color surface;
  final Color surfaceLight;
  final Color textPrimary;
  final Color textMuted;
  final TextEditingController searchCtrl;
  final List<_RetractedPaper> results;
  final int? total;
  final bool loading;
  final String? error;
  final String query;
  final void Function(String) onSearch;
  final void Function(String) onLaunchDoi;

  const _RetractTab({
    required this.accent,
    required this.bg,
    required this.surface,
    required this.surfaceLight,
    required this.textPrimary,
    required this.textMuted,
    required this.searchCtrl,
    required this.results,
    required this.loading,
    required this.error,
    required this.query,
    required this.total,
    required this.onSearch,
    required this.onLaunchDoi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bg,
      child: Column(
        children: [
          // Search bar
          Container(
            color: surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchCtrl,
                    style: TextStyle(color: textPrimary, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Medikament oder Thema',
                      hintStyle: TextStyle(color: textMuted, fontSize: 14),
                      prefixIcon:
                          Icon(Icons.search, color: textMuted, size: 20),
                      filled: true,
                      fillColor: surfaceLight,
                      border: WBInsetBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                    ),
                    onSubmitted: onSearch,
                    textInputAction: TextInputAction.search,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSearch(searchCtrl.text.trim()),
                  child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: WBBoxDecoration(
                          world: WBWorld.materie,
                          color: accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.search,
                            color: Colors.white, size: 20),
                      )),
                ),
              ],
            ),
          ),
          // Info banner
          Container(
            width: double.infinity,
            color: accent.withAlpha(18),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: accent, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Diese Studien haben die Zeitschriften zurückgenommen, wegen Fehlern oder Betrug. Tipp auf eine, um mehr zu lesen.',
                    style:
                        TextStyle(color: accent.withAlpha(200), fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            color: surfaceLight,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              loading || error != null
                  ? 'Quelle: CrossRef'
                  : 'Quelle: CrossRef · ${results.length} von '
                      '${total ?? results.length} Treffern',
              style: TextStyle(color: textMuted, fontSize: 14),
            ),
          ),
          // Content
          Expanded(
            child: loading
                ? const WBLoading(world: WBWorld.materie)
                : error != null
                    ? _ErrorCard(
                        message: error!,
                        accent: accent,
                        surface: surface,
                        onRetry: () => onSearch(query))
                    : results.isEmpty
                        ? _EmptyState(
                            message:
                                'Keine zurückgezogenen Studien gefunden.\nAnderen Begriff eingeben.',
                            accent: accent,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: results.length,
                            itemBuilder: (ctx, i) {
                              final p = results[i];
                              return _RetractedPaperCard(
                                paper: p,
                                accent: accent,
                                surface: surface,
                                surfaceLight: surfaceLight,
                                textPrimary: textPrimary,
                                textMuted: textMuted,
                                onTap: () => onLaunchDoi(p.doi),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class _RetractedPaperCard extends StatelessWidget {
  final _RetractedPaper paper;
  final Color accent;
  final Color surface;
  final Color surfaceLight;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  const _RetractedPaperCard({
    required this.paper,
    required this.accent,
    required this.surface,
    required this.surfaceLight,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: accent.withAlpha(60),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with retracted badge
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              decoration: WBBoxDecoration(
                world: WBWorld.materie,
                color: accent.withAlpha(20),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: WBBoxDecoration(
                      world: WBWorld.materie,
                      color: accent,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'Zurückgezogen',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  if (paper.year.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      paper.year,
                      style: TextStyle(
                        color: textMuted,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (paper.doi.isNotEmpty)
                    Icon(Icons.open_in_new, color: textMuted, size: 14),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    paper.title,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.person_outline, color: textMuted, size: 13),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          paper.authors,
                          style: TextStyle(
                            color: textMuted,
                            fontSize: 14,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (paper.publisher.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.business_outlined,
                            color: textMuted, size: 13),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            paper.publisher,
                            style: TextStyle(color: textMuted, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (paper.doi.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: WBBoxDecoration(
                        world: WBWorld.materie,
                        color: surfaceLight,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        'DOI: ${paper.doi}',
                        style: TextStyle(
                          color: accent.withAlpha(200),
                          fontSize: 12,
                          fontFamily: 'monospace',
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
}

// ═══════════════════════════════════════════════════════════════════════════════
// TAB 3: CMS Open Payments
// ═══════════════════════════════════════════════════════════════════════════════

class _CmsTab extends StatelessWidget {
  final Color accent;
  final Color bg;
  final Color surface;

  const _CmsTab({
    required this.accent,
    required this.bg,
    required this.surface,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bg,
      alignment: Alignment.topCenter,
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withAlpha(80)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Amtliche Datenbank',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Zahlungen von Pharmafirmen an Ärzte und Kliniken in den USA '
              'stehen in der Datenbank CMS Open Payments. Sie lässt sich nur '
              'auf der Webseite der Behörde durchsuchen.',
              style:
                  TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () =>
                  openKbUrl('https://openpaymentsdata.cms.gov/search'),
              style: FilledButton.styleFrom(
                  backgroundColor: accent, foregroundColor: Colors.white),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('Open Payments durchsuchen'),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SHARED HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

class _ErrorCard extends StatelessWidget {
  final String message;
  final Color accent;
  final Color surface;
  final VoidCallback onRetry;

  const _ErrorCard({
    required this.onRetry,
    required this.message,
    required this.accent,
    required this.surface,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: WBBoxDecoration(
            world: WBWorld.materie,
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: accent.withAlpha(80)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, color: accent.withAlpha(180), size: 40),
              const SizedBox(height: 14),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              TextButton(onPressed: onRetry, child: const Text('Noch einmal')),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  final Color accent;

  const _EmptyState({required this.message, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, color: accent.withAlpha(120), size: 48),
            const SizedBox(height: 16),
            WBEmptyText(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
