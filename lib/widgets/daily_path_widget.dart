// The day: weather, a thought, three small exercises and the mood.

import 'package:flutter/material.dart';

import '../services/ambient_service.dart';
import 'wb/wb_box_decoration.dart';
import 'wb/wb_panel.dart';
import 'wb_section_header.dart';
import 'world_switcher_pill.dart';

const _worldNames = {
  'materie': 'Materie',
  'energie': 'Energie',
  'vorhang': 'Vorhang',
  'ursprung': 'Ursprung',
};

/// The server still uses two older names.
String _worldId(String raw) => switch (raw.toLowerCase()) {
      'noir' => 'vorhang',
      'genesis' => 'ursprung',
      final w => w,
    };

IconData dailyWeatherIcon(String? condition) {
  final c = (condition ?? '').toLowerCase();
  bool has(List<String> words) => words.any(c.contains);
  if (has(['gewitter', 'thunder'])) return Icons.thunderstorm_outlined;
  if (has(['schnee', 'snow', 'graupel'])) return Icons.ac_unit_rounded;
  if (has(['regen', 'rain', 'niesel', 'drizzle', 'schauer', 'shower'])) {
    return Icons.water_drop_outlined;
  }
  if (has(['nebel', 'fog', 'mist', 'dunst'])) return Icons.foggy;
  if (has(['wolk', 'cloud', 'bedeckt', 'overcast'])) {
    return Icons.cloud_outlined;
  }
  if (has(['klar', 'clear', 'sonn', 'sun', 'heiter'])) {
    return Icons.wb_sunny_outlined;
  }
  return Icons.thermostat_outlined;
}

/// Meant for a page opened from the start page of [world].
class DailyPathWidget extends StatefulWidget {
  const DailyPathWidget({super.key, required this.world});

  final WBWorld world;

  @override
  State<DailyPathWidget> createState() => _DailyPathWidgetState();
}

class _DailyPathWidgetState extends State<DailyPathWidget> {
  DailyPath? _path;
  bool _loading = true;
  String _mood = 'neutral';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool force = false}) async {
    final mood = await AmbientService.instance.getMood();
    final path =
        await AmbientService.instance.loadDailyPath(forceRefresh: force);
    if (!mounted) return;
    setState(() {
      _path = path;
      _mood = mood;
      _loading = false;
    });
  }

  Future<void> _open(Activity a) async {
    final target = _worldId(a.world);
    final other =
        target != widget.world.name && _worldNames.containsKey(target);
    final page = Navigator.of(context);
    final change = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF15161A),
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                a.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${a.durationMin} Minuten',
                style: const TextStyle(color: Colors.white60, fontSize: 14),
              ),
              const SizedBox(height: 14),
              Text(
                a.description,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              if (other) ...[
                const SizedBox(height: 20),
                OutlinedButton(
                  onPressed: () => Navigator.pop(sheet, true),
                  child: Text('Zur Welt ${_worldNames[target]}'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (change != true || !mounted) return;
    // Back to the world itself, then on to the other one.
    page.pop();
    WorldSwitcherPill.open(page, from: widget.world.name, to: target);
  }

  @override
  Widget build(BuildContext context) {
    final p = _path;
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (p == null) {
      return WBPanel(
        world: widget.world,
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Dein Tag konnte nicht geladen werden.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
            TextButton(
              onPressed: () => _load(force: true),
              child: const Text('Noch einmal'),
            ),
          ],
        ),
      );
    }

    final accent = context.wb.palette(widget.world).primary;
    final ctx = p.context;
    final weather = ctx['weather'] is Map
        ? Map<String, dynamic>.from(ctx['weather'] as Map)
        : <String, dynamic>{};
    final temp = num.tryParse('${weather['temp'] ?? weather['temperature']}');
    final condition = weather['condition']?.toString() ?? '';
    final line = [
      '${weather['city'] ?? ctx['city'] ?? ''}',
      if (temp != null) '${temp.round()} °C',
      condition,
    ].where((t) => t.isNotEmpty).join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (line.isNotEmpty || p.dailyInsight.isNotEmpty)
          WBPanel(
            world: widget.world,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (line.isNotEmpty)
                  Row(
                    children: [
                      Icon(
                        dailyWeatherIcon(condition),
                        color: Colors.white60,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          line,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (line.isNotEmpty && p.dailyInsight.isNotEmpty)
                  const SizedBox(height: 12),
                if (p.dailyInsight.isNotEmpty)
                  Text(
                    p.dailyInsight,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.45,
                    ),
                  ),
              ],
            ),
          ),
        if (p.activities.isNotEmpty) ...[
          const SizedBox(height: 28),
          const WbSectionHeader(label: 'Kleine Übungen'),
          for (final a in p.activities)
            InkWell(
              onTap: () => _open(a),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            a.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${a.durationMin} min',
                      style: TextStyle(color: accent, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: 28),
        const WbSectionHeader(label: 'Wie geht es dir gerade?'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in const {
              'sleepy': 'Müde',
              'neutral': 'Ruhig',
              'focused': 'Gesammelt',
              'energetic': 'Wach',
              'peak': 'Voller Kraft',
            }.entries)
              ChoiceChip(
                label: Text(m.value),
                selected: m.key == _mood,
                showCheckmark: false,
                side: BorderSide.none,
                backgroundColor: const Color(0xFF1C1D21),
                selectedColor: accent.withValues(alpha: 0.35),
                labelStyle: const TextStyle(color: Colors.white, fontSize: 14),
                onSelected: (_) async {
                  await AmbientService.instance.setMood(m.key);
                  if (mounted) setState(() => _mood = m.key);
                },
              ),
          ],
        ),
      ],
    );
  }
}
