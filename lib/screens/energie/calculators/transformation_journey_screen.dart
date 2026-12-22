// Daily check-in for five areas of life (1 to 10) with course over 30 days.
import 'package:weltenbibliothek/utils/saved_entries.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/unified_storage_service.dart';
import '../../../data/spirit_practice.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../services/spirit_store.dart';
import '../../../services/zusammenhang_worte.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/restriction_gate.dart';

class TransformationJourneyScreen extends StatefulWidget {
  const TransformationJourneyScreen({super.key, this.eingebettet = false});

  /// Shown as a tab of "Fortschritt", without its own bar.
  final bool eingebettet;

  @override
  State<TransformationJourneyScreen> createState() =>
      _TransformationJourneyScreenState();
}

class _TransformationJourneyScreenState
    extends State<TransformationJourneyScreen> with TickerProviderStateMixin {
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
  static const String _kvKey = 'transformation_tracker_v1';

  static const List<_Dim> _dims = [
    _Dim('body', 'Körper', '💪', Color(0xFFE53935)),
    _Dim('mind', 'Geist', '🧠', Color(0xFF42A5F5)),
    _Dim('soul', 'Seele', '✨', Color(0xFFAD22C5)),
    _Dim('relations', 'Beziehungen', '💞', Color(0xFFEC407A)),
    _Dim('purpose', 'Berufung', '🎯', Color(0xFF66BB6A)),
  ];

  List<_Snap> _snaps = [];
  Map<String, int> _draft = {for (final d in _dims) d.code: 5};
  bool _loading = true;
  late final AnimationController _drawCtrl;

  @override
  void initState() {
    super.initState();
    _drawCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400));
    _load();
  }

  @override
  void dispose() {
    _drawCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final out = savedEntries(prefs, _kvKey, _Snap.fromJson);
    out.sort((a, b) => b.date.compareTo(a.date));
    if (mounted) {
      setState(() {
        _snaps = out;
        if (out.isNotEmpty) _draft = Map.from(out.first.values);
        _loading = false;
      });
    }
    _drawCtrl.forward();
  }

  String _today() => DateTime.now().toIso8601String().substring(0, 10);

  Future<void> _save() async {
    HapticFeedback.mediumImpact();
    final today = _today();
    final snap = _Snap(
      date: '${today}T${DateTime.now().toIso8601String().substring(11)}',
      values: Map.from(_draft),
    );
    // Entferne älteren Eintrag vom gleichen Tag
    _snaps.removeWhere((s) => s.date.substring(0, 10) == today);
    _snaps.insert(0, snap);
    final prefs = await SharedPreferences.getInstance();
    final list = _snaps.take(365).map((s) => jsonEncode(s.toJson())).toList();
    await prefs.setStringList(_kvKey, list);
    if (mounted) setState(() {});
    // Cloud
    var hochgeladen = true;
    try {
      final username = UnifiedStorageService().getUsername('energie');
      final userId =
          await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
      final summary = '🦋 ${_dimensionsSummary(snap.values)}';
      final result = {'snap': snap.toJson()};
      // One entry per day: a second save today changes the first one.
      final latest = await SpiritReadingService.instance
          .getHistory(userId, 'transformation', limit: 1);
      if (latest.isNotEmpty &&
          dayKey(latest.first.createdAt.toLocal()) == today) {
        await SpiritStore.of('spirit_readings')
            .update(latest.first.id, {'summary': summary, 'result': result});
      } else {
        await SpiritReadingService.instance.save(
          userId: userId,
          username: username,
          tool: 'transformation',
          summary: summary,
          result: result,
        );
      }
    } catch (e) {
      debugPrint('Transformation: Konto-Kopie fehlgeschlagen: $e');
      hochgeladen = false;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(hochgeladen
          ? 'Eintrag gespeichert · ${daysText(_streak)} in Folge'
          : 'Eintrag auf diesem Handy gespeichert · ${daysText(_streak)} in '
              'Folge. Die Kopie in deinem Konto hat gerade nicht geklappt, '
              'sie wird beim nächsten Speichern noch einmal versucht.'),
      backgroundColor: _primary,
    ));
  }

  String _dimensionsSummary(Map<String, int> vals) {
    final entries = vals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries
        .take(2)
        .map((e) =>
            '${_dims.firstWhere((d) => d.code == e.key, orElse: () => _dims[0]).emoji}${e.value}')
        .join(' ');
  }

  int get _streak {
    if (_snaps.isEmpty) return 0;
    int streak = 0;
    var checkDay = DateTime.now();
    final dayMap = <String, bool>{};
    for (final s in _snaps) {
      dayMap[s.date.substring(0, 10)] = true;
    }
    while (true) {
      final key = checkDay.toIso8601String().substring(0, 10);
      if (dayMap[key] == true) {
        streak++;
        checkDay = checkDay.subtract(const Duration(days: 1));
      } else {
        if (streak == 0) {
          // Check if yesterday — wenn ja, weiter
          checkDay = checkDay.subtract(const Duration(days: 1));
          final yKey = checkDay.toIso8601String().substring(0, 10);
          if (dayMap[yKey] == true) {
            streak = 1;
            checkDay = checkDay.subtract(const Duration(days: 1));
          } else {
            break;
          }
        } else {
          break;
        }
      }
    }
    return streak;
  }

  // Pearson-Korrelation der letzten 30 Snaps zwischen zwei Dim
  double _correlation(String a, String b) {
    final last30 = _snaps.take(30).toList();
    if (last30.length < 6) return 0;
    final xs = last30.map((s) => s.values[a]?.toDouble() ?? 0).toList();
    final ys = last30.map((s) => s.values[b]?.toDouble() ?? 0).toList();
    final mx = xs.reduce((a, b) => a + b) / xs.length;
    final my = ys.reduce((a, b) => a + b) / ys.length;
    double num = 0, dx = 0, dy = 0;
    for (int i = 0; i < xs.length; i++) {
      num += (xs[i] - mx) * (ys[i] - my);
      dx += (xs[i] - mx) * (xs[i] - mx);
      dy += (ys[i] - my) * (ys[i] - my);
    }
    if (dx == 0 || dy == 0) return 0;
    return num / math.sqrt(dx * dy);
  }

  // Top 3 Korrelationen (positiv) für Insight-Card
  List<_CorrPair> _topCorrelations() {
    final out = <_CorrPair>[];
    for (int i = 0; i < _dims.length; i++) {
      for (int j = i + 1; j < _dims.length; j++) {
        final c = _correlation(_dims[i].code, _dims[j].code);
        out.add(_CorrPair(_dims[i], _dims[j], c));
      }
    }
    out.sort((a, b) => b.value.abs().compareTo(a.value.abs()));
    return out.take(3).toList();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: !widget.eingebettet,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final body = _body();
    if (widget.eingebettet) return body;
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg(context),
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Transformation',
      ),
      body: body,
    );
  }

  Widget _body() {
    return Stack(fit: StackFit.expand, children: [
      Container(
        decoration: const WBBoxDecoration(
          world: WBWorld.energie,
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.5,
            colors: [Color(0x55BF360C), Color(0x33260C08), _bgDark],
          ),
        ),
      ),
      const IgnorePointer(
          child: WBAmbientParticles(world: WBWorld.energie, count: 40)),
      SafeArea(
        child: _loading
            ? const WBLoading(world: WBWorld.energie)
            : ListView(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 28),
                children: [
                  _streakRow(),
                  const SizedBox(height: 12),
                  _checkInCard(),
                  const SizedBox(height: 14),
                  if (_snaps.isNotEmpty &&
                      _snaps.first.date.startsWith(_today())) ...[
                    _forYou(),
                    const SizedBox(height: 14),
                  ],
                  _chartCard(),
                  const SizedBox(height: 12),
                  _correlationsCard(),
                ],
              ),
      ),
      const IgnorePointer(child: WBVignette()),
    ]);
  }

  Widget _forYou() {
    final note = checkInNote(
        _snaps.first.values, _snaps.length > 1 ? _snaps[1].values : null);
    return SpiritForYou(
      meaning: note.meaning,
      today: note.today,
      question: 'Was würde diesen Bereich um einen Punkt besser machen?',
      source: 'Transformation',
      tool: note.tool,
    );
  }

  Widget _streakRow() {
    final s = _streak;
    final t = _snaps.length;
    final avg = _snaps.isEmpty
        ? 0.0
        : _snaps.first.values.values.fold<int>(0, (s2, v) => s2 + v) /
            _dims.length;
    return Row(children: [
      _statBox('🔥 $s', 'Tag${s == 1 ? "" : "e"} in Folge', _primary),
      const SizedBox(width: 8),
      _statBox('📊 $t', 'Check-Ins gesamt', _accent),
      const SizedBox(width: 8),
      _statBox('⚡ ${avg.toStringAsFixed(1)}', 'Ø heute', _gold),
    ]);
  }

  Widget _statBox(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label,
              style: const TextStyle(color: Colors.white60, fontSize: 14),
              textAlign: TextAlign.center,
              maxLines: 2),
        ]),
      ),
    );
  }

  Widget _checkInCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(colors: [
              _primary.withValues(alpha: 0.18),
              _accent.withValues(alpha: 0.08)
            ]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Heute · Check-in',
                style: TextStyle(
                    color: _gold,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ..._dims.map((d) {
              final v = _draft[d.code] ?? 5;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        WBEmojiIcon(d.emoji, size: 16),
                        const SizedBox(width: 6),
                        Text(d.label,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: WBBoxDecoration(
                            world: WBWorld.energie,
                            color: d.color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: d.color.withValues(alpha: 0.5)),
                          ),
                          child: Text('$v / 10',
                              style: TextStyle(
                                  color: d.color,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ]),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: d.color,
                          inactiveTrackColor:
                              Colors.white.withValues(alpha: 0.1),
                          thumbColor: d.color,
                          overlayColor: d.color.withValues(alpha: 0.2),
                          trackHeight: 4,
                        ),
                        child: Slider(
                          value: v.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          onChanged: (val) {
                            HapticFeedback.selectionClick();
                            setState(() => _draft[d.code] = val.round());
                          },
                        ),
                      ),
                    ]),
              );
            }),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_rounded, size: 16),
                label: const Text('Check-in speichern',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 0)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _chartCard() {
    if (_snaps.length < 2) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Column(children: [
              Icon(Icons.timeline_rounded,
                  color: Colors.white.withValues(alpha: 0.3), size: 60),
              const SizedBox(height: 12),
              const Text('Noch zu wenige Check-Ins für einen Verlauf.',
                  style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 2),
              const Text('Ab dem zweiten Tag erscheint deine Linie.',
                  style: TextStyle(color: Colors.white60, fontSize: 14)),
            ]),
          ),
        ),
      );
    }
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
          child: Column(children: [
            const Text('Verlauf · Letzte 30 Tage',
                style: TextStyle(
                    color: _gold,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            AspectRatio(
              aspectRatio: 1.8,
              child: AnimatedBuilder(
                animation: _drawCtrl,
                builder: (_, __) => WBBoard.paper(
                    child: CustomPaint(
                  size: Size.infinite,
                  painter: _TransformChartPainter(
                    snaps: _snaps.take(30).toList().reversed.toList(),
                    dims: _dims,
                    reveal: _drawCtrl.value,
                  ),
                )),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: _dims
                  .map((d) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: d.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                  color: d.color, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          Text(d.label,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        ]),
                      ))
                  .toList(),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _correlationsCard() {
    final n = math.min(_snaps.length, 30);
    if (_snaps.length < zusammenhangMindestEintraege) {
      if (_snaps.isEmpty) return const SizedBox.shrink();
      return Text(
          'Zusammenhänge zwischen den Bereichen siehst du ab '
          '$zusammenhangMindestEintraege Einträgen. Bisher sind es '
          '${_snaps.length}.',
          style: const TextStyle(color: Colors.white70, fontSize: 14));
    }
    final corrs = _topCorrelations();
    if (corrs.isEmpty) return const SizedBox.shrink();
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
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Was bei dir zusammenhängt',
                style: TextStyle(
                    color: _gold,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
                'Aus deinen letzten $n Einträgen: die drei Paare, die sich am '
                'meisten zusammen bewegen.',
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 10),
            ...corrs.map((p) {
              final pos = p.value > 0;
              final color = pos ? Colors.greenAccent : Colors.redAccent;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text('${p.a.emoji}${p.a.label}',
                            style: TextStyle(
                                color: p.a.color,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        Icon(
                            pos
                                ? Icons.swap_horiz_rounded
                                : Icons.swap_vert_rounded,
                            color: color,
                            size: 18),
                        Text('${p.b.emoji}${p.b.label}',
                            style: TextStyle(
                                color: p.b.color,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Text(
                            '${zusammenhangStaerke(p.value)} · '
                            '${p.value.toStringAsFixed(2).replaceAll('.', ',')}',
                            style: TextStyle(
                                color: color,
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                      ]),
                      const SizedBox(height: 2),
                      Text(
                          zusammenhangInWorten(
                              p.value, p.a.label, p.b.label, n),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14, height: 1.45)),
                    ]),
              );
            }),
            const SizedBox(height: 6),
            Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                iconColor: _gold,
                collapsedIconColor: Colors.white54,
                title: const Text('Wie wird das berechnet?',
                    style: TextStyle(color: _gold, fontSize: 14)),
                children: const [
                  Text(zusammenhangRechenweg,
                      style: TextStyle(
                          color: Colors.white70, fontSize: 14, height: 1.5)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Dim {
  final String code;
  final String label;
  final String emoji;
  final Color color;
  const _Dim(this.code, this.label, this.emoji, this.color);
}

class _Snap {
  final String date;
  final Map<String, int> values;
  const _Snap({required this.date, required this.values});
  Map<String, dynamic> toJson() => {'date': date, 'values': values};
  factory _Snap.fromJson(Map<String, dynamic> j) => _Snap(
        date: j['date'] as String? ?? '',
        values: ((j['values'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k as String, (v as num).toInt())),
      );
}

class _CorrPair {
  final _Dim a;
  final _Dim b;
  final double value;
  const _CorrPair(this.a, this.b, this.value);
}

// ── PAINTER: Multi-Line-Chart ────────────────────────────────────────────────
class _TransformChartPainter extends CustomPainter {
  final List<_Snap> snaps; // chronological (oldest first)
  final List<_Dim> dims;
  final double reveal;

  _TransformChartPainter(
      {required this.snaps, required this.dims, required this.reveal});

  @override
  void paint(Canvas canvas, Size size) {
    if (snaps.length < 2) return;
    const padX = 14.0;
    const padY = 10.0;
    final plotW = size.width - 2 * padX;
    final plotH = size.height - 2 * padY;

    // Achsen
    final axisColor = Paint()
      ..color = wbInk.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(padX, padY + plotH),
        Offset(padX + plotW, padY + plotH), axisColor);
    // 50% line
    canvas.drawLine(
        Offset(padX, padY + plotH / 2),
        Offset(padX + plotW, padY + plotH / 2),
        Paint()..color = wbInk.withValues(alpha: 0.2));

    final maxVisible = (snaps.length * reveal).ceil().clamp(2, snaps.length);

    for (final d in dims) {
      final path = Path();
      for (int i = 0; i < maxVisible; i++) {
        final v = snaps[i].values[d.code]?.toDouble() ?? 5;
        final x = padX +
            (snaps.length == 1 ? plotW / 2 : (i / (snaps.length - 1)) * plotW);
        final y = padY + plotH - ((v - 1) / 9) * plotH;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      craftInk(canvas, path, d.color, 2.6);
    }
  }

  @override
  bool shouldRepaint(_TransformChartPainter old) =>
      old.snaps.length != snaps.length || old.reveal != reveal;
}
