// Learning path of Vorhang and Ursprung, and the lessons about one's own
// shadow in Energie: progress, next module, branches.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/lektion_fortschritt.dart';
import '../../services/unified_profile_service.dart';
import '../../services/ursprung_service.dart';
import '../../services/vorhang_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/lektion/lektion_sperre.dart';
import '../../widgets/vorhang_lektionen.dart';
import '../../widgets/wb_section_header.dart';
import '../ursprung/ursprung_lesson_screen.dart';
import '../ursprung/ursprung_modules_screen.dart';
import '../vorhang/vorhang_lesson_screen.dart';
import 'abschluss_pruefung_screen.dart';

class _Branch {
  const _Branch(this.id, this.title, this.icon);

  final String id;
  final String title;
  final IconData icon;
}

const _ursprung = [
  _Branch('gateway_foundation', 'Grundlagen des Gateway',
      Icons.door_sliding_outlined),
  _Branch('focus_levels', 'Fokus-Stufen', Icons.psychology_outlined),
  _Branch('energy_tools', 'Energiewerkzeuge', Icons.bolt_outlined),
  _Branch('patterning_manifestation', 'Muster und Manifestation',
      Icons.auto_awesome_outlined),
  _Branch('remote_viewing', 'Fernwahrnehmung', Icons.visibility_outlined),
  _Branch('kosmologie_und_astrophysik', 'Das Weltall', Icons.public),
];

typedef WorldModule = Map<String, dynamic>;

String moduleCode(WorldModule m) => '${m['module_code'] ?? ''}';
String moduleTitle(WorldModule m) => '${m['title'] ?? ''}';

/// Modules of a world with the progress of the person.
class WorldModules {
  WorldModules._(this.world, this._byBranch, this.total, this.completed);

  final WBWorld world;
  final Map<String, List<WorldModule>> _byBranch;
  final int total;
  final int completed;

  /// From prepared lessons per area, for previews and tests.
  factory WorldModules.von(
      WBWorld world, Map<String, List<WorldModule>> bereiche) {
    final alle = bereiche.values.expand((l) => l);
    return WorldModules._(
      world,
      bereiche,
      alle.length,
      alle.where((m) => m['is_completed'] == true).length,
    );
  }

  static Future<WorldModules> load(WBWorld world) async {
    LektionFortschritt.instance.nachsenden().ignore();
    final userId = Supabase.instance.client.auth.currentUser?.id ??
        UnifiedProfileService.instance.userId;
    final data = world == WBWorld.ursprung
        ? await UrsprungService.fetchModules(userId: userId)
        : await VorhangService.fetchModules(userId: userId);
    final raw = (data['branches'] as Map?) ?? const {};
    return WorldModules.von(world, {
      for (final id in world == WBWorld.ursprung
          ? _ursprung.map((b) => b.id)
          : _bereiche(world).map((b) => b.id))
        id: [
          for (final m in (raw[id] as List?) ?? const [])
            if (m is Map) m.cast<String, dynamic>(),
        ],
    });
  }

  Iterable<WorldModule> get _all => _byBranch.values.expand((l) => l);

  /// First open module that is not done yet.
  WorldModule? get next {
    for (final m in _all) {
      if (m['is_unlocked'] == true && m['is_completed'] != true) return m;
    }
    return null;
  }

  /// Area of the next module.
  String? get nextBranch {
    final code = next == null ? null : moduleCode(next!);
    for (final e in _byBranch.entries) {
      if (e.value.any((m) => moduleCode(m) == code)) return e.key;
    }
    return null;
  }

  static String _fertigAm(WorldModule m) {
    final p = m['progress'];
    return p is Map ? '${p['completed_at'] ?? ''}' : '';
  }

  List<WorldModule> get lastCompleted {
    final done = _all.where((m) => m['is_completed'] == true).toList()
      ..sort((a, b) => _fertigAm(b).compareTo(_fertigAm(a)));
    return done.take(3).toList();
  }
}

List<VorhangBereich> _bereiche(WBWorld world) =>
    world == WBWorld.energie ? schattenBereiche : vorhangBereiche;

Widget worldLesson(WBWorld world, String code) => world == WBWorld.ursprung
    ? UrsprungLessonScreen(moduleCode: code)
    : VorhangLessonScreen(moduleCode: code);

class WorldLearnScreen extends StatefulWidget {
  const WorldLearnScreen(
      {super.key, required this.world, this.footer, this.laden});

  /// Vorhang or Ursprung, or Energie for the lessons about the shadow.
  final WBWorld world;
  final Widget? footer;

  /// Only set in tests.
  final Future<WorldModules> Function(WBWorld)? laden;

