import '../../services/wissen_service.dart' show WissenOrt;
import '../../widgets/wissen/lese_begleiter.dart';
import 'package:weltenbibliothek/utils/wb_error_text.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/api_config.dart';
import '../../services/gamification_service.dart';
import '../../services/xp_retry_queue.dart';
import '../../services/ursprung_service.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb_cached_image.dart';
import 'tools/gateway_room_screen.dart';
import 'tools/breathmaster_screen.dart';
import 'tools/reality_architect_screen.dart';
import 'tools/rv_trainer_screen.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../widgets/wb_empty_text.dart';

/// 🌀 URSPRUNG Lesson Screen
///
/// 5-Tab Lesson UI für ein einzelnes Modul (U-QC-XX).
/// Tabs: Theorie · Fallstudie · Übung · Test · Videos
///
/// Theorie und Fallstudie werden mit RichText (NICHT flutter_markdown!)
/// gerendert – einfache Heuristik für # Überschriften, **bold**, etc.
///
/// Tests: 5 Fragen normal / 15 Fragen für Boss-Module.
/// Bestehen ab 80% korrekt → XP-Award + Progress-Update auf Server.
class UrsprungLessonScreen extends StatefulWidget {
  final String moduleCode;

  const UrsprungLessonScreen({super.key, required this.moduleCode});

  @override
  State<UrsprungLessonScreen> createState() => _UrsprungLessonScreenState();
}

class _UrsprungLessonScreenState extends State<UrsprungLessonScreen> {
  static const _gold = Color(0xFF40E8C0);
  static const _bgBlack = Color(0xFF090705);
  static const _surface = Color(0xFF16110D);

  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _module;
  Map<String, dynamic>? _progress;
  List<Map<String, dynamic>> _videos = [];
  bool _loadingVideos = false;
  // Auto-load only once: an empty or failed answer must not trigger the
  // next request on every rebuild. The refresh button loads again.
  bool _videosTried = false;

  // Quiz state
  final Map<int, int> _selectedAnswers = {};
  bool _quizSubmitted = false;
  int _correctCount = 0;
  bool _quizPassed = false;
  bool _submittingProgress = false;

  @override
  void initState() {
    super.initState();
    _fetchModule();
  }

