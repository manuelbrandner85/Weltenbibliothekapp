// Runes of the Elder Futhark: cast, texts for every place, bind rune. Every
// cast is saved by itself. The AI reading is an extra.

import 'package:weltenbibliothek/utils/saved_entries.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_oracle_clip.dart';
import 'package:weltenbibliothek/widgets/wb/wb_result_scene.dart';
import 'package:weltenbibliothek/widgets/wb/wb_rune_rods.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/api_config.dart';
import '../../../core/storage/unified_storage_service.dart';
import '../../../data/elder_futhark_24.dart';
import '../../../data/rune_sentences.dart';
import '../../../data/runen_gedicht.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../services/spirit_store.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/wb/wb_emoji_art_map.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/lesson_series_screen.dart';
import '../../../widgets/spirit_for_you.dart';
import '../runen_schatz_screen.dart';
import '../../../data/runen_grundlage.dart' show runenFachwoerter;
import '../../../services/tageskarte.dart';
import '../../../widgets/energie/tageskarten_verlauf.dart';
import '../../../widgets/spirit/aufklapp_text.dart';
import '../../../widgets/spirit/fachwort.dart';
import 'bind_rune_screen.dart';
import 'lernreihen_index_screen.dart';
import '../../../widgets/restriction_gate.dart';

class RunesOracleScreen extends StatefulWidget {
  const RunesOracleScreen({super.key});

  @override
  State<RunesOracleScreen> createState() => _RunesOracleScreenState();
}

