// Bestenliste: wer in einem Zeitraum (und auf Wunsch in einer Welt) die
// meisten Punkte gesammelt hat. Zeitraum-Punkte und Gesamtpunkte stehen
// getrennt da, die eigene Zeile ist immer zu sehen, auch mit 0 Punkten.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../services/leaderboard_service.dart';
import 'easter_egg/geheimnis_stufen.dart';
import '../widgets/cinematic/wb_glass_app_bar.dart';
import '../widgets/cinematic/wb_vignette.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// A world the list can be narrowed to (null id = all worlds).
class BoardWorld {
  const BoardWorld(this.id, this.label);
  final String? id;
  final String label;
}

const boardWorlds = [
  BoardWorld(null, 'Alle Welten'),
  BoardWorld('materie', 'Materie'),
  BoardWorld('energie', 'Energie'),
  BoardWorld('vorhang', 'Vorhang'),
  BoardWorld('ursprung', 'Ursprung'),
];

/// What the points in the list mean, in words.
String boardPeriodLabel(LeaderboardType type) => switch (type) {
      LeaderboardType.allTime => 'insgesamt',
      LeaderboardType.weekly => 'in den letzten 7 Tagen',
      LeaderboardType.monthly => 'in den letzten 30 Tagen',
      LeaderboardType.friends => 'insgesamt, unter denen, denen du folgst',
    };

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  final _service = LeaderboardService();
  late TabController _tabController;

  LeaderboardType _type = LeaderboardType.allTime;
  BoardWorld _world = boardWorlds.first;
  List<LeaderboardEntry> _entries = [];
  LeaderboardEntry? _me;
  bool _isLoading = true;
  bool _failed = false;

  static const _gold = Color(0xFFE7C77A);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() => _type = LeaderboardType.values[_tabController.index]);
    _load();
  }

  Future<void> _load() async {
    // A slow answer for an old choice must not overwrite the current one.
    final type = _type;
    final world = _world;
    setState(() => _isLoading = true);
    try {
      final entries = await _service.getLeaderboard(type, world: world.id);
      if (!mounted || type != _type || world != _world) return;
      setState(() {
        _failed = false;
        _entries = [
          for (final e in entries)
            if (!e.unplaced) e
        ];
        _me = entries.where((e) => e.isCurrentUser).firstOrNull;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || type != _type || world != _world) return;
      setState(() {
        _isLoading = false;
        _failed = true;
      });
    }
  }

  void _showHowItWorks() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF14110F),
      showDragHandle: true,
      builder: (_) => const _HowPointsWork(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: const Color(0xFF000004),
      appBar: WBGlassAppBar(
        title: 'Bestenliste',
        world: WBWorld.neutral,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: Colors.white),
            tooltip: 'Wofür gibt es Punkte?',
            onPressed: _showHowItWorks,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(46),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            indicatorColor: _gold,
            indicatorWeight: 3,
            labelColor: _gold,
            unselectedLabelColor: Colors.white.withValues(alpha: 0.6),
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: [for (final t in LeaderboardType.values) Tab(text: t.label)],
          ),
        ),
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
                    Color(0xFF0E0C0B),
                    Color(0xFF080706),
                    Color(0xFF000004)
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: IgnorePointer(child: WBVignette())),
          RefreshIndicator(
            onRefresh: () async {
              await _service.refresh();
              await _load();
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _worldChips()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    child: Text(
                      'Punkte ${boardPeriodLabel(_type)}'
                      '${_world.id == null ? '' : ' in ${_world.label}'}',
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13),
                    ),
                  ),
                ),
                if (_isLoading)
                  const SliverFillRemaining(child: WBLoading())
                else if (_failed)
                  SliverFillRemaining(child: _message(failed: true))
                else ...[
                  if (_me != null) SliverToBoxAdapter(child: _meCard(_me!)),
                  if (_entries.isEmpty)
                    SliverFillRemaining(
                        hasScrollBody: false, child: _message(failed: false))
                  else ...[
                    if (_entries.length >= 3)
                      SliverToBoxAdapter(child: _podium()),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                      sliver: SliverList.builder(
                        itemCount: _entries.length >= 3
                            ? _entries.length - 3
                            : _entries.length,
                        itemBuilder: (context, i) =>
                            _row(_entries[_entries.length >= 3 ? i + 3 : i]),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _worldChips() => SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          children: [
            for (final w in boardWorlds)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(w.label),
                  selected: w == _world,
                  selectedColor: _gold.withValues(alpha: 0.25),
                  backgroundColor: const Color(0xFF1A1613),
                  labelStyle: TextStyle(
                      color: w == _world ? _gold : Colors.white70,
                      fontWeight: FontWeight.w600),
                  side: BorderSide(
                      color: w == _world
                          ? _gold.withValues(alpha: 0.6)
                          : Colors.white12),
                  onSelected: (_) {
                    if (w == _world) return;
                    setState(() => _world = w);
                    _load();
                  },
                ),
              ),
          ],
        ),
      );

  Widget _message({required bool failed}) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
              failed
                  ? 'Die Bestenliste lässt sich gerade nicht laden. '
                      'Prüfe die Verbindung.'
                  : _type == LeaderboardType.friends
                      ? 'Folge anderen Mitgliedern, dann siehst du sie hier.'
                      : 'In diesem Zeitraum hat noch niemand Punkte gesammelt.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: failed ? _load : _showHowItWorks,
              child: Text(
                  failed ? 'Noch einmal versuchen' : 'Wofür gibt es Punkte?'),
            ),
          ]),
        ),
      );

  Widget _meCard(LeaderboardEntry me) {
    final placed = !me.unplaced;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        color: const Color(0xFF1E1914),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _gold.withValues(alpha: 0.45)),
      ),
      child: Row(children: [
        _RankBadge(rank: me.rank, size: 52),
        const SizedBox(width: 14),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Du',
                  style: TextStyle(
                      color: _gold, fontSize: 13, fontWeight: FontWeight.w600)),
              if (istHueter(me)) const HueterAbzeichen(),
            ]),
            const SizedBox(height: 2),
            Text(
              placed
                  ? 'Platz ${me.rank} mit ${me.totalXp} Punkten'
                  : 'Noch ohne Platz: sammle Punkte, dann erscheinst du hier',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Stufe ${me.level} · ${me.allTimeXp} Punkte gesamt · '
              '${me.achievementCount} Erfolge',
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _podium() {
    final top = _entries.take(3).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: _PodiumPlace(entry: top[1], height: 96)),
        const SizedBox(width: 8),
        Expanded(child: _PodiumPlace(entry: top[0], height: 132)),
        const SizedBox(width: 8),
        Expanded(child: _PodiumPlace(entry: top[2], height: 72)),
      ]),
    );
  }

  Widget _row(LeaderboardEntry e) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: WBBoxDecoration(
          color: e.isCurrentUser
              ? const Color(0xFF2A2219)
              : const Color(0xFF181412),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: e.isCurrentUser
                  ? _gold.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(children: [
          _RankBadge(rank: e.rank),
          const SizedBox(width: 12),
          _Avatar(entry: e, radius: 20),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(
                      e.isCurrentUser ? '${e.username} (du)' : e.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                ),
                if (istHueter(e)) const HueterAbzeichen(),
              ]),
              const SizedBox(height: 2),
              Text('Stufe ${e.level} · ${e.achievementCount} Erfolge',
                  style: const TextStyle(color: Colors.white54, fontSize: 13)),
            ]),
          ),
          Text('${e.totalXp}',
              style: const TextStyle(
                  color: _gold, fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
          const Text('Pkt.',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
        ]),
      );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.entry, required this.radius});
  final LeaderboardEntry entry;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = entry.avatarUrl;
    final letter =
        entry.username.isEmpty ? '?' : entry.username[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withValues(alpha: 0.1),
      foregroundImage:
          url != null && url.startsWith('https://') ? NetworkImage(url) : null,
      child: Text(letter,
          style: TextStyle(
              color: Colors.white,
              fontSize: radius * 0.8,
              fontWeight: FontWeight.bold)),
    );
  }
}