  @override
  State<WorldLearnScreen> createState() => _WorldLearnScreenState();
}

class _WorldLearnScreenState extends State<WorldLearnScreen> {
  WorldModules? _modules;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final modules = await (widget.laden ?? WorldModules.load)(widget.world);
      if (mounted) {
        setState(() {
          _modules = modules;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _go(Widget screen) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (mounted) await _load();
  }

  void _openAll() => _go(const UrsprungModulesScreen());

  void _openLesson(WorldModule m) =>
      _go(worldLesson(widget.world, moduleCode(m)));

  @override
  Widget build(BuildContext context) {
    final modules = _modules;
    return WBSubPage(
      world: widget.world,
      title: widget.world == WBWorld.energie ? 'Schattenarbeit' : 'Lernen',
      onRefresh: _load,
      children: [
        if (modules != null)
          ..._content(modules)
        else if (_failed)
          WBPanel(
            world: widget.world,
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Die Module konnten nicht geladen werden.',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
                TextButton(onPressed: _load, child: const Text('Noch einmal')),
              ],
            ),
          )
        else
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 60),
            child: WBListLoading(),
          ),
        if (widget.footer != null) ...[
          const SizedBox(height: 32),
          widget.footer!,
        ],
      ],
    );
  }

  List<Widget> _content(WorldModules modules) {
    final accent = context.wb.palette(widget.world).primary;
    final next = modules.next;
    final done = modules.lastCompleted;
    return [
      if (modules.total > 0) ...[
        Text(
          modules.completed == modules.total
              ? 'Alle ${modules.total} Module geschafft'
              : '${modules.completed} von ${modules.total} Modulen geschafft',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: modules.completed / modules.total,
            minHeight: 5,
            color: accent,
            backgroundColor: const Color(0x1FFFFFFF),
          ),
        ),
        const SizedBox(height: 24),
      ],
      if (next != null) ...[
        WBPanel(
          world: widget.world,
          onTap: () => _openLesson(next),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      next['is_boss_module'] == true
                          ? 'Nächstes Modul, Abschluss des Bereichs'
                          : 'Nächstes Modul',
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      moduleTitle(next),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if ('${next['subtitle'] ?? ''}'.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${next['subtitle']}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      '${(next['xp_reward'] as num?)?.toInt() ?? 50} Punkte',
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.play_circle_outline_rounded, color: accent, size: 36),
            ],
          ),
        ),
        const SizedBox(height: 28),
      ],
      if (widget.world == WBWorld.ursprung)
        for (final b in _ursprung) ...[
          WbSectionHeader(label: b.title),
          for (final m in modules._byBranch[b.id] ?? const <WorldModule>[])
            WBLinkRow(
              accent: accent,
              link: WBTodayLink(
                icon: m['is_completed'] == true
                    ? Icons.check_circle_outline_rounded
                    : lektionGesperrt(m)
                        ? Icons.lock_outline_rounded
                        : b.icon,
                label: moduleTitle(m),
                sub: m['is_completed'] == true
                    ? 'Geschafft, noch einmal ansehen'
                    : lektionGesperrt(m)
                        ? sperrZeile(m, modules._all)
                        : '${m['subtitle'] ?? ''}'.isNotEmpty
                            ? '${m['subtitle']}'
                            : 'Öffnen',
                onTap: () => lektionGesperrt(m)
                    ? zeigeLektionSperre(context,
                        m: m, alle: modules._all, oeffnen: _openLesson)
                    : _openLesson(m),
              ),
            ),
          if ((modules._byBranch[b.id] ?? const []).isNotEmpty) ...[
            const SizedBox(height: 8),
            AbschlussKarte.fuer(
              world: WBWorld.ursprung,
              branch: b.id,
              titel: b.title,
              module: modules._byBranch[b.id]!,
              oeffnen: _openLesson,
            ),
          ],
          const SizedBox(height: 20),
        ]
      else
        VorhangLektionen(
          lektionen: modules._byBranch,
          oeffnen: _openLesson,
          offen: modules.nextBranch,
          bereiche: _bereiche(widget.world),
          world: widget.world,
        ),
      if (widget.world == WBWorld.ursprung) ...[
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _openAll,
          child: const Text('Alle Lektionen mit Fortschritt'),
        ),
      ],
      if (done.isNotEmpty) ...[
        const SizedBox(height: 28),
        const WbSectionHeader(label: 'Zuletzt geschafft'),
        for (final m in done)
          WBLinkRow(
            accent: accent,
            link: WBTodayLink(
              icon: Icons.check_rounded,
              label: moduleTitle(m),
              sub: 'Noch einmal ansehen',
              onTap: () => _openLesson(m),
            ),
          ),
      ],
    ];
  }
}
