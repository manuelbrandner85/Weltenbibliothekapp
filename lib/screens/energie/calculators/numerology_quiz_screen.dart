// Numerologie-Quiz: drei Stufen mit je 10 Fragen und eine Stufe mit Fragen
// zu den eigenen Zahlen. Antworten werden jedes Mal neu gemischt, falsch
// beantwortete Fragen kommen in der nächsten Runde zuerst wieder.
// 5/10/20 XP pro Frage. Rechenfragen rechnet die NumerologyEngine aus.

import 'dart:math';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../models/energie_profile.dart';
import '../../../services/achievement_service.dart';
import '../../../services/activity_log_service.dart';
import '../../../services/spirit_calculations/numerology_engine.dart';
import '../../../services/spirit_calculations/numerology_quiz_logik.dart';
import '../../../services/storage_service.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/spirit_for_you.dart';
import 'shared_calc_bg.dart';
import '../../../widgets/restriction_gate.dart';

enum _QuizLevel { grundlagen, fortgeschritten, experte, meineZahlen }

/// SharedPreferences key: ids of questions answered wrong.
const _falschKey = 'numerology_quiz_falsch_v1';

class NumerologyQuizScreen extends StatefulWidget {
  const NumerologyQuizScreen({super.key, this.profil, this.zufall});

  /// For pictures and tests; otherwise the profile is loaded.
  final EnergieProfile? profil;

  /// For tests: a fixed order of answers.
  final Random? zufall;

  @override
  State<NumerologyQuizScreen> createState() => _NumerologyQuizScreenState();
}

class _NumerologyQuizScreenState extends State<NumerologyQuizScreen> {
  _QuizLevel _level = _QuizLevel.grundlagen;
  int _index = 0;
  int _score = 0;
  int _xp = 0;
  int? _selected;
  bool _revealed = false;
  bool _finished = false;

  /// First question answered wrong: that is what the user can learn.
  QuizFrage? _missed;

  late final Random _zufall = widget.zufall ?? Random();
  EnergieProfile? _profil;

  /// Questions answered wrong in earlier rounds, kept on this phone.
  Set<String> _falsch = {};

  late List<QuizFrage> _questions;

  @override
  void initState() {
    super.initState();
    _profil = widget.profil;
    _questions = _neu(_level);
    StreakTrackingService().trackToolUsage('numerology_quiz');
    _laden();
  }

