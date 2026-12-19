// Event-Predictor (R4): 4 Tabs - Klassik (hardcoded Fallback), Live-
// Indikatoren (GDELT/USGS/NOAA/Guardian), Community-Voting
// (prediction_votes-Tabelle), Archiv (prediction_outcomes verifiziert).

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/free_api_service.dart';
import '../../services/prediction_outcome_service.dart';
import '../../services/supabase_service.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/wb_empty_text.dart';
import 'kaninchenbau/services/kb_result.dart';
import 'kaninchenbau/widgets/kb_result_list.dart';

class EventPredictorScreen extends StatefulWidget {
  const EventPredictorScreen({super.key});

  @override
  State<EventPredictorScreen> createState() => _EventPredictorScreenState();
}

class _EventPredictorScreenState extends State<EventPredictorScreen>
    with SingleTickerProviderStateMixin {
  static const _accent = Color(0xFF1970FF);
  static const _bg = Color(0xFF0A0A0A);

  late final TabController _tab;
  final _searchController = TextEditingController();
  String _selectedCategory = 'all';

  List<Map<String, dynamic>>? _predictions;
  List<Map<String, dynamic>>? _filteredPredictions;
  bool _isLoading = false;

  /// Admins (admin/root_admin) can record what became of a prediction.
  bool _canResolve = false;

  /// Bumped after a saved verdict so the archive reloads.
  final _archiveVersion = ValueNotifier<int>(0);

  // Hardcoded fallback predictions (gekuerzt vs Original).
  final Map<String, List<Map<String, dynamic>>> _predictionDatabase = {
    'economy': [
      {
        'id': 'wirtschaftskrise-2025',
        'title': 'Globale Wirtschaftskrise 2025',
        'timeframe': '2025-Q2',
        'category': 'economy',
        'patterns': ['Ähnlich 2008', 'Schuldenblase', 'Inflation 1970er'],
        'indicators': [
          'Inflation >7% in Industrieländern',
          'Zentralbanken Zinsen 5%+',
          'Aktienmarkt -20% Korrekturen',
          'Immobilienpreise fallen US/EU'
        ],
        'description':
            'Historische Schuldenblasen führen zu Finanzkrisen. Aktuelle Zinspolitik verschärft Spannungen.',
        'alternativePerspektive':
            'Mainstream verschweigt: Fiat-Geldsystem am Ende. Bitcoin & Edelmetalle als Schutz.',
      },
      {
        'id': 'euro-krise-2',
        'title': 'Euro-Krise 2.0',
        'timeframe': '2025-2026',
        'category': 'economy',
        'patterns': ['Euro-Krise 2011-2013', 'Staatsschuldenkrise'],
        'indicators': [
          'Italien Schuldenquote >150%',
          'EZB Bondaufkäufe steigen',
          'Süd-Nord-Spreads ausweiten',
        ],
        'description':
            'Strukturprobleme der Eurozone ungelöst. Südländer-Schulden nicht tragfähig.',
        'alternativePerspektive':
            'EU-Zentralisierung gescheitert. Dezentrale Lösungen nötig.',
      },
      {
        'id': 'brics-currency',
        'title': 'BRICS-Währung Launch',
        'timeframe': '2024-2025',
        'category': 'economy',
        'patterns': ['Petrodollar Ende', 'Goldrückdeckung'],
        'indicators': [
          'Russland/China Handel in Yuan',
          'Goldreserven BRICS steigen',
          'De-Dollarisierung beschleunigt',
        ],
        'description':
            'BRICS-Staaten arbeiten an Dollar-Alternative. Gold-gedeckte Währung geplant.',
        'alternativePerspektive':
            'Multipolare Weltordnung entsteht. Dollar-Hegemonie endet.',
      },
    ],
    'politics': [
      {
        'id': 'geo-eskalation',
        'title': 'Geopolitische Eskalation Europa',
        'timeframe': '2024-2025',
        'category': 'politics',
        'patterns': ['Kalter Krieg', 'Balkan 1990er'],
        'indicators': [
          'NATO-Russland Spannungen maximal',
          'Militärausgaben steigen EU >2%',
          'Wehrpflicht-Diskussionen',
        ],
        'description':
            'Militarisierung führt historisch zu Konflikten. Rhetorik verschärft sich.',
        'alternativePerspektive':
            'Waffenlobby profitiert. Friedensbewegung totgeschwiegen.',
      },
      {
        'id': 'eu-fragmentierung',
        'title': 'EU-Fragmentierung',
        'timeframe': '2025-2027',
        'category': 'politics',
        'patterns': ['Brexit 2016', 'Sowjetunion Zerfall'],
        'indicators': [
          'Rechtspopulisten stärker',
          'EU-Kritik steigt',
          'Brüssel-Distanz wächst',
        ],
        'description':
            'Zentrifugale Kräfte in EU stärker. Mitgliedstaaten wollen Souveränität.',
        'alternativePerspektive':
            'Demokratiedefizit EU nicht lösbar. Dezentralisierung ist Zukunft.',
      },
    ],
    'technology': [
      {
        'id': 'ki-arbeitsmarkt',
        'title': 'KI ersetzt 30% der Bürojobs',
        'timeframe': '2025-2027',
        'category': 'technology',
        'patterns': ['Industrielle Revolution', 'Automatisierung'],
        'indicators': [
          'GPT-Modelle übernehmen Texte',
          'Junior-Jobs verschwinden',
          'Entlassungswellen Tech',
        ],
        'description':
            'KI-Modelle ersetzen Routine-Bürojobs schneller als erwartet.',
        'alternativePerspektive':
            'Tech-Konzerne profitieren. Soziale Spaltung verschärft.',
      },
    ],
    'society': [
      {
        'id': 'zensur-infrastruktur',
        'title': 'Globale Zensur-Infrastruktur',
        'timeframe': '2024-2026',
        'category': 'society',
        'patterns': ['DSA EU', 'Plattform-Regulierung'],
        'indicators': [
          'DSA EU Durchsetzung',
          'Algorithmische Moderation Standard',
          'Bewegungsprofile Standard',
        ],
        'description':
            'Technologie ermöglicht totalitäre Überwachung. Privatsphäre verschwindet.',
        'alternativePerspektive':
            'Social-Credit-System nach chinesischem Vorbild geplant.',
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _loadAllPredictions();
    PredictionOutcomeService().currentUserCanResolve().then((can) {
      if (mounted && can) setState(() => _canResolve = true);
    }).catchError((Object e) {
      if (kDebugMode) debugPrint('predictor admin check: $e');
    });
  }

  /// Prediction id -> title, so the archive shows names instead of ids.
  Map<String, String> get _titles => {
        for (final list in _predictionDatabase.values)
          for (final p in list) p['id'] as String: p['title'] as String,
      };

  Future<void> _showResolveSheet(Map<String, dynamic> pred) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => _ResolveSheet(
        predictionId: pred['id'] as String,
        title: pred['title'] as String,
        timeframe: pred['timeframe'] as String,
      ),
    );
    if (saved != true || !mounted) return;
    _archiveVersion.value++;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('Ausgang gespeichert. Steht jetzt im Archiv.')),
    );
  }

  @override
  void dispose() {
    _archiveVersion.dispose();
    _tab.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadAllPredictions() {
    setState(() => _isLoading = true);
    Future.delayed(const Duration(milliseconds: 300), () {
      final all = <Map<String, dynamic>>[];
      _predictionDatabase.forEach((_, list) => all.addAll(list));
      if (!mounted) return;
      setState(() {
        _predictions = all;
        _filteredPredictions = all;
        _isLoading = false;
      });
    });
  }

  void _searchPredictions(String query) {
    if (_predictions == null) return;
    setState(() {
      if (query.isEmpty) {
        _filteredPredictions = _predictions;
      } else {
        final q = query.toLowerCase();
        _filteredPredictions = _predictions!.where((p) {
          return (p['title'] as String).toLowerCase().contains(q) ||
              (p['description'] as String).toLowerCase().contains(q);
        }).toList();
      }
      if (_selectedCategory != 'all') {
        _filteredPredictions = _filteredPredictions!
            .where((p) => p['category'] == _selectedCategory)
            .toList();
      }
    });
  }

  void _filterByCategory(String c) {
    setState(() => _selectedCategory = c);
    _searchPredictions(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.materie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.materie),
        backgroundColor: const Color(0xFF0549B4),
        elevation: 0,
        title: const Text('Ereignisprognose',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0)),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          indicatorColor: const Color(0xFF1970FF),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0),
          tabs: const [
            Tab(text: 'Klassik'),
            Tab(text: 'Live'),
            Tab(text: 'Community'),
            Tab(text: 'Archiv'),
          ],
        ),
      ),
      body: Container(
        decoration: const WBBoxDecoration(
          world: WBWorld.materie,
          gradient: LinearGradient(
            colors: [Color(0xFF0549B4), Color(0xFF1A1A1A), Color(0xFF000000)],
          ),
        ),
        child: TabBarView(
          controller: _tab,
          children: [
            _buildKlassikTab(),
            const _LiveIndicatorsTab(),
            const _CommunityVotingTab(),
            _ArchivTab(titles: _titles, version: _archiveVersion),
          ],
        ),
      ),
    );
  }

  Widget _buildKlassikTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Container(
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Thema suchen ...',
                hintStyle: TextStyle(color: Colors.white38),
                prefixIcon: Icon(Icons.search, color: Colors.white54),
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(14),
              ),
              onChanged: _searchPredictions,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _categoryChip('all', 'Alle', Icons.grid_view),
              _categoryChip('economy', 'Wirtschaft', Icons.attach_money),
              _categoryChip('politics', 'Politik', Icons.gavel),
              _categoryChip('technology', 'Technologie', Icons.computer),
              _categoryChip('society', 'Gesellschaft', Icons.groups),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _isLoading
              ? const WBLoading(world: WBWorld.materie)
              : (_filteredPredictions?.isEmpty ?? true)
                  ? Center(
                      child: WBEmptyText('Keine Vorhersagen gefunden',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5))),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredPredictions!.length,
                      itemBuilder: (_, i) =>
                          _predictionCard(_filteredPredictions![i]),
                    ),
        ),
      ],
    );
  }

  Widget _categoryChip(String c, String label, IconData icon) {
    final sel = _selectedCategory == c;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: sel,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: sel ? Colors.white : Colors.white70),
            const SizedBox(width: 4),
            Text(label),
          ],
        ),
        onSelected: (_) => _filterByCategory(c),
        backgroundColor: Colors.white.withValues(alpha: 0.05),
        selectedColor: _accent,
        labelStyle: TextStyle(
            color: sel ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: sel ? FontWeight.bold : FontWeight.normal),
        side: BorderSide(
            color: sel ? _accent : Colors.white.withValues(alpha: 0.2)),
      ),
    );
  }

  Widget _predictionCard(Map<String, dynamic> pred) {
    const color = Color(0xFF8A97A6);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.3), color.withValues(alpha: 0.1)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(pred['title'],
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.access_time, color: Colors.white70, size: 14),
              const SizedBox(width: 6),
              Text(pred['timeframe'],
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 12),
          Text(pred['description'],
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.5)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: const Color(0xFF1970FF).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: const Color(0xFF1970FF).withValues(alpha: 0.5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.remove_red_eye,
                    color: Color(0xFF1970FF), size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Alternative Perspektive',
                          style: TextStyle(
                              color: Color(0xFF1970FF),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0)),
                      const SizedBox(height: 4),
                      Text(pred['alternativePerspektive'],
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14, height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: (pred['patterns'] as List<String>)
                .map((p) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: WBBoxDecoration(
                        world: WBWorld.materie,
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(p,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),
          ...(pred['indicators'] as List<String>).map((i) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.trending_up, color: color, size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(i,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              height: 1.4)),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.psychology, size: 14),
                label: const Text('KI-Analyse'),
                style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF1970FF),
                    padding: const EdgeInsets.symmetric(horizontal: 8)),
                onPressed: () => _showAiAnalysis(pred, color),
              ),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.thumb_up_alt_outlined, size: 14),
                label: const Text('Voten'),
                style: TextButton.styleFrom(
                    foregroundColor: Colors.white70,
                    padding: const EdgeInsets.symmetric(horizontal: 8)),
                onPressed: () => _voteForPrediction(pred),
              ),
            ],
          ),
          if (_canResolve)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.fact_check_outlined, size: 14),
                label: const Text('Ausgang eintragen (Admin)'),
                style: TextButton.styleFrom(
                    foregroundColor: Colors.amber,
                    padding: const EdgeInsets.symmetric(horizontal: 8)),
                onPressed: () => _showResolveSheet(pred),
              ),
            ),
        ],
      ),
    );
  }

  void _showAiAnalysis(Map<String, dynamic> pred, Color color) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      shape: const WBSlabShape(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.psychology, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(pred['title'],
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Synthese aus Mustern und Indikatoren:',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Text(
              '${pred['description']}\n\n'
              'Treiber: ${(pred['indicators'] as List).take(2).join("; ")}.\n'
              'Historische Parallelen: ${(pred['patterns'] as List).join(", ")}.\n\n'
              'Zeitraum der Einschätzung: ${pred['timeframe']}.',
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: WBBoxDecoration(
                world: WBWorld.materie,
                color: Colors.amber.withValues(alpha: 0.1),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Hinweis: Redaktionelle Szenarien ohne berechnete Wahrscheinlichkeit, keine Anlage- oder Politikberatung.',
                style: TextStyle(color: Colors.amber, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _voteForPrediction(Map<String, dynamic> pred) async {
    try {
      final client = supabase;
      // 2026-06-07: Upsert auf UNIQUE(prediction_id, user_id) -- ein
      // schneller Doppelklick erzeugt jetzt 1 Reihe statt 2. Idempotent.
      await client.from('prediction_votes').upsert({
        'prediction_id': pred['id'],
        'vote': 1,
        'user_id': client.auth.currentUser?.id,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'prediction_id,user_id');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Vote registriert'),
            backgroundColor: Color(0xFF2196F3)),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('vote err: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vote derzeit nicht möglich')),
      );
    }
  }
}

// ─── LIVE-INDIKATOREN-TAB ────────────────────────────────────────────────────

class _LiveIndicatorsTab extends StatefulWidget {
  const _LiveIndicatorsTab();

  @override
  State<_LiveIndicatorsTab> createState() => _LiveIndicatorsTabState();
}

class _LiveIndicatorsTabState extends State<_LiveIndicatorsTab>
    with SingleTickerProviderStateMixin {
  static const _accent = Color(0xFF1970FF);

  late final TabController _sub;
  final _api = FreeApiService.instance;

  KbResult<GdeltArticle>? _gdelt;
  KbResult<Earthquake>? _quakes;
  KbResult<Map<String, dynamic>>? _flares;
  KbResult<GuardianArticle>? _news;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _sub = TabController(length: 4, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _sub.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final gdelt = guardKb<GdeltArticle>(() async => KbResult(
        await _api.fetchGdeltEvents(
            query: '(crisis OR election OR conflict)',
            limit: 50,
            strict: true)));
    final quakes = guardKb<Earthquake>(
        () async => KbResult(await _api.fetchEarthquakes(strict: true)));
    final flares = guardKb<Map<String, dynamic>>(() async {
      final data = await kbGetJson(Uri.parse(
              'https://services.swpc.noaa.gov/json/goes/primary/xray-flares-7-day.json'))
          as List;
      return KbResult(data.whereType<Map<String, dynamic>>().toList().reversed);
    });
    final news = guardKb<GuardianArticle>(() async => KbResult(
        await _api.fetchGuardianNews('forecast', limit: 50, strict: true)));
    final gdeltResult = await gdelt;
    final quakeResult = await quakes;
    final flareResult = await flares;
    final newsResult = await news;
    if (!mounted) return;
    setState(() {
      _gdelt = gdeltResult;
      _quakes = quakeResult;
      _flares = flareResult;
      _news = newsResult;
      _loading = false;
    });
  }

  static String _count(KbResult<Object?>? items) =>
      items == null || items.failed ? '–' : kbCount(items);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.black54,
          child: TabBar(
            controller: _sub,
            indicatorColor: _accent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            isScrollable: true,
            labelStyle:
                const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'GDELT (${_count(_gdelt)})'),
              Tab(text: 'Beben (${_count(_quakes)})'),
              Tab(text: 'Sonne (${_count(_flares)})'),
              Tab(text: 'Guardian (${_count(_news)})'),
            ],
          ),
        ),
        if (_loading) const LinearProgressIndicator(color: _accent),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            color: _accent,
            child: TabBarView(
              controller: _sub,
              children: [
                _gdeltList(),
                _quakeList(),
                _flareList(),
                _newsList(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _list<T>(
    KbResult<T>? items,
    String empty,
    Widget Function(T item) builder,
  ) =>
      ListView(
        padding: const EdgeInsets.all(12),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (items != null)
            KbResultList<T>(
              items: items,
              first: 20,
              builder: builder,
              empty: _empty(empty),
            ),
        ],
      );

  Widget _gdeltList() => _list<GdeltArticle>(
        _gdelt,
        'Keine GDELT-Meldungen.',
        (a) => _tile(
            title: a.title,
            subtitle: '${a.domain} - ${a.seendate}',
            url: a.url,
            icon: Icons.public,
            color: Colors.orange),
      );

  Widget _quakeList() => _list<Earthquake>(
        _quakes,
        'Keine signifikanten Beben in den letzten 7 Tagen.',
        (q) => _tile(
            title: '${q.magnitudeLabel} M${q.magnitude.toStringAsFixed(1)}',
            subtitle:
                '${q.place} - ${q.time.toIso8601String().substring(0, 16)}',
            url: q.url,
            icon: Icons.terrain,
            color: q.magnitude >= 7
                ? Colors.red
                : q.magnitude >= 6
                    ? Colors.orange
                    : Colors.yellow),
      );

  Widget _flareList() => _list<Map<String, dynamic>>(
        _flares,
        'Keine Sonneneruptionen in den letzten 7 Tagen.',
        (f) => _tile(
            title: 'Sonneneruption Klasse ${f['max_class'] ?? 'unbekannt'}',
            subtitle: '${kbText(f['begin_time']).replaceFirst('T', ' ')}'
                ' - NOAA GOES-${f['satellite'] ?? ''}',
            url: 'https://www.swpc.noaa.gov/products/goes-x-ray-flux',
            icon: Icons.wb_sunny,
            color: Colors.amber),
      );

  Widget _newsList() => _list<GuardianArticle>(
        _news,
        'Keine Guardian-Artikel.',
        (a) => _tile(
            title: a.webTitle,
            subtitle: [
              a.sectionName ?? '',
              kbDay(DateTime.tryParse(a.webPublicationDate ?? '')),
            ].where((t) => t.isNotEmpty).join(' - '),
            url: a.webUrl,
            icon: Icons.article,
            color: Colors.cyan),
      );

  Widget _tile({
    required String title,
    required String subtitle,
    required String? url,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.white60, fontSize: 14)),
        trailing: url == null
            ? null
            : const Icon(Icons.open_in_new, color: Colors.white38, size: 16),
        onTap: url == null
            ? null
            : () async {
                final uri = Uri.parse(url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
      ),
    );
  }

  Widget _empty(String msg) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(msg,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5), fontSize: 14)),
        ),
      );
}

