// Affirmations: sentences for what is on the user's mind or for a category.
// They work offline; the AI can write others on request.
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/api_config.dart';
import '../../../core/storage/unified_storage_service.dart';
import '../../../data/spirit_practice.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/energie/geburt_seite.dart' show datumLang;
import 'voice_affirmation_screen.dart';

class AffirmationsStudioScreen extends StatefulWidget {
  const AffirmationsStudioScreen({super.key});

  @override
  State<AffirmationsStudioScreen> createState() =>
      _AffirmationsStudioScreenState();
}

class _AffirmationsStudioScreenState extends State<AffirmationsStudioScreen> {
  static const Color _bgDark = Color(0xFF070608);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _gold = Color(0xFFBB85FF);

  late final FlutterTts _tts;
  late final PageController _pageCtrl;

  _Category _selected = _categories[0];
  List<String> _affirmations = [];
  int _currentIndex = 0;
  bool _generating = false;
  bool _speakingIndex = false;
  bool _aiUsed = false; // true wenn Worker geantwortet hat

  final TextEditingController _concern = TextEditingController();

  /// Found in the typed text; null = the sentences belong to [_selected].
  AffirmationTopic? _topic;

  /// Something was typed, but no topic fits it.
  bool _noTopic = false;
  bool _needsHelp = false;

  /// Sets saved before, newest first.
  List<SpiritReading> _gespeichert = [];

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _setupTts();
    _pageCtrl = PageController();

