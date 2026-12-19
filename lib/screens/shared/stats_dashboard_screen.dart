import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/stats/stats_charts.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';
import '../../widgets/world_xp_header.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// Numbers of one world, from what the server keeps for good:
/// points per world and day (point_events, see migration v190) and the own
/// posts. Chat messages are not used: they are deleted after a few hours.
class StatsDashboardScreen extends StatefulWidget {
  /// Id of one of the four worlds.
  final String world;

  const StatsDashboardScreen({super.key, required this.world});

  @override
  State<StatsDashboardScreen> createState() => _StatsDashboardScreenState();
}

/// What a kind of point event means, in plain words.
class StatsKind {
  const StatsKind(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Kind of a point event, from the first part of its ref
/// (visit_materie -> visit, search_14 -> search, energie_meditation -> world).
StatsKind statsKind(String kind) => switch (kind) {
      'visit' =>
        const StatsKind('Besuche dieser Welt', Icons.travel_explore_rounded),
      'search' => const StatsKind('Recherchen', Icons.search_rounded),
      'reading' =>
        const StatsKind('Deutungen und Legungen', Icons.psychology_rounded),
      'chat' => const StatsKind('Stunden mit Chat', Icons.chat_bubble_outline),
      'challenge' => const StatsKind('Tagesaufgaben', Icons.stars_rounded),
      'start' =>
        const StatsKind('Mitgebrachte Punkte', Icons.inventory_2_outlined),
      'materie' ||
      'energie' ||
      'vorhang' ||
      'ursprung' =>
        const StatsKind('Lernen und Werkzeuge', Icons.school_rounded),
      _ => const StatsKind('Weiteres Mitmachen', Icons.more_horiz_rounded),
    };

/// Groups the server's kinds by their label, biggest first.
List<MapEntry<StatsKind, int>> groupKinds(Map<String, int> kinds) {
  final byLabel = <String, MapEntry<StatsKind, int>>{};
  kinds.forEach((k, n) {
    final s = statsKind(k);
    final old = byLabel[s.label];
    byLabel[s.label] = MapEntry(s, (old?.value ?? 0) + n);
  });
  return byLabel.values.toList()..sort((a, b) => b.value.compareTo(a.value));
}

class _StatsDashboardScreenState extends State<StatsDashboardScreen> {
  final _db = Supabase.instance.client;

  int _points = 0;
  int _week = 0;
  int _streak = 0;
  int _activeDays = 0;
  int _posts = 0;
  int _likes = 0;
  List<MapEntry<StatsKind, int>> _kinds = [];
  List<Map<String, dynamic>> _history = [];
  Map<String, int> _heat = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    if (_db.auth.currentUser == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Melde dich an, dann zählen deine Punkte in jeder Welt.';
        });
      }
      return;
    }
    try {
      final stats = await _db.rpc('my_world_stats', params: {
        'p_world': widget.world
      }).timeout(const Duration(seconds: 12));
      final posts = await _db
          .from('community_posts')
          .select('likes_count')
          .eq('user_id', _db.auth.currentUser!.id)
          .eq('world', widget.world)
          .limit(500)
          .timeout(const Duration(seconds: 12));
      final m = stats is Map ? stats : const {};
      Map<String, int> ints(Object? raw) => raw is Map
          ? {
              for (final e in raw.entries)
                if (e.value is num) '${e.key}': (e.value as num).toInt()
            }
          : {};
      final byDay = ints(m['by_day']);
      if (!mounted) return;
      setState(() {
        _points = (m['points'] as num?)?.toInt() ?? 0;
        _week = (m['week'] as num?)?.toInt() ?? 0;
        _streak = (m['streak'] as num?)?.toInt() ?? 0;
        _activeDays = (m['active_days'] as num?)?.toInt() ?? 0;
        _kinds = groupKinds(ints(m['kinds']));
        _posts = (posts as List).length;
        _likes = posts.fold<int>(
            0, (s, p) => s + ((p['likes_count'] as num?)?.toInt() ?? 0));
        _history = _buildHistory(byDay);
        _heat = _buildHeat(byDay);
        _isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) debugPrint('stats: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Deine Zahlen lassen sich gerade nicht laden. '
              'Prüfe die Verbindung und versuche es noch einmal.';
        });
      }
    }
  }

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  List<Map<String, dynamic>> _buildHistory(Map<String, int> byDay) {
    final now = DateTime.now();
    var sum = 0;
    return [
      for (var i = 30; i >= 0; i--)
        () {
          final date = now.subtract(Duration(days: i));
          final day = byDay[_dayKey(date)] ?? 0;
          sum += day;
          return {'date': date, 'progress': sum, 'dailyCount': day};
        }()
    ];
  }

  Map<String, int> _buildHeat(Map<String, int> byDay) {
    final now = DateTime.now();
    return {
      for (var i = 90; i >= 0; i--)
        _dayKey(now.subtract(Duration(days: i))):
            byDay[_dayKey(now.subtract(Duration(days: i)))] ?? 0
    };
  }

  @override
  Widget build(BuildContext context) {
    final world = WBWorld.values.byName(widget.world);
    final accent = context.wb.palette(world).primary;

    return WBScaffold(
      world: world,
      appBar: WBGlassAppBar(
        world: world,
        title: 'Deine Zahlen in '
            '${widget.world[0].toUpperCase()}${widget.world.substring(1)}',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadAll,
            tooltip: 'Neu laden',
          ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: IgnorePointer(child: WBVignette())),
          if (_isLoading)
            const WBLoading()
          else
            RefreshIndicator(
              onRefresh: _loadAll,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  WorldXpHeader(world: widget.world, accent: accent),
                  const SizedBox(height: 14),
                  if (_error != null)
                    _ErrorBox(text: _error!, onRetry: _loadAll)
                  else ...[
                    _counters(),
                    const SizedBox(height: 24),
                    _header('Was du hier gemacht hast',
                        'Jede Aktion zählt einmal am Tag'),
                    const SizedBox(height: 10),
                    if (_kinds.isEmpty)
                      const Text(
                          'Noch nichts gezählt. Lies, recherchiere oder probiere '
                          'ein Werkzeug dieser Welt aus, dann erscheint es hier.',
                          style: TextStyle(color: Colors.white60, height: 1.4))
                    else
                      for (final k in _kinds)
                        _KindRow(kind: k.key, count: k.value, accent: accent),
                    const SizedBox(height: 10),
                    _KindRow(
                        kind:
                            const StatsKind('Eigene Beiträge', Icons.edit_note),
                        count: _posts,
                        accent: accent,
                        extra: _likes > 0 ? '$_likes Likes' : null),
                    const SizedBox(height: 24),
                    _header('Punkte-Verlauf', 'Letzte 30 Tage, aufsummiert'),
                    const SizedBox(height: 16),
                    ReadingProgressChart(data: _history, world: widget.world),
                    const SizedBox(height: 24),
                    _header('Aktive Tage', 'Letzte 90 Tage'),
                    const SizedBox(height: 16),
                    StreakHeatmap(data: _heat, world: widget.world),
                    const SizedBox(height: 24),
                    const Text(
                        'Punkte gibt es fürs Lesen, Recherchieren, die Werkzeuge, '
                        'Chats und Tagesaufgaben. Wer jeden Tag etwas in dieser '
                        'Welt macht, sammelt Tage in Folge.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.white54, fontSize: 13, height: 1.4)),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _counters() => Column(children: [
        Row(children: [
          Expanded(
            child: AnimatedCounterCard(
                title: 'Punkte in dieser Welt',
                value: _points,
                icon: Icons.stars_rounded,
                color: Colors.amber),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedCounterCard(
                title: 'Diese Woche',
                value: _week,
                icon: Icons.trending_up_rounded,
                color: Colors.teal),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: AnimatedCounterCard(
                title: 'Tage in Folge',
                value: _streak,
                icon: Icons.local_fire_department,
                color: Colors.deepOrange,
                suffix: _streak == 1 ? ' Tag' : ' Tage'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedCounterCard(
                title: 'Aktive Tage gesamt',
                value: _activeDays,
                icon: Icons.calendar_month_rounded,
                color: Colors.blue),
          ),
        ]),
      ]);

  Widget _header(String title, String subtitle) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(fontSize: 14, color: Colors.white54)),
        ],
      );
}

class _KindRow extends StatelessWidget {
  const _KindRow(
      {required this.kind,
      required this.count,
      required this.accent,
      this.extra});
  final StatsKind kind;
  final int count;
  final Color accent;
  final String? extra;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(kind.icon, color: accent, size: 22),
        const SizedBox(width: 12),
        Expanded(
            child: Text(kind.label,
                style: const TextStyle(color: Colors.white, fontSize: 15))),
        if (extra != null)
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Text(extra!,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ),
        Text('$count',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
      ]),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.text, required this.onRetry});
  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: [
        const Icon(Icons.cloud_off_rounded, color: Colors.white54, size: 32),
        const SizedBox(height: 8),
        Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, height: 1.4)),
        const SizedBox(height: 10),
        OutlinedButton(onPressed: onRetry, child: const Text('Noch einmal')),
      ]),
    );
  }
}
