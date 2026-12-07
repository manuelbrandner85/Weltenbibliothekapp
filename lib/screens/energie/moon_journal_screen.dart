import 'dart:math' as math;
import 'package:weltenbibliothek/services/moon_calculator.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui' as ui;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart'
    if (dart.library.html) '../../stubs/sqflite_stub.dart';
import 'package:path/path.dart' as p;

import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
// ──────────────────────────────────────────────────────────────
// Mondtagebuch – Weltenbibliothek Energie-Welt
// Cinema-Stil: Sternenhimmel + astronomisch korrekte Mondphasen
// ──────────────────────────────────────────────────────────────

class MoonJournalScreen extends StatefulWidget {
  const MoonJournalScreen({super.key});

  @override
  State<MoonJournalScreen> createState() => _MoonJournalScreenState();
}

class _MoonJournalScreenState extends State<MoonJournalScreen>
    with TickerProviderStateMixin {
  // ── Animation Controllers ──────────────────────────────────
  late final AnimationController _moonGlowCtrl;
  late final AnimationController _entryCtrl;

  // ── State ──────────────────────────────────────────────────
  final TextEditingController _noteController = TextEditingController();
  List<_MoonEntry> _entries = [];
  String _selectedMood = '';
  bool _isSaving = false;
  Database? _db;

  // ── Stimmungen ─────────────────────────────────────────────
  static const List<_Mood> _moods = [
    _Mood('😌', 'Ruhig'),
    _Mood('✨', 'Inspiriert'),
    _Mood('💫', 'Träumerisch'),
    _Mood('🌊', 'Emotional'),
    _Mood('🔥', 'Energetisch'),
    _Mood('🌑', 'Dunkel'),
    _Mood('🌟', 'Klar'),
  ];

  static const List<String> _prompts = [
    'Wie fühle ich mich heute?',
    'Was träume ich?',
    'Was lasse ich los?',
  ];

  // ── Farben ─────────────────────────────────────────────────
  static const Color _bgDark = Color(0xFF070608);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _accent = Color(0xFFA855F7);
  static const Color _accentLight = Color(0xFFB99FFF);
  static const Color _teal = Color(0xFF4ECDC4);

  @override
  void initState() {
    super.initState();

    _moonGlowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _initDb();
  }

  @override
  void dispose() {
    _moonGlowCtrl.dispose();
    _entryCtrl.dispose();
    _noteController.dispose();
    _db?.close();
    super.dispose();
  }

  // ── SQLite ─────────────────────────────────────────────────
  Future<void> _initDb() async {
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dbPath, 'moon_journal.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE moon_entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date_iso TEXT NOT NULL,
            note TEXT NOT NULL,
            mood TEXT,
            moon_phase_pct REAL,
            moon_phase_name TEXT
          )
        ''');
      },
    );
    await _loadEntries();
  }

  Future<void> _loadEntries() async {
    if (_db == null) return;
    final rows = await _db!.query(
      'moon_entries',
      orderBy: 'date_iso DESC',
      limit: 50,
    );
    if (mounted) {
      setState(() {
        _entries = rows.map(_MoonEntry.fromMap).toList();
      });
    }
  }

  Future<void> _saveEntry() async {
    final text = _noteController.text.trim();
    if (text.isEmpty) return;
    if (_db == null) return;

    setState(() => _isSaving = true);
    // ignore: unawaited_futures
    HapticFeedback.lightImpact();

    final now = DateTime.now();
    final phasePct = _getMoonPhaseProgress();
    final phaseName = _getMoonPhaseName(phasePct);

    final id = await _db!.insert('moon_entries', {
      'date_iso': now.toIso8601String(),
      'note': text,
      'mood': _selectedMood,
      'moon_phase_pct': phasePct,
      'moon_phase_name': phaseName,
    });

    final entry = _MoonEntry(
      id: id,
      date: now,
      note: text,
      mood: _selectedMood,
      moonPhasePct: phasePct,
      moonPhaseName: phaseName,
    );

    _noteController.clear();
    if (mounted) {
      setState(() {
        _entries.insert(0, entry);
        _selectedMood = '';
        _isSaving = false;
      });
    }
    // ignore: unawaited_futures
    _entryCtrl.forward(from: 0);
  }

  Future<void> _deleteEntry(int id) async {
    await _db?.delete('moon_entries', where: 'id = ?', whereArgs: [id]);
    if (mounted) {
      setState(() => _entries.removeWhere((e) => e.id == id));
    }
  }

  // ── Mondphase (Ephemeride) ─────────────────────────────────
  double _getMoonPhaseProgress() =>
      calculateMoonSnapshot(DateTime.now().toUtc()).phaseAngle / 360;

  String _getMoonPhaseName(double pct) {
    if (pct < 0.0625 || pct >= 0.9375) return 'Neumond';
    if (pct < 0.1875) return 'Zunehmende Sichel';
    if (pct < 0.3125) return 'Erstes Viertel';
    if (pct < 0.4375) return 'Zunehmender Mond';
    if (pct < 0.5625) return 'Vollmond';
    if (pct < 0.6875) return 'Abnehmender Mond';
    if (pct < 0.8125) return 'Letztes Viertel';
    return 'Abnehmende Sichel';
  }

  double _getIllumination(double pct) {
    return (1 - math.cos(2 * math.pi * pct)) / 2;
  }

  DateTime _getNextFullMoon() =>
      nextMoonPhase(DateTime.now().toUtc(), 180).toLocal();

  DateTime _getNextNewMoon() =>
      nextMoonPhase(DateTime.now().toUtc(), 0).toLocal();

  // ── Build ──────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final phasePct = _getMoonPhaseProgress();
    final phaseName = _getMoonPhaseName(phasePct);
    final illumination = _getIllumination(phasePct);
    final nextFull = _getNextFullMoon();
    final nextNew = _getNextNewMoon();
    final daysToFull = nextFull.difference(DateTime.now()).inDays;
    final daysToNew = nextNew.difference(DateTime.now()).inDays;

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg(context),
      body: Stack(
        children: [
          // ── Nebel-Gradient ──
          Positioned.fill(
            child: DecoratedBox(
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                gradient: RadialGradient(
                  center: const Alignment(-0.4, -0.6),
                  radius: 0.8,
                  colors: [
                    const Color(0xFF3D1D6E).withValues(alpha: 0.3),
                    _bg(context).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          // ── Haupt-Inhalt ──
          CustomScrollView(
            slivers: [
              _buildAppBar(phasePct),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      _buildMoonVisual(phasePct),
                      const SizedBox(height: 16),
                      _buildPhaseInfo(phaseName, illumination, phasePct,
                          daysToFull, daysToNew),
                      const SizedBox(height: 20),
                      _buildMoodPicker(),
                      const SizedBox(height: 16),
                      _buildJournalInput(),
                      const SizedBox(height: 24),
                      _buildEntriesHeader(),
                    ],
                  ),
                ),
              ),
              _buildEntriesList(),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────
  SliverAppBar _buildAppBar(double phasePct) {
    return SliverAppBar(
      expandedHeight: 60,
      pinned: true,
      backgroundColor: Colors.transparent,
      automaticallyImplyLeading: false,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Zurück',
                      icon: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white70, size: 20),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Text(
                      'Mondtagebuch',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    _MiniMoon(phase: phasePct, size: 36),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Mond-Visualisierung ────────────────────────────────────
  Widget _buildMoonVisual(double phasePct) {
    return AnimatedBuilder(
      animation: _moonGlowCtrl,
      builder: (_, __) {
        final glow = 0.6 + 0.4 * _moonGlowCtrl.value;
        return Center(
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _accentLight.withValues(alpha: 0.15 * glow),
                  blurRadius: 40 + 20 * _moonGlowCtrl.value,
                  spreadRadius: 10,
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.05 * glow),
                  blurRadius: 60,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: WBEmojiIcon(_moonIcon(phasePct), size: 160),
          ),
        );
      },
    );
  }

  // ── Phasen-Info ────────────────────────────────────────────
  Widget _buildPhaseInfo(String phaseName, double illumination, double pct,
      int daysToFull, int daysToNew) {
    final daysSinceNew = (pct * 29.53).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Text(
            phaseName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _InfoChip(
                label: 'Beleuchtung',
                value: '${(illumination * 100).round()}%',
                icon: Icons.brightness_high_rounded,
                color: _accentLight,
              ),
              _InfoChip(
                label: 'Seit Neumond',
                value: '${daysSinceNew}d',
                icon: Icons.timelapse_rounded,
                color: _teal,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _CountdownTile(
                  label: 'Nächster Vollmond',
                  days: daysToFull,
                  color: const Color(0xFFFFF176),
                  icon: '🌕',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CountdownTile(
                  label: 'Nächster Neumond',
                  days: daysToNew,
                  color: _accentLight,
                  icon: '🌑',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Stimmungs-Picker ───────────────────────────────────────
  Widget _buildMoodPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Heutige Stimmung',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _moods.map((mood) {
            final selected = _selectedMood == mood.emoji;
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _selectedMood = selected ? '' : mood.emoji;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: selected
                      ? _accent.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected
                        ? _accent.withValues(alpha: 0.7)
                        : Colors.white.withValues(alpha: 0.12),
                    width: selected ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(mood.emoji, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 6),
                    Text(
                      mood.label,
                      style: TextStyle(
                        color: selected ? _accentLight : Colors.white70,
                        fontSize: 14,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Journal-Eingabe ────────────────────────────────────────
  Widget _buildJournalInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mondreflektion',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteController,
            maxLines: 4,
            style:
                const TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
            decoration: InputDecoration(
              hintText: 'Schreibe deine Gedanken bei diesem Mondstand...',
              hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3), fontSize: 14),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            children: _prompts.map((prompt) {
              return GestureDetector(
                onTap: () {
                  _noteController.text = prompt;
                  _noteController.selection = TextSelection.fromPosition(
                    TextPosition(offset: prompt.length),
                  );
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: _accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _accent.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    prompt,
                    style: TextStyle(
                      color: _accentLight.withValues(alpha: 0.9),
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveEntry,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent.withValues(alpha: 0.85),
                foregroundColor: Colors.white,
                disabledBackgroundColor: _accent.withValues(alpha: 0.3),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: WBSlabShape(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      'Eintrag speichern',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Eintrags-Header ────────────────────────────────────────
  Widget _buildEntriesHeader() {
    return Row(
      children: [
        const Icon(Icons.auto_stories_rounded, color: _accentLight, size: 18),
        const SizedBox(width: 8),
        Text(
          'Meine Einträge',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: _accent.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '${_entries.length}',
            style: const TextStyle(color: _accentLight, fontSize: 14),
          ),
        ),
      ],
    );
  }

  // ── Eintrags-Liste ─────────────────────────────────────────
  Widget _buildEntriesList() {
    if (_entries.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.nights_stay_rounded,
                  color: Colors.white.withValues(alpha: 0.2), size: 48),
              const SizedBox(height: 12),
              Text(
                'Noch keine Einträge vorhanden',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Beginne dein Mondtagebuch oben',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.2),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          final entry = _entries[i];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            child: _EntryCard(
              entry: entry,
              onDelete: () => _deleteEntry(entry.id),
            ),
          );
        },
        childCount: _entries.length,
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Datenmodelle
// ──────────────────────────────────────────────────────────────

class _Mood {
  final String emoji;
  final String label;
  const _Mood(this.emoji, this.label);
}

class _MoonEntry {
  final int id;
  final DateTime date;
  final String note;
  final String mood;
  final double moonPhasePct;
  final String moonPhaseName;

  const _MoonEntry({
    required this.id,
    required this.date,
    required this.note,
    required this.mood,
    required this.moonPhasePct,
    required this.moonPhaseName,
  });

  factory _MoonEntry.fromMap(Map<String, dynamic> map) {
    return _MoonEntry(
      id: map['id'] as int,
      date: DateTime.parse(map['date_iso'] as String),
      note: map['note'] as String,
      mood: (map['mood'] as String?) ?? '',
      moonPhasePct: (map['moon_phase_pct'] as num?)?.toDouble() ?? 0.0,
      moonPhaseName: (map['moon_phase_name'] as String?) ?? '',
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Hilfs-Widgets
// ──────────────────────────────────────────────────────────────

class _MiniMoon extends StatelessWidget {
  final double phase;
  final double size;

  const _MiniMoon({required this.phase, required this.size});

  @override
  Widget build(BuildContext context) {
    return WBEmojiIcon(_moonIcon(phase), size: size);
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _InfoChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _CountdownTile extends StatelessWidget {
  final String label;
  final int days;
  final Color color;
  final String icon;

  const _CountdownTile({
    required this.label,
    required this.days,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          WBEmojiIcon(icon, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  days == 0 ? 'Heute!' : 'in ${days}d',
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45),
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  final _MoonEntry entry;
  final VoidCallback onDelete;

  const _EntryCard({required this.entry, required this.onDelete});

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mär',
    'Apr',
    'Mai',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Okt',
    'Nov',
    'Dez',
  ];

  String _formatDate(DateTime dt) {
    return '${dt.day}. ${_months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF9C6FFF);
    const accentLight = Color(0xFFB99FFF);

    return Dismissible(
      key: Key('entry_${entry.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: Colors.red.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            color: Colors.redAccent, size: 24),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.12),
                border: Border.all(color: accent.withValues(alpha: 0.2)),
              ),
              child: WBEmojiIcon(_moonIcon(entry.moonPhasePct), size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _formatDate(entry.date),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 14,
                        ),
                      ),
                      if (entry.mood.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Text(entry.mood, style: const TextStyle(fontSize: 14)),
                      ],
                      const Spacer(),
                      Text(
                        entry.moonPhaseName,
                        style: TextStyle(
                          color: accentLight.withValues(alpha: 0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  PlainText(
                    entry.note,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.45,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Phase 0..1 (0 = new moon, 0.5 = full moon), same limits as the names.
String _moonIcon(double pct) {
  if (pct < 0.0625 || pct >= 0.9375) return '🌑';
  if (pct < 0.1875) return '🌒';
  if (pct < 0.3125) return '🌓';
  if (pct < 0.4375) return '🌔';
  if (pct < 0.5625) return '🌕';
  if (pct < 0.6875) return '🌖';
  if (pct < 0.8125) return '🌗';
  return '🌘';
}
