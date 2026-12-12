// ☯ I-GING-ORAKEL · cinematic Münzwurf + Wandlung + AI-Lesung + Journal
//
// 4-Phasen-Flow:
//   1. IDLE: User formuliert Frage, drückt 'Münzen werfen'
//   2. THROWING: 6 Linien × 3 Münzen werden animiert geworfen (~10s)
//   3. RESULT: Hexagramm + ggf. Wandlungs-Hexagramm + AI-Lesung
//   4. JOURNAL: Verlaufs-Liste aller Befragungen (lokal SharedPreferences)

import 'package:weltenbibliothek/widgets/wb/wb_oracle_clip.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/api_config.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../data/iching_kingwen_64.dart';
import '../../../widgets/lesson_series_screen.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/spirit_for_you.dart';

/// One small thing to do for the upper half of a sign.
const _steps = {
  'Himmel': 'Beginne eine Sache, die du selbst in der Hand hast.',
  'Erde': 'Hör jemandem zu, ohne gleich einen Rat zu geben.',
  'Donner': 'Mach den ersten Schritt in den nächsten zehn Minuten.',
  'Wasser':
      'Schreib auf, was dir Sorgen macht. Schreib daneben, wer helfen kann.',
  'Berg': 'Halte einmal bewusst inne, bevor du antwortest oder zusagst.',
  'Wind': 'Mach einen sehr kleinen Schritt und wiederhole ihn morgen.',
  'Feuer': 'Sprich eine Sache freundlich aus, die du klar siehst.',
  'See': 'Tu etwas, das dir Freude macht, am besten mit jemandem zusammen.',
};

enum _Phase { idle, throwing, result, journal }

class IChingOracleScreen extends StatefulWidget {
  const IChingOracleScreen({super.key});

  @override
  State<IChingOracleScreen> createState() => _IChingOracleScreenState();
}