  Future<void> _laden() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final falsch = (prefs.getStringList(_falschKey) ?? const []).toSet();
      final profil = widget.profil ??
          (await StorageService().loadEnergieProfile())?.forCalculation;
      if (!mounted) return;
      setState(() {
        _falsch = falsch;
        _profil = profil;
        // Only reorder before the first answer, never in the middle of a round.
        if (_index == 0 && !_revealed) _questions = _neu(_level);
      });
    } catch (e) {
      // Without saved data the quiz simply starts in its normal order.
      debugPrint('Numerologie-Quiz: $e');
    }
  }

  Future<void> _merken(String id, bool richtig) async {
    _falsch = merkeAntwort(_falsch, id, richtig);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_falschKey, _falsch.toList());
    } catch (e) {
      debugPrint('Numerologie-Quiz: $e');
    }
  }

  List<QuizFrage> _neu(_QuizLevel level) =>
      wiederholungZuerst(_buildQuestions(level, _zufall, _profil), _falsch);

  /// Questions of this round that were answered wrong before.
  int get _wiederholungen =>
      _questions.where((q) => _falsch.contains(q.id)).length;

  int get _xpPerQuestion => switch (_level) {
        _QuizLevel.grundlagen => 5,
        _QuizLevel.fortgeschritten => 10,
        _QuizLevel.experte => 20,
        _QuizLevel.meineZahlen => 10,
      };

  String get _levelLabel => switch (_level) {
        _QuizLevel.grundlagen => 'Grundlagen',
        _QuizLevel.fortgeschritten => 'Fortgeschritten',
        _QuizLevel.experte => 'Experte',
        _QuizLevel.meineZahlen => 'Meine Zahlen',
      };

  /// Seven of ten, or the same share of a shorter round.
  int get _bestehen => (_questions.length * 0.7).ceil();

  void _pick(int i) {
    if (_revealed) return;
    final q = _questions[_index];
    final correct = i == q.richtig;
    _merken(q.id, correct);
    setState(() {
      _selected = i;
      _revealed = true;
      if (correct) {
        _score++;
        _xp += _xpPerQuestion;
      } else {
        _missed ??= q;
      }
    });
    // Echtzeit-Tagging: jede Antwort -> ActivityLog (XP serverseitig).
    ActivityLogService.instance.logQuestionAnswered(
      quizId: 'numerology_${_level.name}',
      xp: correct ? _xpPerQuestion : 0,
      correct: correct,
    );
  }

  void _next() {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _selected = null;
        _revealed = false;
      });
    } else {
      setState(() => _finished = true);
      _grantAchievements();
    }
  }

  Future<void> _grantAchievements() async {
    final passed = _score >= _bestehen;
    final allRight = _score == _questions.length;
    final svc = AchievementService();
    if (passed) {
      switch (_level) {
        case _QuizLevel.grundlagen:
          await svc.incrementProgress('numerology_quiz_lehrling');
          break;
        case _QuizLevel.fortgeschritten:
          await svc.incrementProgress('numerology_quiz_geselle');
          break;
        case _QuizLevel.experte:
          await svc.incrementProgress('numerology_quiz_meister');
          if (allRight) {
            await svc.incrementProgress('numerology_quiz_guru');
          }
          break;
        case _QuizLevel.meineZahlen:
          break;
      }
    }
  }

  void _switchLevel(_QuizLevel l) {
    setState(() {
      _level = l;
      _questions = _neu(l);
      _index = 0;
      _score = 0;
      _xp = 0;
      _selected = null;
      _revealed = false;
      _finished = false;
      _missed = null;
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
      backgroundColor: const Color(0xFF070608),
      extendBodyBehindAppBar: true,
      appBar: const WBGlassAppBar(
        title: 'Numerologie-Quiz',
        world: WBWorld.energie,
      ),
      body: CalcAnimatedBg(
        primaryColor: const Color(0xFF7C4DFF),
        secondaryColor: const Color(0xFFBB85FF),
        child: Stack(
          children: [
            const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 30),
            ),
            const WBVignette(),
            SafeArea(
              child: _finished ? _buildResults() : _buildQuiz(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuiz() {
    final q = _questions[_index];
    return Column(
      children: [
        _levelSwitcher(),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (_index + 1) / _questions.length,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation(Color(0xFF7C4DFF)),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text('Frage ${_index + 1} / ${_questions.length}',
                  style: const TextStyle(color: Colors.white60, fontSize: 14)),
              const Spacer(),
              Text('$_xp XP gesammelt',
                  style: const TextStyle(
                      color: Color(0xFFBB85FF),
                      fontSize: 14,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
            children: [
              if (_index == 0 && _wiederholungen > 0) ...[
                _wiederholungHinweis(),
                const SizedBox(height: 10),
              ],
              _questionCard(q.frage),
              const SizedBox(height: 14),
              ...List.generate(q.antworten.length, (i) {
                final isCorrect = i == q.richtig;
                final isSelected = _selected == i;
                Color border = Colors.white.withValues(alpha: 0.08);
                Color bg = Colors.white.withValues(alpha: 0.05);
                if (_revealed) {
                  if (isCorrect) {
                    border = Colors.greenAccent;
                    bg = Colors.green.withValues(alpha: 0.15);
                  } else if (isSelected) {
                    border = Colors.redAccent;
                    bg = Colors.red.withValues(alpha: 0.15);
                  }
                } else if (isSelected) {
                  border = const Color(0xFF7C4DFF);
                  bg = const Color(0xFF7C4DFF).withValues(alpha: 0.18);
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _pick(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(14),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: bg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: border, width: 1.4),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: WBCoinDecoration(Color(0xFF8552CB)),
                            child: Text(
                              String.fromCharCode(65 + i),
                              style: const TextStyle(
                                color: WBCoinDecoration.ink,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              q.antworten[i],
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 1.4),
                            ),
                          ),
                          if (_revealed && isCorrect)
                            const Icon(Icons.check_circle,
                                color: Colors.greenAccent, size: 18)
                          else if (_revealed && isSelected)
                            const Icon(Icons.cancel,
                                color: Colors.redAccent, size: 18),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              if (_revealed) ...[
                const SizedBox(height: 10),
                _explanationCard(q.erklaerung),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C4DFF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: WBSlabShape(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _index + 1 < _questions.length
                          ? 'Weiter'
                          : 'Ergebnis ansehen',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _levelSwitcher() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: _QuizLevel.values.map((l) {
          final sel = l == _level;
          final label = switch (l) {
            _QuizLevel.grundlagen => 'Grundlagen\n5 XP',
            _QuizLevel.fortgeschritten => 'Fortgeschritten\n10 XP',
            _QuizLevel.experte => 'Experte\n20 XP',
            _QuizLevel.meineZahlen => 'Meine Zahlen\n10 XP',
          };
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: GestureDetector(
                onTap: () => _switchLevel(l),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: sel
                        ? const Color(0xFF7C4DFF).withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: sel
                          ? const Color(0xFF7C4DFF)
                          : Colors.white.withValues(alpha: 0.1),
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: sel ? Colors.white : Colors.white60,
                      fontSize: 13,
                      fontWeight: sel ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _wiederholungHinweis() => Container(
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: const Color(0xFFEBBE3A).withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: const Color(0xFFEBBE3A).withValues(alpha: 0.45)),
        ),
        child: Row(children: [
          const Icon(Icons.replay_rounded, color: Color(0xFFEBBE3A), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _wiederholungen == 1
                  ? 'Die erste Frage hattest du beim letzten Mal falsch. '
                      'Jetzt kommt sie noch einmal.'
                  : 'Die ersten $_wiederholungen Fragen hattest du beim '
                      'letzten Mal falsch. Jetzt kommen sie noch einmal.',
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.4),
            ),
          ),
        ]),
      );

  Widget _questionCard(String text) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: const Color(0xFF7C4DFF).withValues(alpha: 0.4)),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
        ),
      ),
    );
  }

  Widget _explanationCard(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Color(0xFFBB85FF).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFFBB85FF).withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline_rounded,
              color: Color(0xFFBB85FF), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final total = _questions.length;
    final pct = _score / total;
    final passed = _score >= _bestehen;
    final medal = switch (_level) {
      _QuizLevel.grundlagen => passed ? '🥉 Lehrling' : 'noch nicht bestanden',
      _QuizLevel.fortgeschritten =>
        passed ? '🥈 Geselle' : 'noch nicht bestanden',
      _QuizLevel.experte => passed ? '🥇 Meister' : 'noch nicht bestanden',
      _QuizLevel.meineZahlen =>
        passed ? 'Du kennst deine Zahlen' : 'noch nicht bestanden',
    };
    final allRight = _score == total;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 30),
        const Text(
          'Quiz beendet!',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4),
        ),
        const SizedBox(height: 6),
        Text(
          '$_levelLabel · ${(pct * 100).toStringAsFixed(0)} %',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white60, fontSize: 14),
        ),
        const SizedBox(height: 24),
        Center(
          child: Container(
            width: 140,
            height: 140,
            decoration: WBCoinDecoration(Color(0xFF7C4DFF)),
            alignment: Alignment.center,
            child: Text('$_score / $total',
                style: const TextStyle(
                    color: WBCoinDecoration.ink,
                    fontSize: 30,
                    fontWeight: FontWeight.w900)),
          ),
        ),
        const SizedBox(height: 24),
        SpiritForYou(
          meaning: _missed == null
              ? 'Alles richtig. Du kannst Zahlen jetzt selbst deuten.'
              : 'Das nimmst du mit: '
                  '${_missed!.erklaerung.replaceAll('--', '–')} '
                  'Diese Frage kommt in der nächsten Runde wieder.',
          today: switch (_level) {
            _QuizLevel.grundlagen =>
              'Rechne die Lebenszahl eines Menschen aus, den du magst: '
                  'Kürze Tag, Monat und Jahr einzeln auf eine Ziffer, zähl sie '
                  'zusammen und kürze noch einmal. Nur 11, 22 und 33 bleiben '
                  'stehen.',
            _QuizLevel.fortgeschritten =>
              'Schau dir deine Seelenzahl an und überleg, ob sie zu dem passt, '
                  'was du dir gerade wünschst.',
            _QuizLevel.experte =>
              'Erklär heute jemandem in zwei Sätzen, wie die Lebenszahl '
                  'entsteht. So merkst du sie dir am besten.',
            _QuizLevel.meineZahlen =>
              'Schreib deine Lebenszahl und dein persönliches Jahr auf einen '
                  'Zettel und lies abends nach, was sie bedeuten.',
          },
          tool: 'Numerologie',
          toolLabel: 'Meine Zahlen ansehen',
        ),
        const SizedBox(height: 16),
        _statCard('XP verdient', '+$_xp XP', Icons.bolt_rounded),
        const SizedBox(height: 8),
        _statCard('Auszeichnung', medal, Icons.workspace_premium_rounded),
        if (allRight) ...[
          const SizedBox(height: 8),
          _statCard(
              'Perfekt!', '💎 Zahlen-Guru (Platin)', Icons.diamond_rounded),
        ],
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _switchLevel(_level),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C4DFF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: WBSlabShape(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Nochmal versuchen',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('Zurück', style: TextStyle(color: Colors.white70)),
          ),
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFBB85FF), size: 20),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
// QUESTIONS -- Antworten werden jede Runde neu gemischt. Rechenfragen
// rechnet die Engine, die falschen Zahlen kommen zufällig aus allen
// möglichen Ergebnissen.
// ══════════════════════════════════════════════════════════════════════

List<QuizFrage> _buildQuestions(
    _QuizLevel level, Random zufall, EnergieProfile? profil) {
  switch (level) {
    case _QuizLevel.grundlagen:
      return [for (final q in _grundlagenFragen) q.gemischt(zufall)];
    case _QuizLevel.fortgeschritten:
      return [for (final q in _fortgeschrittenFragen) q.gemischt(zufall)];
    case _QuizLevel.experte:
      return _expertenFragen(zufall);
    case _QuizLevel.meineZahlen:
      if (profil == null) return [_ohneProfil];
      return eigeneFragen(
        geburt: profil.birthDate,
        vorname: profil.firstName,
        nachname: profil.lastName,
        heute: DateTime.now(),
        zufall: zufall,
      );
  }
}

/// Shown while there is no profile: still a fair question.
const _ohneProfil = QuizFrage(
  id: 'eigen_ohne_profil',
  frage: 'Für Fragen zu deinen eigenen Zahlen brauchen wir dein Geburtsdatum '
      'und deinen Namen im Energie-Profil. Woraus entsteht die Lebenszahl?',
  antworten: [
    'Aus dem Geburtsdatum',
    'Aus dem Vornamen',
    'Aus der Hausnummer',
    'Aus dem Sternzeichen',
  ],
  richtig: 0,
  erklaerung: 'Die Lebenszahl kommt nur aus dem Geburtsdatum. Leg dein Profil '
      'an, dann rechnet das Quiz mit deinen echten Zahlen.',
);

const _grundlagenFragen = <QuizFrage>[
  QuizFrage(
    id: 'g_lebenszahl',
    frage: 'Wie berechnet man die Lebenszahl?',
    antworten: [
      'Alle Buchstaben des Namens addieren',
      'Geburtsdatum auf eine Ziffer reduzieren',
      'Geburtsmonat mal Geburtstag',
      'Quersumme des Geburtsjahres',
    ],
    richtig: 1,
    erklaerung:
        'Die Lebenszahl entsteht durch das Reduzieren des vollständigen Geburtsdatums (Tag + Monat + Jahr) auf eine einzelne Ziffer.',
  ),
  QuizFrage(
    id: 'g_meister',
    frage: 'Welche Zahlen sind Meisterzahlen?',
    antworten: ['10, 20, 30', '11, 22, 33', '7, 13, 21', '1, 2, 3'],
    richtig: 1,
    erklaerung:
        'Die Meisterzahlen 11, 22 und 33 werden nicht weiter reduziert. In der Numerologie gelten sie als verstärkte Zahlen.',
  ),
  QuizFrage(
    id: 'g_seele',
    frage: 'Was zeigt die Seelenzahl?',
    antworten: [
      'Dein äußeres Erscheinungsbild',
      'Deine innersten Wünsche und Sehnsüchte',
      'Dein Beruf',
      'Dein Todesdatum',
    ],
    richtig: 1,
    erklaerung:
        'Die Seelenzahl steht in der Numerologie für das, was du dir im Innersten wünschst. Sie wird aus den Vokalen des Namens berechnet.',
  ),
  QuizFrage(
    id: 'g_vokale',
    frage: 'Welche Buchstaben werden für die Seelenzahl verwendet?',
    antworten: [
      'Konsonanten',
      'Nur der erste Buchstabe',
      'Vokale (A, E, I, O, U)',
      'Alle Buchstaben',
    ],
    richtig: 2,
    erklaerung:
        'Für die Seelenzahl zählen nur die Vokale A, E, I, O und U. Die Mitlaute ergeben die Persönlichkeitszahl.',
  ),
  QuizFrage(
    id: 'g_jahr',
    frage: 'Was ist das Persönliche Jahr?',
    antworten: [
      'Dein Alter',
      'Ein 9-Jahres-Zyklus basierend auf Geburtstag + aktuellem Jahr',
      'Das Jahr deiner Geburt',
      'Immer das aktuelle Kalenderjahr',
    ],
    richtig: 1,
    erklaerung:
        'Persönliches Jahr = (Geburtstag + Geburtsmonat + aktuelles Jahr), reduziert. Es läuft in 9-Jahres-Zyklen.',
  ),
  QuizFrage(
    id: 'g_ausdruck',
    frage: 'Was zeigt die Ausdruckszahl?',
    antworten: [
      'Deine Talente und Fähigkeiten',
      'Nur deinen Beruf',
      'Deine Vergangenheit',
      'Das aktuelle Datum',
    ],
    richtig: 0,
    erklaerung:
        'Die Ausdruckszahl wird aus allen Buchstaben des Geburtsnamens berechnet. In der Numerologie steht sie für deine Talente.',
  ),
  QuizFrage(
    id: 'g_zyklus',
    frage: 'Wie lange dauert ein Zyklus der persönlichen Jahre?',
    antworten: ['9 Jahre', '7 Jahre', '12 Jahre', '28 Jahre'],
    richtig: 0,
    erklaerung:
        'Die persönlichen Jahre laufen von 1 bis 9, danach beginnt ein neuer Zyklus. Die drei großen Lebenszyklen dauern in dieser App dagegen je 28 Jahre.',
  ),
  QuizFrage(
    id: 'g_buchstabe_a',
    frage: 'Welchen Wert hat der Buchstabe A im pythagoreischen System?',
    antworten: ['1', '2', '3', '5'],
    richtig: 0,
    erklaerung:
        'Pythagoreisch beginnt das Alphabet bei 1: A=1, B=2, C=3 ... I=9, J=1, K=2 usw.',
  ),
  QuizFrage(
    id: 'g_neun',
    frage: 'Wofür steht die 9 als Lebenszahl?',
    antworten: [
      'Beginn und Pionierenergie',
      'Vollendung, Mitgefühl, Menschlichkeit',
      'Materieller Erfolg',
      'Stabilität und Ordnung',
    ],
    richtig: 1,
    erklaerung:
        'Die 9 steht am Ende der Reihe 1 bis 9. Die Numerologie verbindet sie mit Abschließen, Loslassen und Mitgefühl.',
  ),
  QuizFrage(
    id: 'g_eins',
    frage: 'Welche Zahl steht für Pionier-Energie?',
    antworten: ['1', '4', '6', '8'],
    richtig: 0,
    erklaerung:
        'Die 1 steht in der Numerologie für den Anfang: selbst losgehen, etwas Neues beginnen.',
  ),
];

const _fortgeschrittenFragen = <QuizFrage>[
  QuizFrage(
    id: 'f_sieben',
    frage: 'Was bedeutet die Lebenszahl 7?',
    antworten: [
      'Materieller Erfolg',
      'Suche nach Sinn und innerer Weisheit',
      'Kreativität und Freude',
      'Familiäre Verantwortung',
    ],
    richtig: 1,
    erklaerung:
        'Die 7 gilt als Zahl der Forschenden und Suchenden: nach innen schauen, nachdenken, in die Tiefe gehen.',
  ),
  QuizFrage(
    id: 'f_cheiro',
    frage: 'Wer hat das chaldäische System im 20. Jahrhundert bekannt gemacht?',
    antworten: [
      'Der Handleser Cheiro',
      'Pythagoras',
      'Albert Einstein',
      'Johannes Kepler',
    ],
    richtig: 0,
    erklaerung:
        'Bekannt wurde das chaldäische System durch Cheiro (William John Warner) und sein Zahlenbuch von 1926. Der Name verweist auf das alte Babylon, aber wie alt die Tabelle wirklich ist, lässt sich nicht belegen.',
  ),
  QuizFrage(
    id: 'f_karma',
    frage: 'Die Karma-Zahlen sind:',
    antworten: ['11, 22, 33', '13, 14, 16, 19', '1, 4, 7', '3, 6, 9'],
    richtig: 1,
    erklaerung:
        'Die Karma-Zahlen 13, 14, 16 und 19 deutet die Numerologie als Lernaufgaben. Manche Bücher verbinden sie mit früheren Leben, das ist Glaube, kein Beleg.',
  ),
  QuizFrage(
    id: 'f_chaldaeisch_neun',
    frage: 'Welche Zahl trägt das chaldäische System KEINEM Buchstaben zu?',
    antworten: ['7', '9', '5', '3'],
    richtig: 1,
    erklaerung:
        'Im chaldäischen System gehen die Buchstabenwerte nur von 1 bis 8. Die 9 gilt dort als heilig und bekommt keinen Buchstaben.',
  ),
  QuizFrage(
    id: 'f_bruecke',
    frage: 'Was ist eine Brückenzahl?',
    antworten: [
      'Eine spezielle Zahl, die fehlt',
      'Die Differenz zwischen zwei Kernzahlen mit eigener Deutung',
      'Eine Zahl über 100',
      'Die höchste Lebenszahl',
    ],
    richtig: 1,
    erklaerung:
        'Eine Brückenzahl ist der Abstand zwischen zwei Kernzahlen, zum Beispiel |Lebenszahl – Ausdruckszahl|. Sie zeigt, was beide Seiten verbindet.',
  ),
  QuizFrage(
    id: 'f_fehlend',
    frage:
        'Welche Zahl in der Häufigkeitstabelle deutet auf eine Karmische Lektion?',
    antworten: [
      '5x vorkommend',
      '3x vorkommend',
      '0x vorkommend',
      '1x vorkommend',
    ],
    richtig: 2,
    erklaerung:
        'Zahlen, die in deinem Namen gar nicht vorkommen, gelten in der Numerologie als Lernthemen, die du üben darfst.',
  ),
  QuizFrage(
    id: 'f_22',
    frage: 'Wofür steht die Meisterzahl 22?',
    antworten: [
      'Für Erleuchtung',
      'Große Ideen praktisch umsetzen',
      'Für das Lehren',
      'Für Diplomatie',
    ],
    richtig: 1,
    erklaerung:
        'Die 22 heißt in Büchern oft „Meister-Baumeister“. Sie steht dafür, große Pläne Schritt für Schritt wirklich umzusetzen.',
  ),
  QuizFrage(
    id: 'f_gruppe',
    frage:
        'Mit welcher Zahl teilt die 5 nach der klassischen Dreier-Einteilung eine Gruppe?',
    antworten: ['7', '2', '6', '9'],
    richtig: 0,
    erklaerung:
        'Die Numerologie teilt die Zahlen oft in drei Gruppen: 1, 5, 7 (Denken und Freiheit), 2, 4, 8 (Aufbauen und Sicherheit) und 3, 6, 9 (Gefühl und Ausdruck). Daraus liest diese App, wie nah sich zwei Zahlen stehen, ohne Prozentzahl.',
  ),
  QuizFrage(
    id: 'f_solfeggio',
    frage: 'Welche Solfeggio-Frequenz wird der Lebenszahl 5 zugeordnet?',
    antworten: ['174 Hz', '417 Hz', '528 Hz', '963 Hz'],
    richtig: 2,
    erklaerung:
        '528 Hz wird der 5 zugeordnet. Der Ton gilt in der Tradition als Ton der Liebe und des Wandels.',
  ),
  QuizFrage(
    id: 'f_sephira',
    frage: 'Welche Sephira entspricht der Lebenszahl 6?',
    antworten: ['Kether', 'Yesod', 'Tiphareth', 'Geburah'],
    richtig: 2,
    erklaerung:
        'Tiphareth (Schönheit) ist das Herzzentrum des Lebensbaums. Die sechste Sephira wird der 6 zugeordnet.',
  ),
];

List<QuizFrage> _expertenFragen(Random zufall) {
  // Die Engine rechnet die richtigen Antworten aus -- nichts ist hartkodiert.
  final lp1 = NumerologyEngine.calculateLifePath(DateTime(1985, 11, 29));
  final lp2 = NumerologyEngine.calculateLifePath(DateTime(1990, 7, 4));
  final exp1 = NumerologyEngine.calculateExpressionNumber('Anna', 'Schmidt');
  final soul1 = NumerologyEngine.calculateSoulNumber('Maria', 'Mueller');
  final personalYear1 = NumerologyEngine.calculatePersonalYear(
      DateTime(1985, 5, 15), DateTime(2024, 1, 1));
  final addr1 = NumerologyEngine.calculateAddressNumber('Musterstrasse 42');
  final addr2 = NumerologyEngine.calculateAddressNumber('Hauptplatz 123/4');
  final chal1 = NumerologyEngine.calculateChaldeanName('David', 'Cohen');
  final pyth1 = NumerologyEngine.calculateExpressionNumber('David', 'Cohen');

  return [
    zahlenFrage(
      id: 'e_lebenszahl_1985',
      frage: 'Berechne die Lebenszahl für den 29.11.1985.',
      richtig: lp1,
      typischeFehler: const [11],
      erklaerung:
          'Tag 29 -> 11 (Meisterzahl). Monat 11 (Meisterzahl). Jahr 1985 -> 23 -> 5. 11+11+5 = 27 -> 9.',
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'e_lebenszahl_1990',
      frage: 'Berechne die Lebenszahl für den 04.07.1990.',
      richtig: lp2,
      erklaerung:
          'Tag 4. Monat 7. Jahr 1990 -> 19 -> 10 -> 1. Summe: 4+7+1 = 12 -> 3.',
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'e_ausdruck_anna',
      frage: 'Wie lautet die Ausdruckszahl von "Anna Schmidt"?',
      richtig: exp1,
      erklaerung: NumerologyEngine.explainNameNumber('Anna', 'Schmidt',
          label: 'Ausdruckszahl'),
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'e_seele_maria',
      frage: 'Wie lautet die Seelenzahl von "Maria Mueller"?',
      richtig: soul1,
      erklaerung: NumerologyEngine.explainNameNumber('Maria', 'Mueller',
          vowelsOnly: true, label: 'Seelenzahl'),
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'e_jahr_2024',
      frage: 'Persönliches Jahr für Geburtstag 15.05.1985 im Jahr 2024?',
      richtig: personalYear1,
      vorrat: einstelligeZahlen,
      erklaerung: 'Tag 1+5 + Monat 5 + Jahr 2024->8 = 6+5+8 = 19 -> 10 -> 1.',
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'e_haus_42',
      frage: 'Hauszahl von "Musterstrasse 42"?',
      richtig: addr1,
      vorrat: einstelligeZahlen,
      erklaerung: 'Nur Ziffern: 4+2 = 6.',
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'e_haus_123',
      frage: 'Hauszahl von "Hauptplatz 123/4"?',
      richtig: addr2,
      vorrat: einstelligeZahlen,
      typischeFehler: const [6],
      erklaerung: 'Nur Ziffern: 1+2+3+4 = 10 -> 1.',
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'e_chaldaeisch_david',
      frage: 'Chaldäische Namenszahl von "David Cohen"?',
      richtig: chal1,
      typischeFehler: [pyth1],
      erklaerung: NumerologyEngine.explainNameNumber('David', 'Cohen',
          label: 'Chaldäische Namenszahl', chaldean: true),
      zufall: zufall,
    ),
    zahlenFrage(
      id: 'e_pythagoreisch_david',
      frage: 'Pythagoreische Ausdruckszahl von "David Cohen"?',
      richtig: pyth1,
      typischeFehler: [chal1],
      erklaerung: NumerologyEngine.explainNameNumber('David', 'Cohen',
          label: 'Ausdruckszahl'),
      zufall: zufall,
    ),
    const QuizFrage(
      id: 'e_paar_4_5',
      frage: 'Lebenszahl 4 und Lebenszahl 5: Was sagt die Dreier-Einteilung?',
      antworten: [
        'Verschiedene Gruppen: ergänzend, braucht Absprachen',
        'Dieselbe Gruppe: sehr ähnlich',
        'Gleiche Zahl',
        '85 Prozent Übereinstimmung',
      ],
      richtig: 0,
      erklaerung:
          'Die 4 gehört zu 2, 4, 8 (Aufbauen und Sicherheit), die 5 zu 1, 5, 7 (Denken und Freiheit). Feste Abläufe treffen Abwechslung. Eine Prozentzahl dafür gibt es nicht, sie wäre erfunden.',
    ).gemischt(zufall),
  ];
}
