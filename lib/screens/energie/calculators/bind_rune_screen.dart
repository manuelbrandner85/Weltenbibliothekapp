// Bind-Rune-Generator: 2-3 Runen ueber gemeinsamem Stav kombinieren.
// Die Rune liegt als Metallstaebe auf Schiefer, siehe wb_rune_rods.dart.

import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_result_scene.dart';
import 'package:weltenbibliothek/widgets/wb/wb_rune_rods.dart';
import 'dart:async';
import 'dart:convert';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/runen_bilder.dart';
import '../../../data/runen_grundlage.dart';
import '../../../services/spirit_erinnerung_plan.dart';
import '../../../services/wuensche_rueckblick.dart';
import '../erinnerungen_screen.dart';
import '../wuensche_rueckblick_screen.dart';
import 'lernreihen_index_screen.dart';
import '../../../data/spirit_practice.dart';
import '../../../utils/wb_toast.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../core/storage/unified_storage_service.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/akten/akten_screen.dart';
import '../../../widgets/restriction_gate.dart';

typedef _BindRune = RunenGrund;

/// The same 24 runes as in the rune oracle.
const List<_BindRune> _runes = runenGrundlage;

extension on RunenGrund {
  String get shortPower => kraft;
}

class BindRuneScreen extends StatefulWidget {
  const BindRuneScreen({super.key, this.startNamen = const []});

  /// Runes chosen already, e.g. from a cast in the rune oracle.
  final List<String> startNamen;

  @override
  State<BindRuneScreen> createState() => _BindRuneScreenState();
}

class _BindRuneScreenState extends State<BindRuneScreen> {
  final Set<int> _selected = {}; // Indices in _runes
  final _intentionCtrl = TextEditingController();
  static const _gold = Color(0xFFEBBE3A);
  static const _bg = Color(0xFF080609);
  static const _kWeek = 'bind_rune_week_v1';

