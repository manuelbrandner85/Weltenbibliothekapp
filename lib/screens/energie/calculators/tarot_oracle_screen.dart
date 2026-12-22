// Tarot spreads with all 78 cards. Every reading is saved by itself; the card
// of the day is the one of the Spirit start page. The AI reading is an extra.

import 'package:weltenbibliothek/utils/saved_entries.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_oracle_clip.dart';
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
import '../../../data/tarot_minor_arcana.dart';
import '../../../data/tarot_sentences.dart';
import '../../../services/spirit_day.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../services/spirit_store.dart';
import '../../../services/tarot_stil.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/wb/wb_tarot_card.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/energie/tarot_original.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/restriction_gate.dart';
import 'lernreihen_index_screen.dart';
import 'new_spirit_tool_screens.dart' show TarotDailyDrawScreen;
import 'tarot_lexicon_screen.dart';

class TarotOracleScreen extends StatefulWidget {
  const TarotOracleScreen({super.key});

  @override
  State<TarotOracleScreen> createState() => _TarotOracleScreenState();
}

class _TarotOracleScreenState extends State<TarotOracleScreen>
    with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF070608);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _primary = Color(0xFF9E38FF);
  static const Color _accent = Color(0xFF9E38FF);
  static const Color _gold = Color(0xFFBB85FF);
  static const String _kvKey = 'tarot_history_v1';

  _Phase _phase = _Phase.pickSpread;

  /// The card of the day has its own tool, see TarotDailyDrawScreen.
  _Spread _spread = _spreads[1];
  String _question = '';
  List<_DrawnCard> _drawn = [];
  int _focusIndex = 0;

  /// False until the first card lies face up.
  bool _turned = false;
  String? _aiReading;
  String? _aiError;
  bool _loadingAi = false;

  /// Diary row of the open reading.
  String? _savedId;
  List<_TarotHistoryEntry> _history = [];

  late final AnimationController _shuffleCtrl;
  late final AnimationController _glowCtrl;

  @override
  void initState() {
    super.initState();
    _shuffleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
    _loadHistory();
  }

  @override
  void dispose() {
    _shuffleCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final out = savedEntries(prefs, _kvKey, _TarotHistoryEntry.fromJson);
    if (mounted) setState(() => _history = out);
  }

  Future<void> _persistHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _history.take(30).map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_kvKey, list);
  }

  Future<void> _shuffleAndDraw() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _phase = _Phase.shuffling;
      _aiReading = null;
      _aiError = null;
      _savedId = null;
    });
    _shuffleCtrl.forward(from: 0);
    final List<_DrawnCard> picks;
    if (_spread.code == 'daily') {
      try {
        picks = [
          _DrawnCard(
              card: await drawSpiritDayCard(),
              reversed: false,
              position: _spread.positions.first),
        ];
      } catch (_) {
        if (!mounted) return;
        setState(() => _phase = _Phase.pickSpread);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Die Karte konnte nicht gezogen werden. Versuch es '
                'noch einmal.')));
        return;
      }
    } else {
      final rand = math.Random();
      final deck = tarotDeck..shuffle(rand);
      picks = [
        for (var i = 0; i < _spread.count; i++)
          _DrawnCard(
              card: deck[i],
              reversed: rand.nextDouble() < 0.35,
              position: _spread.positions[i]),
      ];
    }
    if (picks.first.hasClip) {
      WBOracleClip.preload('tarot_${picks.first.card.index}');
    }
    await Future.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    setState(() {
      _drawn = picks;
      _turned = !picks.first.hasClip;
      _focusIndex = 0;
      _phase = _Phase.revealing;
    });
    HapticFeedback.heavyImpact();
    // The card of the day is already in the diary.
    if (_spread.code != 'daily') await _saveReading();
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
      final cardsText = _drawn
          .map((d) =>
              '${d.position}: ${d.card.name}${d.reversed ? " (umgekehrt)" : ""}: ${d.reversed ? d.card.reversedMeaning : d.card.meaning}')
          .join('\n');
      final prompt = StringBuffer()
        ..writeln('Lies das folgende Tarot-Legesystem für die Frage:')
        ..writeln(
            'Frage: "${_question.isEmpty ? "Was darf ich heute wissen?" : _question}"')
        ..writeln('Spread: ${_spread.name}')
        ..writeln('Karten:')
        ..writeln(cardsText)
        ..writeln('')
        ..writeln(
            'Lies in 4-6 Absätzen: erst Gesamtbild, dann Karte für Karte, '
            'dann konkrete Handlungsempfehlung. Schreib in der Du-Form, '
            'mit Wärme aber ohne Esoterik-Klischees.');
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
      // Handled below: the texts of the cards stay.
    }
    // Another reading was started meanwhile.
    if (!mounted || !identical(drawn, _drawn)) return;
    setState(() {
      _loadingAi = false;
      if (answer.isEmpty) {
        _aiError = 'Die ausführliche Deutung ist gerade nicht erreichbar. Die '
            'Texte zu deinen Karten stehen oben.';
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
      'cards': [
        for (final d in drawn)
          {
            'index': d.card.index,
            'id': d.card.fullId,
            'name': d.card.name,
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
      tool: 'tarot',
      summary: '${spread.name}: ${drawn.map((d) => d.card.name).join(", ")}',
      result: result,
    );
    _history = [
      _TarotHistoryEntry(
        spread: spread.code,
        question: question,
        cardNames: drawn.map((d) => d.card.name).toList(),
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
        title: 'Tarot-Orakel',
        actions: [
          if (_phase == _Phase.revealing && _drawn.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              tooltip: 'Neue Lesung',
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
              child: WBAmbientParticles(world: WBWorld.energie, count: 38)),
          SafeArea(child: _buildContent()),
          const IgnorePointer(child: WBVignette()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_phase) {
      case _Phase.pickSpread:
        return _pickSpreadPhase();
      case _Phase.shuffling:
        return _shufflingPhase();
      case _Phase.revealing:
        return _revealPhase();
    }
  }

  Widget _pickSpreadPhase() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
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
                  _primary.withValues(alpha: 0.25),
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
                            'Wenn du magst, z. B. "Was darf ich loslassen?"',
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
        const Text('Wähle dein Legesystem',
            style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.w700),
            textAlign: TextAlign.center),
        const SizedBox(height: 10),
        const TarotStilSchalter(),
        const SizedBox(height: 10),
        // The card of the day lives in its own tool, so it is drawn only
        // once a day and keeps its history with question and note.
        _dailyLink(),
        ..._spreads.where((s) => s.code != 'daily').map((s) => _spreadCard(s)),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const LernreihenIndexScreen())),
            child: const Text('Die Karten Schritt für Schritt lernen '
                '(Lernreihe)'),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const TarotLexiconScreen(lernen: true))),
            child: const Text('Karten abfragen und lernen'),
          ),
        ),
        if (_history.isNotEmpty) ...[
          const SizedBox(height: 18),
          Center(
            child: TextButton.icon(
              onPressed: _showHistory,
              icon: const Icon(Icons.history_rounded,
                  color: Colors.white54, size: 16),
              label: Text('Verlauf · ${_history.length} Lesungen',
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ),
          ),
        ],
      ],
    );
  }

  Widget _dailyLink() => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const TarotDailyDrawScreen())),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: const Row(children: [
                WBEmojiIcon('🌅', size: 32),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tageskarte',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 3),
                        Text(
                            'Eine Karte pro Tag, mit Verlauf. Öffnet das '
                            'eigene Werkzeug.',
                            style: TextStyle(
                                color: Colors.white60,
                                fontSize: 14,
                                height: 1.3)),
                      ]),
                ),
                Icon(Icons.chevron_right, color: Colors.white54),
              ]),
            ),
          ),
        ),
      );

  Widget _spreadCard(_Spread s) {
    final sel = s.code == _spread.code;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _spread = s);
            _shuffleAndDraw();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: sel
                  ? LinearGradient(colors: [
                      _primary.withValues(alpha: 0.3),
                      _accent.withValues(alpha: 0.15)
                    ])
                  : null,
              color: sel ? null : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sel ? _primary : Colors.white12),
            ),
            child: Row(children: [
              WBEmojiIcon(s.icon, size: 36),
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
                              color: Colors.white60, fontSize: 14, height: 1.3),
                          maxLines: 2),
                    ]),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: _gold.withValues(alpha: 0.15),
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
  }

  Widget _shufflingPhase() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedBuilder(
          animation: _shuffleCtrl,
          builder: (_, __) {
            return SizedBox(
              width: 160,
              height: 220,
              child: Stack(
                children: List.generate(7, (i) {
                  final t = _shuffleCtrl.value;
                  final offset =
                      math.sin((t * 4 + i * 0.5) * math.pi) * 30 * (1 - t);
                  final rotation =
                      math.sin((t * 6 + i * 0.7) * math.pi) * 0.4 * (1 - t);
                  return Positioned(
                    left: 50 + offset,
                    top: 30 + i * 6.0 - i * t * 30,
                    child: Transform.rotate(
                      angle: rotation,
                      child: _cardBack(width: 60, height: 100),
                    ),
                  );
                }),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        const Text('Die Karten werden gemischt',
            style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        const Text('Denk an deine Frage.',
            style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
                fontStyle: FontStyle.italic)),
      ]),
    );
  }

  Widget _revealPhase() {
    if (_drawn.isEmpty) return const SizedBox.shrink();
    final focused = _drawn[_focusIndex];
    final single = _drawn.length == 1;
    final main = _drawn[_spread.main];

    return Column(children: [
      // Karten-Reihe (klein, scroll-bar)
      if (_drawn.length > 1)
        _afterTurn(Container(
          height: 130,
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
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 70,
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                  color: _primary.withValues(alpha: 0.6),
                                  blurRadius: 14,
                                  spreadRadius: 1)
                            ]
                          : null,
                    ),
                    child: _cardFace(d, mini: true, selected: selected),
                  ),
                ),
              );
            },
          ),
        )),

      // Fokussierte Karte gross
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
            if (focused.hasClip)
              WBOracleClip(
                'tarot_${focused.card.index}',
                surface: 'wood',
                reversed: focused.reversed,
                semanticLabel: focused.card.name,
                fallback: _cardFace(focused, mini: false),
                onDone: _showMeaning,
              )
            else
              _cardFace(focused, mini: false),
            const SizedBox(height: 14),
            _afterTurn(Column(children: [
              Text(
                focused.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                single
                    ? 'Das ist deine Karte für heute. Sie bleibt bis Mitternacht '
                        'dieselbe.'
                    : '${tarotPositionTexts[focused.position]} '
                        '${focused.sentence}',
                style: const TextStyle(
                    color: Colors.white70, fontSize: 16, height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TarotDeutungKarte(focused.card, umgekehrt: focused.reversed),
              const SizedBox(height: 16),
              SpiritForYou(
                meaning: single
                    ? main.sentence
                    : 'Schau besonders auf „${main.position}“. Dort liegt '
                        '${main.title}. ${main.sentence}',
                today: main.card.step,
                question: main.card.question,
                source: 'Tarot',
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
              // AI-Lesung
              if (_aiReading == null && !_loadingAi)
                ElevatedButton.icon(
                  onPressed: _requestAiReading,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Von der KI deuten lassen',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, letterSpacing: 0)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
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
                      decoration: WBCoinDecoration(_primary),
                      child: const Center(
                          child: Icon(Icons.auto_awesome,
                              color: WBCoinDecoration.ink, size: 28)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text('Die KI deutet deine Karten',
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
                        color: _primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: _primary.withValues(alpha: 0.4)),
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
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              if (_question.isNotEmpty) ...[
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
                const SizedBox(height: 14),
              ],
              const Text('Diese Karten stehen auch in deinem Tagebuch.',
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                  textAlign: TextAlign.center),
            ])),
          ]),
        ),
      ),
    ]);
  }

  void _showMeaning() {
    if (!_turned) setState(() => _turned = true);
  }

  Widget _afterTurn(Widget child) => IgnorePointer(
        ignoring: !_turned,
        child: AnimatedOpacity(
          opacity: _turned ? 1 : 0,
          duration: const Duration(milliseconds: 400),
          child: child,
        ),
      );

  Widget _cardBack({double width = 100, double height = 160}) => WBTarotCard(
        'back',
        height: height,
        fallback: _drawnBack(width: width, height: height),
      );

  Widget _drawnBack({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: const LinearGradient(
          colors: [Color(0xFF311B92), Color(0xFF4527A0), Color(0xFF161319)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _gold.withValues(alpha: 0.5), width: 1.2),
        boxShadow: [
          BoxShadow(
              color: _primary.withValues(alpha: 0.3),
              blurRadius: 8,
              spreadRadius: 1),
        ],
      ),
      child: Center(
        child: Text('☽',
            style: TextStyle(
                fontSize: width * 0.45, color: _gold.withValues(alpha: 0.7))),
      ),
    );
  }

  Widget _cardFace(_DrawnCard d, {bool mini = false, bool selected = false}) {
    final w = mini ? 60.0 : 180.0;
    final h = mini ? 95.0 : 280.0;
    final drawn = Container(
      width: w,
      height: h,
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [
            const Color(0xFFF5E6D3),
            const Color(0xFFE8D4B8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(mini ? 6 : 12),
        border: Border.all(
            color: selected ? _gold : _primary.withValues(alpha: 0.6),
            width: mini ? 1 : 2),
        boxShadow: [
          BoxShadow(
              color: _primary.withValues(alpha: 0.3),
              blurRadius: mini ? 6 : 16,
              spreadRadius: 1),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          WBEmojiIcon(d.card.emoji, size: mini ? 28 : 80),
          if (!mini) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(d.card.name,
                  style: const TextStyle(
                      color: Color(0xFF4A148C),
                      fontSize: 14,
                      fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center),
            ),
          ],
        ],
      ),
    );
    return Transform.rotate(
      angle: d.reversed ? math.pi : 0,
      child: DecoratedBox(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          borderRadius: BorderRadius.circular(mini ? 4 : 10),
          boxShadow: [
            BoxShadow(
                color: (selected ? _gold : Colors.black)
                    .withValues(alpha: selected ? 0.7 : 0.45),
                blurRadius: mini ? 8 : 18,
                spreadRadius: selected ? 1 : 0),
          ],
        ),
        child: WBTarotCard(
          d.card.fullId,
          height: h,
          fallback: drawn,
          semanticLabel: d.title,
        ),
      ),
    );
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF110E13),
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
                child: Text('Noch keine Lesungen.',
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
                            WBEmojiIcon(_spreadIcon(h.spread), size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(_spreadName(h.spread),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                            ),
                            Text(_fmt(h.createdAt),
                                style: const TextStyle(
                                    color: Colors.white60, fontSize: 14)),
                          ]),
                          if (h.question.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            PlainText('„${h.question}“',
                                style: const TextStyle(
                                    color: Colors.white60,
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                          ],
                          const SizedBox(height: 6),
                          Text(h.cardNames.join(' · '),
                              style: TextStyle(
                                  color: const Color(0xFFA982E9)
                                      .withValues(alpha: 0.9),
                                  fontSize: 14),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                        ]),
                  )),
          ],
        ),
      ),
    );
  }

  String _spreadIcon(String code) => _spreads
      .firstWhere((s) => s.code == code, orElse: () => _spreads[0])
      .icon;
  String _spreadName(String code) => _spreads
      .firstWhere((s) => s.code == code, orElse: () => _spreads[0])
      .name;
  String _fmt(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.';
    } catch (_) {
      return '';
    }
  }
}

