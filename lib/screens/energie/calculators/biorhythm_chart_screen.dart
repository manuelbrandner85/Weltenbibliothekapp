// 📊 BIORHYTHMUS · 90-Tage-Chart mit Mond + Astro-Korrelation
//
// 6 Zyklen (3 klassisch + 3 Zusatzwellen ohne eigene Grundlage, im
// Bildschirm als "Zusatz" gekennzeichnet):
// • Physical 23d · Emotional 28d · Intellectual 33d
// • Intuition 38d · Aesthetic 43d · Spiritual 53d
//
// Math: sin(2π · daysSinceBirth / cycleLength)
//
// 90-Tage Forecast als Line-Chart mit Critical-Days-Markern (Null-Durchgänge).
// Oben der heutige Stand mit einem Tipp je Welle.
// Mond-Phase als zusätzliches Overlay (subtile Welle).

import 'package:weltenbibliothek/services/moon_calculator.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../../../core/storage/unified_storage_service.dart';
import '../../../services/spirit_pair.dart';
import '../../../services/spirit_calculations/sterne_mond.dart';
import '../../../services/spirit_erinnerungen.dart';
import '../../../services/spirit_people.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../services/storage_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/energie/fuer_wen.dart';
import '../../../widgets/energie/rechenweg_box.dart';
import '../../../widgets/spirit/aufklapp_text.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/restriction_gate.dart';

/// Wellenwert [offset] Tage nach heute.
double _wave(DateTime birth, int length, int offset) {
  final now = DateTime.now();
  return biorhythmWave(
      birth, length, DateTime(now.year, now.month, now.day + offset));
}

/// Lebenstage in Kalendertagen. Mit UTC, damit die Sommerzeit keinen Tag kostet.
int _daysSince(DateTime birth) {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day)
      .difference(DateTime.utc(birth.year, birth.month, birth.day))
      .inDays;
}

class BiorhythmChartScreen extends StatefulWidget {
  const BiorhythmChartScreen({super.key});

  @override
  State<BiorhythmChartScreen> createState() => _BiorhythmChartScreenState();
}

