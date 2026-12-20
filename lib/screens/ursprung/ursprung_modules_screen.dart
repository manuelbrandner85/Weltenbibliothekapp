import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/utils/wb_error_text.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../widgets/animations/wb_tap_scale.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/new_unlock_tracker.dart';
import '../../services/unified_profile_service.dart';
import '../../services/ursprung_service.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../shared/abschluss_pruefung_screen.dart';
import '../../widgets/lektion/lektion_sperre.dart';
import '../../widgets/responsive_web_container.dart';
import 'ursprung_lesson_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

/// 🌀 URSPRUNG Modules Screen
///
/// Zeigt alle Ursprung-Lektionen gruppiert in 6 Bereiche.
///
/// Jede Branche ist eine ExpansionTile mit:
/// - Branch-Icon + Titel + Fortschrittsbalken
/// - 5 ListTiles (eine pro Modul) mit Status-Icon
///   ✅ completed | 🔓 available | 🔒 locked
/// Tap auf freigeschaltetes Modul → UrsprungLessonScreen.
class UrsprungModulesScreen extends StatefulWidget {
  const UrsprungModulesScreen({super.key});

  @override
  State<UrsprungModulesScreen> createState() => _UrsprungModulesScreenState();
}

class _UrsprungModulesScreenState extends State<UrsprungModulesScreen> {
  // Ursprung-Akzent: Cyan/Teal (matching world_color)
  static const _gold = Color(0xFF24FFCB);
  static const _goldDim = Color(0xFF008B72);
  static const _bgBlack = Color(0xFF090705);
  static const _surface = Color(0xFF16110D);

  bool _loading = true;
  String? _error;
  Map<String, List<Map<String, dynamic>>> _branches = {};
  int _totalCount = 0;
  int _completedCount = 0;

  // V1-Pattern: Modul-Suche
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  // 2026-06-07: 200ms Debounce -- bei 25+ Modulen filterte jeder Tastendruck
  // sofort und liess die UI laggy wirken. Jetzt erst nach kurzer Pause.
  Timer? _searchDebounce;

  // A3: neu freigeschaltete Module (seit letztem Besuch)
  Set<String> _newModuleCodes = {};

  // Branch-Code → Icon. Codes wie in der DB (snake_case).
  static const Map<String, IconData> _branchIcons = {
    'gateway_foundation': Icons.foundation,
    'focus_levels': Icons.tune,
    'energy_tools': Icons.bolt,
    'patterning_manifestation': Icons.auto_fix_high,
    'remote_viewing': Icons.remove_red_eye,
    'kosmologie_und_astrophysik': Icons.public,
  };

  // Lesbare Anzeige-Titel pro Branch-Code.
  static const Map<String, String> _branchTitles = {
    'gateway_foundation': 'Grundlagen des Gateway',
    'focus_levels': 'Fokus-Stufen',
    'energy_tools': 'Energiewerkzeuge',
    'patterning_manifestation': 'Muster und Manifestation',
    'remote_viewing': 'Fernwahrnehmung',
    'kosmologie_und_astrophysik': 'Das Weltall',
  };

  // Reihenfolge auf der Seite.
  static const List<String> _branchOrder = [
    'gateway_foundation',
    'focus_levels',
    'energy_tools',
    'patterning_manifestation',
    'remote_viewing',
    'kosmologie_und_astrophysik',
  ];

