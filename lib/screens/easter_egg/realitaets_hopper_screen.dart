// Welt-Quiz: 7 questions that map the user to one of the app's four real
// worlds (Materie, Energie, Vorhang, Ursprung); the result opens that world. Replaces the previous
// 60-second glitch effect which lacked clear user intent. Cinematic styling
// stays consistent with WBGlassAppBar / WBAmbientParticles / WBVignette.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_ambient_particles.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';
import '../../widgets/wb/wb_emoji_icon.dart';
import '../energie_world_wrapper.dart';
import '../materie_world_wrapper.dart';
import '../ursprung/ursprung_world_wrapper.dart';
import '../vorhang/vorhang_world_wrapper.dart';

// ---------------------------------------------------------------------------
// Domain models
// ---------------------------------------------------------------------------

/// The four symbolic worlds that a user can land in.
enum QuizWorld { materie, energie, vorhang, ursprung }

/// Static metadata for a [QuizWorld]. Plain class instead of records to keep
/// dart2js compilation safe and readable.
class QuizWorldInfo {
  const QuizWorldInfo({
    required this.world,
    required this.name,
    required this.emoji,
    required this.color,
    required this.description,
  });

  final QuizWorld world;
  final String name;
  final String emoji;
  final Color color;
  final String description;
}

/// One answer option of a question. Picking it grants +1 point to [world].
class QuizOption {
  const QuizOption({required this.label, required this.world});

  final String label;
  final QuizWorld world;
}

/// A single quiz question with exactly four [options].
class QuizQuestion {
  // NOTE: dart2js kann List.length im const-Kontext nicht evaluieren - daher
  // KEIN assert hier. Alle Fragen oben haben per Convention 4 Optionen.
  const QuizQuestion({required this.prompt, required this.options});

  final String prompt;
  final List<QuizOption> options;
}

/// Persisted quiz result, serialised as JSON in SharedPreferences.
class QuizResult {
  const QuizResult({
    required this.world,
    required this.scores,
    required this.timestamp,
  });

  final QuizWorld world;
  final Map<QuizWorld, int> scores;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'world': world.name,
        'scores': <String, int>{
          for (final entry in scores.entries) entry.key.name: entry.value,
        },
        'date': timestamp.toIso8601String(),
      };

  static QuizResult? fromJson(Map<String, dynamic> json) {
    try {
      final worldName = json['world'] as String?;
      final dateStr = json['date'] as String?;
      final rawScores = json['scores'] as Map<String, dynamic>?;
      if (worldName == null || dateStr == null || rawScores == null) {
        return null;
      }
      final world = QuizWorld.values.firstWhere(
        (w) => w.name == worldName,
        orElse: () => QuizWorld.materie,
      );
      final scores = <QuizWorld, int>{
        for (final w in QuizWorld.values)
          w: (rawScores[w.name] as num?)?.toInt() ?? 0,
      };
      return QuizResult(
        world: world,
        scores: scores,
        timestamp: DateTime.tryParse(dateStr) ?? DateTime.now(),
      );
    } on Object {
      return null;
    }
  }
}

// ---------------------------------------------------------------------------
// Static catalogue
// ---------------------------------------------------------------------------

const Map<QuizWorld, QuizWorldInfo> _kWorldInfo = <QuizWorld, QuizWorldInfo>{
  QuizWorld.materie: QuizWorldInfo(
    world: QuizWorld.materie,
    name: 'Materie',
    emoji: '📜',
    color: Color(0xFF4FC3F7),
    description:
        'Du willst wissen, was wirklich war: Quellen, Akten und Belege. In der Materie recherchierst du Geschichte und Gegenwart.',
  ),
  QuizWorld.energie: QuizWorldInfo(
    world: QuizWorld.energie,
    name: 'Energie',
    emoji: '🧘',
    color: Color(0xFFB388FF),
    description:
        'Du suchst Sinn und innere Kraft. In der Energie findest du Meditation, Symbole und spirituelle Werkzeuge.',
  ),
  QuizWorld.vorhang: QuizWorldInfo(
    world: QuizWorld.vorhang,
    name: 'Vorhang',
    emoji: '🕯️',
    color: Color(0xFFE57373),
    description:
        'Dich ziehen Rätsel und Unerklärtes an. Hinter dem Vorhang warten Mythen, Geister und Übernatürliches mit Fakten dazu.',
  ),
  QuizWorld.ursprung: QuizWorldInfo(
    world: QuizWorld.ursprung,
    name: 'Ursprung',
    emoji: '🌌',
    color: Color(0xFFFFD54F),
    description:
        'Du fragst, woher alles kommt. Im Ursprung erkundest du Kosmos, Planet Erde und die Physik dahinter.',
  ),
};

