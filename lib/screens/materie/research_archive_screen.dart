import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/free_api_service.dart';
import '../../widgets/wb_empty_text.dart';
import 'kaninchenbau/services/kb_result.dart';
import 'kaninchenbau/widgets/kb_result_list.dart';
import '../../widgets/restriction_gate.dart';

/// 📚 Forschungs-Archiv — OpenAlex (250M+ Papers, kein API-Key)
class ResearchArchiveScreen extends StatefulWidget {
  final String roomId;
  const ResearchArchiveScreen({super.key, required this.roomId});

  @override
  State<ResearchArchiveScreen> createState() => _ResearchArchiveScreenState();
}

class _ResearchArchiveScreenState extends State<ResearchArchiveScreen> {
  final _api = FreeApiService.instance;
  final _searchCtrl = TextEditingController();

  KbResult<OpenAlexWork> _works = KbResult(const []);
  bool _loading = false;
  String _query = '';
  Timer? _debounce;

  static const _defaultQueries = [
    'mobile phone radiation brain tumor',
    'thalidomide history',
    'media ownership concentration',
    'conspiracy beliefs psychology',
    'near-death experience study',
    'geomagnetic pole wandering',
    'plant medicine phytochemicals',
  ];
  static const _namen = [
    'Handystrahlung',
    'Contergan',
    'Wem Medien gehören',
    'Glaube an Verborgenes',
    'Nahtod',
    'Wandernde Pole',
    'Heilpflanzen',
  ];
  final int _queryIndex = 0;

  @override
  void initState() {
    super.initState();
    _search(_defaultQueries[0]);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _search(String q) async {
    if (q.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _query = q;
    });
    final results = await guardKb<OpenAlexWork>(() async =>
        KbResult(await _api.fetchOpenAlexWorks(q, limit: 100, strict: true)));
    if (mounted && q == _query) {
      setState(() {
        _works = results;
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () => _search(val));
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    const accent = Color(0xFF1970FF);
    const bg = Color(0xFF070708);

    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 120,
            backgroundColor: const Color(0xFF0B0C0D),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Ganz lesbare Studien',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              background: Container(
                decoration: WBBoxDecoration(
                  world: WBWorld.materie,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF0B0C0D),
                      accent.withValues(alpha: 0.15)
                    ],
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.auto_stories_rounded,
                      size: 48, color: Color(0x331970FF)),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearchChanged,
                  onSubmitted: _search,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Thema, am besten auf Englisch',
                    hintStyle:
                        TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFF1970FF)),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Leeren',
                            icon:
                                const Icon(Icons.clear, color: Colors.white54),
                            onPressed: () {
                              _searchCtrl.clear();
                              _search(_defaultQueries[_queryIndex]);
                            })
                        : null,
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: WBInsetBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Themen-Chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _defaultQueries.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final active = _query == _defaultQueries[i];
                  return GestureDetector(
                    onTap: () {
                      _searchCtrl.text = _defaultQueries[i];
                      _search(_defaultQueries[i]);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: WBBoxDecoration(
                        world: WBWorld.materie,
                        color: active
                            ? accent.withValues(alpha: 0.25)
                            : Colors.white.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: active
                              ? accent
                              : Colors.white.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Text(
                        _namen[i],
                        style: TextStyle(
                          color: active ? accent : Colors.white70,
                          fontSize: 14,
                          fontWeight:
                              active ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          if (_loading)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: accent),
                    const SizedBox(height: 16),
                    Text('Die Studien werden gesucht …',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6))),
                  ],
                ),
              ),
            )
          else if (_works.isEmpty && !_works.failed)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.find_in_page_outlined,
                        size: 64, color: Colors.white.withValues(alpha: 0.2)),
                    const SizedBox(height: 16),
                    WBEmptyText('Keine Ergebnisse für "$_query"',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5))),
                  ],
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_works.failed)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Text(
                        '${_works.length} Studien, Quelle: OpenAlex',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  KbResultList<OpenAlexWork>(
                    items: _works,
                    first: 20,
                    builder: (w) => _WorkCard(work: w, accent: accent),
                    empty: const WBEmptyText('Keine Ergebnisse'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _WorkCard extends StatelessWidget {
  final OpenAlexWork work;
  final Color accent;

  const _WorkCard({required this.work, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            final url = work.openAccessUrl ??
                (work.doi != null
                    ? 'https://doi.org/${work.doi!.replaceFirst('https://doi.org/', '')}'
                    : null);
            if (url != null) {
              launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        work.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: WBBoxDecoration(
                        world: WBWorld.materie,
                        color: accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        work.year?.toString() ?? '—',
                        style: TextStyle(
                          color: accent,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (work.authors.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    work.authors.join(', '),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 14,
                    ),
                  ),
                ],
                if (work.abstract.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  KbExpandableText(
                    work.abstract,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  children: [
                    if (work.citedBy > 0) ...[
                      Icon(Icons.format_quote_rounded,
                          size: 13, color: Colors.white.withValues(alpha: 0.4)),
                      const SizedBox(width: 3),
                      Text(
                        '${work.citedBy} Zitate',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (work.openAccessUrl != null) ...[
                      Icon(Icons.lock_open_rounded,
                          size: 13,
                          color:
                              const Color(0xFF4CAF50).withValues(alpha: 0.8)),
                      const SizedBox(width: 3),
                      Text(
                        'Kostenlos lesbar',
                        style: TextStyle(
                          color: const Color(0xFF4CAF50).withValues(alpha: 0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                    ...work.concepts.map((c) => Container(
                          margin: const EdgeInsets.only(left: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: WBBoxDecoration(
                            world: WBWorld.materie,
                            color: accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            c,
                            style: TextStyle(
                              color: accent.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                        )),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