  @override
  void initState() {
    super.initState();
    _fetchModules();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  /// All lessons in the order shown.
  Iterable<Map<String, dynamic>> get _alle =>
      _branchOrder.expand((b) => _branches[b] ?? const []);

  List<Map<String, dynamic>> _searchResults() {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final results = <Map<String, dynamic>>[];
    for (final branch in _branchOrder) {
      for (final m in _branches[branch] ?? const []) {
        final title = (m['title'] as String?)?.toLowerCase() ?? '';
        final code = (m['module_code'] as String?)?.toLowerCase() ?? '';
        final sub = (m['subtitle'] as String?)?.toLowerCase() ?? '';
        if (title.contains(q) || code.contains(q) || sub.contains(q)) {
          results.add(m);
        }
      }
    }
    return results;
  }

  Map<String, dynamic>? _nextModule() {
    for (final branch in _branchOrder) {
      for (final m in _branches[branch] ?? const []) {
        final completed = m['is_completed'] == true;
        final unlocked = m['is_unlocked'] == true;
        if (unlocked && !completed) return m;
      }
    }
    return null;
  }

  Future<void> _fetchModules() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Fall back to UnifiedProfileService.userId when no Supabase Auth
      // session exists (InvisibleAuth users) -- otherwise admin module
      // overrides never load for app-only profiles.
      final user = Supabase.instance.client.auth.currentUser;
      final userId = user?.id ?? UnifiedProfileService.instance.userId;
      // Direct-Supabase Pfad (Worker-Bypass) — funktioniert auch bei
      // Cloudflare-Worker-Quota-Outage.
      final data = await UrsprungService.fetchModules(userId: userId);
      final rawBranches = (data['branches'] as Map?) ?? {};
      final mapped = <String, List<Map<String, dynamic>>>{};
      for (final b in _branchOrder) {
        final list = (rawBranches[b] as List?) ?? const [];
        mapped[b] = list
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      }
      if (!mounted) return;
      setState(() {
        _branches = mapped;
        _totalCount = (data['total'] as num?)?.toInt() ?? 0;
        _completedCount = (data['completed'] as num?)?.toInt() ?? 0;
        _loading = false;
      });
      await _detectNewUnlocks(mapped);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = wbErrorText(e);
        _loading = false;
      });
    }
  }

  /// A3: neu freigeschaltete, nicht abgeschlossene Module erkennen.
  Future<void> _detectNewUnlocks(
      Map<String, List<Map<String, dynamic>>> mapped) async {
    final unlockedCodes = <String>[];
    for (final list in mapped.values) {
      for (final m in list) {
        if (m['is_unlocked'] == true && m['is_completed'] != true) {
          final code = m['module_code'] as String?;
          if (code != null) unlockedCodes.add(code);
        }
      }
    }
    final fresh = <String>{};
    final bekannt = await NewUnlockTracker.instance.hatStand('ursprung');
    for (final code in bekannt ? unlockedCodes : const <String>[]) {
      if (await NewUnlockTracker.instance.isNew('ursprung', code)) {
        fresh.add(code);
      }
    }
    await NewUnlockTracker.instance.markSeen('ursprung', unlockedCodes);
    if (mounted && fresh.isNotEmpty) {
      setState(() => _newModuleCodes = fresh);
      // B1: Sofort-Feedback -- zeigt welche Module gerade freigeschaltet wurden.
      final titles = <String>[];
      for (final list in mapped.values) {
        for (final m in list) {
          if (fresh.contains(m['module_code'])) {
            titles.add(
                (m['title'] as String?) ?? (m['module_code'] as String? ?? ''));
          }
        }
      }
      if (titles.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Neu freigeschaltet: ${titles.join(', ')}'),
          backgroundColor: meldungErfolg,
          duration: const Duration(seconds: 4),
        ));
      }
    }
  }

  void _openLesson(Map<String, dynamic> module) {
    final code = module['module_code'] as String?;
    if (code == null) return;
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => UrsprungLessonScreen(moduleCode: code),
          ),
        )
        .then((_) => _fetchModules());
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.ursprung,
      extendBodyBehindAppBar: true,
      backgroundColor: _bgBlack,
      appBar: WBGlassAppBar(
        world: WBWorld.ursprung,
        title: 'Alle Lektionen',
        leading: IconButton(
          tooltip: 'Zurück',
          icon: const Icon(Icons.arrow_back, color: _gold),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: _gold),
            tooltip: 'Neu laden',
            onPressed: _fetchModules,
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const WBLoading(world: WBWorld.ursprung)
            : _error != null
                ? _buildError()
                : _buildContent(),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline,
                color: _gold.withValues(alpha: 0.6), size: 48),
            const SizedBox(height: 16),
            Text(
              'Module konnten nicht geladen werden',
              style: TextStyle(
                color: _gold,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _fetchModules,
              icon: const Icon(Icons.refresh, color: _gold),
              label: const Text('Erneut versuchen',
                  style: TextStyle(color: _gold)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: _gold.withValues(alpha: 0.4)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    final percent = _totalCount > 0 ? _completedCount / _totalCount : 0.0;
    final next = _nextModule();
    final results = _searchResults();
    // Responsive: bound the reading column on tablet/desktop so module tiles
    // stay readable instead of stretching edge-to-edge (phones unchanged).
    return ResponsiveWebContainer(
      variant: WebContainerVariant.compact,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 100, 16, 32),
        children: [
          // Overall progress card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.ursprung,
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _surface,
                  _gold.withValues(alpha: 0.08),
                  _bgBlack,
                ],
              ),
              border: Border.all(color: _gold.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_stories, color: _gold, size: 22),
                    const SizedBox(width: 10),
                    const Text(
                      'Gesamtfortschritt',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0,
                        color: _gold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$_completedCount / $_totalCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 8,
                    backgroundColor: _gold.withValues(alpha: 0.1),
                    valueColor: const AlwaysStoppedAnimation(_gold),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${(percent * 100).round()}% geschafft',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
                if (next != null) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _openLesson(next),
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: Text(
                        'Weitermachen: ${next['title'] ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: _bgBlack,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: WBSlabShape(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Modul-Suche
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: Colors.white),
            onChanged: (v) {
              // 200ms Debounce: Filter setzt erst wenn der User kurz pausiert.
              _searchDebounce?.cancel();
              _searchDebounce = Timer(const Duration(milliseconds: 200), () {
                if (mounted) setState(() => _searchQuery = v);
              });
            },
            decoration: InputDecoration(
              hintText: 'Modul suchen (Code oder Stichwort)',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              prefixIcon:
                  Icon(Icons.search, color: _gold.withValues(alpha: 0.7)),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Schließen',
                      icon: Icon(Icons.close,
                          color: _gold.withValues(alpha: 0.7)),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.04),
              border: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _gold.withValues(alpha: 0.2)),
              ),
              enabledBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _gold.withValues(alpha: 0.2)),
              ),
              focusedBorder: WBInsetBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _gold.withValues(alpha: 0.6)),
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (_searchQuery.trim().isNotEmpty) ...[
            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    'Kein Modul gefunden für "$_searchQuery"',
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                  ),
                ),
              )
            else
              ...results.map(_buildModuleTile),
          ] else
            // 5 Branches
            for (final branchName in _branchOrder)
              _buildBranchTile(branchName, _branches[branchName] ?? const []),
        ],
      ),
    );
  }

  Widget _buildBranchTile(
      String branchName, List<Map<String, dynamic>> modules) {
    final icon = _branchIcons[branchName] ?? Icons.folder;
    final completed = modules.where((m) => m['is_completed'] == true).length;
    final total = modules.length;
    final percent = total > 0 ? completed / total : 0.0;
    final allDone = total > 0 && completed == total;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        borderRadius: BorderRadius.circular(14),
        color: _surface.withValues(alpha: 0.55),
        border: Border.all(
          color: allDone
              ? _gold.withValues(alpha: 0.5)
              : _gold.withValues(alpha: 0.18),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          unselectedWidgetColor: _gold,
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: _gold),
        ),
        child: ExpansionTile(
          // Alle Branches per Default offen — sonst sieht der User nur Header
          // mit Zähler und glaubt, die Lektionen fehlen.
          initiallyExpanded: true,
          maintainState: true,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          iconColor: _gold,
          collapsedIconColor: _gold,
          leading: Container(
            width: 44,
            height: 44,
            decoration: WBCoinDecoration(_gold),
            child: Icon(icon, color: WBCoinDecoration.ink, size: 22),
          ),
          title: Text(
            _branchTitles[branchName] ?? branchName,
            style: const TextStyle(
              color: _gold,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              letterSpacing: 0.5,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: percent,
                          minHeight: 5,
                          backgroundColor: _gold.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation(
                            allDone ? _gold : _goldDim,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$completed/$total',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          children: [
            // Statt eigener BranchPath-Widget (gibt's für Ursprung noch nicht):
            // schlichte vertikale Liste der Modul-Tiles.
            for (final m in modules) _buildModuleTile(m),
            // Final test: open once every lesson of the branch is done.
            if (total > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
                child: AbschlussKarte.fuer(
                  world: WBWorld.ursprung,
                  branch: branchName,
                  titel: _branchTitles[branchName] ?? branchName,
                  module: modules,
                  oeffnen: _openLesson,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildModuleTile(Map<String, dynamic> module) {
    final isCompleted = module['is_completed'] == true;
    final isUnlocked = module['is_unlocked'] == true;
    final isBoss = module['is_boss_module'] == true;
    final title = (module['title'] as String?) ?? '?';
    final subtitle = (module['subtitle'] as String?) ?? '';
    final code = (module['module_code'] as String?) ?? '';
    final xp = (module['xp_reward'] as num?)?.toInt() ?? 50;

    IconData statusIcon;
    Color statusColor;
    String statusLabel;
    if (isCompleted) {
      statusIcon = Icons.check_circle;
      statusColor = const Color(0xFF4CAF50);
      statusLabel = 'Abgeschlossen';
    } else if (isUnlocked) {
      statusIcon = Icons.lock_open;
      statusColor = _gold;
      statusLabel = 'Verfügbar';
    } else {
      statusIcon = Icons.lock;
      statusColor = Colors.white.withValues(alpha: 0.65);
      statusLabel = sperrZeile(module, _alle);
    }

    // WbTapScale: Scale-on-Press + Haptik. A closed lesson says what is missing.
    return WbTapScale(
      onTap: () => isUnlocked || isCompleted
          ? _openLesson(module)
          : zeigeLektionSperre(context,
              m: module, alle: _alle, oeffnen: _openLesson),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.ursprung,
          borderRadius: BorderRadius.circular(10),
          color:
              isCompleted ? _gold.withValues(alpha: 0.06) : Colors.transparent,
          border: Border.all(
            color: isBoss
                ? _gold.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.05),
            width: isBoss ? 1.2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(statusIcon, color: statusColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isBoss) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: WBBoxDecoration(
                            world: WBWorld.ursprung,
                            gradient: LinearGradient(colors: [
                              _gold,
                              _gold.withValues(alpha: 0.7),
                            ]),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Abschluss',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                      ],
                      // A3: NEU-Badge fuer frisch freigeschaltete Module
                      if (_newModuleCodes.contains(code)) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: WBBoxDecoration(
                            world: WBWorld.ursprung,
                            color: const Color(0xFF00E9BB),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Neu',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        '$xp Punkte',
                        style: TextStyle(
                          color: _gold.withValues(alpha: 0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: TextStyle(
                      color: isUnlocked || isCompleted
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.6),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            if (isUnlocked || isCompleted)
              Icon(Icons.chevron_right,
                  color: _gold.withValues(alpha: 0.6), size: 20),
          ],
        ),
      ),
    );
  }
}