const List<QuizQuestion> _kQuestions = <QuizQuestion>[
  QuizQuestion(
    prompt: 'Du hast einen freien Abend. Was reizt dich am meisten?',
    options: <QuizOption>[
      QuizOption(
        label: 'Einer Sache auf den Grund gehen, bis ich die Belege kenne.',
        world: QuizWorld.materie,
      ),
      QuizOption(
        label: 'Meditieren oder in mich hineinhören.',
        world: QuizWorld.energie,
      ),
      QuizOption(
        label: 'Eine alte Spukgeschichte lesen und prüfen, was dran ist.',
        world: QuizWorld.vorhang,
      ),
      QuizOption(
        label: 'Unter freiem Himmel die Sterne anschauen.',
        world: QuizWorld.ursprung,
      ),
    ],
  ),
  QuizQuestion(
    prompt: 'Eine Nachricht klingt unglaublich. Was tust du?',
    options: <QuizOption>[
      QuizOption(
        label: 'Ich suche die Originalquelle und Gegenbelege.',
        world: QuizWorld.materie,
      ),
      QuizOption(
        label: 'Ich achte darauf, wie sie sich für mich anfühlt.',
        world: QuizWorld.energie,
      ),
      QuizOption(
        label: 'Ich frage mich, was hinter dem Vorhang verborgen bleibt.',
        world: QuizWorld.vorhang,
      ),
      QuizOption(
        label: 'Ich frage, was die Naturgesetze dazu sagen.',
        world: QuizWorld.ursprung,
      ),
    ],
  ),
  QuizQuestion(
    prompt: 'Welche Frage lässt dich nicht los?',
    options: <QuizOption>[
      QuizOption(
        label: 'Wer hat in der Geschichte wirklich entschieden?',
        world: QuizWorld.materie,
      ),
      QuizOption(
        label: 'Was gibt meinem Leben Sinn und Kraft?',
        world: QuizWorld.energie,
      ),
      QuizOption(
        label: 'Gibt es Dinge, die wir uns nicht erklären können?',
        world: QuizWorld.vorhang,
      ),
      QuizOption(
        label: 'Woher kommt alles, was es gibt?',
        world: QuizWorld.ursprung,
      ),
    ],
  ),
  QuizQuestion(
    prompt: 'Welches Buch würdest du zuerst aufschlagen?',
    options: <QuizOption>[
      QuizOption(
        label: 'Ein Archiv mit Akten und Dokumenten.',
        world: QuizWorld.materie,
      ),
      QuizOption(
        label: 'Ein Buch über Symbole, Chakren und Meditation.',
        world: QuizWorld.energie,
      ),
      QuizOption(
        label: 'Eine Sammlung von Mythen und Legenden.',
        world: QuizWorld.vorhang,
      ),
      QuizOption(
        label: 'Ein Buch über Kosmos, Erde und Leben.',
        world: QuizWorld.ursprung,
      ),
    ],
  ),
  QuizQuestion(
    prompt: 'Was ist für dich ein guter Beweis?',
    options: <QuizOption>[
      QuizOption(
        label: 'Ein Dokument, das man nachprüfen kann.',
        world: QuizWorld.materie,
      ),
      QuizOption(
        label: 'Eine Erfahrung, die mich verändert.',
        world: QuizWorld.energie,
      ),
      QuizOption(
        label: 'Viele Zeugen, die unabhängig dasselbe berichten.',
        world: QuizWorld.vorhang,
      ),
      QuizOption(
        label: 'Eine Messung, die jeder wiederholen kann.',
        world: QuizWorld.ursprung,
      ),
    ],
  ),
  QuizQuestion(
    prompt: 'Wo fühlst du dich am wohlsten?',
    options: <QuizOption>[
      QuizOption(
        label: 'In einer Bibliothek voller Fakten.',
        world: QuizWorld.materie,
      ),
      QuizOption(
        label: 'In der Stille eines Waldes.',
        world: QuizWorld.energie,
      ),
      QuizOption(
        label: 'In einer alten Burg mit Geschichten.',
        world: QuizWorld.vorhang,
      ),
      QuizOption(
        label: 'Auf einem Berg unter dem Nachthimmel.',
        world: QuizWorld.ursprung,
      ),
    ],
  ),
  QuizQuestion(
    prompt: 'Welcher Satz passt am besten zu dir?',
    options: <QuizOption>[
      QuizOption(
        label: 'Ich glaube, was ich prüfen kann.',
        world: QuizWorld.materie,
      ),
      QuizOption(
        label: 'Ich vertraue meiner inneren Stimme.',
        world: QuizWorld.energie,
      ),
      QuizOption(
        label: 'Die Welt ist geheimnisvoller, als sie scheint.',
        world: QuizWorld.vorhang,
      ),
      QuizOption(
        label: 'Alles hängt mit allem zusammen, vom Atom bis zur Galaxie.',
        world: QuizWorld.ursprung,
      ),
    ],
  ),
];