class _RunesOracleScreenState extends State<RunesOracleScreen>
    with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF080709);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _primary = Color(0xFF9E38FF);
  static const Color _accent = Color(0xFF9E38FF);
  static const Color _gold = Color(0xFFBB85FF);
  static const String _kvKey = 'runes_history_v1';

  _Phase _phase = _Phase.pickSpread;
  _Spread _spread = _spreads[0];
  String _question = '';
  List<_DrawnRune> _drawn = [];
  int _focusIndex = 0;

  /// False until the first rune lies on the leather.
  bool _landed = false;
  String? _aiReading;
  String? _aiError;
  bool _loadingAi = false;

  /// Diary row of the open cast.
  String? _savedId;
  List<_RuneHistory> _history = [];

  // Bind-Rune
  bool _bindMode = false;
  final List<int> _bindSelection = [];

  late final AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _glowCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 5))
          ..repeat(reverse: true);
    _loadHistory();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final out = savedEntries(prefs, _kvKey, _RuneHistory.fromJson);
    if (mounted) setState(() => _history = out);
  }

  Future<void> _persistHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _history.take(30).map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_kvKey, list);
  }

  /// Counts up when today's rune was drawn, so the history loads again.
  int _dayDrawn = 0;

  /// The rune of the day is drawn once a day; tapping again shows it.
  Future<void> _dailyRune() async {
    HapticFeedback.mediumImpact();
    TageskartenZug? today;
    try {
      today = await Tageskarte.heute(TageskartenArt.rune);
    } catch (_) {
      today = null;
    }
    if (!mounted) return;
    if (today == null) {
      _castRunes();
      final d = _drawn.first;
      try {
        await Tageskarte.ziehe(TageskartenArt.rune,
            karte: d.rune.name, umgekehrt: d.reversed, frage: _question);
      } catch (_) {
        // The cast itself is in the diary; only the day rule is missing.
      }
      if (mounted) setState(() => _dayDrawn++);
      return;
    }
    final day = today;
    final rune = _elderFuthark.firstWhere((r) => r.name == day.karte,
        orElse: () => _elderFuthark.first);
    setState(() {
      _drawn = [
        _DrawnRune(
            rune: rune,
            reversed: day.umgekehrt && rune.canReverse,
            position: _spread.positions.first),
      ];
      _question = day.frage;
      _landed = false;
      _aiReading = null;
      _aiError = null;
      _savedId = null;
      _focusIndex = 0;
      _phase = _Phase.revealing;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Deine Rune für heute liegt schon. Morgen gibt es eine '
            'neue.')));
  }

  void _castRunes() {
    HapticFeedback.mediumImpact();
    final rand = math.Random();
    final deck = List<int>.generate(_elderFuthark.length, (i) => i)
      ..shuffle(rand);
    final picks = <_DrawnRune>[];
    for (int i = 0; i < _spread.count; i++) {
      final rune = _elderFuthark[deck[i]];
      final reversed = rand.nextDouble() < 0.30 && rune.canReverse;
      picks.add(_DrawnRune(
          rune: rune, reversed: reversed, position: _spread.positions[i]));
    }
    setState(() {
      _drawn = picks;
      _landed = false;
      _aiReading = null;
      _aiError = null;
      _savedId = null;
      _focusIndex = 0;
      _phase = _Phase.revealing;
    });
    _saveReading();
  }

  Future<void> _requestAiReading() async {
    HapticFeedback.selectionClick();
    setState(() {
      _loadingAi = true;
      _aiError = null;
    });
    final drawn = _drawn;
    var answer = '';
    try {
      final runesText = _drawn
          .map((d) => '${d.position}: ${d.rune.name} (${d.rune.glyph})'
              '${d.reversed ? " — umgekehrt/merkstave" : ""}: ${d.reversed ? d.rune.reversedMeaning : d.rune.meaning}')
          .join('\n');
      final prompt = StringBuffer()
        ..writeln(
            'Deute diesen Runenwurf in der Tradition des älteren Futhark:')
        ..writeln(
            'Frage: "${_question.isEmpty ? "Was zeigt das Wyrd?" : _question}"')
        ..writeln('Spread: ${_spread.name}')
        ..writeln('Runen:')
        ..writeln(runesText)
        ..writeln('')
        ..writeln('Lies in 4-5 Absätzen: erst der Gesamteindruck (Wyrd), dann '
            'Rune für Rune im Kontext, dann konkrete Handlung. '
            'Nordisch-mythologisch grundiert (Odin, Yggdrasil, Nornen), '
            'aber direkt anwendbar. Du-Form, ohne Disclaimer.');
      final token =
          Supabase.instance.client.auth.currentSession?.accessToken ?? '';
      final res = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/mentor/chat'),
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'personality': 'alchemist',
              'message': prompt.toString(),
              'world': 'energie',
              'conversationHistory': [],
            }),
          )
          .timeout(const Duration(seconds: 40));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        answer =
            '${data['reply'] ?? data['answer'] ?? data['response'] ?? data['message'] ?? ''}'
                .trim();
      }
    } catch (_) {
      // Handled below: the texts of the runes stay.
    }
    // Other runes were cast meanwhile.
    if (!mounted || !identical(drawn, _drawn)) return;
    setState(() {
      _loadingAi = false;
      if (answer.isEmpty) {
        _aiError = 'Die ausführliche Deutung ist gerade nicht erreichbar. Die '
            'Texte zu deinen Runen stehen oben.';
      } else {
        _aiReading = answer;
      }
    });
    if (answer.isNotEmpty) await _saveReading();
  }

  Future<void> _saveReading() async {
    final drawn = _drawn;
    final result = {
      'spread': _spread.code,
      'question': _question,
      'runes': [
        for (final d in drawn)
          {
            'glyph': d.rune.glyph,
            'name': d.rune.name,
            'reversed': d.reversed,
            'position': d.position,
          },
      ],
      'text': [
        for (final d in drawn) '${d.position}: ${d.title}. ${d.sentence}',
      ].join('\n'),
      'ai_reading': _aiReading,
    };
    final id = _savedId;
    if (id != null) {
      try {
        await SpiritStore.of('spirit_readings').update(id, {'result': result});
      } catch (_) {
        // The entry was deleted in the diary meanwhile.
      }
      return;
    }
    final spread = _spread;
    final question = _question;
    final userId = await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
    final saved = await SpiritReadingService.instance.save(
      userId: userId,
      username: UnifiedStorageService().getUsername('energie'),
      tool: 'runes',
      summary: '${spread.name}: ${drawn.map((d) => d.rune.name).join(", ")}',
      result: result,
    );
    _history = [
      _RuneHistory(
        spread: spread.code,
        question: question,
        glyphs: drawn.map((d) => d.rune.glyph).toList(),
        createdAt: DateTime.now().toIso8601String(),
      ),
      ..._history.take(29),
    ];
    await _persistHistory();
    if (!mounted) return;
    setState(() {
      if (identical(drawn, _drawn)) _savedId = saved?.id;
    });
  }

  void _reset() {
    setState(() {
      _phase = _Phase.pickSpread;
      _drawn = [];
      _aiReading = null;
      _aiError = null;
      _loadingAi = false;
      _savedId = null;
      _question = '';
      _bindMode = false;
      _bindSelection.clear();
    });
  }

  void _toggleBindRune() {
    HapticFeedback.selectionClick();
    setState(() {
      _bindMode = !_bindMode;
      _bindSelection.clear();
    });
  }

  void _toggleBindSelect(int idx) {
    HapticFeedback.lightImpact();
    setState(() {
      if (_bindSelection.contains(idx)) {
        _bindSelection.remove(idx);
      } else if (_bindSelection.length < 3) {
        _bindSelection.add(idx);
      }
    });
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
        title: 'Runen-Orakel',
        actions: [
          if (_phase == _Phase.revealing && _drawn.length > 1)
            IconButton(
              icon: Icon(Icons.link_rounded,
                  color: _bindMode ? _gold : Colors.white70),
              tooltip: _bindMode
                  ? 'Zurück zu deinen Runen'
                  : 'Runen zu einer Binderune verbinden',
              onPressed: _toggleBindRune,
            ),
          if (_phase == _Phase.revealing && _drawn.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              tooltip: 'Neuer Wurf',
              onPressed: _reset,
            ),
          if (_phase == _Phase.pickSpread && _history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.history_rounded, color: Colors.white),
              tooltip: 'Verlauf',
              onPressed: _showHistory,
            ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: wbPageTone(WBWorld.energie)),
          const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 32)),
          SafeArea(child: _content()),
          const IgnorePointer(child: WBVignette()),
        ],
      ),
    );
  }

  Widget _content() {
    switch (_phase) {
      case _Phase.pickSpread:
        return _pickSpreadPhase();
      case _Phase.revealing:
        return _revealPhase();
    }
  }

  Widget _pickSpreadPhase() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                gradient: LinearGradient(colors: [
                  _primary.withValues(alpha: 0.3),
                  _accent.withValues(alpha: 0.08)
                ]),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Stelle eine Frage',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            letterSpacing: 0,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    TextField(
                      maxLines: 2,
                      maxLength: 140,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText:
                            'Wenn du magst, z. B. "Welche Kraft ruft mich?"',
                        hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6)),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        counterStyle: const TextStyle(
                            color: Colors.white60, fontSize: 14),
                        border: WBInsetBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none),
                      ),
                      onChanged: (v) => _question = v.trim(),
                    ),
                  ]),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Wähle den Wurf',
            style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.w700),
            textAlign: TextAlign.center),
        const SizedBox(height: 14),
        ..._spreads.map((s) {
          final sel = s.code == _spread.code;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  setState(() => _spread = s);
                  if (s.code == 'daily') {
                    _dailyRune();
                  } else {
                    _castRunes();
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.all(14),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    gradient: sel
                        ? LinearGradient(colors: [
                            _primary.withValues(alpha: 0.4),
                            _accent.withValues(alpha: 0.15)
                          ])
                        : null,
                    color: sel ? null : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: sel ? _accent : Colors.white12),
                  ),
                  child: Row(children: [
                    WBEmojiIcon(s.icon, size: 32),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 3),
                            Text(s.tagline,
                                style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 14,
                                    height: 1.3),
                                maxLines: 2),
                          ]),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: _gold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _gold.withValues(alpha: 0.4)),
                      ),
                      child: Text('${s.count}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                    ),
                  ]),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const RunenSchatzScreen())),
            child: const Text('Echte Funde und alte Runenlieder ansehen'),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const LernreihenIndexScreen())),
            child: const Text('Die 24 Runen Tag für Tag lernen (Lernreihe)'),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            const Text('Begriffe:',
                style: TextStyle(color: Colors.white70, fontSize: 14)),
            for (final e in runenFachwoerter.entries)
              Fachwort(e.key,
                  erklaerung: e.value,
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
          ],
        ),
        const SizedBox(height: 18),
        TageskartenVerlauf(art: TageskartenArt.rune, neu: _dayDrawn),
      ],
    );
  }

  Widget _revealPhase() {
    if (_drawn.isEmpty) return const SizedBox.shrink();
    if (_bindMode) return _bindRuneView();

    final focused = _drawn[_focusIndex];
    final single = _drawn.length == 1;
    final main = _drawn[_spread.main];
    final vers = runenVerse[focused.rune.name]!;
    return Column(children: [
      // Runen-Reihe
      if (_drawn.length > 1)
        _afterLanding(Container(
          height: 110,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _drawn.length,
            itemBuilder: (_, i) {
              final d = _drawn[i];
              final selected = i == _focusIndex;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _focusIndex = i);
                  },
                  child: _runeStone(d, mini: true, selected: selected),
                ),
              );
            },
          ),
        )),

      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(children: [
            Text(focused.position,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            WBOracleClip(
              'rune_${kWBEmojiArt[focused.rune.glyph]?.replaceFirst('futhark_', '')}',
              surface: 'leather',
              reversed: focused.reversed,
              semanticLabel: focused.rune.name,
              fallback: _runeStone(focused, mini: false),
              onDone: _showMeaning,
            ),
            const SizedBox(height: 14),
            _afterLanding(Column(children: [
              Text(
                focused.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              Text(focused.rune.transliteration,
                  style: const TextStyle(
                      color: _accent, fontSize: 14, letterSpacing: 0)),
              const SizedBox(height: 8),
              Text(
                single
                    ? runePositionTexts[focused.position]!
                    : '${runePositionTexts[focused.position]} '
                        '${focused.sentence}',
                style: const TextStyle(
                    color: Colors.white70, fontSize: 16, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              SpiritForYou(
                meaning: single
                    ? main.sentence
                    : 'Schau besonders auf „${main.position}“. Dort liegt '
                        '${main.title}. ${main.sentence}',
                today: runeSentences[main.rune.name]![2]!,
                question: main.lesson.reflection.replaceAll(' — ', ', '),
                source: 'Runen',
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Short first, the rest opens on a tap.
                      AufklappText(
                        titel: focused.rune.name,
                        kurz: 'Liebe: ${vers.liebe}\n\n'
                            'Arbeit: ${vers.arbeit}',
                        lang: 'Achte auf: ${vers.warnung}\n\n'
                            'Überliefert: ${focused.lesson.meaning}\n\n'
                            'Stichworte: ${focused.reversed ? focused.rune.reversedMeaning : focused.rune.meaning}\n\n'
                            'Element: ${focused.rune.element}\n\n'
                            'Gottheit: ${focused.rune.deity}',
                      ),
                      if (focused.reversed) ...[
                        const SizedBox(height: 8),
                        Fachwort('Was heißt umgekehrt?',
                            erklaerung: runenFachwoerter['Merkstave']!,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 14)),
                      ],
                      const SizedBox(height: 12),
                      const Text('Aus dem altenglischen Runengedicht',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      RunenStrophe(focused.rune.name),
                    ]),
              ),
              const SizedBox(height: 18),
              if (_aiError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_aiError!,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14, height: 1.4),
                      textAlign: TextAlign.center),
                ),
              if (_aiReading == null && !_loadingAi)
                ElevatedButton.icon(
                  onPressed: _requestAiReading,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Von der KI deuten lassen',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, letterSpacing: 0)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                  ),
                )
              else if (_loadingAi)
                Column(children: [
                  AnimatedBuilder(
                    animation: _glowCtrl,
                    builder: (_, __) => Container(
                      width: 60,
                      height: 60,
                      decoration: WBCoinDecoration(_accent),
                      child: const Center(
                          child: Icon(Icons.auto_awesome,
                              color: WBCoinDecoration.ink, size: 26)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text('Die KI deutet deine Runen',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                ])
              else if (_aiReading != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: _accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: _accent.withValues(alpha: 0.4)),
                      ),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(Icons.auto_awesome_rounded,
                                  color: _gold, size: 18),
                              const SizedBox(width: 6),
                              const Text('Deutung der KI',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      letterSpacing: 0,
                                      fontWeight: FontWeight.w700)),
                            ]),
                            const SizedBox(height: 10),
                            SelectableText(_aiReading!,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    height: 1.6)),
                          ]),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (_question.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(children: [
                    const Icon(Icons.help_outline_rounded,
                        color: _gold, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: PlainText('„$_question“',
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontStyle: FontStyle.italic)),
                    ),
                  ]),
                ),
              const SizedBox(height: 12),
              const Text('Dieser Wurf steht auch in deinem Tagebuch.',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                  textAlign: TextAlign.center),
            ])),
          ]),
        ),
      ),
    ]);
  }

  void _showMeaning() {
    if (_landed) return;
    HapticFeedback.mediumImpact();
    setState(() => _landed = true);
  }

  Widget _afterLanding(Widget child) => IgnorePointer(
        ignoring: !_landed,
        child: AnimatedOpacity(
          opacity: _landed ? 1 : 0,
          duration: const Duration(milliseconds: 400),
          child: child,
        ),
      );

  Widget _bindRuneView() {
    return Column(children: [
      Container(
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _gold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _gold.withValues(alpha: 0.4)),
        ),
        child: Column(children: [
          const Text('Binderune',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            _bindSelection.isEmpty
                ? 'Wähle zwei oder drei Runen, die du verbinden willst.'
                : '${_bindSelection.length} Rune(n) gewählt: ${_bindSelection.map((i) => _drawn[i].rune.glyph).join(" + ")}',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ]),
      ),
      // Runen-Auswahl
      Container(
        height: 100,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: _drawn.length,
          itemBuilder: (_, i) {
            final d = _drawn[i];
            final sel = _bindSelection.contains(i);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () => _toggleBindSelect(i),
                child: _runeStone(d, mini: true, selected: sel),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 12),
      // Bind-Vorschau
      if (_bindSelection.length >= 2)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: WBResultScene(
              surface: 'leather',
              padding: EdgeInsets.zero,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: WBBindRune(
                  glyphs:
                      _bindSelection.map((i) => _drawn[i].rune.glyph).toList(),
                  height: 220,
                ),
              ),
            ),
          ),
        )
      else
        const Expanded(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                  'Sobald zwei Runen gewählt sind, siehst du hier die Binderune.',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                  textAlign: TextAlign.center),
            ),
          ),
        ),
      if (_bindSelection.length >= 2)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: FilledButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => BindRuneScreen(
                    startNamen: [
                      for (final i in _bindSelection) _drawn[i].rune.name
                    ]))),
            child: const Text('In der Binderune weitermachen: tragen, '
                'speichern, zurückschauen'),
          ),
        ),
    ]);
  }

  Widget _runeStone(_DrawnRune d, {bool mini = false, bool selected = false}) =>
      Center(
        widthFactor: 1,
        heightFactor: 1,
        child: WBRuneStone(
          d.rune.glyph,
          height: mini ? 80 : 230,
          reversed: d.reversed,
          selected: selected,
          semanticLabel: d.rune.name,
        ),
      );

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161219),
      isScrollControlled: true,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Verlauf',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
            const SizedBox(height: 14),
            if (_history.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text('Noch keine Würfe.',
                    style: TextStyle(color: Colors.white54),
                    textAlign: TextAlign.center),
              )
            else
              ..._history.map((h) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Text(h.glyphs.join(' '),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 20)),
                            const Spacer(),
                            Text(_fmt(h.createdAt),
                                style: const TextStyle(
                                    color: Colors.white60, fontSize: 14)),
                          ]),
                          if (h.question.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            PlainText('„${h.question}“',
                                style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ]),
                  )),
          ],
        ),
      ),
    );
  }

  String _fmt(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.';
    } catch (_) {
      return '';
    }
  }
}