// ─── COMMUNITY-VOTING-TAB ────────────────────────────────────────────────────

class _CommunityVotingTab extends StatefulWidget {
  const _CommunityVotingTab();

  @override
  State<_CommunityVotingTab> createState() => _CommunityVotingTabState();
}

class _CommunityVotingTabState extends State<_CommunityVotingTab> {
  List<Map<String, dynamic>> _ranks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final client = supabase;
      final res = await client
          .from('prediction_votes')
          .select('prediction_id, vote')
          .limit(500);
      final Map<String, int> tally = {};
      for (final row in res as List) {
        final m = Map<String, dynamic>.from(row as Map);
        final id = m['prediction_id'] as String? ?? '';
        final v = (m['vote'] as num?)?.toInt() ?? 0;
        if (id.isEmpty) continue;
        tally[id] = (tally[id] ?? 0) + v;
      }
      final ranks = tally.entries
          .map((e) => {'id': e.key, 'score': e.value})
          .toList()
        ..sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
      if (!mounted) return;
      setState(() {
        _ranks = ranks;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _ranks = [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const WBLoading(world: WBWorld.materie);
    }
    if (_ranks.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        color: const Color(0xFF2196F3),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Column(
                children: [
                  Icon(Icons.how_to_vote_outlined,
                      color: Colors.white.withValues(alpha: 0.3), size: 64),
                  const SizedBox(height: 12),
                  WBEmptyText('Noch keine Votes.',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 14)),
                  const SizedBox(height: 6),
                  Text('Stimme im Klassik-Tab für eine Vorhersage ab.',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFF2196F3),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _ranks.length,
        itemBuilder: (_, i) {
          final r = _ranks[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: const Color(0xFF2196F3).withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: const WBCoinDecoration(Color(0xFF2196F3)),
                  child: Text('${i + 1}',
                      style: const TextStyle(
                          color: WBCoinDecoration.ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(r['id'] as String,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    color: Colors.green.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('+${r['score']}',
                      style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── ARCHIV-TAB ──────────────────────────────────────────────────────────────

class _ArchivTab extends StatefulWidget {
  const _ArchivTab({required this.titles, required this.version});

  /// Prediction id -> title of the predictions shown in "Klassik".
  final Map<String, String> titles;

  /// Changes after an admin saved a verdict.
  final ValueListenable<int> version;

  @override
  State<_ArchivTab> createState() => _ArchivTabState();
}

class _ArchivTabState extends State<_ArchivTab> {
  List<Map<String, dynamic>> _outcomes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.version.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.version.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = supabase;
      final res = await client
          .from('prediction_outcomes')
          .select()
          // Columns per v97: outcome, evidence_text, evidence_url,
          // verified_at. resolved_at/was_correct/notes never existed.
          .order('created_at', ascending: false)
          .limit(50);
      if (!mounted) return;
      setState(() {
        _outcomes = (res as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _loading = false;
      });
    } catch (e) {
      if (kDebugMode) debugPrint('prediction outcomes: $e');
      if (!mounted) return;
      setState(() {
        _outcomes = [];
        _loading = false;
        _error = 'Das Archiv konnte nicht geladen werden. '
            'Zum Neuladen nach unten ziehen.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const WBLoading(world: WBWorld.materie);
    }
    if (_outcomes.isEmpty) {
      return RefreshIndicator(
        onRefresh: _load,
        color: const Color(0xFF2196F3),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Column(
                children: [
                  Icon(Icons.archive_outlined,
                      color: Colors.white.withValues(alpha: 0.3), size: 64),
                  const SizedBox(height: 12),
                  WBEmptyText(
                      _error ??
                          'Noch keine aufgelösten Vorhersagen. '
                              'Sobald ein Admin den Ausgang einer Vorhersage '
                              'einträgt, steht sie hier.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFF2196F3),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _outcomes.length,
        itemBuilder: (_, i) {
          final o = _outcomes[i];
          final outcome = o['outcome']?.toString() ?? 'offen';
          final correct = outcome == 'eingetreten';
          final color = switch (outcome) {
            'eingetreten' => Colors.green,
            'nicht_eingetreten' => Colors.red,
            'teilweise' => Colors.amber,
            _ => Colors.blueGrey,
          };
          final date = DateTime.tryParse(
              (o['verified_at'] ?? o['created_at'] ?? '').toString());
          final evidence = o['evidence_text']?.toString();
          final source = o['evidence_url']?.toString();
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.materie,
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                        correct
                            ? Icons.check_circle
                            : outcome == 'nicht_eingetreten'
                                ? Icons.cancel
                                : outcome == 'teilweise'
                                    ? Icons.remove_circle_outline
                                    : Icons.help_outline,
                        color: color,
                        size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.titles[o['prediction_id']] ??
                            o['prediction_id'] as String? ??
                            '',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                        date == null
                            ? ''
                            : '${date.day.toString().padLeft(2, '0')}.'
                                '${date.month.toString().padLeft(2, '0')}.'
                                '${date.year}',
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                    switch (outcome) {
                      'eingetreten' => 'Eingetreten',
                      'nicht_eingetreten' => 'Nicht eingetreten',
                      'teilweise' => 'Teilweise eingetreten',
                      _ => 'Noch offen',
                    },
                    style: TextStyle(color: color, fontSize: 13)),
                if (evidence != null && evidence.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(evidence,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 14)),
                ],
                if (source != null && source.startsWith('http')) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () => launchUrl(Uri.parse(source),
                        mode: LaunchMode.externalApplication),
                    child: Row(children: [
                      const Icon(Icons.link, color: Colors.white54, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                            'Quelle: ${Uri.tryParse(source)?.host ?? source}',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 13)),
                      ),
                    ]),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── ADMIN: AUSGANG EINTRAGEN ────────────────────────────────────────────────

/// Admin sheet: pick what became of a prediction, give a reason or source,
/// save through the worker. Pops `true` once saved.
class _ResolveSheet extends StatefulWidget {
  const _ResolveSheet({
    required this.predictionId,
    required this.title,
    required this.timeframe,
  });

  final String predictionId;
  final String title;
  final String timeframe;

  @override
  State<_ResolveSheet> createState() => _ResolveSheetState();
}

class _ResolveSheetState extends State<_ResolveSheet> {
  final _text = TextEditingController();
  final _url = TextEditingController();
  String _outcome = 'eingetreten';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    _url.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_outcome != 'offen' &&
        _text.text.trim().isEmpty &&
        _url.text.trim().isEmpty) {
      setState(() => _error = 'Bitte nenne eine Begründung oder eine Quelle.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await PredictionOutcomeService().save(
        predictionId: widget.predictionId,
        outcome: _outcome,
        evidenceText: _text.text,
        evidenceUrl: _url.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on PredictionOutcomeException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  InputDecoration _field(String label, String hint) => InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Colors.white70),
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Ausgang eintragen',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('${widget.title} (${widget.timeframe})',
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in predictionOutcomeLabels.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _outcome == e.key,
                    onSelected:
                        _busy ? null : (_) => setState(() => _outcome = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _text,
              enabled: !_busy,
              maxLines: 3,
              maxLength: 1000,
              style: const TextStyle(color: Colors.white),
              decoration: _field('Begründung',
                  'Was ist tatsächlich passiert? Kurz und belegbar.'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _url,
              enabled: !_busy,
              keyboardType: TextInputType.url,
              style: const TextStyle(color: Colors.white),
              decoration: _field('Quelle (Link)', 'https://...'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  style: const TextStyle(color: Colors.amber, fontSize: 14)),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_busy ? 'Speichert ...' : 'Speichern'),
            ),
          ],
        ),
      ),
    );
  }
}