class _BiorhythmChartScreenState extends State<BiorhythmChartScreen>
    with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF0A080B);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _primary = Color(0xFF9E38FF);
  static const Color _accent = Color(0xFF9E38FF);
  static const Color _gold = Color(0xFFBB85FF);

  DateTime? _birthDate;

  /// Somebody from "Meine Menschen"; null means the user.
  SpiritPerson? _person;

  int _windowDays = 90;
  int _focusOffset = 0; // 0 = heute, +i = i Tage in der Zukunft
  late final AnimationController _drawCtrl;

  static const List<_Cycle> _cycles = [
    _Cycle('physical', 'Körper', 23, Color(0xFFE53935), '💪', [
      'Dein Körper hat Kraft. Gut für Sport und Erledigungen.',
      'Dein Körper will Pause. Geh früher schlafen.',
      'Dein Körper stellt sich um. Lass es langsam angehen.',
    ]),
    _Cycle('emotional', 'Gefühl', 28, Color(0xFFEC407A), '💖', [
      'Du bist offen. Gut für Gespräche und Nähe.',
      'Du bist empfindlicher. Sei sanft mit dir.',
      'Deine Stimmung kann wechseln. Schlaf vor einer Antwort eine Nacht darüber.',
    ]),
    _Cycle('intellectual', 'Geist', 33, Color(0xFF42A5F5), '🧠', [
      'Dein Kopf ist klar. Gut zum Lernen und Planen.',
      'Denken kostet mehr Mühe. Mach eins nach dem anderen.',
      'Deine Gedanken springen. Schreib Wichtiges auf.',
    ]),
    _Cycle('intuitive', 'Intuition', 38, Color(0xFF7C4DFF), '🌌', [
      'Dein erstes Gefühl ist deutlich. Nimm es ernst und prüf es dann.',
      'Dein Bauchgefühl ist leise. Verlass dich mehr auf Fakten.',
      'Dein Bauchgefühl schwankt. Warte noch ab.',
    ]),
    _Cycle('aesthetic', 'Sinn für Schönes', 43, Color(0xFFFFB74D), '🎨', [
      'Du hast ein gutes Auge. Mach etwas Schönes.',
      'Schönes kommt nicht auf Druck. Schau dir einfach etwas an.',
      'Dein Geschmack ändert sich. Probier eine Kleinigkeit aus.',
    ]),
    _Cycle('spiritual', 'Innere Ruhe', 53, Color(0xFF66BB6A), '✨', [
      'Stille fällt dir leicht. Gut für eine Meditation.',
      'Halt es einfach: drei ruhige Atemzüge reichen.',
      'Neue Fragen tauchen auf. Schreib eine davon auf.',
    ]),
  ];

  final Set<String> _enabled = {'physical', 'emotional', 'intellectual'};

  @override
  void initState() {
    super.initState();
    _drawCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _drawCtrl.forward();
    _prefillFromProfile();
  }

  Future<void> _prefillFromProfile() async {
    final p = (await StorageService().loadEnergieProfile())?.forCalculation;
    if (p == null || !mounted || _birthDate != null) return;
    setState(() {
      _birthDate = p.birthDate;
    });
  }

  void _choose(SpiritPerson? p) {
    setState(() {
      _person = p;
      _birthDate = p?.birthDate;
    });
    _drawCtrl.forward(from: 0);
    if (p == null) _prefillFromProfile();
  }

  @override
  void dispose() {
    _drawCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    HapticFeedback.selectionClick();
    final d = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: _primary,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (d == null) return;
    setState(() => _birthDate = d);
    _drawCtrl.forward(from: 0);
  }

  void _toggleCycle(String code) {
    HapticFeedback.lightImpact();
    setState(() {
      if (_enabled.contains(code)) {
        if (_enabled.length > 1) _enabled.remove(code);
      } else {
        _enabled.add(code);
      }
    });
  }

  double _cycleValue(int cycleLength, int dayOffset) =>
      _wave(_birthDate!, cycleLength, dayOffset);

  double _moonPhase(int dayOffset) {
    // -1 (Neumond) bis +1 (Vollmond)
    final t = DateTime.now().add(Duration(days: dayOffset));
    final phase = calculateMoonSnapshot(t.toUtc()).phaseAngle / 360;
    // -cos maps new moon (phase 0) to -1 and full moon (phase 0.5) to +1.
    return -math.cos(phase * 2 * math.pi);
  }

  String _phaseLabel(int dayOffset) {
    final t = DateTime.now().add(Duration(days: dayOffset));
    final moon = calculateMoonSnapshot(t.toUtc());
    return '${moon.phaseEmoji} ${moon.phaseLabel}';
  }

  Future<void> _save() async {
    final birth = _birthDate;
    if (birth == null) return;
    final username = UnifiedStorageService().getUsername('energie');
    final userId = await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
    final today = <String, double>{};
    for (final c in _cycles) {
      today[c.code] = _cycleValue(c.length, 0);
    }
    final saved = await SpiritReadingService.instance.save(
      userId: userId,
      username: username,
      tool: 'biorhythm',
      summary: '📊 ${_fmtDate(birth)} → heute',
      result: {
        'birth_date': birth.toIso8601String(),
        'today': today,
        'moon': _moonPhase(0),
      },
      onlyHere: _person != null,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved != null
              ? '📊 Biorhythmus gespeichert'
              : '⚠️ Speichern fehlgeschlagen',
        ),
        backgroundColor: _primary,
      ),
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  /// Always about today, also while the chart shows another day.
  Widget _forYou() {
    const steps = {
      'Körper': 'Geh heute zwanzig Minuten an die frische Luft und lauf zügig.',
      'Gefühl': 'Ruf heute einen Menschen an, der dir wichtig ist.',
      'Geist': 'Erledige heute zuerst die Aufgabe, für die du einen klaren '
          'Kopf brauchst.',
    };
    final waves = [
      MapEntry('Körper', _cycleValue(23, 0)),
      MapEntry('Gefühl', _cycleValue(28, 0)),
      MapEntry('Geist', _cycleValue(33, 0)),
    ]..sort((a, b) => b.value.compareTo(a.value));
    final top = waves.first;
    final strong = top.value >= 0.2;
    final days = _daysSince(_birthDate!);
    String pct(double v) => '${(v * 100).round()} %';
    RechenSchritt step(String name, int len) {
      final v = _cycleValue(len, 0);
      final at = days % len;
      return RechenSchritt(name, pct(v),
          rechnung: '$days Tage seit der Geburt. $days geteilt durch $len '
              'ergibt Rest $at. Welle: sin(2π × $at / $len) = ${pct(v)}.',
          merken: false);
    }

    return Column(children: [
      RechenwegBox(
        tool: 'Biorhythmus',
        ueberlieferung: 'biorhythmus',
        merken: _person == null,
        schritte: [
          step('Körper', 23),
          step('Gefühl', 28),
          step('Geist', 33),
          RechenSchritt('Stärkste Welle heute', top.key,
              rechnung: 'Die Welle mit dem höchsten Wert.'),
        ],
      ),
      SpiritForYou(
        meaning: !strong
            ? 'Heute ist keine deiner drei Hauptwellen stark. Ein guter Tag für '
                'kleine Schritte.'
            : waves.last.value <= -0.2
                ? 'Am meisten Kraft hat heute dein Bereich ${top.key}. Der '
                    'Bereich ${waves.last.key} braucht eher Ruhe.'
                : 'Am meisten Kraft hat heute dein Bereich ${top.key}. Die '
                    'anderen Hauptwellen bremsen dich nicht.',
        today: strong
            ? steps[top.key]!
            : 'Leg jetzt eine Pause für heute fest: zehn Minuten ohne Handy.',
        question: 'Passt das zu dem, wie du dich heute fühlst?',
        source: 'Biorhythmus',
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg(context),
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Biorhythmus',
        actions: [
          if (_birthDate != null)
            IconButton(
              icon: const Icon(Icons.bookmark_added_rounded, color: _gold),
              tooltip: 'Heute speichern',
              onPressed: _save,
            ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const WBBoxDecoration(
              world: WBWorld.energie,
              gradient: RadialGradient(
                center: Alignment(0, -0.3),
                radius: 1.5,
                colors: [Color(0x550D2F4E), Color(0x33060F1A), _bgDark],
              ),
            ),
          ),
          const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.energie, count: 30),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
              children: [
                FuerWen(person: _person, onGewaehlt: _choose),
                const SizedBox(height: 4),
                if (_birthDate != null) ...[
                  _todayCard(),
                  const SizedBox(height: 12),
                  _forYou(),
                  const SizedBox(height: 12),
                  _criticalDaysCard(),
                  const SizedBox(height: 12),
                  _cycleToggleRow(),
                  const SizedBox(height: 8),
                  _zusatzHinweis(),
                  const SizedBox(height: 12),
                  _chartCard(),
                  const SizedBox(height: 12),
                ],
                _birthDateCard(),
              ],
            ),
          ),
          const IgnorePointer(child: WBVignette()),
        ],
      ),
    );
  }

  Widget _birthDateCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: GestureDetector(
            onTap: _pickDate,
            child: Row(
              children: [
                Icon(Icons.cake_rounded, color: _gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Geburtsdatum',
                        style: TextStyle(
                          color: _gold,
                          fontSize: 12,
                          letterSpacing: 0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _birthDate == null
                            ? 'Tippe, um es zu wählen'
                            : _fmtDate(_birthDate!),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (_birthDate != null)
                        Text(
                          '${_daysSince(_birthDate!)} Tage gelebt',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(Icons.edit_calendar_rounded, color: _primary, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _todayCard() {
    final offset = _focusOffset;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              colors: [
                _primary.withValues(alpha: 0.2),
                _accent.withValues(alpha: 0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _primary.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    offset == 0
                        ? 'Heute'
                        : (offset > 0
                            ? 'In $offset Tagen'
                            : 'Vor ${-offset} Tagen'),
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 12,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _phaseLabel(offset),
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final c in _cycles.where((c) => _enabled.contains(c.code)))
                _waveRow(c, _cycleValue(c.length, offset)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _waveRow(_Cycle c, double v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WBEmojiIcon(c.emoji, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${c.label}${_zusatz(c) ? ' (Zusatz)' : ''}: ${biorhythmWord(v)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              LayoutBuilder(
                builder: (_, box) {
                  final mid = box.maxWidth / 2;
                  final w = mid * v.abs();
                  return Container(
                    margin: EdgeInsets.only(left: v > 0 ? mid : mid - w),
                    width: w,
                    height: 8,
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: c.color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            c.tip(v),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  /// The three extra waves are no part of the classic teaching.
  Widget _zusatzHinweis() => const AufklappText(
        kurz: 'Klassisch sind es drei Wellen: Körper, Gefühl und Geist. Die '
            'anderen drei sind als Zusatz gekennzeichnet.',
        lang: 'Die klassische Lehre kennt nur Körper (23 Tage), Gefühl (28) '
            'und Geist (33). Intuition (38), Sinn für Schönes (43) und Innere '
            'Ruhe (53) sind später dazugekommene Zusatzwellen. Sie sind nicht '
            'Teil der klassischen Lehre, und für sie gibt es keine eigene '
            'Grundlage. Nimm sie höchstens als Spiel. Auch die drei klassischen '
            'Wellen sind eine Überlieferung und wissenschaftlich nicht '
            'bestätigt.',
      );

  static bool _zusatz(_Cycle c) => c.length > 33;

  Widget _cycleToggleRow() {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _cycles.length,
        itemBuilder: (_, i) {
          final c = _cycles[i];
          final sel = _enabled.contains(c.code);
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => _toggleCycle(c.code),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: sel
                      ? c.color.withValues(alpha: 0.3)
                      : Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: sel ? c.color : Colors.transparent),
                ),
                child: Row(
                  children: [
                    WBEmojiIcon(c.emoji, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      c.label,
                      style: TextStyle(
                        color: sel ? Colors.white : Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      _zusatz(c)
                          ? '${c.length} Tage · Zusatz'
                          : '${c.length} Tage',
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _chartCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Text('$_kChartTitle '),
                  const Spacer(),
                  ..._windowOptions.map((w) {
                    final sel = w == _windowDays;
                    return Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: GestureDetector(
                        onTap: () => setState(() => _windowDays = w),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color: sel
                                ? _primary.withValues(alpha: 0.3)
                                : Colors.white.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: sel ? _primary : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            '${w}d',
                            style: TextStyle(
                              color: sel ? Colors.white : Colors.white60,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onPanUpdate: (d) {
                  final dx = d.delta.dx;
                  final maxOffset = _windowDays ~/ 2;
                  setState(() {
                    _focusOffset = (_focusOffset - (dx / 4).round()).clamp(
                      -maxOffset,
                      maxOffset,
                    );
                  });
                },
                child: AspectRatio(
                  aspectRatio: 1.7,
                  child: AnimatedBuilder(
                    animation: _drawCtrl,
                    builder: (_, __) => WBBoard.paper(
                        child: CustomPaint(
                      size: Size.infinite,
                      painter: _BiorhythmChartPainter(
                        birthDate: _birthDate!,
                        cycles: _cycles
                            .where((c) => _enabled.contains(c.code))
                            .toList(),
                        windowDays: _windowDays,
                        focusOffset: _focusOffset,
                        reveal: _drawCtrl.value,
                        gold: _gold,
                      ),
                    )),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Wisch nach links oder rechts. In der Mitte ist heute.',
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _kChartTitle = 'Verlauf';
  static const _windowOptions = [30, 90, 180];

  static const _monate = [
    'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', //
    'August', 'September', 'Oktober', 'November', 'Dezember',
  ];
  static const _wochentage = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  /// Change days of the switched-on waves in the next 30 days.
  List<Wechseltag> get _wechsel =>
      wechseltage(_birthDate!, DateTime.now(), perioden: [
        for (final c in _cycles)
          if (_enabled.contains(c.code)) c.length,
      ]);

  _Cycle _cycleOf(int length) => _cycles.firstWhere((c) => c.length == length);

  Future<void> _erinnern(Wechseltag w) async {
    final messenger = ScaffoldMessenger.of(context);
    final namen = w.perioden.map((p) => _cycleOf(p).label).join(' und ');
    try {
      await SpiritErinnerungen.planen(
        id: 'biorhythmus_wechseltag',
        titel: 'Biorhythmus: Wechseltag',
        text: 'Heute wechselt deine Welle $namen. Nimm dir etwas mehr Zeit '
            'und plan Pausen ein.',
        wann: DateTime(w.tag.year, w.tag.month, w.tag.day, 8),
      );
      messenger.showSnackBar(SnackBar(
          content: Text('Wir erinnern dich am ${w.tag.day}. '
              '${_monate[w.tag.month - 1]} um 8 Uhr.')));
    } on SpiritErinnerungFehler catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.meldung)));
    }
  }

  Widget _criticalDaysCard() {
    // Zero crossings of the switched-on waves, the classic "critical days".
    final list = _wechsel;
    final now = DateTime.now();
    final heute = DateTime(now.year, now.month, now.day);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: _gold.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _gold.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Deine Wechseltage in den nächsten 30 Tagen',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'An diesen Tagen kreuzt eine Welle die Mittellinie, zwischen '
                'stark und ruhig. Die alte Lehre nennt sie kritische Tage. Nimm '
                'dir da etwas mehr Zeit. Wechseln zwei Wellen am selben Tag, '
                'heißt das Doppel-Wechseltag.',
                style: TextStyle(
                    color: Colors.white70, fontSize: 14, height: 1.45),
              ),
              const SizedBox(height: 8),
              if (list.isEmpty)
                const Text(
                  'In den nächsten 30 Tagen wechselt keine der gewählten Wellen.',
                  style: TextStyle(color: Colors.white, fontSize: 15),
                )
              else
                for (final w in list)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 92,
                          child: Text(
                            '${_wochentage[w.tag.weekday - 1]}, ${w.tag.day}. '
                            '${_monate[w.tag.month - 1].substring(0, 3)}.',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 2,
                            children: [
                              for (final p in w.perioden)
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  WBEmojiIcon(_cycleOf(p).emoji, size: 14),
                                  const SizedBox(width: 4),
                                  Text(_cycleOf(p).label,
                                      style: TextStyle(
                                        color: _cycleOf(p).color,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      )),
                                ]),
                              if (w.doppelt)
                                const Text('Doppel-Wechseltag',
                                    style: TextStyle(
                                        color: _gold,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        Text(
                          switch (
                              DateTime.utc(w.tag.year, w.tag.month, w.tag.day)
                                  .difference(DateTime.utc(
                                      heute.year, heute.month, heute.day))
                                  .inDays) {
                            1 => 'morgen',
                            final n => 'in $n Tagen',
                          },
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
              if (list.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                        foregroundColor: _gold, minimumSize: const Size(0, 48)),
                    onPressed: () => _erinnern(list.first),
                    icon: const Icon(Icons.notifications_active, size: 20),
                    label: const Text('An den nächsten Wechseltag erinnern'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cycle {
  final String code;
  final String label;
  final int length;
  final Color color;
  final String emoji;

  /// Strong, calm, changing.
  final List<String> tips;
  const _Cycle(
      this.code, this.label, this.length, this.color, this.emoji, this.tips);

  String tip(double v) => tips[v.abs() < 0.2 ? 2 : (v > 0 ? 0 : 1)];
}

// ── PAINTER: Biorhythmus Line-Chart ──────────────────────────────────────────
class _BiorhythmChartPainter extends CustomPainter {
  final DateTime birthDate;
  final List<_Cycle> cycles;
  final int windowDays;
  final int focusOffset;
  final double reveal; // 0..1
  final Color gold;

  _BiorhythmChartPainter({
    required this.birthDate,
    required this.cycles,
    required this.windowDays,
    required this.focusOffset,
    required this.reveal,
    required this.gold,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const padX = 16.0;
    const padY = 18.0;
    final plotW = w - 2 * padX;
    final plotH = h - 2 * padY;
    final centerY = padY + plotH / 2;

    // Achsen
    final axisPaint = Paint()
      ..color = wbInk.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(padX, centerY),
      Offset(padX + plotW, centerY),
      axisPaint,
    );
    // 50% lines
    canvas.drawLine(
      Offset(padX, padY + plotH * 0.25),
      Offset(padX + plotW, padY + plotH * 0.25),
      Paint()..color = wbInk.withValues(alpha: 0.18),
    );
    canvas.drawLine(
      Offset(padX, padY + plotH * 0.75),
      Offset(padX + plotW, padY + plotH * 0.75),
      Paint()..color = wbInk.withValues(alpha: 0.18),
    );

    // Heute-Linie (Mitte des Fensters)
    final today = focusOffset;
    final halfWindow = windowDays ~/ 2;
    final startOffset = today - halfWindow;
    final endOffset = today + halfWindow;
    final todayX =
        padX + ((today - startOffset) / (endOffset - startOffset)) * plotW;
    canvas.drawLine(
      Offset(todayX, padY),
      Offset(todayX, padY + plotH),
      Paint()
        ..color = wbInk.withValues(alpha: 0.8)
        ..strokeWidth = 1.5,
    );

    // Heute-Label
    craftText(canvas, 'heute', Offset(todayX, padY - 9));

    // Linien für jeden Zyklus
    final visiblePoints = (windowDays + 1).clamp(2, 600);
    final maxVisible = (visiblePoints * reveal).ceil();
    for (final c in cycles) {
      final path = Path();
      for (int i = 0; i < maxVisible && i <= windowDays; i++) {
        final dayOffset = startOffset + i;
        final v = _wave(birthDate, c.length, dayOffset);
        final x = padX + (i / windowDays) * plotW;
        final y = centerY - (v * plotH / 2 * 0.9);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      craftInk(canvas, path, c.color, 2.6);

      // Critical-Days (Null-Durchgänge) als kleine Punkte
      for (int i = 1; i < maxVisible && i <= windowDays; i++) {
        final dayOffset = startOffset + i;
        final v0 = _wave(birthDate, c.length, dayOffset - 1);
        final v1 = _wave(birthDate, c.length, dayOffset);
        if ((v0 >= 0) != (v1 >= 0)) {
          final x = padX + (i / windowDays) * plotW;
          canvas.drawCircle(Offset(x, centerY), 3, Paint()..color = wbInk);
        }
      }
    }

    // Skala-Labels (-100, 0, +100)
    _drawScaleLabel(canvas, '+', padY);
    _drawScaleLabel(canvas, '0', centerY);
    _drawScaleLabel(canvas, '−', padY + plotH);
  }

  void _drawScaleLabel(Canvas canvas, String text, double y) {
    craftText(canvas, text, Offset(8, y), size: 14);
  }

  @override
  bool shouldRepaint(_BiorhythmChartPainter old) =>
      old.birthDate != birthDate ||
      old.windowDays != windowDays ||
      old.focusOffset != focusOffset ||
      old.reveal != reveal ||
      old.cycles.length != cycles.length;
}