enum _Phase { pickSpread, revealing }

class _Spread {
  final String code;
  final String name;
  final String tagline;
  final String icon;
  final int count;
  final List<String> positions;

  /// Index of the rune that gives the advice.
  final int main;
  const _Spread(
      this.code, this.name, this.tagline, this.icon, this.count, this.positions,
      {this.main = 0});
}

const List<_Spread> _spreads = [
  _Spread(
    'daily',
    'Tagesrune',
    'Eine Rune für den heutigen Tag.',
    'ᚱ',
    1,
    ['Heute'],
  ),
  _Spread(
    'norns',
    'Nornen-Wurf',
    'Drei Runen für gestern, heute und morgen.',
    'ᚦ',
    3,
    ['Urd (Vergangenheit)', 'Verdandi (Gegenwart)', 'Skuld (Zukunft)'],
    main: 1,
  ),
  _Spread(
    'asgard',
    'Asgard-Kreuz',
    'Fünf Runen für große Fragen.',
    'ᚹ',
    5,
    [
      'Wurzel der Frage',
      'Hindernis',
      'Verborgener Einfluss',
      'Empfohlene Tat',
      'Endergebnis',
    ],
    main: 3,
  ),
];

class _Rune {
  final String glyph;
  final String name;
  final String transliteration;
  final String meaning;
  final String reversedMeaning;
  final String element;
  final String deity;
  final bool canReverse;
  const _Rune(this.glyph, this.name, this.transliteration, this.meaning,
      this.reversedMeaning, this.element, this.deity, this.canReverse);
}