class _PodiumPlace extends StatelessWidget {
  const _PodiumPlace({required this.entry, required this.height});
  final LeaderboardEntry entry;
  final double height;

  @override
  Widget build(BuildContext context) {
    final color = switch (entry.rank) {
      1 => const Color(0xFFE7C77A),
      2 => const Color(0xFFC9CDD2),
      _ => const Color(0xFFC08A5B),
    };
    return Column(mainAxisAlignment: MainAxisAlignment.end, children: [
      Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
            shape: BoxShape.circle, border: Border.all(color: color, width: 2)),
        child: _Avatar(entry: entry, radius: entry.rank == 1 ? 30 : 24),
      ),
      const SizedBox(height: 6),
      if (istHueter(entry)) const HueterAbzeichen(),
      Text(entry.username,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
      Text('${entry.totalXp} Punkte',
          style: const TextStyle(color: Colors.white70, fontSize: 13)),
      const SizedBox(height: 8),
      Container(
        height: height,
        width: double.infinity,
        decoration: WBBoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.55),
              color.withValues(alpha: 0.15)
            ],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        alignment: Alignment.center,
        child: Text('${entry.rank}',
            style: TextStyle(
                color: color, fontSize: 30, fontWeight: FontWeight.w800)),
      ),
    ]);
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank, this.size = 38});
  final int rank;
  final double size;

  @override
  Widget build(BuildContext context) {
    final top = rank > 0 && rank <= 3;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: top ? const Color(0xFF3A2E1C) : const Color(0xFF24201C),
        border: Border.all(
            color: top ? const Color(0xFFE7C77A) : Colors.white24, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(rank > 0 ? '$rank' : '–',
          style: TextStyle(
              color: top ? const Color(0xFFE7C77A) : Colors.white,
              fontSize: size * 0.38,
              fontWeight: FontWeight.bold)),
    );
  }
}

