import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../models/search_history.dart';
import '../../services/search_history_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_tabs.dart';
import 'kaninchenbau/kaninchenbau_screen.dart';
import 'kaninchenbau/services/kb_history_service.dart';
import '../../widgets/restriction_gate.dart';

const _bg = Color(0xFF070808);
const _title = TextStyle(
  color: Colors.white,
  fontSize: 20,
  fontWeight: FontWeight.w600,
);
const _body = TextStyle(color: Colors.white, fontSize: 16);
const _note = TextStyle(color: Colors.white60, fontSize: 14, height: 1.4);

String _day(DateTime d) => '${d.day}.${d.month}.${d.year}';

/// Shared guard for redraws after an `await`: the user may have left the
/// page meanwhile, so the redraw only happens while the state is mounted.
/// Runs synchronously, exactly like a plain `setState`, so nothing flickers.
mixin _SafeSetState<T extends StatefulWidget> on State<T> {
  void _safeSetState(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
  }
}

/// Research tab of Materie: search, history, statistics.
class RechercheScreen extends StatefulWidget {
  const RechercheScreen({super.key});

  @override
  State<RechercheScreen> createState() => _RechercheScreenState();
}

class _RechercheScreenState extends State<RechercheScreen> with _SafeSetState {
  int _index = 0;

  /// Tabs opened so far; they keep their inputs while another one is open.
  final _seen = {0};

  /// A new key starts the research anew with [_topic].
  int _run = 0;
  String? _topic;

  Future<void> _select(int i) async {
    if (i > 0) await KbHistoryService.load();
    _safeSetState(() {
      _index = i;
      _seen.add(i);
    });
  }

  void _replay(String query) => setState(() {
        _topic = query;
        _run++;
        _index = 0;
      });

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return ColoredBox(
      color: _bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: WBTabs(
              world: WBWorld.materie,
              labels: const ['Recherche', 'Verlauf', 'Statistik'],
              selected: _index,
              onSelected: _select,
            ),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // A running research goes on while another tab is open.
                Offstage(
                  offstage: _index != 0,
                  child: TickerMode(
                    enabled: _index == 0,
                    child: KaninchenbauScreen(
                      key: ValueKey(_run),
                      initialTopic: _topic,
                      embedded: true,
                    ),
                  ),
                ),
                if (_seen.contains(1))
                  Offstage(
                    offstage: _index != 1,
                    child: TickerMode(
                      enabled: _index == 1,
                      child: _HistoryTab(onReplay: _replay),
                    ),
                  ),
                if (_seen.contains(2))
                  Offstage(
                    offstage: _index != 2,
                    child: TickerMode(
                      enabled: _index == 2,
                      // Not const: new searches have to show up here.
                      // ignore: prefer_const_constructors
                      child: _StatsTab(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTab extends StatefulWidget {
  const _HistoryTab({required this.onReplay});

  final ValueChanged<String> onReplay;

  @override
  State<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<_HistoryTab> with _SafeSetState {
  String _filter = '';
  bool _oldestFirst = false;

  Future<void> _delete(SearchHistoryEntry e) async {
    await SearchHistoryService.deleteEntry(e.id);
    _safeSetState(() {});
  }

  Future<void> _clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: const Text('Verlauf löschen'),
        content: const Text('Wirklich alle Themen aus dem Verlauf löschen?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await SearchHistoryService.clearAllHistory();
    _safeSetState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(WBWorld.materie).primary;
    var rows = SearchHistoryService.searchHistory(_filter);
    if (_oldestFirst) rows = rows.reversed.toList();
    if (SearchHistoryService.getHistoryCount() == 0) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Noch keine Themen. Alles, was du recherchierst, steht dann hier.',
            textAlign: TextAlign.center,
            style: _note,
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      children: [
        TextField(
          style: _body,
          decoration: const InputDecoration(
            hintText: 'Verlauf durchsuchen',
            prefixIcon: Icon(Icons.search, color: Colors.white60),
          ),
          onChanged: (v) => setState(() => _filter = v),
        ),
        Row(
          children: [
            TextButton(
              onPressed: () => setState(() => _oldestFirst = !_oldestFirst),
              child: Text(
                _oldestFirst ? 'Älteste zuerst' : 'Neueste zuerst',
                style: TextStyle(color: accent, fontSize: 14),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: _clear,
              child: Text(
                'Alles löschen',
                style: TextStyle(color: accent, fontSize: 14),
              ),
            ),
          ],
        ),
        if (rows.isEmpty) const Text('Kein Thema gefunden.', style: _note),
        for (final e in rows)
          ListTile(
            key: ValueKey(e.id),
            contentPadding: EdgeInsets.zero,
            title: Text(e.query, style: _body),
            subtitle: Text(_day(e.timestamp), style: _note),
            trailing: IconButton(
              tooltip: 'Aus dem Verlauf löschen',
              icon: const Icon(Icons.close, color: Colors.white60, size: 20),
              onPressed: () => _delete(e),
            ),
            onTap: () => widget.onReplay(e.query),
          ),
      ],
    );
  }
}

class _StatsTab extends StatefulWidget {
  const _StatsTab();

  @override
  State<_StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<_StatsTab> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(WBWorld.materie).primary;
    final topics = SearchHistoryService.getAllHistory();
    final times = [for (final e in topics) ...SearchHistoryService.timesOf(e)]
      ..sort();
    if (times.isEmpty) {
      return const Center(
        child: Text('Noch keine Recherche gestartet.', style: _note),
      );
    }
    final now = DateTime.now();
    final days = [
      for (var i = _days - 1; i >= 0; i--)
        DateTime(now.year, now.month, now.day - i),
    ];
    final counts = [
      for (final d in days)
        times.where((t) => DateUtils.isSameDay(t, d)).length,
    ];
    final most = counts.reduce((a, b) => a > b ? a : b);
    final top = SearchHistoryService.getMostSearchedQueries(limit: 5);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        WBPanel(
          world: WBWorld.materie,
          child: Text(
            '${times.length} Recherchen zu ${topics.length} Themen '
            'seit dem ${_day(times.first)}',
            style: _body,
          ),
        ),
        const SizedBox(height: 28),
        const Text('Recherchen pro Tag', style: _title),
        WBTabs(
          world: WBWorld.materie,
          labels: const ['7 Tage', '30 Tage'],
          selected: _days == 7 ? 0 : 1,
          onSelected: (i) => setState(() => _days = i == 0 ? 7 : 30),
        ),
        const SizedBox(height: 16),
        if (most == 0)
          const Text('In dieser Zeit keine Recherche.', style: _note)
        else ...[
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < counts.length; i++)
                  Expanded(
                    child: Tooltip(
                      message: '${_day(days[i])}: ${counts[i]}',
                      child: Container(
                        height: 3 + 137 * counts[i] / most,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: counts[i] == 0 ? Colors.white12 : accent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_day(days.first), style: _note),
              Text('höchstens $most am Tag', style: _note),
              const Text('heute', style: _note),
            ],
          ),
        ],
        const SizedBox(height: 28),
        const Text('Deine häufigsten Themen', style: _title),
        const SizedBox(height: 8),
        for (final q in top)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(q, style: _body),
          ),
      ],
    );
  }
}