const List<_Rune> _elderFuthark = [
  _Rune(
      'ᚠ',
      'Fehu',
      'F',
      'Vieh, Wohlstand, Anfangskapital, materielle Manifestation, Erfolg durch Energie.',
      'Verlust von Reichtum, Habsucht, Energie blockiert.',
      'Feuer',
      'Frey · Vanir',
      true),
  _Rune(
      'ᚢ',
      'Uruz',
      'U',
      'Ur-Stier, Urkraft, Rohenergie, Vitalität, Mut zur Verwandlung.',
      'Schwäche, missbrauchte Kraft, gehemmte Lebensenergie.',
      'Erde',
      'Audhumla',
      true),
  _Rune(
      'ᚦ',
      'Thurisaz',
      'TH',
      'Dorn, Riesenkraft, durchbrechende Energie, Thor\'s Hammer, Schutz.',
      'Naive Verteidigung, unbedachtes Handeln, Aggression nach innen.',
      'Feuer',
      'Thor',
      true),
  _Rune(
      'ᚨ',
      'Ansuz',
      'A',
      'Odin, göttlicher Atem, Inspiration, gesprochenes Wort, Offenbarung.',
      'Manipulation durch Worte, Missverständnisse, Lügen.',
      'Luft',
      'Odin',
      true),
  _Rune(
      'ᚱ',
      'Raidho',
      'R',
      'Reise, Rad, Reise zu sich selbst, Rhythmus, geordnete Bewegung.',
      'Stillstand, falsche Richtung, Reise unterbrochen.',
      'Luft',
      'Forseti',
      true),
  _Rune(
      'ᚲ',
      'Kenaz',
      'K',
      'Fackel, Erkenntnis, Klarheit, Lehrmeisterschaft, schöpferisches Feuer.',
      'Verdunklung, Verlust von Hoffnung, Erkenntnis verweigert.',
      'Feuer',
      'Heimdall',
      true),
  _Rune(
      'ᚷ',
      'Gebo',
      'G',
      'Gabe, Austausch, Beziehung, sakrale Vereinigung, gegenseitige Hingabe.',
      '— (kann nicht umgekehrt werden)',
      'Luft',
      'Odin/Gefjon',
      false),
  _Rune(
      'ᚹ',
      'Wunjo',
      'W',
      'Freude, Harmonie, Gemeinschaft, das gute Zuhause, erfüllte Sehnsucht.',
      'Unzufriedenheit, Entfremdung von Gemeinschaft, Verlust der Freude.',
      'Erde',
      'Odin',
      true),
  _Rune(
      'ᚺ',
      'Hagalaz',
      'H',
      'Hagel, Krise als Reinigung, unausweichlicher Wandel, alte Strukturen brechen.',
      '— (Krise ist immer Krise)',
      'Wasser/Eis',
      'Urd · Niflheim',
      false),
  _Rune(
      'ᚾ',
      'Nauthiz',
      'N',
      'Not, Notwendigkeit, das was sein muss, innere Disziplin im Mangel.',
      'Verstärkter Mangel, Erschöpfung, falsche Knappheits-Annahme.',
      'Feuer/Eis',
      'Skuld',
      true),
  _Rune(
      'ᛁ',
      'Isa',
      'I',
      'Eis, Stillstand, Selbstkonzentration, Frieren als Schutz, Pause.',
      '— (Eis ist Eis)',
      'Eis',
      'Verdandi · Frost',
      false),
  _Rune(
      'ᛃ',
      'Jera',
      'J',
      'Jahr, Ernte, Zyklus, das was reift, geduldige Belohnung nach Arbeit.',
      '— (Zyklus ist immer Zyklus)',
      'Erde',
      'Frey/Freyja',
      false),
  _Rune(
      'ᛇ',
      'Eihwaz',
      'EI',
      'Eibe, Weltbaum, Lebensbaum, Verbindung Himmel-Erde, Unsterblichkeit.',
      '— (Weltbaum steht)',
      'Erde/Feuer',
      'Yggdrasil',
      false),
  _Rune(
      'ᛈ',
      'Perthro',
      'P',
      'Würfelbecher, Schicksal, das Verborgene wird offenbar, Geheimnisse.',
      'Manipulation durch Geheimnisse, schlechte Gewohnheit, Stagnation.',
      'Wasser',
      'Urd · Wyrd',
      true),
  _Rune(
      'ᛉ',
      'Algiz',
      'Z',
      'Elch, Schutz, höheres Selbst, Verbindung zu den Göttern, sakrale Grenze.',
      'Verlust des Schutzes, Verletzlichkeit, Verbindung zu Selbst gebrochen.',
      'Luft',
      'Heimdall',
      true),
  _Rune(
      'ᛊ',
      'Sowilo',
      'S',
      'Sonne, Sieg, Lebenskraft, Erleuchtung, Vollendung der Tat.',
      '— (Sonne scheint)',
      'Feuer',
      'Sol · Sonnengott',
      false),
  _Rune(
      'ᛏ',
      'Tiwaz',
      'T',
      'Tyr, Krieger-Gerechtigkeit, Opfer für höhere Sache, klares Urteil.',
      'Ungerechtigkeit, falscher Sieg, Opfer ohne Sinn.',
      'Luft',
      'Tyr',
      true),
  _Rune(
      'ᛒ',
      'Berkano',
      'B',
      'Birke, Mutter, Geburt, neuer Anfang, weibliche Schöpfungskraft.',
      'Familienkrise, gestörtes Wachstum, Vernachlässigung.',
      'Erde',
      'Frigg/Berchta',
      true),
  _Rune(
      'ᛖ',
      'Ehwaz',
      'E',
      'Pferd, Partnerschaft, harmonische Bewegung zu zweit, Vertrauen.',
      'Disharmonie in Partnerschaft, Vertrauensbruch, Stillstand.',
      'Erde',
      'Sleipnir · Freyr',
      true),
  _Rune(
      'ᛗ',
      'Mannaz',
      'M',
      'Mensch, Selbst-Reflexion, Menschheit, Selbst im Bezug zu anderen.',
      'Isolation, Selbsttäuschung, kalte Einsamkeit.',
      'Luft',
      'Heimdall/Mensch',
      true),
  _Rune(
      'ᛚ',
      'Laguz',
      'L',
      'Wasser, Intuition, Mond, Tiefen des Unbewussten, Fluss.',
      'Angst vor Tiefe, Überflutung von Emotionen, Verirrung.',
      'Wasser',
      'Njörd/Mond',
      true),
  _Rune(
      'ᛜ',
      'Ingwaz',
      'NG',
      'Frey/Ing, fruchtbarer Same, innere Wachstumskraft, Potenzial.',
      '— (Same ist Same)',
      'Erde',
      'Frey/Ing',
      false),
  _Rune(
      'ᛞ',
      'Dagaz',
      'D',
      'Tag, Durchbruch, Erleuchtung, Übergang Nacht-zu-Tag.',
      '— (Tag bricht an)',
      'Feuer/Luft',
      'Dagr',
      false),
  _Rune(
      'ᛟ',
      'Othala',
      'O',
      'Erbe, Heimat, Ahnenkraft, das was uns weitergegeben wurde, Wurzeln.',
      'Vorurteil, Klan-Engstirnigkeit, ungelöste Ahnen-Themen.',
      'Erde',
      'Ahnen · Asgard',
      true),
];

class _DrawnRune {
  final _Rune rune;
  final bool reversed;
  final String position;
  const _DrawnRune(
      {required this.rune, required this.reversed, required this.position});

  String get title => '${rune.name}${reversed ? ", umgekehrt" : ""}';
  String get sentence => runeSentences[rune.name]![reversed ? 1 : 0]!;

  /// The entry of the lesson series; both lists have the same order.
  LessonSeriesEntry get lesson =>
      elderFutharkPath24[_elderFuthark.indexOf(rune)];
}

class _RuneHistory {
  final String spread;
  final String question;
  final List<String> glyphs;
  final String createdAt;
  const _RuneHistory({
    required this.spread,
    required this.question,
    required this.glyphs,
    required this.createdAt,
  });
  Map<String, dynamic> toJson() => {
        'spread': spread,
        'question': question,
        'glyphs': glyphs,
        'createdAt': createdAt,
      };
  factory _RuneHistory.fromJson(Map<String, dynamic> j) => _RuneHistory(
        spread: j['spread'] as String? ?? 'daily',
        question: j['question'] as String? ?? '',
        glyphs: ((j['glyphs'] as List?) ?? const []).cast<String>(),
        createdAt: j['createdAt'] as String? ?? '',
      );
}
