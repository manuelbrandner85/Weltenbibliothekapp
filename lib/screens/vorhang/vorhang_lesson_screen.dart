import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/utils/wb_error_text.dart';
import '../../services/wissen_service.dart' show WissenOrt;
import '../../widgets/wissen/lese_begleiter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/api_config.dart';
import '../../services/lektion_fragen.dart';
import '../../widgets/lektion/frage_karte.dart';
import '../../widgets/lektion/lektion_bild.dart';
import '../../widgets/lektion/lektion_quellen.dart';
import '../../services/archive_video_service.dart'; // C3: kuratierte Modul-Videos
import '../../services/gamification_service.dart';
import '../../services/lektion_fortschritt.dart';
import '../../services/module_rating_service.dart'; // ⭐ V-X5
import '../../services/vorhang_lesson_notes_service.dart'; // 📝 I1
import '../../services/vorhang_service.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/wb_cached_image.dart';
import 'versuche_screen.dart';
import 'vorhang_page_route.dart';
import '../../widgets/wb/wb_world_home.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../utils/entwurf.dart';
import '../../widgets/wb_empty_text.dart';
import '../../services/upload_auth.dart';

/// 🎭 VORHANG Lesson Screen
///
/// 5-Tab Lesson UI für ein einzelnes Modul (V-XX).
/// Tabs: Theorie · Fallstudie · Übung · Test · Videos
///
/// Theorie und Fallstudie werden mit RichText (NICHT flutter_markdown!)
/// gerendert – einfache Heuristik für # Überschriften, **bold**, etc.
///
/// Tests: 5 Fragen, im Abschluss eines Bereichs 10. Die Antworten werden bei
/// jedem Versuch neu gemischt. Bestanden ist ab 80 Prozent.
class VorhangLessonScreen extends StatefulWidget {
  final String moduleCode;

  const VorhangLessonScreen({super.key, required this.moduleCode});

  @override
  State<VorhangLessonScreen> createState() => _VorhangLessonScreenState();
}

class _VorhangLessonScreenState extends State<VorhangLessonScreen> {
  static const _gold = Color(0xFFFFDE66);
  static const _bgBlack = Color(0xFF000000);
  static const _surface = Color(0xFF0F0809);

  bool _loading = true;
  // An admin closed this lesson for the person.
  bool _gesperrt = false;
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
  List<LektionsFrage> _fragen = const [];
  bool _quizSubmitted = false;
  int _correctCount = 0;
  bool _quizPassed = false;
  bool _submittingProgress = false;