enum _ScreenPhase { intro, quiz, result }

class RealitaetsHopperScreen extends StatefulWidget {
  const RealitaetsHopperScreen({super.key});

  @override
  State<RealitaetsHopperScreen> createState() => _RealitaetsHopperScreenState();
}

class _RealitaetsHopperScreenState extends State<RealitaetsHopperScreen>
    with TickerProviderStateMixin {
  static const String _prefsKey = 'welt_quiz_result_v1';

  late final AnimationController _ambientCtrl;
  late final AnimationController _questionCtrl;
  late final AnimationController _resultCtrl;

  _ScreenPhase _phase = _ScreenPhase.intro;
  int _currentIndex = 0;
  final Map<QuizWorld, int> _scores = <QuizWorld, int>{
    for (final w in QuizWorld.values) w: 0,
  };
  QuizResult? _lastResult;
  QuizResult? _currentResult;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
    _questionCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _resultCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _loadLastResult();
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _questionCtrl.dispose();
    _resultCtrl.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Persistence
  // -------------------------------------------------------------------------

  Future<void> _loadLastResult() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null) return;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final parsed = QuizResult.fromJson(decoded);
        if (mounted && parsed != null) {
          setState(() => _lastResult = parsed);
        }
      }
    } on Object {
      // Ignore corrupt cache entries -- quiz still works fresh.
    }
  }

  Future<void> _persistResult(QuizResult result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(result.toJson()));
    } on Object {
      // Persistence failure is non-fatal.
    }
  }

  // -------------------------------------------------------------------------
  // Flow control
  // -------------------------------------------------------------------------

  void _startQuiz() {
    HapticFeedback.selectionClick();
    setState(() {
      _phase = _ScreenPhase.quiz;
      _currentIndex = 0;
      for (final w in QuizWorld.values) {
        _scores[w] = 0;
      }
    });
    _questionCtrl
      ..reset()
      ..forward();
  }

  Future<void> _answerSelected(QuizOption option) async {
    HapticFeedback.selectionClick();
    _scores[option.world] = (_scores[option.world] ?? 0) + 1;

    if (_currentIndex >= _kQuestions.length - 1) {
      await _finishQuiz();
      return;
    }

    await _questionCtrl.reverse();
    if (!mounted) return;
    setState(() => _currentIndex += 1);
    _questionCtrl.forward();
  }

  Future<void> _finishQuiz() async {
    // Determine winning world. On ties, prefer order in enum to stay stable.
    QuizWorld winner = QuizWorld.materie;
    int best = -1;
    for (final w in QuizWorld.values) {
      final score = _scores[w] ?? 0;
      if (score > best) {
        best = score;
        winner = w;
      }
    }

    final result = QuizResult(
      world: winner,
      scores: Map<QuizWorld, int>.from(_scores),
      timestamp: DateTime.now(),
    );

    await _persistResult(result);
    HapticFeedback.mediumImpact();

    if (!mounted) return;
    setState(() {
      _phase = _ScreenPhase.result;
      _currentResult = result;
      _lastResult = result;
    });
    _resultCtrl
      ..reset()
      ..forward();
  }

  Future<void> _share(QuizResult result) async {
    final info = _kWorldInfo[result.world]!;
    final text =
        'Mein Weltenbibliothek-Welt-Quiz-Ergebnis: ${info.emoji} ${info.name} '
        '(${info.description})';

    try {
      await Share.share(text, subject: 'Mein Welt-Quiz-Ergebnis');
    } on Object {
      // Fallback: clipboard + snackbar.
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('In Zwischenablage kopiert'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF070605),
      appBar: WBGlassAppBar(
        world: WBWorld.vorhang,
        title: 'Welt-Quiz',
        centerTitle: true,
      ),
      body: Stack(
        children: <Widget>[
          const _AmbientBackground(),
          AnimatedBuilder(
            animation: _ambientCtrl,
            builder: (context, _) => _OrbsLayer(progress: _ambientCtrl.value),
          ),
          const WBAmbientParticles(
            world: WBWorld.vorhang,
            count: 50,
          ),
          const WBVignette(),
          SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _buildPhase(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhase() {
    switch (_phase) {
      case _ScreenPhase.intro:
        return _IntroView(
          key: const ValueKey<String>('intro'),
          lastResult: _lastResult,
          onStart: _startQuiz,
        );
      case _ScreenPhase.quiz:
        final q = _kQuestions[_currentIndex];
        return _QuizView(
          key: ValueKey<int>(_currentIndex),
          question: q,
          index: _currentIndex,
          total: _kQuestions.length,
          animation: _questionCtrl,
          onSelected: _answerSelected,
        );
      case _ScreenPhase.result:
        final result = _currentResult;
        if (result == null) {
          // Defensive: should not happen, but fall back to intro.
          return _IntroView(
            key: const ValueKey<String>('intro-fallback'),
            lastResult: _lastResult,
            onStart: _startQuiz,
          );
        }
        return _ResultView(
          key: const ValueKey<String>('result'),
          result: result,
          animation: _resultCtrl,
          onShare: () => _share(result),
          onRetry: _startQuiz,
        );
    }
  }
}

// ---------------------------------------------------------------------------
// Background layers
// ---------------------------------------------------------------------------

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.2, -0.4),
          radius: 1.4,
          colors: <Color>[
            Color(0xFF1B1714),
            Color(0xFF0D0B0A),
            Color(0xFF050404),
          ],
          stops: <double>[0.0, 0.55, 1.0],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}

class _OrbsLayer extends StatelessWidget {
  const _OrbsLayer({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final t = progress * 2 * math.pi;
    return IgnorePointer(
      child: Stack(
        children: <Widget>[
          _orb(
            left: 40 + math.sin(t) * 18,
            top: 90 + math.cos(t * 0.7) * 22,
            size: 220,
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.18),
          ),
          _orb(
            right: 30 + math.cos(t * 0.5) * 20,
            top: 240 + math.sin(t * 0.4) * 18,
            size: 180,
            color: const Color(0xFF00D3ED).withValues(alpha: 0.16),
          ),
          _orb(
            left: 80 + math.cos(t * 0.3) * 14,
            bottom: 80 + math.sin(t * 0.6) * 24,
            size: 260,
            color: const Color(0xFFFFD700).withValues(alpha: 0.10),
          ),
        ],
      ),
    );
  }

  Widget _orb({
    double? left,
    double? right,
    double? top,
    double? bottom,
    required double size,
    required Color color,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, Colors.transparent],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Intro view
// ---------------------------------------------------------------------------

class _IntroView extends StatelessWidget {
  const _IntroView(
      {super.key, required this.lastResult, required this.onStart});

  final QuizResult? lastResult;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final lr = lastResult;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 80, 28, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Spacer(),
          Center(
            child: Text(
              'Welche Welt\ngehört zu dir?',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 42,
                height: 1.05,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.96),
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              '7 Fragen. Sei ehrlich, nicht clever.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.white.withValues(alpha: 0.68),
                letterSpacing: 0.4,
              ),
            ),
          ),
          const Spacer(),
          _GlassPrimaryButton(
            label: 'Quiz starten',
            onTap: onStart,
            accent: const Color(0xFFFFD700),
          ),
          const SizedBox(height: 18),
          if (lr != null) _LastResultPill(result: lr),
        ],
      ),
    );
  }
}