enum _Phase { pickSpread, shuffling, revealing }

class _Spread {
  final String code;
  final String name;
  final String tagline;
  final String icon;
  final int count;
  final List<String> positions;

  /// Index of the card that gives the advice.
  final int main;
  const _Spread(
      this.code, this.name, this.tagline, this.icon, this.count, this.positions,
      {this.main = 0});
}

const List<_Spread> _spreads = [
  _Spread(
    'daily',
    'Tageskarte',
    'Eine Karte für heute',
    '🌅',
    1,
    ['Heute'],
  ),
  _Spread(
    'vgz',
    'Vergangenheit · Gegenwart · Zukunft',
    'Klassische Legung mit 3 Karten',
    '⚖️',
    3,
    ['Vergangenheit', 'Gegenwart', 'Zukunft'],
    main: 1,
  ),
  _Spread(
    'relationship',
    'Beziehung',
    '5 Karten für dich und einen anderen Menschen',
    '💞',
    5,
    [
      'Du',
      'Der andere Mensch',
      'Eure Verbindung',
      'Was du brauchst',
      'Was der andere braucht',
    ],
    main: 3,
  ),
  _Spread(
    'celtic',
    'Keltisches Kreuz',
    '10 Karten für große Fragen',
    '✨',
    10,
    [
      'Gegenwart',
      'Herausforderung',
      'Wurzel/Vergangenheit',
      'Mögliche Zukunft',
      'Bewusstes Ziel',
      'Nahe Zukunft',
      'Dein Standpunkt',
      'Äußere Einflüsse',
      'Hoffnung/Furcht',
      'Endergebnis',
    ],
    main: 6,
  ),
];

class _DrawnCard {
  final TarotCard card;
  final bool reversed;
  final String position;
  const _DrawnCard(
      {required this.card, required this.reversed, required this.position});

  /// Only the major arcana are filmed being turned over.
  bool get hasClip => card.suit == TarotSuit.major && !tarotOriginal.value;
  String get title => '${card.name}${reversed ? ", umgekehrt" : ""}';
  String get sentence => card.sentence(reversed: reversed);
}

class _TarotHistoryEntry {
  final String spread;
  final String question;
  final List<String> cardNames;
  final String createdAt;
  const _TarotHistoryEntry({
    required this.spread,
    required this.question,
    required this.cardNames,
    required this.createdAt,
  });
  Map<String, dynamic> toJson() => {
        'spread': spread,
        'question': question,
        'cards': cardNames,
        'createdAt': createdAt,
      };
  factory _TarotHistoryEntry.fromJson(Map<String, dynamic> j) =>
      _TarotHistoryEntry(
        spread: j['spread'] as String? ?? 'daily',
        question: j['question'] as String? ?? '',
        cardNames: ((j['cards'] as List?) ?? const []).cast<String>(),
        createdAt: j['createdAt'] as String? ?? '',
      );
}