class _HowPointsWork extends StatelessWidget {
  const _HowPointsWork();

  @override
  Widget build(BuildContext context) {
    const rows = <List<String>>[
      ['Eine Welt besuchen', '2 Punkte, einmal am Tag je Welt'],
      ['Recherchieren', '3 Punkte je Stunde mit Recherche'],
      [
        'Deutungen, Legungen, Werkzeuge',
        'bis 10 Punkte, einmal am Tag je Werkzeug'
      ],
      ['Im Chat schreiben', 'Punkte je Stunde, in der du schreibst'],
      ['Tagesaufgaben', 'die Punkte der Aufgabe'],
      ['Erfolge freischalten', '10 bis 1000 Punkte je Erfolg'],
      ['Live mitmachen', 'Fragen, Quiz und Reaktionen'],
    ];
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          const Text('Wofür gibt es Punkte?',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                    flex: 5,
                    child: Text(r[0],
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14))),
                Expanded(
                    flex: 6,
                    child: Text(r[1],
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 14))),
              ]),
            ),
          const SizedBox(height: 12),
          const Text(
            'Am Tag zählen höchstens 300 Punkte aus Aktivitäten, Erfolge kommen dazu. '
            'Die Stufe richtet sich nach allen Punkten, die du je gesammelt hast. '
            'Woche und Monat zählen nur die Punkte dieses Zeitraums.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// Guardian of the library: points total (all worlds, all time) at the stage
/// "hueter" of the hidden area.
bool istHueter(LeaderboardEntry e) => e.allTimeXp >= hueterPunkte;

class HueterAbzeichen extends StatelessWidget {
  const HueterAbzeichen({super.key});

  @override
  Widget build(BuildContext context) => const Tooltip(
        message: 'Hüter der Weltenbibliothek',
        child: Padding(
          padding: EdgeInsets.only(left: 6),
          child: Icon(Icons.workspace_premium_rounded,
              color: Color(0xFFE7C77A), size: 18),
        ),
      );
}