    _autoSelectByTime();
    _ladeGespeichert();
  }

  Future<void> _ladeGespeichert() async {
    final userId = await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
    final liste =
        await SpiritReadingService.instance.getHistory(userId, 'affirmation');
    if (mounted) setState(() => _gespeichert = liste);
  }

  static List<String> _saetzeAus(SpiritReading r) => [
        for (final s in (r.result['affirmations'] as List?) ?? const [])
          if (s is String && s.trim().isNotEmpty) s,
      ];

  void _zeigeGespeichert(SpiritReading r) {
    final saetze = _saetzeAus(r);
    if (saetze.isEmpty) return;
    setState(() {
      _affirmations = saetze;
      _currentIndex = 0;
      _needsHelp = false;
      _noTopic = false;
      _topic = null;
      final code = r.result['category_code'];
      _selected = _categories.firstWhere((c) => c.code == code,
          orElse: () => _selected);
    });
    if (_pageCtrl.hasClients) _pageCtrl.jumpToPage(0);
  }

  void _einsprechen(List<String> saetze) => Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => VoiceAffirmationScreen(vorlagen: saetze)),
      );

  @override
  void dispose() {
    _tts.stop();
    _concern.dispose();
    _pageCtrl.dispose();

    super.dispose();
  }

  Future<void> _setupTts() async {
    await _tts.setLanguage('de-DE');
    await _tts.setSpeechRate(0.42); // langsam, klar
    await _tts.setPitch(0.95);
    await _tts.setVolume(1.0);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speakingIndex = false);
    });
  }

  void _autoSelectByTime() {
    final h = DateTime.now().hour;
    final code = h < 11 ? 'morgen' : (h < 17 ? 'fokus' : 'abend');
    final match = _categories.firstWhere(
      (c) => c.code == code,
      orElse: () => _categories[0],
    );
    _selected = match;
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Tiefe Nacht';
    if (h < 11) return 'Guten Morgen';
    if (h < 14) return 'Mittagskraft';
    if (h < 18) return 'Nachmittag';
    if (h < 22) return 'Guter Abend';
    return 'Stille Stunde';
  }

  /// Sentences for [concern], or for the chosen category if it is empty.
  void _show(String concern) {
    FocusScope.of(context).unfocus();
    final help = needsHelpNow(concern);
    final topics = affirmationsFor(concern);
    final sentences = topics.isEmpty
        ? ([..._selected.staticAffirmations]..shuffle(math.Random()))
        : [for (final t in topics) ...t.sentences];
    setState(() {
      _needsHelp = help;
      _topic = topics.isEmpty ? null : topics.first;
      _noTopic = concern.isNotEmpty && topics.isEmpty;
      _aiUsed = false;
    });
    _setSentences(help ? [] : sentences.take(6).toList());
  }

  void _setSentences(List<String> sentences) {
    _tts.stop();
    setState(() {
      _affirmations = sentences;
      _currentIndex = 0;
      _speakingIndex = false;
    });
    if (_pageCtrl.hasClients) _pageCtrl.jumpToPage(0);
  }

  Future<void> _generate() async {
    HapticFeedback.mediumImpact();
    final concern = _concern.text.trim();
    _show(concern);
    if (_needsHelp) return;
    setState(() => _generating = true);
    try {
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
              'message': 'Schreibe 6 deutsche Affirmationen '
                  '${concern.isEmpty ? 'im Bereich "${_selected.label}"' : 'für einen Menschen, den das beschäftigt: "$concern"'}. '
                  'Sie sind freundlich, glaubhaft und versprechen keine Heilung. '
                  'Jede Affirmation ist 1 Satz, beginnt mit "Ich". '
                  'Verwende Gegenwartsform. Kein Disclaimer, keine Einleitung, '
                  'nur die 6 Sätze nummeriert 1. bis 6., jeweils auf einer Zeile.',
              'world': 'energie',
              'conversationHistory': [],
              'fresh': true,
            }),
          )
          .timeout(const Duration(seconds: 25));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final answer = (data['reply'] ??
            data['answer'] ??
            data['response'] ??
            data['message'] ??
            '') as String;
        final parsed = _parseAffirmations(answer);
        if (parsed.length >= 3) {
          if (!mounted) return;
          _setSentences(parsed);
          setState(() {
            _aiUsed = true;
            _generating = false;
          });
          return;
        }
      }
    } catch (_) {
      // The sentences already shown stay.
    }
    if (!mounted) return;
    setState(() => _generating = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Die KI antwortet gerade nicht. Diese Sätze sind aus der '
          'App.'),
    ));
  }

  List<String> _parseAffirmations(String text) {
    // Findet nummerierte Zeilen "1. xxx" oder "1) xxx" oder "- xxx"
    final lines = text.split('\n');
    final out = <String>[];
    final re = RegExp(r'^\s*(\d+[\.\)\-]|\-|\*)\s*(.+)$');
    for (final l in lines) {
      final m = re.firstMatch(l);
      if (m != null) {
        final s = m.group(2)!.trim();
        if (s.length > 6 && s.length < 200) out.add(s);
      } else {
        final t = l.trim();
        if (t.startsWith('Ich ') && t.length < 200) out.add(t);
      }
    }
    return out.take(8).toList();
  }

  Future<void> _speak(int index) async {
    if (index < 0 || index >= _affirmations.length) return;
    HapticFeedback.lightImpact();
    setState(() => _speakingIndex = true);
    await _tts.stop();
    await _tts.speak(_affirmations[index]);
  }

  Future<void> _saveSet() async {
    if (_affirmations.isEmpty) return;
    final username = UnifiedStorageService().getUsername('energie');
    final userId = await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
    final saved = await SpiritReadingService.instance.save(
      userId: userId,
      username: username,
      tool: 'affirmation',
      summary:
          '${_selected.emoji} ${_topic?.label ?? _selected.label} · ${_affirmations.length} Affirmationen',
      result: {
        'category_code': _selected.code,
        'category_label': _selected.label,
        'affirmations': _affirmations,
        if (_topic != null) 'topic': _topic!.label,
        'ai_used': _aiUsed,
        'time_of_day': _greeting(),
      },
    );
    if (!mounted) return;
    if (saved != null) _ladeGespeichert();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved != null
          ? '✨ Sätze gespeichert'
          : '⚠️ Speichern fehlgeschlagen'),
      backgroundColor: saved != null ? _selected.primary : Colors.redAccent,
    ));
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final hasResults = _affirmations.isNotEmpty;

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg(context),
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Affirmations-Studio',
        actions: [
          if (hasResults)
            IconButton(
              icon: const Icon(Icons.bookmark_added_rounded, color: _gold),
              tooltip: 'Sätze speichern',
              onPressed: _saveSet,
            ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Layer 1: Radial-Nebula passend zur Kategorie
          Container(
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: RadialGradient(
                center: const Alignment(0, -0.3),
                radius: 1.4,
                colors: [
                  _selected.primary.withValues(alpha: 0.25),
                  _selected.accent.withValues(alpha: 0.12),
                  _bg(context),
                ],
                stops: const [0.0, 0.4, 1.0],
              ),
            ),
          ),
          // Layer 2: CineOrbs
          // Layer 3: Particles
          const IgnorePointer(
              child: WBAmbientParticles(world: WBWorld.energie, count: 40)),

          // Layer 4: Content
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
              children: [
                _greetingCard(),
                const SizedBox(height: 14),
                TextField(
                  controller: _concern,
                  maxLength: 200,
                  minLines: 1,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: const InputDecoration(
                    labelText: 'Was beschäftigt dich?',
                    hintText: 'Zum Beispiel: Streit mit meiner Schwester',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 12),
                _showButton(),
                TextButton(
                  onPressed: _generating ? null : _generate,
                  child: Text(
                    _generating
                        ? 'Die KI schreibt …'
                        : 'Von der KI schreiben lassen',
                    style: const TextStyle(color: _gold, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Oder wähl einen Bereich',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),
                _categoryPicker(),
                const SizedBox(height: 14),
                if (_needsHelp)
                  WBPanel(
                    world: WBWorld.energie,
                    child: SelectableText(
                      helpNowText,
                      style: const TextStyle(
                        color: Color(0xFFF3ECE0),
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  )
                else if (hasResults) ...[
                  _affirmationCards(),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _einsprechen(_affirmations),
                    icon: const Icon(Icons.mic_rounded, color: _gold),
                    label: const Text('Diese Sätze selbst einsprechen',
                        style: TextStyle(color: _gold)),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48)),
                  ),
                  const SizedBox(height: 16),
                  _forYou(),
                ] else
                  _idleState(),
                if (_gespeichert.isNotEmpty) ..._gespeichertTeil(),
              ],
            ),
          ),

          // Layer 5: Vignette
          const IgnorePointer(child: WBVignette()),
        ],
      ),
    );
  }

  List<Widget> _gespeichertTeil() => [
        const SizedBox(height: 20),
        const Text('Gespeichert',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final r in _gespeichert.take(12))
          if (_saetzeAus(r) case final saetze when saetze.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: WBPanel(
                world: WBWorld.energie,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.summary ?? '${saetze.length} Affirmationen',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    Text(datumLang(r.createdAt.toLocal()),
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 6),
                    Text(saetze.first,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.4)),
                    Wrap(
                      spacing: 4,
                      children: [
                        TextButton(
                          onPressed: () => _zeigeGespeichert(r),
                          child: const Text('Ansehen',
                              style: TextStyle(color: _gold)),
                        ),
                        TextButton(
                          onPressed: () => _einsprechen(saetze),
                          child: const Text('Selbst einsprechen',
                              style: TextStyle(color: _gold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ];

  Widget _forYou() {
    final topic = _topic;
    return SpiritForYou(
      meaning: [
        if (topic != null)
          'Dein Thema ist gerade: ${topic.label}.'
        else if (_noTopic && !_aiUsed)
          'Zu deinen Worten habe ich kein Thema gefunden. Das sind Sätze aus '
              '„${_selected.label}“.'
        else if (!_noTopic)
          'Du hast „${_selected.label}“ gewählt.',
        'Nimm den Satz, den du dir am ehesten glaubst.',
      ].join(' '),
      today: topic?.today ??
          'Sag deinen Satz heute dreimal laut: jetzt, am Mittag und vor dem '
              'Schlafen.',
      question: 'Welcher Satz passt zu dir, und warum?',
      source: 'Affirmationen',
      tool: 'Voice-Affirmation',
      toolLabel: 'Selbst aufnehmen',
    );
  }

  Widget _greetingCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(children: [
            WBEmojiIcon(_selected.emoji, size: 26),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_greeting(),
                      style: TextStyle(
                          color: _gold.withValues(alpha: 0.9),
                          fontSize: 14,
                          letterSpacing: 0,
                          fontWeight: FontWeight.w700)),
                  Text(_selected.label,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            if (_aiUsed)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: _selected.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: _selected.primary.withValues(alpha: 0.5)),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.auto_awesome, color: Colors.white, size: 11),
                  SizedBox(width: 3),
                  Text('KI',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold)),
                ]),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _categoryPicker() {
    return SizedBox(
      height: 48 + MediaQuery.textScalerOf(context).scale(44),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (_, i) {
          final c = _categories[i];
          final sel = c.code == _selected.code;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: _generating
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      _selected = c;
                      _show('');
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 100,
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: sel
                      ? LinearGradient(
                          colors: [c.primary, c.accent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight)
                      : null,
                  color: sel ? null : Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: sel ? Colors.transparent : Colors.white12,
                      width: sel ? 0 : 1),
                  boxShadow: sel
                      ? [
                          BoxShadow(
                            color: c.primary.withValues(alpha: 0.4),
                            blurRadius: 14,
                            spreadRadius: 1,
                          )
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    WBEmojiIcon(c.emoji, size: 26),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(c.label,
                          style: TextStyle(
                              color: sel ? Colors.white : Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w700),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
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

  Widget _idleState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.format_quote_rounded,
                color: _selected.primary.withValues(alpha: 0.6), size: 70),
            const SizedBox(height: 16),
            Text(_selected.tagline,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.5),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            const Text(
                'Schreib oben ein paar Worte. Du bekommst Sätze, die dazu '
                'passen.',
                style:
                    TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _affirmationCards() {
    return Column(
      children: [
        SizedBox(
          height: 380,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: _affirmations.length,
            onPageChanged: (i) {
              HapticFeedback.selectionClick();
              _tts.stop();
              setState(() {
                _currentIndex = i;
                _speakingIndex = false;
              });
            },
            itemBuilder: (_, i) {
              final selected = i == _currentIndex;
              return AnimatedScale(
                scale: selected ? 1.0 : 0.92,
                duration: const Duration(milliseconds: 250),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              _selected.primary.withValues(alpha: 0.18),
                              _selected.accent.withValues(alpha: 0.06),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                              color: _selected.primary.withValues(alpha: 0.4)),
                          boxShadow: [
                            BoxShadow(
                              color: _selected.primary.withValues(alpha: 0.25),
                              blurRadius: 28,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('${i + 1} / ${_affirmations.length}',
                                style: TextStyle(
                                    color: _gold.withValues(alpha: 0.7),
                                    fontSize: 14,
                                    letterSpacing: 0,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 22),
                            Icon(Icons.format_quote_rounded,
                                color: _gold.withValues(alpha: 0.5), size: 32),
                            const SizedBox(height: 14),
                            Expanded(
                              child: Center(
                                child: SingleChildScrollView(
                                  child: SelectableText(
                                    _affirmations[i],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      height: 1.55,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _speakingIndex &&
                                          i == _currentIndex
                                      ? () => _tts.stop().then((_) => setState(
                                          () => _speakingIndex = false))
                                      : () => _speak(i),
                                  icon: Icon(
                                    _speakingIndex && i == _currentIndex
                                        ? Icons.stop_rounded
                                        : Icons.volume_up_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                      _speakingIndex && i == _currentIndex
                                          ? 'Stop'
                                          : 'Sprechen'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _selected.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18, vertical: 10),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                IconButton(
                                  onPressed: () {
                                    Clipboard.setData(
                                        ClipboardData(text: _affirmations[i]));
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(SnackBar(
                                      content: const Text('In Zwischenablage'),
                                      backgroundColor: _selected.accent,
                                      duration: const Duration(seconds: 2),
                                    ));
                                  },
                                  icon: Icon(Icons.copy_rounded,
                                      color: _gold.withValues(alpha: 0.8)),
                                  tooltip: 'Kopieren',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_affirmations.length, (i) {
            final sel = i == _currentIndex;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: sel ? 18 : 6,
              height: 6,
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: sel ? _selected.primary : Colors.white24,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _showButton() {
    return FilledButton(
      onPressed: _generating ? null : () => _show(_concern.text.trim()),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        backgroundColor: const Color(0xFF9E38FF),
        foregroundColor: Colors.white,
      ),
      child:
          const Text('Passende Sätze zeigen', style: TextStyle(fontSize: 16)),
    );
  }
}

// ── Kategorien (9 mit eigenem Farb-Akkord) ──────────────────────────────────
class _Category {
  final String code;
  final String label;
  final String emoji;
  final String tagline;
  final Color primary;
  final Color accent;
  final List<String> staticAffirmations;
  const _Category(this.code, this.label, this.emoji, this.tagline, this.primary,
      this.accent, this.staticAffirmations);
}

const List<_Category> _categories = [
  _Category(
    'morgen',
    'Morgens',
    '🌅',
    'Der Tag öffnet sich für dich.',
    Color(0xFFFFA726),
    Color(0xFFBB85FF),
    [
      'Ich begrüße diesen Tag mit offenem Herzen.',
      'Heute ziehe ich Gutes magnetisch an.',
      'Mein Körper ist ausgeruht und voller Energie.',
      'Ich vertraue dem Fluss des heutigen Tages.',
      'Mit jedem Atemzug werde ich präsenter.',
      'Heute zähle ich, was zählt — und übe gelassen.',
    ],
  ),
  _Category(
    'fokus',
    'Fokus & Kraft',
    '⚡',
    'Erst das Wichtige, dann der Rest.',
    Color(0xFF1EDCF4),
    Color(0xFF107EEB),
    [
      'Ich konzentriere mich auf das, was ich beeinflussen kann.',
      'Meine Gedanken sind klar und scharf.',
      'Ich erledige das Wichtige zuerst.',
      'Jeder Schritt vorwärts ist Sieg genug.',
      'Mein Verstand ist mein Verbündeter.',
      'Ich bin diszipliniert und liebevoll mit mir gleichzeitig.',
    ],
  ),
  _Category(
    'abend',
    'Abends',
    '🌙',
    'Loslassen ist eine heilige Kunst.',
    Color(0xFF895AD9),
    Color(0xFF6433C6),
    [
      'Ich entlasse den Tag, er hat seine Arbeit getan.',
      'Mein Körper sinkt in tiefe Erholung.',
      'Was ich nicht erledigt habe, war heute nicht meins.',
      'Mein Atem wird langsam, weich, weit.',
      'Ich vergebe mir alles, was ich noch festhalte.',
      'Heute Nacht darf sich erholen, was müde wurde.',
    ],
  ),
  _Category(
    'liebe',
    'Selbstliebe',
    '💖',
    'Du darfst dich selbst meinen.',
    Color(0xFFEC407A),
    Color(0xFFAD1457),
    [
      'Ich bin wertvoll, allein weil ich bin.',
      'Ich darf Grenzen setzen und sie wahren.',
      'Mein Körper trägt mich durchs Leben — ich danke ihm.',
      'Ich liebe die Person, die ich gestern war.',
      'Selbstmitgefühl macht mich nicht weniger stark.',
      'Ich verdiene Zärtlichkeit von mir selbst.',
    ],
  ),
  _Category(
    'fuelle',
    'Fülle',
    '🌾',
    'Dankbarkeit zieht mehr Fülle an.',
    Color(0xFF66BB6A),
    Color(0xFF2E7D32),
    [
      'Ich nehme wahr, was ich habe — und es wächst.',
      'Geld fließt zu mir aus erwarteten und unerwarteten Quellen.',
      'Ich darf empfangen, ohne Schuldgefühl.',
      'Meine Großzügigkeit kehrt vervielfacht zurück.',
      'Ich erkenne Wert und biete Wert.',
      'Die Welt ist großzügig zu mir, weil ich es zulasse.',
    ],
  ),
  _Category(
    'heilung',
    'Heilung',
    '🌿',
    'Dein Körper kennt den Weg.',
    Color(0xFF22BAAC),
    Color(0xFF00695C),
    [
      'Jede Zelle in mir erinnert sich an Gesundheit.',
      'Mein Körper darf sich ausruhen, während ich atme.',
      'Schmerz darf da sein, aber er definiert mich nicht.',
      'Ich höre auf die leisen Botschaften meines Körpers.',
      'Ich gehe meinen Weg in meinem eigenen Tempo.',
      'Was vergangen wurde, darf jetzt weichen.',
    ],
  ),
  _Category(
    'mut',
    'Mut',
    '🦁',
    'Du hast schon Schlimmeres überstanden.',
    Color(0xFFFF7043),
    Color(0xFFBF360C),
    [
      'Ich bin mutiger als ich denke.',
      'Angst ist ein Kompass — sie zeigt, was wichtig ist.',
      'Ich gehe voran, auch wenn die Stimme leise wird.',
      'Jeder kleine Schritt baut mein Selbstvertrauen.',
      'Ich darf scheitern und es trotzdem versuchen.',
      'Mein nächstes Kapitel beginnt mit einem mutigen Atemzug.',
    ],
  ),
  _Category(
    'frieden',
    'Frieden',
    '🕊️',
    'Stille ist nicht leer — sie ist voll.',
    Color(0xFF9FA8DA),
    Color(0xFF5C6BC0),
    [
      'Ich gönne mir den Raum, nicht reagieren zu müssen.',
      'Mein Atem ist mein Anker.',
      'Was ich nicht ändern kann, lasse ich los.',
      'Konflikt im außen muss nicht Konflikt im innen sein.',
      'Stille ist eine erlaubte Antwort.',
      'Ich wähle Frieden, immer wieder.',
    ],
  ),
  _Category(
    'spirit',
    'Spirit',
    '✨',
    'Du bist nie allein.',
    Color(0xFF9E38FF),
    Color(0xFF871AB5),
    [
      'Ich vertraue dem unsichtbaren Plan, der mich trägt.',
      'Ich bin verbunden mit allem, was lebt.',
      'Mein höheres Selbst flüstert mir die richtige Richtung.',
      'Synchronizitäten sind Zeichen meines Weges.',
      'Ich bin Geist, der gerade einen Körper trägt.',
      'Mein Herz weiß, was mein Verstand noch nicht weiß.',
    ],
  ),
];

// ── PAINTER: 3 Orbs in Kategorie-Farben ──────────────────────────────────────