  // Theory-Tab: Inhaltsverzeichnis ein-/ausgeklappt.
  bool _tocExpanded = false;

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
      final data = await VorhangService.fetchModule(
        widget.moduleCode,
        userId: user?.id,
      );
      if (!mounted) return;
      setState(() {
        _module = (data['module'] as Map?)?.cast<String, dynamic>();
        _progress = (data['progress'] as Map?)?.cast<String, dynamic>();
        _gesperrt = data['is_unlocked'] == false;
        _mischen();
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
      // C3: zuerst kuratierte (vom Admin zugeordnete) Videos laden.
      final curated = await ArchiveVideoService.instance.fetchByModule(
        world: 'vorhang',
        moduleCode: widget.moduleCode,
      );
      final curatedMapped = curated
          .map(
            (v) => <String, dynamic>{
              'videoId': v.youtubeVideoId,
              'title': v.title.isNotEmpty ? v.title : v.rawTitle,
              'thumbnail': v.effectiveThumbnail,
              'curated': true,
            },
          )
          .toList();

      final uri = Uri.parse(
        '${ApiConfig.workerUrl}/api/vorhang/youtube/${Uri.encodeComponent(widget.moduleCode)}',
      );
      final res = await http.get(uri, headers: {
        'Accept': 'application/json'
      }).timeout(const Duration(seconds: 15));
      final fetched = <Map<String, dynamic>>[];
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final list = (data['videos'] as List?) ?? const [];
        fetched.addAll(
          list.whereType<Map>().map((e) => e.cast<String, dynamic>()),
        );
      }
      // Kuratierte zuerst, dann Suchergebnisse (ohne Duplikate).
      final seen = curatedMapped
          .map((e) => e['videoId'] as String?)
          .whereType<String>()
          .toSet();
      final merged = [
        ...curatedMapped,
        ...fetched.where((e) => !seen.contains(e['videoId'] as String?)),
      ];
      if (mounted) setState(() => _videos = merged);
    } catch (_) {
      // silent
    } finally {
      if (mounted) setState(() => _loadingVideos = false);
    }
  }

  Future<void> _submitQuiz() async {
    final questions = _fragen;
    if (questions.isEmpty) return;
    if (_selectedAnswers.length < questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bitte alle Fragen beantworten'),
          backgroundColor: meldungFehler,
        ),
      );
      return;
    }
    int correct = 0;
    for (var i = 0; i < questions.length; i++) {
      if (_selectedAnswers[i] == questions[i].richtig) correct++;
    }
    final scorePercent = (correct / questions.length * 100).round();
    final passed = scorePercent >= 80;
    // A passed lesson counts today for the run of days.
    if (passed) GamificationService().checkAndUpdateStreak('vorhang').ignore();
    setState(() {
      _quizSubmitted = true;
      _correctCount = correct;
      _quizPassed = passed;
    });

    // Send to server
    await _submitProgress(scorePercent: scorePercent, passed: passed);
  }

  Future<void> _submitProgress({
    required int scorePercent,
    required bool passed,
  }) async {
    setState(() => _submittingProgress = true);
    final sendung = await LektionFortschritt.instance.sende(
      welt: 'vorhang',
      code: widget.moduleCode,
      punktzahl: scorePercent,
      bestanden: passed,
    );
    if (!mounted) return;
    setState(() => _submittingProgress = false);
    if (sendung.punkte > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Geschafft. ${sendung.punkte} Punkte für dich.'),
          backgroundColor: _gold,
        ),
      );
    } else if (passed && !sendung.gespeichert) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(LektionFortschritt.hinweisOffen),
          backgroundColor: meldungFehler,
          duration: Duration(seconds: 8),
        ),
      );
    }
  }

  /// Reads the questions and puts the answers in a new order.
  void _mischen() {
    _fragen = mischeFragen(leseFragen(_module?['test_questions']), Random());
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: WBScaffold(
        world: WBWorld.vorhang,
        extendBodyBehindAppBar: true,
        backgroundColor: _bgBlack,
        appBar: WBGlassAppBar(
          world: WBWorld.vorhang,
          title: _module != null ? '${_module!['title']}' : 'Lektion',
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
                    text: 'Fallstudie',
                  ),
                  Tab(icon: Icon(Icons.edit_note, size: 18), text: 'Übung'),
                  Tab(icon: Icon(Icons.quiz_outlined, size: 18), text: 'Test'),
                  Tab(
                    icon: Icon(Icons.play_circle_outline, size: 18),
                    text: 'Videos',
                  ),
                  Tab(
                    icon: Icon(Icons.note_add_outlined, size: 18),
                    text: 'Notizen',
                  ),
                ],
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: _loading
              ? const WBLoading(world: WBWorld.vorhang)
              : _error != null
                  ? _buildError()
                  : _module == null
                      ? const SizedBox.shrink()
                      : _gesperrt
                          ? _buildGesperrt()
                          : TabBarView(
                              children: [
                                _buildTheoryTab(),
                                _buildCaseStudyTab(),
                                _buildExerciseTab(),
                                _buildTestTab(),
                                _buildVideosTab(),
                                _LessonNotesTab(moduleCode: widget.moduleCode),
                              ],
                            ),
        ),
      ),
    );
  }

  Widget _buildGesperrt() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline_rounded, color: _gold, size: 48),
            SizedBox(height: 16),
            Text(
              'Diese Lektion ist gerade gesperrt',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _gold,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Was fehlt, ist die Freigabe vom Team. Punkte oder andere '
              'Lektionen öffnen sie nicht. Offene Lektionen findest du unter '
              '„Lernen“.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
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
            Icon(
              Icons.error_outline,
              color: _gold.withValues(alpha: 0.7),
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Modul konnte nicht geladen werden',
              style: TextStyle(
                color: _gold,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _fetchModule,
              icon: const Icon(Icons.refresh, color: _gold),
              label: const Text(
                'Erneut versuchen',
                style: TextStyle(color: _gold),
              ),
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
    return _buildRichTextScroll(
      text,
      padding: const EdgeInsets.fromLTRB(20, 110, 20, 32),
      showMeta: true,
    );
  }

  /// Estimates reading time in minutes from word count (~200 wpm, min 1).
  int _estimateReadingMinutes(String text) {
    final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return (words.length / 200).ceil().clamp(1, 99);
  }

  /// Extracts `#`/`##` headings as (level, title) for the table of contents.
  List<MapEntry<int, String>> _extractHeadings(String text) {
    final result = <MapEntry<int, String>>[];
    for (final raw in text.split('\n')) {
      final line = raw.trimRight();
      if (line.startsWith('## ')) {
        result.add(MapEntry(2, line.substring(3).trim()));
      } else if (line.startsWith('# ')) {
        result.add(MapEntry(1, line.substring(2).trim()));
      }
    }
    return result;
  }

  /// Reading-time chip + collapsible table of contents for the Theory tab.
  Widget _buildTheoryMeta(String text) {
    final minutes = _estimateReadingMinutes(text);
    final headings = _extractHeadings(text);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Reading-time + section count row
          Row(
            children: [
              Icon(
                Icons.schedule,
                size: 14,
                color: _gold.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 6),
              Text(
                '$minutes Min Lesezeit',
                style: TextStyle(
                  color: _gold.withValues(alpha: 0.85),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (headings.isNotEmpty) ...[
                const SizedBox(width: 14),
                Icon(
                  Icons.list_alt,
                  size: 14,
                  color: _gold.withValues(alpha: 0.8),
                ),
                const SizedBox(width: 6),
                Text(
                  '${headings.length} Abschnitte',
                  style: TextStyle(
                    color: _gold.withValues(alpha: 0.85),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          if (headings.isNotEmpty) ...[
            const SizedBox(height: 10),
            // Collapsible TOC
            Container(
              decoration: WBBoxDecoration(
                world: WBWorld.vorhang,
                borderRadius: BorderRadius.circular(12),
                color: _gold.withValues(alpha: 0.05),
                border: Border.all(color: _gold.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => setState(() => _tocExpanded = !_tocExpanded),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.menu_book, color: _gold, size: 16),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Inhaltsverzeichnis',
                              style: TextStyle(
                                color: _gold,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                          Icon(
                            _tocExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: _gold.withValues(alpha: 0.8),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_tocExpanded)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < headings.length; i++)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: 6,
                                left: headings[i].key == 2 ? 16.0 : 0.0,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${i + 1}.',
                                    style: TextStyle(
                                      color: _gold.withValues(alpha: 0.7),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      headings[i].value,
                                      style: TextStyle(
                                        color: Colors.white.withValues(
                                          alpha: 0.8,
                                        ),
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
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
    return _buildRichTextScroll(
      text,
      padding: const EdgeInsets.fromLTRB(20, 110, 20, 32),
    );
  }

  // ── Tab 3: Exercise ───────────────────────────────────────────
  Widget _buildExerciseTab() {
    // Three minutes for everybody, the long version only for those who like.
    final teile = ((_module?['exercise_description'] as String?) ?? '')
        .split('\n\nWer mag: ');
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 110, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: WBBoxDecoration(
            world: WBWorld.vorhang,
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
                    'Übung, etwa drei Minuten',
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
              ..._richTextBloecke(teile.first),
              if (teile.length > 1)
                Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    iconColor: _gold,
                    collapsedIconColor: _gold,
                    title: const Text(
                      'Wer mag: die lange Fassung',
                      style: TextStyle(color: _gold, fontSize: 16),
                    ),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: _richTextBloecke(teile[1]),
                  ),
                ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  world: WBWorld.vorhang,
                  color: _gold.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _gold.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: _gold.withValues(alpha: 0.8),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Was du schreibst, gehört nur dir. '
                        'Ein paar Stichworte genügen.',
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
      ],
    );
  }

  // ── Tab 4: Test ───────────────────────────────────────────────
  Widget _buildTestTab() {
    final questions = _fragen;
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
            world: WBWorld.vorhang,
            borderRadius: BorderRadius.circular(14),
            color: _surface.withValues(alpha: 0.6),
            border: Border.all(color: _gold.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isBoss ? Icons.military_tech : Icons.quiz_outlined,
                    color: _gold,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isBoss ? 'Abschluss' : 'Test',
                    style: const TextStyle(
                      color: _gold,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$xp Punkte',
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
                '${questions.length} Fragen. Mit ${(questions.length * 0.8).ceil()} richtigen Antworten hast du bestanden.',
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
                    world: WBWorld.vorhang,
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
                              ? 'Bestanden. $_correctCount von ${questions.length} sind richtig.'
                              : 'Noch nicht bestanden. $_correctCount von ${questions.length} sind richtig. Unter jeder Frage steht, warum die Antwort stimmt.',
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
        const SizedBox(height: 12),

        // Cards with the test questions
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            VorhangPageRoute(
              builder: (_) => _QuickReviewScreen(
                questions: questions,
                accent: _gold,
                title: (_module?['title'] as String?) ?? '',
              ),
            ),
          ),
          icon: const Icon(Icons.style_outlined, color: _gold, size: 18),
          label: const Text(
            'Kurz wiederholen mit Karten',
            style: TextStyle(color: _gold),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 44),
            side: BorderSide(color: _gold.withValues(alpha: 0.4)),
          ),
        ),
        const SizedBox(height: 16),

        // Questions
        for (var i = 0; i < questions.length; i++)
          FrageKarte(
            world: WBWorld.vorhang,
            farbe: _gold,
            nummer: i + 1,
            frage: questions[i],
            gewaehlt: _selectedAnswers[i],
            ausgewertet: _quizSubmitted,
            onWahl: (a) => setState(() => _selectedAnswers[i] = a),
            abschnitt: _quizSubmitted
                ? abschnittZurFrage(
                    '${_module?['theory_content'] ?? ''}', questions[i])
                : '',
          ),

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
                      strokeWidth: 2,
                      color: Colors.black,
                    ),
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
                _mischen();
              });
            },
            icon: const Icon(Icons.refresh, color: _gold),
            label: const Text(
              'Erneut versuchen',
              style: TextStyle(
                color: _gold,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _gold.withValues(alpha: 0.6)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),

        // ⭐ V-X5: Modul-Bewertung nach bestandenem Test
        if (_quizSubmitted && _quizPassed) ...[
          const SizedBox(height: 16),
          _ModuleRatingCard(moduleCode: widget.moduleCode, accent: _gold),
        ],
      ],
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
            child: WBLoading(world: WBWorld.vorhang),
          )
        else if (_videos.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(
                  Icons.video_library_outlined,
                  color: _gold.withValues(alpha: 0.4),
                  size: 48,
                ),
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
            world: WBWorld.vorhang,
            borderRadius: BorderRadius.circular(12),
            color: _surface.withValues(alpha: 0.5),
            border: Border.all(color: _gold.withValues(alpha: 0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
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
                          child: Icon(
                            Icons.video_library,
                            color: _gold.withValues(alpha: 0.4),
                            size: 40,
                          ),
                        ),
                      ),
                      Container(
                        decoration: WBBoxDecoration(
                          world: WBWorld.vorhang,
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
                        child: Icon(
                          Icons.play_circle_fill,
                          color: _gold,
                          size: 56,
                        ),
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

  // Small renderer for the markup of the lessons.
  List<Widget> _richTextBloecke(String text) {
    final lines = text.split('\n');
    final spans = <Widget>[];
    for (final raw in lines) {
      final line = raw.trimRight();
      if (line.isEmpty) {
        spans.add(const SizedBox(height: 10));
        continue;
      }
      if (line.startsWith('# ')) {
        spans.add(
          Padding(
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
          ),
        );
      } else if (line.startsWith('## ')) {
        spans.add(
          Padding(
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
          ),
        );
      } else if (line.startsWith('### ')) {
        spans.add(
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Text(
              line.substring(4),
              style: TextStyle(
                color: _gold.withValues(alpha: 0.85),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      } else if (line.startsWith('> ')) {
        spans.add(
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: _gold, width: 3)),
              color: _gold.withValues(alpha: 0.05),
            ),
            child: _inlineRichText(
              line.substring(2),
              baseColor: Colors.white.withValues(alpha: 0.85),
              italic: true,
            ),
          ),
        );
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        spans.add(
          Padding(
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
                  child: _inlineRichText(
                    line.substring(2),
                    baseColor: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        );
      } else if (RegExp(r'^\d+\. ').hasMatch(line)) {
        final m = RegExp(r'^(\d+)\. (.*)').firstMatch(line);
        if (m != null) {
          spans.add(
            Padding(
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
                    child: _inlineRichText(
                      m.group(2) ?? '',
                      baseColor: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      } else {
        spans.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: _inlineRichText(
              line,
              baseColor: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        );
      }
    }

    return spans;
  }

  Widget _buildRichTextScroll(
    String text, {
    required EdgeInsets padding,
    bool showMeta = false,
  }) {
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
                world: WBWorld.vorhang,
                borderRadius: BorderRadius.circular(12),
                color: _gold.withValues(alpha: 0.06),
                border: Border.all(color: _gold.withValues(alpha: 0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
        if (showMeta)
          LektionBild(world: WBWorld.vorhang, code: widget.moduleCode),
        // Theory-only: reading time + collapsible table of contents.
        if (showMeta) _buildTheoryMeta(text),
        ..._richTextBloecke(text),
        if (showMeta && widget.moduleCode == 'V-34')
          WBLinkRow(
            accent: _gold,
            link: WBTodayLink(
              icon: Icons.groups,
              label: 'Versuche zum Mitmachen',
              sub: 'Entscheide selbst, wann du aufhörst',
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => const VersucheScreen()),
              ),
            ),
          ),
        if (showMeta) LektionQuellen(_module?['sources'], farbe: _gold),
        // Reading companion below the theory: key points, terms, questions
        // to keep and the same idea in other worlds.
        if (showMeta && text.trim().isNotEmpty) ...[
          const SizedBox(height: 24),
          LeseBegleiter(
            welt: 'vorhang',
            titel: (_module?['title'] as String?) ?? widget.moduleCode,
            text: text,
            ort: WissenOrt(art: 'vorhang_modul', code: widget.moduleCode),
            quelleTabelle: 'vorhang_modules',
            quelleId: widget.moduleCode,
          ),
        ],
      ],
    );
  }

  /// Inline rich-text mit **bold** / *italic* support.
  Widget _inlineRichText(
    String text, {
    required Color baseColor,
    bool italic = false,
  }) {
    final parts = <TextSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*');
    int last = 0;
    for (final m in regex.allMatches(text)) {
      if (m.start > last) {
        parts.add(TextSpan(text: text.substring(last, m.start)));
      }
      if (m.group(1) != null) {
        parts.add(
          TextSpan(
            text: m.group(1),
            style: TextStyle(color: _gold, fontWeight: FontWeight.w700),
          ),
        );
      } else if (m.group(2) != null) {
        parts.add(
          TextSpan(
            text: m.group(2),
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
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

// 📝 I1: Notizen-Tab pro Lektion (sync via VorhangLessonNotesService)
class _LessonNotesTab extends StatefulWidget {
  final String moduleCode;
  const _LessonNotesTab({required this.moduleCode});

  @override
  State<_LessonNotesTab> createState() => _LessonNotesTabState();
}

class _LessonNotesTabState extends State<_LessonNotesTab> {
  static const _gold = Color(0xFFFFDE66);
  late final _ctrl = EntwurfController('vorhang_notiz_${widget.moduleCode}');
  bool _loading = true;
  bool _ladefehler = false;
  bool _saving = false;
  DateTime? _lastSavedAt;

  /// Text the server has.
  String _gesichert = '';
  bool _nichtGesichert = false;
  Timer? _timer;
  Future<bool>? _lauf;

  String? get _userId => Supabase.instance.client.auth.currentUser?.id;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (!_loading && !_ladefehler) _sichere().ignore();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _ladefehler = false;
    });
    try {
      // Signs in first when there was no internet at the start.
      if (_userId == null) await identityHeaders();
      final n = await VorhangLessonNotesService.instance.getFor(
        _userId!,
        widget.moduleCode,
      );
      if (!mounted) return;
      _gesichert = n?.body ?? '';
      // Typed on this phone but not stored yet: newer than the server.
      final offen = await _ctrl.laden();
      if (!mounted) return;
      if (!offen && _ctrl.text.isEmpty) {
        _ctrl.text = _gesichert;
        await _ctrl.gesichert();
        if (!mounted) return;
      }
      setState(() {
        _lastSavedAt = n?.updatedAt.toLocal();
        _loading = false;
      });
      _sichere().ignore();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _ladefehler = true;
        _loading = false;
      });
    }
  }

  void _getippt(String _) {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 2), _sichere);
  }

  /// Stores the text on the server, one request after the other. The phone
  /// keeps it until that worked. False when it did not.
  Future<bool> _sichere() async {
    _timer?.cancel();
    while (_lauf != null) {
      await _lauf;
    }
    final text = _ctrl.text;
    if (text == _gesichert) return true;
    final lauf = _schicke(text);
    _lauf = lauf;
    try {
      return await lauf;
    } finally {
      _lauf = null;
    }
  }

  Future<bool> _schicke(String text) async {
    final userId = _userId;
    final saved = userId == null
        ? null
        : await VorhangLessonNotesService.instance.save(
            userId: userId,
            moduleCode: widget.moduleCode,
            body: text,
          );
    if (saved != null) {
      _gesichert = text;
      if (_ctrl.text == text) await _ctrl.gesichert();
    }
    if (mounted) {
      setState(() {
        _nichtGesichert = saved == null;
        if (saved != null) _lastSavedAt = saved.updatedAt.toLocal();
      });
    }
    return saved != null;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await _sichere();
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Gespeichert'
            : 'Noch nicht gespeichert. Dein Text bleibt auf diesem Handy und '
                'wird gesendet, wenn du die Notizen wieder öffnest.'),
        duration: Duration(seconds: ok ? 2 : 6),
      ),
    );
  }

  Future<void> _exportAll() async {
    await _sichere();
    final md = await VorhangLessonNotesService.instance.exportMarkdown(
      _userId ?? '',
    );
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => WBAlertDialog(
        backgroundColor: const Color(0xFF0F0809),
        title: const Text(
          'Alle Notizen exportiert',
          style: TextStyle(color: _gold),
        ),
        content: SizedBox(
          width: 500,
          height: 400,
          child: SingleChildScrollView(
            child: SelectableText(
              md,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Schließen', style: TextStyle(color: _gold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const WBLoading(world: WBWorld.vorhang);
    }
    if (_ladefehler) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Deine Notizen laden gerade nicht. Bitte prüfe dein Internet.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh, color: _gold),
                label: const Text(
                  'Erneut versuchen',
                  style: TextStyle(color: _gold),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 110, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.note_alt_outlined, color: _gold, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Deine Notizen zu dieser Lektion',
                  style: TextStyle(color: _gold, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              if (_nichtGesichert)
                const Text(
                  'Noch nicht gespeichert',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                )
              else if (_lastSavedAt != null)
                Text(
                  'Gespeichert: ${_lastSavedAt!.hour.toString().padLeft(2, '0')}:${_lastSavedAt!.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: TextField(
              controller: _ctrl,
              onChanged: _getippt,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText: 'Was nimmst du aus dieser Lektion mit? '
                    'Schreibe deine Gedanken, Fragen, Erkenntnisse …',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                ),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.04),
                contentPadding: const EdgeInsets.all(14),
                border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: _gold.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                focusedBorder: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _gold, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            valueColor: AlwaysStoppedAnimation(Colors.black),
                          ),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Speichern'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: _exportAll,
                icon: const Icon(Icons.share_outlined, color: _gold, size: 16),
                label: const Text('Export', style: TextStyle(color: _gold)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  side: BorderSide(color: _gold.withValues(alpha: 0.4)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cards with the test questions, to repeat them.
///
/// Zeigt jede Frage einzeln; per Tap wird die richtige Antwort + Erklaerung
/// aufgedeckt. Kein Scoring -- reines Wiederholen zum Festigen.
class _QuickReviewScreen extends StatefulWidget {
  final List<LektionsFrage> questions;
  final Color accent;
  final String title;

  const _QuickReviewScreen({
    required this.questions,
    required this.accent,
    required this.title,
  });

  @override
  State<_QuickReviewScreen> createState() => _QuickReviewScreenState();
}

class _QuickReviewScreenState extends State<_QuickReviewScreen> {
  int _index = 0;
  bool _revealed = false;

  static const _bg = Color(0xFF000000);

  void _next() {
    if (_index < widget.questions.length - 1) {
      setState(() {
        _index++;
        _revealed = false;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent;
    final q = widget.questions[_index];
    return WBScaffold(
      world: WBWorld.vorhang,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.vorhang),
        backgroundColor: _bg,
        elevation: 0,
        iconTheme: IconThemeData(color: accent),
        title: Text('Karte ${_index + 1} von ${widget.questions.length}',
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (_index + 1) / widget.questions.length,
                  minHeight: 6,
                  backgroundColor: accent.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation(accent),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _revealed = !_revealed),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: WBBoxDecoration(
                      world: WBWorld.vorhang,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          accent.withValues(alpha: 0.12),
                          Colors.white.withValues(alpha: 0.02),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: accent.withValues(alpha: 0.3)),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Frage',
                            style: TextStyle(
                              color: accent.withValues(alpha: 0.7),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            q.frage,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (_revealed) ...[
                            Divider(color: accent.withValues(alpha: 0.2)),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.greenAccent,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Antwort',
                                  style: TextStyle(
                                    color: Colors.greenAccent.withValues(
                                      alpha: 0.9,
                                    ),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              q.loesung,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (q.erklaerung.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Text(
                                q.erklaerung,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ] else
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 20),
                                child: Text(
                                  'Tippe, um die Antwort aufzudecken',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 14,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: WBSlabShape(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _index < widget.questions.length - 1
                        ? 'Nächste Karte'
                        : 'Fertig',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ⭐ V-X5: Modul-Bewertung (lokal, 1-5 Sterne)
class _ModuleRatingCard extends StatefulWidget {
  final String moduleCode;
  final Color accent;
  const _ModuleRatingCard({required this.moduleCode, required this.accent});

  @override
  State<_ModuleRatingCard> createState() => _ModuleRatingCardState();
}

class _ModuleRatingCardState extends State<_ModuleRatingCard> {
  int? _rating;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await ModuleRatingService.instance.getRating(widget.moduleCode);
    if (mounted) {
      setState(() {
        _rating = r;
        _loaded = true;
      });
    }
  }

  Future<void> _set(int stars) async {
    setState(() => _rating = stars);
    await ModuleRatingService.instance.setRating(widget.moduleCode, stars);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Danke für deine Bewertung: $stars/5'),
          duration: const Duration(seconds: 2),
          backgroundColor: const Color(0xFF211114),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.vorhang,
        borderRadius: BorderRadius.circular(14),
        color: const Color(0xFF180D0F).withValues(alpha: 0.6),
        border: Border.all(color: widget.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _rating == null
                ? 'Wie hat dir dieses Modul gefallen?'
                : 'Deine Bewertung',
            style: TextStyle(
              color: widget.accent,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  visualDensity: VisualDensity.standard,
                  icon: Icon(
                    (_rating ?? 0) >= i
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: widget.accent,
                    size: 32,
                  ),
                  onPressed: () => _set(i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