  Future<void> _fetchModule() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = Supabase.instance.client.auth.currentUser;
      // Direct-Supabase Pfad (Worker-Bypass) — funktioniert auch bei
      // Cloudflare-Worker-Quota-Outage.
      final data = await UrsprungService.fetchModule(
        widget.moduleCode,
        userId: user?.id,
      );
      if (!mounted) return;
      setState(() {
        _module = (data['module'] as Map?)?.cast<String, dynamic>();
        _progress = (data['progress'] as Map?)?.cast<String, dynamic>();
        _loading = false;
        // pre-fill if already passed
        if (_progress != null && _progress!['test_passed'] == true) {
          _quizPassed = true;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = wbErrorText(e);
        _loading = false;
      });
    }
  }

  Future<void> _fetchVideos() async {
    if (_loadingVideos || _videos.isNotEmpty) return;
    _videosTried = true;
    setState(() => _loadingVideos = true);
    try {
      final uri = Uri.parse(
        '${ApiConfig.workerUrl}/api/ursprung/youtube/${Uri.encodeComponent(widget.moduleCode)}',
      );
      final res = await http.get(uri, headers: {
        'Accept': 'application/json'
      }).timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = (data['videos'] as List?) ?? const [];
        if (!mounted) return;
        setState(() {
          _videos = list
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList();
        });
      }
    } catch (_) {
      // silent
    } finally {
      if (mounted) setState(() => _loadingVideos = false);
    }
  }

  Future<void> _submitQuiz() async {
    final questions = _testQuestions();
    if (questions.isEmpty) return;
    if (_selectedAnswers.length < questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bitte alle Fragen beantworten'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    int correct = 0;
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final correctIndex = (q['correct_index'] as num?)?.toInt() ?? 0;
      if (_selectedAnswers[i] == correctIndex) correct++;
    }
    final scorePercent = (correct / questions.length * 100).round();
    final passed = scorePercent >= 80;
    setState(() {
      _quizSubmitted = true;
      _correctCount = correct;
      _quizPassed = passed;
    });

    // Send to server
    await _submitProgress(scorePercent: scorePercent, passed: passed);
  }

  Future<void> _submitProgress(
      {required int scorePercent, required bool passed}) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    setState(() => _submittingProgress = true);
    try {
      final uri = Uri.parse('${ApiConfig.workerUrl}/api/ursprung/progress');
      final res = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'user_id': user.id,
              'module_code': widget.moduleCode,
              'test_score': scorePercent,
              'test_passed': passed,
              'completed': passed,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (res.statusCode == 200 && passed) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final xpAwarded = (data['xp_awarded'] as num?)?.toInt() ?? 0;
        final alreadyCompleted = data['already_completed'] == true;
        if (xpAwarded > 0 && !alreadyCompleted) {
          // Mirror in local gamification service. Failure -> Retry-Queue.
          try {
            await GamificationService().addXp(
              'ursprung',
              xpAwarded,
              reason: 'ursprung_module:${widget.moduleCode}',
              syncServer: false,
            );
          } catch (e) {
            if (kDebugMode) {
              debugPrint(
                  'ursprung_lesson_screen: XP-Sync fehlgeschlagen -> $e');
            }
            await XpRetryQueue.enqueue(
              world: 'ursprung',
              xp: xpAwarded,
              reason: 'ursprung_module:${widget.moduleCode}',
            );
          }
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('+$xpAwarded XP – Modul abgeschlossen!'),
                backgroundColor: _gold,
              ),
            );
          }
        }
      }
    } catch (_) {
      // silent – user already sees quiz result
    } finally {
      if (mounted) setState(() => _submittingProgress = false);
    }
  }

  List<Map<String, dynamic>> _testQuestions() {
    final raw = _module?['test_questions'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    }
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList();
        }
      } catch (e) {
        if (kDebugMode)
          debugPrint('ursprung_lesson_screen: silent catch -> $e');
      }
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: WBScaffold(
        world: WBWorld.ursprung,
        extendBodyBehindAppBar: true,
        backgroundColor: _bgBlack,
        appBar: WBGlassAppBar(
          world: WBWorld.ursprung,
          title: _module != null
              ? '${_module!['module_code']} · ${_module!['title']}'
              : 'LEKTION',
          leading: IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.arrow_back, color: _gold),
            onPressed: () => Navigator.of(context).pop(),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              color: _bgBlack.withValues(alpha: 0.7),
              child: const TabBar(
                isScrollable: true,
                indicatorColor: _gold,
                indicatorWeight: 2,
                labelColor: _gold,
                unselectedLabelColor: Colors.white54,
                labelStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
                tabs: [
                  Tab(icon: Icon(Icons.menu_book, size: 18), text: 'Theorie'),
                  Tab(
                      icon: Icon(Icons.cases_outlined, size: 18),
                      text: 'Fallstudie'),
                  Tab(icon: Icon(Icons.edit_note, size: 18), text: 'Übung'),
                  Tab(icon: Icon(Icons.quiz_outlined, size: 18), text: 'Test'),
                  Tab(
                      icon: Icon(Icons.play_circle_outline, size: 18),
                      text: 'Videos'),
                ],
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: _loading
              ? const WBLoading(world: WBWorld.ursprung)
              : _error != null
                  ? _buildError()
                  : _module == null
                      ? const SizedBox.shrink()
                      : TabBarView(
                          children: [
                            _buildTheoryTab(),
                            _buildCaseStudyTab(),
                            _buildExerciseTab(),
                            _buildTestTab(),
                            _buildVideosTab(),
                          ],
                        ),
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline,
                color: _gold.withValues(alpha: 0.7), size: 48),
            const SizedBox(height: 16),
            const Text(
              'Modul konnte nicht geladen werden',
              style: TextStyle(
                  color: _gold, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _fetchModule,
              icon: const Icon(Icons.refresh, color: _gold),
              label: const Text('Erneut versuchen',
                  style: TextStyle(color: _gold)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: _gold.withValues(alpha: 0.4)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Tab 1: Theory ─────────────────────────────────────────────
  Widget _buildTheoryTab() {
    final text = (_module?['theory_content'] as String?) ?? '';
    return _buildRichTextScroll(text,
        padding: const EdgeInsets.fromLTRB(20, 110, 20, 32), begleiter: true);
  }

  // ── Tab 2: Case Study ─────────────────────────────────────────
  Widget _buildCaseStudyTab() {
    final text = (_module?['case_study'] as String?) ?? '';
    if (text.trim().isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 130, 20, 32),
        child: Text(
          'Keine Fallstudie verfügbar.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );
    }
    return _buildRichTextScroll(text,
        padding: const EdgeInsets.fromLTRB(20, 110, 20, 32));
  }

  // ── Tab 3: Exercise ───────────────────────────────────────────
  Widget _buildExerciseTab() {
    final text = (_module?['exercise_description'] as String?) ?? '';
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 110, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: WBBoxDecoration(
            world: WBWorld.ursprung,
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_surface, _gold.withValues(alpha: 0.06)],
            ),
            border: Border.all(color: _gold.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.edit_note, color: _gold, size: 24),
                  const SizedBox(width: 10),
                  const Text(
                    'Praktische Übung',
                    style: TextStyle(
                      color: _gold,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SelectableText(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  world: WBWorld.ursprung,
                  color: _gold.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _gold.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline,
                        color: _gold.withValues(alpha: 0.8), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Notiere deine Erkenntnisse in einem Journal. '
                        'Der wahre Test ist das gelebte Wissen.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // U1: Verknüpfung Modul -> passendes Praxis-Tool
        ..._buildToolLink(),
      ],
    );
  }

  /// U1: Mappt die Branch eines Moduls auf das passende Praxis-Tool.
  _ToolLink? _toolForBranch() {
    final branch = (_module?['branch'] as String?) ?? '';
    switch (branch) {
      case 'gateway_foundation':
      case 'focus_levels':
        return _ToolLink(
          label: 'In der Gateway-Kammer üben',
          icon: Icons.blur_on,
          build: () => const GatewayRoomScreen(),
        );
      case 'energy_tools':
        return _ToolLink(
          label: 'Mit dem Atemmeister üben',
          icon: Icons.spa_rounded,
          build: () => const BreathmasterScreen(),
        );
      case 'patterning_manifestation':
        return _ToolLink(
          label: 'Im Realitäts-Architekt üben',
          icon: Icons.auto_fix_high,
          build: () => const RealityArchitectScreen(),
        );
      case 'remote_viewing':
        return _ToolLink(
          label: 'Im RV-Trainer üben',
          icon: Icons.remove_red_eye,
          build: () => const RvTrainerScreen(),
        );
    }
    return null;
  }

  List<Widget> _buildToolLink() {
    final tool = _toolForBranch();
    if (tool == null) return const [];
    return [
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => tool.build()),
          ),
          icon: Icon(tool.icon, size: 20),
          label: Text(tool.label),
          style: ElevatedButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: WBSlabShape(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    ];
  }

  // ── Tab 4: Test ───────────────────────────────────────────────
  Widget _buildTestTab() {
    final questions = _testQuestions();
    if (questions.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 130, 20, 32),
        child: Text(
          'Kein Test verfügbar.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );
    }
    final isBoss = _module?['is_boss_module'] == true;
    final xp = (_module?['xp_reward'] as num?)?.toInt() ?? 50;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 110, 16, 32),
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            world: WBWorld.ursprung,
            borderRadius: BorderRadius.circular(14),
            color: _surface.withValues(alpha: 0.6),
            border: Border.all(color: _gold.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(isBoss ? Icons.military_tech : Icons.quiz_outlined,
                      color: _gold, size: 24),
                  const SizedBox(width: 10),
                  Text(
                    isBoss ? 'BOSS-PRÜFUNG' : 'WISSENS-TEST',
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '+$xp XP',
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${questions.length} Fragen · Bestehen ab 80% (${(questions.length * 0.8).ceil()} richtige Antworten)',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14,
                ),
              ),
              if (_quizSubmitted) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: WBBoxDecoration(
                    world: WBWorld.ursprung,
                    color: _quizPassed
                        ? const Color(0xFF1B5E20).withValues(alpha: 0.4)
                        : const Color(0xFF8B0000).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color:
                          _quizPassed ? Colors.greenAccent : Colors.redAccent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _quizPassed ? Icons.check_circle : Icons.cancel,
                        color:
                            _quizPassed ? Colors.greenAccent : Colors.redAccent,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _quizPassed
                              ? 'Bestanden! $_correctCount / ${questions.length} richtig'
                              : 'Nicht bestanden: $_correctCount / ${questions.length} richtig. Versuche es erneut.',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Questions
        for (var i = 0; i < questions.length; i++)
          _buildQuestionCard(i, questions[i]),

        const SizedBox(height: 16),

        // Submit / Retry button
        if (!_quizSubmitted)
          ElevatedButton.icon(
            onPressed: _submittingProgress ? null : _submitQuiz,
            icon: _submittingProgress
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.black),
                  )
                : const Icon(Icons.check, color: Colors.black),
            label: const Text(
              'Test abgeben',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w800,
                letterSpacing: 0,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _gold,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          )
        else if (!_quizPassed)
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _quizSubmitted = false;
                _correctCount = 0;
                _selectedAnswers.clear();
              });
            },
            icon: const Icon(Icons.refresh, color: _gold),
            label: const Text(
              'Erneut versuchen',
              style: TextStyle(
                  color: _gold, fontWeight: FontWeight.w700, letterSpacing: 0),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _gold.withValues(alpha: 0.6)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
      ],
    );
  }

  Widget _buildQuestionCard(int index, Map<String, dynamic> q) {
    final question = (q['question'] as String?) ?? '';
    final options = (q['options'] as List?)?.cast<dynamic>() ?? const [];
    final correctIndex = (q['correct_index'] as num?)?.toInt() ?? 0;
    final explanation = (q['explanation'] as String?) ?? '';
    final selected = _selectedAnswers[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.ursprung,
        borderRadius: BorderRadius.circular(12),
        color: _surface.withValues(alpha: 0.5),
        border: Border.all(color: _gold.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: WBBoxDecoration(
                  world: WBWorld.ursprung,
                  color: _gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  question,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < options.length; i++)
            _buildOption(
                index, i, options[i].toString(), selected, correctIndex),
          if (_quizSubmitted && explanation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: WBBoxDecoration(
                world: WBWorld.ursprung,
                color: _gold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _gold.withValues(alpha: 0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline,
                      color: _gold.withValues(alpha: 0.8), size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      explanation,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOption(
    int questionIndex,
    int optionIndex,
    String text,
    int? selected,
    int correctIndex,
  ) {
    final isSelected = selected == optionIndex;
    Color bgColor = Colors.transparent;
    Color borderColor = Colors.white.withValues(alpha: 0.15);
    IconData? iconAfter;
    Color? iconColor;

    if (_quizSubmitted) {
      if (optionIndex == correctIndex) {
        bgColor = Colors.green.withValues(alpha: 0.15);
        borderColor = Colors.greenAccent;
        iconAfter = Icons.check;
        iconColor = Colors.greenAccent;
      } else if (isSelected && optionIndex != correctIndex) {
        bgColor = Colors.red.withValues(alpha: 0.15);
        borderColor = Colors.redAccent;
        iconAfter = Icons.close;
        iconColor = Colors.redAccent;
      }
    } else if (isSelected) {
      bgColor = _gold.withValues(alpha: 0.12);
      borderColor = _gold;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _quizSubmitted
            ? null
            : () =>
                setState(() => _selectedAnswers[questionIndex] = optionIndex),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: WBBoxDecoration(
            world: WBWorld.ursprung,
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor),
                  color: isSelected
                      ? _gold.withValues(alpha: 0.3)
                      : Colors.transparent,
                ),
                child: isSelected
                    ? const Icon(Icons.circle, color: _gold, size: 10)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ),
              if (iconAfter != null) ...[
                const SizedBox(width: 8),
                Icon(iconAfter, color: iconColor, size: 18),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── Tab 5: Videos ─────────────────────────────────────────────
  Widget _buildVideosTab() {
    // Lazy-load videos on first view
    if (_videos.isEmpty && !_loadingVideos && !_videosTried) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetchVideos());
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 110, 16, 32),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: [
              const Icon(Icons.play_circle_outline, color: _gold, size: 22),
              const SizedBox(width: 8),
              const Text(
                'Vertiefung · Videos',
                style: TextStyle(
                  color: _gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Aktualisieren',
                onPressed: _loadingVideos
                    ? null
                    : () {
                        setState(() => _videos = []);
                        _fetchVideos();
                      },
                icon: const Icon(Icons.refresh, color: _gold, size: 18),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_loadingVideos)
          const Padding(
            padding: EdgeInsets.all(32),
            child: WBLoading(world: WBWorld.ursprung),
          )
        else if (_videos.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(Icons.video_library_outlined,
                    color: _gold.withValues(alpha: 0.4), size: 48),
                const SizedBox(height: 12),
                WBEmptyText(
                  'Keine Videos verfügbar.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                ),
              ],
            ),
          )
        else
          for (final v in _videos) _buildVideoCard(v),
      ],
    );
  }

  Widget _buildVideoCard(Map<String, dynamic> v) {
    final title = (v['title'] as String?) ?? 'Video';
    final videoId = (v['videoId'] as String?) ?? '';
    final thumb = (v['thumbnail'] as String?) ??
        'https://img.youtube.com/vi/$videoId/mqdefault.jpg';
    final channel = (v['channel'] as String?) ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          if (videoId.isEmpty) return;
          final uri = Uri.parse('https://www.youtube.com/watch?v=$videoId');
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: WBBoxDecoration(
            world: WBWorld.ursprung,
            borderRadius: BorderRadius.circular(12),
            color: _surface.withValues(alpha: 0.5),
            border: Border.all(color: _gold.withValues(alpha: 0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // PERF (P11): Video-Thumbnails cachen.
                      WbCachedImage(
                        thumb,
                        fit: BoxFit.cover,
                        errorWidget: Container(
                          color: _surface,
                          child: Icon(Icons.video_library,
                              color: _gold.withValues(alpha: 0.4), size: 40),
                        ),
                      ),
                      Container(
                        decoration: WBBoxDecoration(
                          world: WBWorld.ursprung,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.6),
                            ],
                          ),
                        ),
                      ),
                      const Center(
                        child: Icon(Icons.play_circle_fill,
                            color: _gold, size: 56),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (channel.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        channel,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Markdown-ish RichText renderer (NO flutter_markdown) ──────
  Widget _buildRichTextScroll(String text,
      {required EdgeInsets padding, bool begleiter = false}) {
    final lines = text.split('\n');
    final spans = <Widget>[];
    for (final raw in lines) {
      final line = raw.trimRight();
      if (line.isEmpty) {
        spans.add(const SizedBox(height: 10));
        continue;
      }
      if (line.startsWith('# ')) {
        spans.add(Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 10),
          child: Text(
            line.substring(2),
            style: const TextStyle(
              color: _gold,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ));
      } else if (line.startsWith('## ')) {
        spans.add(Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 8),
          child: Text(
            line.substring(3),
            style: TextStyle(
              color: _gold.withValues(alpha: 0.9),
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ));
      } else if (line.startsWith('### ')) {
        spans.add(Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6),
          child: Text(
            line.substring(4),
            style: TextStyle(
              color: _gold.withValues(alpha: 0.85),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ));
      } else if (line.startsWith('> ')) {
        spans.add(Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: _gold, width: 3)),
            color: _gold.withValues(alpha: 0.05),
          ),
          child: _inlineRichText(line.substring(2),
              baseColor: Colors.white.withValues(alpha: 0.85), italic: true),
        ));
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        spans.add(Padding(
          padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Icon(Icons.circle, size: 6, color: _gold),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _inlineRichText(line.substring(2),
                    baseColor: Colors.white.withValues(alpha: 0.85)),
              ),
            ],
          ),
        ));
      } else if (RegExp(r'^\d+\. ').hasMatch(line)) {
        final m = RegExp(r'^(\d+)\. (.*)').firstMatch(line);
        if (m != null) {
          spans.add(Padding(
            padding: const EdgeInsets.only(left: 8, top: 2, bottom: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${m.group(1)}.',
                  style: const TextStyle(
                    color: _gold,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _inlineRichText(m.group(2) ?? '',
                      baseColor: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ));
        }
      } else {
        spans.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: _inlineRichText(line,
              baseColor: Colors.white.withValues(alpha: 0.88)),
        ));
      }
    }

    return ListView(
      padding: padding,
      children: [
        // Subtitle / module header
        if (_module != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: WBBoxDecoration(
                world: WBWorld.ursprung,
                borderRadius: BorderRadius.circular(12),
                color: _gold.withValues(alpha: 0.06),
                border: Border.all(color: _gold.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_module!['module_code']} · ${_module!['branch']}',
                    style: TextStyle(
                      color: _gold.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    (_module!['subtitle'] as String?) ?? '',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ...spans,
        // Reading companion below the theory.
        if (begleiter && text.trim().isNotEmpty) ...[
          const SizedBox(height: 24),
          LeseBegleiter(
            welt: 'ursprung',
            titel: (_module?['title'] as String?) ?? widget.moduleCode,
            text: text,
            ort: WissenOrt(art: 'ursprung_modul', code: widget.moduleCode),
            quelleTabelle: 'ursprung_modules',
            quelleId: widget.moduleCode,
          ),
        ],
      ],
    );
  }

  /// Inline rich-text mit **bold** / *italic* support.
  Widget _inlineRichText(String text,
      {required Color baseColor, bool italic = false}) {
    final parts = <TextSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');
    int last = 0;
    for (final m in regex.allMatches(text)) {
      if (m.start > last) {
        parts.add(TextSpan(text: text.substring(last, m.start)));
      }
      if (m.group(1) != null) {
        parts.add(TextSpan(
          text: m.group(1),
          style: TextStyle(color: _gold, fontWeight: FontWeight.w700),
        ));
      } else if (m.group(2) != null) {
        parts.add(TextSpan(
          text: m.group(2),
          style: const TextStyle(fontStyle: FontStyle.italic),
        ));
      }
      last = m.end;
    }
    if (last < text.length) {
      parts.add(TextSpan(text: text.substring(last)));
    }
    return SelectableText.rich(
      TextSpan(
        style: TextStyle(
          color: baseColor,
          fontSize: 14,
          height: 1.65,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        ),
        children: parts.isEmpty ? [TextSpan(text: text)] : parts,
      ),
    );
  }
}

// dart2js-Bug-Workaround: Named Records kompilieren nicht zuverlaessig.
class _ToolLink {
  final String label;
  final IconData icon;
  final Widget Function() build;
  const _ToolLink({
    required this.label,
    required this.icon,
    required this.build,
  });
}