class _IChingOracleScreenState extends State<IChingOracleScreen>
    with TickerProviderStateMixin {
  static const _bg = Color(0xFF080609);
  static const _primary = Color(0xFF9E38FF);
  static const _accent = Color(0xFF9E38FF);
  static const _gold = Color(0xFFBB85FF);
  static const _kvKey = 'iching_journal_v1';

  late final AnimationController _bgCtrl;

  _Phase _phase = _Phase.idle;
  final _questionCtrl = TextEditingController();
  int _currentLine = 0; // 0..5

  /// The three coins of the current throw: clip name and what it waits for.
  String _coinClip = '';
  Completer<void> _coinsLie = Completer<void>();
  final List<int> _lineValues =
      []; // 6=alter Yin, 7=junges Yang, 8=junges Yin, 9=altes Yang
  String? _aiInterpretation;
  String? _aiError;
  bool _aiLoading = false;
  List<_JournalEntry> _journal = [];

  @override
  void initState() {
    super.initState();
    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..repeat(reverse: true);
    _loadJournal();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _questionCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadJournal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kvKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List;
        _journal = list
            .map((e) => _JournalEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  Future<void> _saveJournal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kvKey, jsonEncode(_journal.map((e) => e.toJson()).toList()));
  }

  Future<void> _throwAll() async {
    setState(() {
      _phase = _Phase.throwing;
      _currentLine = 0;
      _lineValues.clear();
      _aiInterpretation = null;
      _aiError = null;
      _aiLoading = false;
    });
    // 3 Münzen, jede 2 oder 3 (Yin/Yang) → Summe 6/7/8/9
    final rng = math.Random();
    final sums = List.generate(
        6,
        (_) =>
            6 +
            Iterable.generate(3, (_) => rng.nextInt(2))
                .reduce((a, b) => a + b));
    final clips = [for (final s in sums) 'coins_${rng.nextInt(2)}_$s'];
    clips.forEach(WBOracleClip.preload);
    for (var i = 0; i < 6; i++) {
      setState(() {
        _currentLine = i;
        _coinClip = clips[i];
        _coinsLie = Completer<void>();
      });
      await _coinsLie.future;
      if (!mounted || _phase != _Phase.throwing) return;
      HapticFeedback.mediumImpact();
      setState(() => _lineValues.add(sums[i]));
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted || _phase != _Phase.throwing) return;
    }
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted || _phase != _Phase.throwing) return;
    setState(() => _phase = _Phase.result);
    await _saveCurrentToJournal();
  }

  int _primaryHexIdx() {
    // Lines bottom-up. Build binary: yang=1, yin=0.
    // primary: 6→yin, 7→yang, 8→yin, 9→yang (alte werden zur Norm)
    var bin = 0;
    for (var i = 0; i < _lineValues.length; i++) {
      final v = _lineValues[i];
      final yang = v == 7 || v == 9;
      if (yang) bin |= (1 << i);
    }
    return _kingWenIndexFromBinary(bin);
  }

  int? _changingHexIdx() {
    // Nur wenn mindestens 1 alte Linie (6 oder 9) → Wandlung
    if (!_lineValues.any((v) => v == 6 || v == 9)) return null;
    var bin = 0;
    for (var i = 0; i < _lineValues.length; i++) {
      final v = _lineValues[i];
      // Alte Linien wandeln sich: 6→yang, 9→yin. Junge bleiben.
      final yang = v == 6 || v == 7;
      if (yang) bin |= (1 << i);
    }
    return _kingWenIndexFromBinary(bin);
  }

  // Binary (bottom-up, 6 bits) → King-Wen-Index (1..64)
  // Standard-Lookup nach Wilhelm. Vereinfachte Permutation:
  static const List<int> _kingWenLookup = [
    2,
    24,
    7,
    19,
    15,
    36,
    46,
    11,
    16,
    51,
    40,
    54,
    62,
    55,
    32,
    34,
    8,
    3,
    29,
    60,
    39,
    63,
    48,
    5,
    45,
    17,
    47,
    58,
    31,
    49,
    28,
    43,
    23,
    27,
    4,
    41,
    52,
    22,
    18,
    26,
    35,
    21,
    64,
    38,
    56,
    30,
    50,
    14,
    20,
    42,
    59,
    61,
    53,
    37,
    57,
    9,
    12,
    25,
    6,
    10,
    33,
    13,
    44,
    1,
  ];

  int _kingWenIndexFromBinary(int bin) {
    return _kingWenLookup[bin];
  }

  Future<void> _saveCurrentToJournal() async {
    final primaryIdx = _primaryHexIdx();
    final changingIdx = _changingHexIdx();
    _journal.insert(
        0,
        _JournalEntry(
          timestamp: DateTime.now(),
          question: _questionCtrl.text.trim(),
          primaryHex: primaryIdx,
          changingHex: changingIdx,
          changingLines: [
            for (var i = 0; i < _lineValues.length; i++)
              if (_lineValues[i] == 6 || _lineValues[i] == 9) i
          ],
        ));
    if (_journal.length > 50) _journal = _journal.sublist(0, 50);
    await _saveJournal();
  }

  Future<void> _runAILesung() async {
    setState(() {
      _aiLoading = true;
      _aiError = null;
    });
    final lines = [..._lineValues];
    final primary = ichingKingWen64[_primaryHexIdx() - 1];
    final changing = _changingHexIdx() != null
        ? ichingKingWen64[_changingHexIdx()! - 1]
        : null;
    final question = _questionCtrl.text.trim();

    final message = StringBuffer()
      ..writeln(
          'Meine Frage: ${question.isEmpty ? "(keine konkrete Frage)" : question}')
      ..writeln('')
      ..writeln('Primäres Hexagramm: ${primary.title} (${primary.subtitle})')
      ..writeln('Bedeutung: ${primary.meaning}');
    if (changing != null) {
      message
        ..writeln('')
        ..writeln(
            'Wandlungs-Hexagramm: ${changing.title} (${changing.subtitle})')
        ..writeln('Bedeutung: ${changing.meaning}');
    }
    message
      ..writeln('')
      ..writeln(
          'Bitte deute meine Befragung im Stil der Wilhelm-Übersetzung. Beziehe '
          'mich konkret auf meine Frage. Strukturiere: 1) Was die Situation jetzt zeigt '
          '2) Die richtige Haltung 3) Konkrete nächste Handlung.');

    var reply = '';
    try {
      final token =
          Supabase.instance.client.auth.currentSession?.accessToken ?? '';
      final uid = Supabase.instance.client.auth.currentUser?.id ?? '';
      final res = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/mentor/chat'),
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'personality': 'heiler',
              'message': message.toString(),
              'conversationHistory': [],
              'world': 'energie',
              'userId': uid,
              'systemPrompt':
                  'Du bist ein erfahrener I-Ging-Deuter im Stil von Richard Wilhelm. '
                      'Du sprichst weise, knapp, mit konkreten Hinweisen. Du erkennst '
                      'die Symbolik der Trigramme und Linien-Wandlungen.',
              'mentorDisplayName': 'I-Ging-Deuter',
              'mentorAvatarEmoji': '☯',
            }),
          )
          .timeout(const Duration(seconds: 45));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        reply = '${data['response'] ?? data['message'] ?? data['reply'] ?? ''}'
            .trim();
      }
    } catch (_) {
      // Handled below: the texts of the signs stay.
    }
    // Other coins were thrown meanwhile.
    if (!mounted || lines.join() != _lineValues.join()) return;
    setState(() {
      _aiLoading = false;
      if (reply.isEmpty) {
        _aiError = 'Die ausführliche Deutung ist gerade nicht erreichbar. Die '
            'Texte zu deinen Zeichen stehen oben.';
      } else {
        _aiInterpretation = reply;
      }
    });
  }

  void _resetToIdle() {
    setState(() {
      _phase = _Phase.idle;
      _lineValues.clear();
      _currentLine = 0;
      _aiInterpretation = null;
      _aiError = null;
      _aiLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'I-Ging-Orakel',
        actions: [
          IconButton(
            tooltip: 'Verlauf',
            icon: const Icon(Icons.history, color: _gold),
            onPressed: () => setState(() => _phase = _Phase.journal),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (_, child) => Stack(
          children: [
            Positioned.fill(
                child: DecoratedBox(
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                gradient: RadialGradient(
                  center: Alignment(
                      0.4 - _bgCtrl.value * 0.5, -0.4 + _bgCtrl.value * 0.3),
                  radius: 1.4,
                  colors: [
                    _accent.withValues(alpha: 0.20),
                    _primary.withValues(alpha: 0.09),
                    const Color(0xFF080609),
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            )),
            Positioned(
                top: -100 + _bgCtrl.value * 60,
                right: -70,
                child: _orb(_accent, 360, 0.15 + _bgCtrl.value * 0.06)),
            Positioned(
                bottom: -120 + _bgCtrl.value * 40,
                left: -60,
                child: _orb(_primary, 300, 0.12)),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.45,
              left: MediaQuery.of(context).size.width * 0.3,
              child: _orb(_gold, 200, 0.08),
            ),
            const Positioned.fill(
                child: IgnorePointer(
                    child:
                        WBAmbientParticles(world: WBWorld.energie, count: 32))),
            const Positioned.fill(child: IgnorePointer(child: WBVignette())),
            child!,
          ],
        ),
        child: SafeArea(
          child: switch (_phase) {
            _Phase.idle => _buildIdle(),
            _Phase.throwing => _buildThrowing(),
            _Phase.result => _buildResult(),
            _Phase.journal => _buildJournal(),
          },
        ),
      ),
    );
  }

  Widget _buildIdle() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      child: Column(
        children: [
          const Text('Stell deine Frage',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0)),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.black.withValues(alpha: 0.4),
                  border: Border.all(color: _accent.withValues(alpha: 0.35)),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextField(
                  controller: _questionCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText:
                        'z. B. "Wie sollte ich mit dieser Veränderung umgehen?"',
                    hintStyle: TextStyle(
                        color: Colors.white.withValues(alpha: 0.35),
                        fontSize: 14),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _throwAll,
              icon: const WBEmojiIcon('🪙', size: 24),
              label: const Text('Münzen werfen',
                  style:
                      TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Du wirfst drei Münzen sechsmal. Jeder Wurf ergibt eine Linie, von unten nach oben.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildThrowing() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text('Wurf ${_currentLine + 1} von 6',
              style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(height: 16),
          WBOracleClip(
            _coinClip,
            run: _currentLine,
            surface: 'wood',
            semanticLabel: 'Drei Münzen fallen auf den Tisch',
            fallback: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                WBEmojiIcon('🪙', size: 72),
                SizedBox(width: 12),
                WBEmojiIcon('🪙', size: 72),
                SizedBox(width: 12),
                WBEmojiIcon('🪙', size: 72),
              ],
            ),
            onDone: () {
              if (!_coinsLie.isCompleted) _coinsLie.complete();
            },
          ),
          const SizedBox(height: 18),
          // Schon geworfene Linien (von unten nach oben)
          for (var i = 5; i >= 0; i--)
            _renderLine(i, isPlaceholder: i >= _lineValues.length),
        ],
      ),
    );
  }

  Widget _renderLine(int idx, {required bool isPlaceholder}) {
    if (isPlaceholder) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        height: 6,
        width: 80,
        color: Colors.white.withValues(alpha: 0.06),
      );
    }
    final v = _lineValues[idx];
    final yang = v == 7 || v == 9;
    final changing = v == 6 || v == 9;
    if (yang) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        height: 6,
        width: 80,
        decoration: BoxDecoration(
          color: changing ? _gold : Colors.white,
          boxShadow: changing
              ? [BoxShadow(color: _gold.withValues(alpha: 0.7), blurRadius: 10)]
              : null,
        ),
      );
    } else {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 3),
            height: 6,
            width: 35,
            decoration: BoxDecoration(
              color: changing ? _gold : Colors.white,
              boxShadow: changing
                  ? [
                      BoxShadow(
                          color: _gold.withValues(alpha: 0.7), blurRadius: 10)
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 3),
            height: 6,
            width: 35,
            decoration: BoxDecoration(
              color: changing ? _gold : Colors.white,
              boxShadow: changing
                  ? [
                      BoxShadow(
                          color: _gold.withValues(alpha: 0.7), blurRadius: 10)
                    ]
                  : null,
            ),
          ),
        ],
      );
    }
  }

  Widget _buildResult() {
    final primaryIdx = _primaryHexIdx();
    final changingIdx = _changingHexIdx();
    final primary = ichingKingWen64[primaryIdx - 1];
    final changing =
        changingIdx != null ? ichingKingWen64[changingIdx - 1] : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_questionCtrl.text.trim().isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: PlainText('„${_questionCtrl.text.trim()}“',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontStyle: FontStyle.italic)),
            ),
          _hexCard('Dein Zeichen', primary, _lineValues, isChanging: false),
          if (changing != null) ...[
            const SizedBox(height: 14),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: _gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _gold.withValues(alpha: 0.5)),
                ),
                child: const Text('wandelt sich zu',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        letterSpacing: 0,
                        fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 14),
            _hexCard('Das Zeichen danach', changing, _lineValues,
                isChanging: true),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: _gold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _gold.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      'Sich wandelnde Linien (${_lineValues.where((v) => v == 6 || v == 9).length})',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          letterSpacing: 0,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  for (var i = 0; i < _lineValues.length; i++)
                    if (_lineValues[i] == 6 || _lineValues[i] == 9)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          'Linie ${i + 1} (${_lineValues[i] == 9 ? "Altes Yang" : "Altes Yin"}): '
                          '${_lineValues[i] == 9 ? "Ausgereiftes Yang wird zu Yin." : "Ausgereiftes Yin wird zu Yang."}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 14, height: 1.4),
                        ),
                      ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          _forYou(primary, changing),
          const SizedBox(height: 18),
          if (_aiError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_aiError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.4)),
            ),
          if (_aiInterpretation == null && !_aiLoading)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _runAILesung,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Von der KI deuten lassen',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, letterSpacing: 0)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          if (_aiLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(color: _gold),
              ),
            ),
          if (_aiInterpretation != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                gradient: LinearGradient(colors: [
                  _gold.withValues(alpha: 0.15),
                  _accent.withValues(alpha: 0.08)
                ]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _gold.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Text('Deutung der KI',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            letterSpacing: 0,
                            fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 10),
                  SelectableText(_aiInterpretation!,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14, height: 1.6)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _resetToIdle,
            icon: const Icon(Icons.refresh, color: Color(0xFFBB85FF)),
            label: const Text('Neue Befragung',
                style: TextStyle(color: const Color(0xFFBB85FF))),
            style: OutlinedButton.styleFrom(
                side: BorderSide(color: _accent.withValues(alpha: 0.5))),
          ),
        ],
      ),
    );
  }

  Widget _forYou(LessonSeriesEntry sign, LessonSeriesEntry? next) {
    final moving = _lineValues.where((v) => v == 6 || v == 9).length;
    final parts = sign.subtitle.split(' · ');
    final name = '„${parts.first}“';
    return SpiritForYou(
      meaning: next == null
          ? 'Dein Zeichen $name wandelt sich nicht. Die Lage ist gerade '
              'beständig, du kannst dich in Ruhe darauf einstellen.'
          : moving < 3
              ? 'Aus $name wird „${next.subtitle.split(' · ').first}“. Ein '
                  'Teil deiner Lage ist schon in Bewegung.'
              : 'Aus $name wird „${next.subtitle.split(' · ').first}“. Vieles '
                  'ändert sich zugleich. Lass dir Zeit und nimm eins nach dem '
                  'anderen.',
      today: _steps[parts.last.split('/').first] ?? _steps['Wind']!,
      question: sign.reflection.replaceAll(' — ', ', '),
      source: 'I-Ging',
    );
  }

  /// The title without the day of the lesson series.
  static String _title(LessonSeriesEntry hex) => hex.title.split(' — ').last;

  Widget _hexCard(String label, LessonSeriesEntry hex, List<int> lines,
      {required bool isChanging}) {
    final binaryYang = isChanging
        ? <bool>[
            for (var i = 0; i < lines.length; i++)
              lines[i] == 6 || lines[i] == 7
          ]
        : <bool>[
            for (var i = 0; i < lines.length; i++)
              lines[i] == 7 || lines[i] == 9
          ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.black.withValues(alpha: 0.4),
            border: Border.all(color: _accent.withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                  color: _accent.withValues(alpha: 0.25),
                  blurRadius: 20,
                  spreadRadius: -4),
            ],
          ),
          child: Column(
            children: [
              Text(label,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      letterSpacing: 0,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(hex.symbol,
                  style: const TextStyle(fontSize: 64, color: _gold, shadows: [
                    Shadow(color: Colors.black87, blurRadius: 14)
                  ])),
              const SizedBox(height: 8),
              Text(_title(hex),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              Text(hex.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontStyle: FontStyle.italic)),
              const SizedBox(height: 14),
              // 6 Linien von oben (idx 5) nach unten (idx 0)
              for (var i = 5; i >= 0; i--) _staticLine(binaryYang[i]),
              const SizedBox(height: 14),
              Text(hex.meaning,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 14, height: 1.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _staticLine(bool yang) {
    if (yang) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        height: 5,
        width: 90,
        color: Colors.white,
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          height: 5,
          width: 40,
          color: Colors.white),
      const SizedBox(width: 10),
      Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          height: 5,
          width: 40,
          color: Colors.white),
    ]);
  }

  Widget _buildJournal() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        children: [
          Row(children: [
            IconButton(
              tooltip: 'Zurück',
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => setState(() => _phase = _Phase.idle),
            ),
            Text('Verlauf · ${_journal.length} Befragungen',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.bold)),
          ]),
          Expanded(
            child: _journal.isEmpty
                ? const Center(
                    child: Text('Noch keine Befragungen',
                        style: TextStyle(color: Colors.white60)))
                : ListView.builder(
                    itemCount: _journal.length,
                    itemBuilder: (_, i) {
                      final e = _journal[i];
                      final hex = ichingKingWen64[e.primaryHex - 1];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: _accent.withValues(alpha: 0.2)),
                        ),
                        child: Row(children: [
                          Text(hex.symbol,
                              style:
                                  const TextStyle(fontSize: 32, color: _gold)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    '${e.timestamp.day}.${e.timestamp.month}.${e.timestamp.year}',
                                    style: TextStyle(
                                        color: const Color(0xFFBB85FF),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600)),
                                Text(_title(hex),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold)),
                                if (e.question.isNotEmpty)
                                  PlainText('„${e.question}“',
                                      style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                          fontStyle: FontStyle.italic),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis),
                                if (e.changingHex != null)
                                  Text(
                                      '→ ${_title(ichingKingWen64[e.changingHex! - 1])}',
                                      style: TextStyle(
                                          color: _gold.withValues(alpha: 0.8),
                                          fontSize: 14)),
                              ],
                            ),
                          ),
                        ]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _orb(Color color, double size, double opacity) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: WBBoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: opacity * 0.4),
            color.withValues(alpha: 0),
          ]),
        ),
      ),
    );
  }
}

class _JournalEntry {
  final DateTime timestamp;
  final String question;
  final int primaryHex;
  final int? changingHex;
  final List<int> changingLines;
  const _JournalEntry({
    required this.timestamp,
    required this.question,
    required this.primaryHex,
    this.changingHex,
    required this.changingLines,
  });
  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'question': question,
        'primaryHex': primaryHex,
        'changingHex': changingHex,
        'changingLines': changingLines,
      };
  factory _JournalEntry.fromJson(Map<String, dynamic> j) => _JournalEntry(
        timestamp: DateTime.parse(j['timestamp'] as String),
        question: j['question'] as String? ?? '',
        primaryHex: (j['primaryHex'] as num).toInt(),
        changingHex: (j['changingHex'] as num?)?.toInt(),
        changingLines: ((j['changingLines'] as List?)?.cast<num>() ?? const [])
            .map((e) => e.toInt())
            .toList(),
      );
}