class _LastResultPill extends StatelessWidget {
  const _LastResultPill({required this.result});

  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    final info = _kWorldInfo[result.world]!;
    final days = DateTime.now().difference(result.timestamp).inDays;
    final label = days <= 0
        ? 'heute'
        : days == 1
            ? 'gestern'
            : 'vor $days Tagen';
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: WBBoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: info.color.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                WBEmojiIcon(info.emoji, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Zuletzt: ${info.name} ($label)',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 14,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Quiz view
// ---------------------------------------------------------------------------

class _QuizView extends StatelessWidget {
  const _QuizView({
    super.key,
    required this.question,
    required this.index,
    required this.total,
    required this.animation,
    required this.onSelected,
  });

  final QuizQuestion question;
  final int index;
  final int total;
  final AnimationController animation;
  final ValueChanged<QuizOption> onSelected;

  @override
  Widget build(BuildContext context) {
    final progress = (index + 1) / total;
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
    final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _ProgressBar(progress: progress),
          const SizedBox(height: 10),
          Text(
            'Frage ${index + 1} von $total',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 14,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 28),
          FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: slide,
              child: Text(
                question.prompt,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.94),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Expanded(
            child: FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: slide,
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: question.options.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final opt = question.options[i];
                    return _OptionCard(
                      label: opt.label,
                      onTap: () => onSelected(opt),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Stack(
        children: <Widget>[
          Container(
            height: 4,
            color: Colors.white.withValues(alpha: 0.08),
          ),
          AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              height: 4,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[Color(0xFFFFD700), Color(0xFF7C4DFF)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatefulWidget {
  const _OptionCard({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_OptionCard> createState() => _OptionCardState();
}

class _OptionCardState extends State<_OptionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(
                  alpha: _pressed ? 0.12 : 0.06,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(
                    alpha: _pressed ? 0.32 : 0.16,
                  ),
                  width: 1,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          Color(0xFFFFD700),
                          Color(0xFF7C4DFF),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: GoogleFonts.inter(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 16,
                        height: 1.35,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Result view
// ---------------------------------------------------------------------------

class _ResultView extends StatelessWidget {
  const _ResultView({
    super.key,
    required this.result,
    required this.animation,
    required this.onShare,
    required this.onRetry,
  });

  final QuizResult result;

  void _openWorld(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => switch (result.world) {
              QuizWorld.energie => const EnergieWorldWrapper(),
              QuizWorld.vorhang => const VorhangWorldWrapper(),
              QuizWorld.ursprung => const UrsprungWorldWrapper(),
              QuizWorld.materie => const MaterieWorldWrapper(),
            }));
  }

  final AnimationController animation;
  final VoidCallback onShare;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final info = _kWorldInfo[result.world]!;
    final totalPoints = _kQuestions.length;
    final scale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
    );
    final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 96, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: FadeTransition(
              opacity: fade,
              child: ScaleTransition(
                scale: scale,
                child: Container(
                  width: 168,
                  height: 168,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: <Color>[
                        info.color.withValues(alpha: 0.45),
                        Colors.transparent,
                      ],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: info.color.withValues(alpha: 0.55),
                        blurRadius: 60,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: WBEmojiIcon(info.emoji, size: 96),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          FadeTransition(
            opacity: fade,
            child: Text(
              info.name,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: info.color,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: 4,
                shadows: <Shadow>[
                  Shadow(
                    color: info.color.withValues(alpha: 0.6),
                    blurRadius: 18,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FadeTransition(
            opacity: fade,
            child: Text(
              info.description,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: 20,
                height: 1.4,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 32),
          FadeTransition(
            opacity: fade,
            child: Text(
              'DEINE AFFINITÄTEN',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 14,
                letterSpacing: 2.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final w in QuizWorld.values)
            FadeTransition(
              opacity: fade,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _AffinityBar(
                  info: _kWorldInfo[w]!,
                  score: result.scores[w] ?? 0,
                  total: totalPoints,
                  isWinner: w == result.world,
                ),
              ),
            ),
          const SizedBox(height: 26),
          FadeTransition(
            opacity: fade,
            child: _GlassPrimaryButton(
              label: '${info.name.toUpperCase()} BETRETEN',
              onTap: () => _openWorld(context),
              accent: info.color,
            ),
          ),
          const SizedBox(height: 12),
          FadeTransition(
            opacity: fade,
            child: _GlassPrimaryButton(
              label: 'ERGEBNIS TEILEN',
              onTap: onShare,
              accent: info.color,
            ),
          ),
          const SizedBox(height: 12),
          FadeTransition(
            opacity: fade,
            child: TextButton(
              onPressed: onRetry,
              child: Text(
                'Quiz wiederholen',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AffinityBar extends StatelessWidget {
  const _AffinityBar({
    required this.info,
    required this.score,
    required this.total,
    required this.isWinner,
  });

  final QuizWorldInfo info;
  final int score;
  final int total;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (score / total).clamp(0.0, 1.0);
    final percent = (ratio * 100).round();
    final emphasis = isWinner ? 1.0 : 0.55;
    return Opacity(
      opacity: isWinner ? 1.0 : 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              WBEmojiIcon(info.emoji, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  info.name,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6 + 0.4 * emphasis),
                    fontSize: 14,
                    fontWeight: isWinner ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              Text(
                '$percent %',
                style: TextStyle(
                  color: info.color.withValues(alpha: 0.55 + 0.45 * emphasis),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: <Widget>[
                Container(
                  height: isWinner ? 8 : 5,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: ratio),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return FractionallySizedBox(
                      widthFactor: value,
                      child: Container(
                        height: isWinner ? 8 : 5,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              info.color.withValues(alpha: 0.95),
                              info.color.withValues(alpha: 0.55),
                            ],
                          ),
                          boxShadow: isWinner
                              ? <BoxShadow>[
                                  BoxShadow(
                                    color: info.color.withValues(alpha: 0.6),
                                    blurRadius: 10,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared primary button
// ---------------------------------------------------------------------------

class _GlassPrimaryButton extends StatefulWidget {
  const _GlassPrimaryButton({
    required this.label,
    required this.onTap,
    required this.accent,
  });

  final String label;
  final VoidCallback onTap;
  final Color accent;

  @override
  State<_GlassPrimaryButton> createState() => _GlassPrimaryButtonState();
}

class _GlassPrimaryButtonState extends State<_GlassPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
              decoration: WBBoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    widget.accent.withValues(alpha: 0.18),
                    widget.accent.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: widget.accent.withValues(alpha: 0.45),
                  width: 1.2,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: widget.accent.withValues(alpha: 0.35),
                    blurRadius: 24,
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.96),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.5,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
