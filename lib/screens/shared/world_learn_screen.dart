// Learning path of Vorhang and Ursprung: progress, next module, branches.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/unified_profile_service.dart';
import '../../services/ursprung_service.dart';
import '../../services/vorhang_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wb_section_header.dart';
import '../ursprung/ursprung_lesson_screen.dart';
import '../ursprung/ursprung_modules_screen.dart';
import '../vorhang/vorhang_lesson_screen.dart';
import '../vorhang/vorhang_modules_screen.dart';

class _Branch {
  const _Branch(this.id, this.title, this.icon);

  final String id;
  final String title;
  final IconData icon;
}

const _vorhang = [
  _Branch('Machtpsychologie', 'Machtpsychologie', Icons.psychology_outlined),
  _Branch(
      'Manipulationserkennung', 'Manipulation erkennen', Icons.shield_outlined),
  _Branch('Verhandlung & Überzeugung', 'Verhandlung und Überzeugung',
      Icons.handshake_outlined),
  _Branch('Körpersprache & Nonverbales', 'Körpersprache',
      Icons.accessibility_new_rounded),
  _Branch('Strategisches Denken', 'Strategisches Denken', Icons.military_tech),
  _Branch('Schattenarbeit', 'Schattenarbeit', Icons.dark_mode_outlined),
];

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

  static Future<WorldModules> load(WBWorld world) async {
    final userId = Supabase.instance.client.auth.currentUser?.id ??
        UnifiedProfileService.instance.userId;
    final data = world == WBWorld.vorhang
        ? await VorhangService.fetchModules(userId: userId)
        : await UrsprungService.fetchModules(userId: userId);
    final raw = (data['branches'] as Map?) ?? const {};
    return WorldModules._(
      world,
      {
        for (final b in world == WBWorld.vorhang ? _vorhang : _ursprung)
          b.id: [
            for (final m in (raw[b.id] as List?) ?? const [])
              if (m is Map) m.cast<String, dynamic>(),
          ],
      },
      (data['total'] as num?)?.toInt() ?? 0,
      (data['completed'] as num?)?.toInt() ?? 0,
    );
  }

  Iterable<WorldModule> get _all => _byBranch.values.expand((l) => l);

  /// First open module that is not done yet.
  WorldModule? get next {
    for (final m in _all) {
      if (m['is_unlocked'] == true && m['is_completed'] != true) return m;
    }
    return null;
  }

  List<WorldModule> get lastCompleted {
    final done = _all.where((m) => m['is_completed'] == true).toList()
      ..sort((a, b) => moduleCode(b).compareTo(moduleCode(a)));
    return done.take(3).toList();
  }
}

Widget worldLesson(WBWorld world, String code) => world == WBWorld.vorhang
    ? VorhangLessonScreen(moduleCode: code)
    : UrsprungLessonScreen(moduleCode: code);

class WorldLearnScreen extends StatefulWidget {
  const WorldLearnScreen({super.key, required this.world, this.footer});

  /// Vorhang or Ursprung.
  final WBWorld world;
  final Widget? footer;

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
      final modules = await WorldModules.load(widget.world);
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

  void _openAll() => _go(
        widget.world == WBWorld.vorhang
            ? const VorhangModulesScreen()
            : const UrsprungModulesScreen(),
      );

  void _openLesson(WorldModule m) =>
      _go(worldLesson(widget.world, moduleCode(m)));

  @override
  Widget build(BuildContext context) {
    final modules = _modules;
    return WBSubPage(
      world: widget.world,
      title: 'Lernen',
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
            child: Center(child: CircularProgressIndicator()),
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
                          ? 'Nächstes Modul, Abschluss des Zweigs'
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
                    : m['is_unlocked'] == false
                        ? Icons.lock_outline_rounded
                        : b.icon,
                label: moduleTitle(m),
                sub: m['is_completed'] == true
                    ? 'Geschafft, noch einmal ansehen'
                    : '${m['subtitle'] ?? ''}'.isNotEmpty
                        ? '${m['subtitle']}'
                        : 'Öffnen',
                onTap: () {
                  if (m['is_unlocked'] != false) _openLesson(m);
                },
              ),
            ),
          const SizedBox(height: 20),
        ]
      else ...[
        const WbSectionHeader(label: 'Zweige'),
        for (final b in _vorhang)
          WBLinkRow(
            accent: accent,
            link: WBTodayLink(
              icon: b.icon,
              label: b.title,
              sub: _count(modules._byBranch[b.id] ?? const []),
              onTap: _openAll,
            ),
          ),
      ],
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _openAll,
        child: Text(widget.world == WBWorld.ursprung
            ? 'Als Lernpfad ansehen'
            : 'Alle Module ansehen'),
      ),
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

  String _count(List<WorldModule> list) {
    final done = list.where((m) => m['is_completed'] == true).length;
    return '$done von ${list.length} Modulen';
  }
}