  /// The rune worn for a week: start, glyphs, names, wish.
  Map<String, dynamic>? _week;
  String? _hint;

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('bind_rune');
    for (final n in widget.startNamen.take(3)) {
      final i = _runes.indexWhere((r) => r.name == n);
      if (i >= 0) _selected.add(i);
    }
    _loadWeek();
  }

  Future<void> _loadWeek() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kWeek);
    if (raw == null || !mounted) return;
    try {
      final week = jsonDecode(raw) as Map<String, dynamic>;
      DateTime.parse(week['start'] as String);
      setState(() => _week = week);
    } catch (_) {
      // Unreadable entry: as if no week was started.
    }
  }

  /// Keeps the running week for the look back of all wishes.
  Future<void> _archive() async {
    final week = _week;
    if (week == null) return;
    try {
      await WuenscheRueckblick.binderuneAblegen(BinderuneWoche.fromJson(week));
    } catch (_) {
      // A damaged week is not worth keeping.
    }
  }

  Future<void> _wearWeek() async {
    await _archive();
    final runes = _selected.map((i) => _runes[i]);
    final week = {
      'start': dayKey(DateTime.now()),
      'glyphs': runes.map((r) => r.glyph).join(' '),
      'names': runes.map((r) => r.name).toList(),
      'wish': _intentionCtrl.text.trim(),
    };
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kWeek, jsonEncode(week));
    unawaited(SpiritErinnerungPlan.neuPlanen(ErinnerungsArt.binderune));
    if (!mounted) return;
    setState(() => _week = week);
    WBToast.info(context, 'Heute ist Tag 1. Den Stand siehst du hier oben.');
  }

  Future<void> _endWeek() async {
    await _archive();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kWeek);
    unawaited(SpiritErinnerungPlan.neuPlanen(ErinnerungsArt.binderune));
    if (mounted) setState(() => _week = null);
  }

  void _suggest() {
    FocusScope.of(context).unfocus();
    final names = runesForWish(_intentionCtrl.text);
    setState(() {
      if (names.isEmpty) {
        _hint = _intentionCtrl.text.trim().isEmpty
            ? 'Schreib zuerst auf, was du dir wünschst.'
            : 'Dazu finde ich keine Rune. Versuch es mit einem Wort wie '
                'Schutz, Mut, Liebe, Ruhe oder Neuanfang.';
        return;
      }
      _selected
        ..clear()
        ..addAll(names.map((n) => _runes.indexWhere((r) => r.name == n)));
      _hint = 'Vorschlag: ${names.join(', ')}. Deine Binderune siehst du '
          'unter den Runen.';
    });
  }

  @override
  void dispose() {
    _intentionCtrl.dispose();
    super.dispose();
  }

  void _toggle(int i) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selected.contains(i)) {
        _selected.remove(i);
      } else if (_selected.length < 3) {
        _selected.add(i);
      } else {
        // Wenn schon 3 ausgewaehlt: ersetze aelteste durch neue.
        final first = _selected.first;
        _selected.remove(first);
        _selected.add(i);
      }
    });
  }

  Future<void> _save() async {
    if (_selected.length < 2) return;
    HapticFeedback.mediumImpact();
    final runes = _selected.map((i) => _runes[i]).toList();
    final glyphs = runes.map((r) => r.glyph).join('');
    final names = runes.map((r) => r.name).join(' · ');
    final intention = _intentionCtrl.text.trim();
    final username = UnifiedStorageService().getUsername('energie');
    final userId = await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
    final saved = await SpiritReadingService.instance.save(
      userId: userId,
      username: username,
      tool: 'bind_rune',
      summary: '🪬 Binderune $glyphs · $names'
          '${intention.isEmpty ? '' : ' (Intention: $intention)'}',
      result: {
        'runes': runes.map((r) => r.name).toList(),
        'glyphs': glyphs,
        'intention': intention,
      },
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved != null
          ? '🪬 Binderune gespeichert'
          : 'Speichern fehlgeschlagen'),
      backgroundColor: _gold,
    ));
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final selected = _selected.map((i) => _runes[i]).toList();
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      extendBodyBehindAppBar: true,
      appBar: const WBGlassAppBar(
        title: 'Binderune',
        world: WBWorld.energie,
      ),
      body: Stack(
        children: [
          const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.energie, count: 24),
          ),
          const WBVignette(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 24),
              child: Column(
                children: [
                  if (_week != null) ...[
                    _weekPanel(_week!),
                    const SizedBox(height: 20),
                  ],
                  _intentionField(),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _suggest,
                      child: const Text('Passende Runen vorschlagen'),
                    ),
                  ),
                  if (_hint != null) ...[
                    const SizedBox(height: 8),
                    Text(_hint!,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14, height: 1.4)),
                  ],
                  const SizedBox(height: 14),
                  _gridLabel(),
                  const SizedBox(height: 8),
                  _runeGrid(),
                  const SizedBox(height: 16),
                  _previewCard(selected),
                  if (selected.length >= 2) ...[
                    const SizedBox(height: 14),
                    _forYou(selected),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _wearWeek,
                        child: Text(_week == null
                            ? 'Eine Woche tragen'
                            : 'Ab heute diese Rune tragen'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  _saveButton(),
                  const SizedBox(height: 8),
                  const WuenscheRueckblickLink(),
                  Wrap(spacing: 8, runSpacing: 4, children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => const ErinnerungenScreen())),
                      child: const Text('Am 7. Tag erinnern lassen'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                              builder: (_) => const LernreihenIndexScreen())),
                      child: const Text('Runen in der Lernreihe lernen'),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  const Text(
                    'Eine Binderune sind zwei oder mehr Runen, die sich einen '
                    'Stab (den senkrechten Mittelstrich) teilen. Früher sparte man damit oft einfach Platz '
                    'beim Ritzen. Binderunen für einen Wunsch sind ein '
                    'heutiger Brauch.',
                    style: TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.5),
                  ),
                  if (echteBinderunen.isNotEmpty) ...[
                    const WissenTitel('Echte Binderunen'),
                    for (final b in echteBinderunen)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: AktenBildKarte(WBWorld.energie, b),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _forYou(List<_BindRune> runes) => SpiritForYou(
        meaning: 'Deine Binderune verbindet '
            '${runes.map((r) => '${r.name} (${r.shortPower})').join(', ')}. '
            'Sie erinnert dich an deinen Wunsch. Den Weg dorthin gehst du '
            'selbst.',
        today: '${wishOfRunes(runes.map((r) => r.name))?.today ?? ''} Zeichne '
                'die Rune dazu auf einen Zettel und steck ihn ein.'
            .trim(),
        question: 'Woran merkst du in einer Woche, dass sich etwas bewegt hat?',
        source: 'Binderune',
      );

  Widget _weekPanel(Map<String, dynamic> week) {
    final day =
        daysBetween(DateTime.parse(week['start'] as String), DateTime.now()) +
            1;
    final over = day > 7;
    final wish = week['wish'] as String? ?? '';
    final names = [for (final n in week['names'] as List? ?? []) '$n'];
    const style = TextStyle(color: Colors.white70, fontSize: 16, height: 1.4);
    return Column(
      children: [
        WBPanel(
          world: WBWorld.energie,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  over
                      ? 'Deine Woche mit der Rune ist um'
                      : 'Du trägst deine Rune: Tag $day von 7',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text('${week['glyphs']}  ${names.join(', ')}', style: style),
                if (wish.isNotEmpty)
                  PlainText('Dein Wunsch: $wish', style: style),
                TextButton(
                  onPressed: _endWeek,
                  child: Text(over ? 'Abschließen' : 'Vorher beenden'),
                ),
              ],
            ),
          ),
        ),
        if (_selected.length < 2) ...[
          const SizedBox(height: 12),
          SpiritForYou(
            meaning: over
                ? 'Sieben Tage hast du an deinen Wunsch gedacht. Schau, was '
                    'sich verändert hat, auch im Kleinen.'
                : 'Die Rune erinnert dich jeden Tag an deinen Wunsch. Heute '
                    'ist Tag $day.',
            today: over
                ? 'Bedank dich bei dir selbst und leg den Zettel weg oder '
                    'behalte ihn.'
                : wishOfRunes(names)?.today ??
                    'Schau die Rune heute dreimal an und atme dabei ruhig.',
            question: over
                ? 'Was hat sich in dieser Woche bewegt?'
                : 'Was hast du heute für deinen Wunsch getan?',
            source: 'Binderune',
          ),
        ],
      ],
    );
  }

  Widget _previewCard(List<_BindRune> selected) {
    return Container(
      height: 280,
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B161E), Color(0xFF2C2532)],
        ),
        border: Border.all(color: _gold.withValues(alpha: 0.4), width: 1.4),
        boxShadow: [
          BoxShadow(
              color: _gold.withValues(alpha: 0.25),
              blurRadius: 28,
              offset: const Offset(0, 8)),
        ],
      ),
      child: selected.isEmpty
          ? const Center(
              child: Text(
                'Wähle oben zwei oder drei Runen.',
                style: TextStyle(
                    color: Colors.white60,
                    fontSize: 14,
                    fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            )
          : Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(child: WBBoard.slate()),
                Align(
                  alignment: const Alignment(0, -0.5),
                  child: WBBindRune(
                    glyphs: selected.map((r) => r.glyph).toList(),
                    height: 170,
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 16,
                  right: 16,
                  child: Center(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      alignment: WrapAlignment.center,
                      children: selected
                          .map((r) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: WBBoxDecoration(
                                  world: WBWorld.energie,
                                  color: _gold.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: _gold.withValues(alpha: 0.5)),
                                ),
                                child: Text('${r.glyph} ${r.name}',
                                    style: const TextStyle(
                                        color: _gold,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700)),
                              ))
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _intentionField() {
    return TextField(
      controller: _intentionCtrl,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      maxLength: 80,
      decoration: InputDecoration(
        hintText: 'Dein Wunsch (freiwillig, z. B. "Schutz auf Reisen")',
        hintStyle: const TextStyle(color: Colors.white60, fontSize: 14),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        border: WBInsetBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        counterStyle: const TextStyle(color: Colors.white60, fontSize: 14),
      ),
    );
  }

  Widget _gridLabel() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        '24 RUNEN · ${_selected.length}/3 gewählt',
        style: const TextStyle(
            color: Color(0xFFEBBE3A),
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 0),
      ),
    );
  }

  Widget _runeGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 0.8,
      ),
      itemCount: _runes.length,
      itemBuilder: (_, i) {
        final r = _runes[i];
        final sel = _selected.contains(i);
        return GestureDetector(
          onTap: () => _toggle(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: sel
                  ? _gold.withValues(alpha: 0.25)
                  : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: sel ? _gold : Colors.white.withValues(alpha: 0.12),
                width: sel ? 1.6 : 1,
              ),
              boxShadow: sel
                  ? [
                      BoxShadow(
                        color: _gold.withValues(alpha: 0.35),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                WBRuneStone(r.glyph, height: 54, selected: sel),
                const SizedBox(height: 4),
                FittedBox(
                  child: Text(r.name,
                      style: TextStyle(
                          fontSize: 14,
                          color: sel ? Colors.white : Colors.white70,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _saveButton() {
    final ok = _selected.length >= 2;
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: ok ? _save : null,
        icon: const Icon(Icons.save_alt_rounded),
        label: const Text('Binderune speichern'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _gold,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: WBSlabShape(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 0),
        ),
      ),
    );
  }
}
