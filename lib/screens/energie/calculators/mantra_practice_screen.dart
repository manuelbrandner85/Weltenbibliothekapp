// Mantra practice: pronunciation, 108 bead counter and the days practised.
import 'dart:async';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:weltenbibliothek/services/spirit_sound.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/mantras_extended.dart';
import '../../../data/spirit_practice.dart';
import '../../../services/daily_mantra_service.dart';
import '../../../services/spirit_praxis.dart';
import '../../../widgets/spirit/stimmung_check.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/restriction_gate.dart';

class MantraPracticeScreen extends StatefulWidget {
  const MantraPracticeScreen({super.key});

  @override
  State<MantraPracticeScreen> createState() => _MantraPracticeScreenState();
}

class _MantraPracticeScreenState extends State<MantraPracticeScreen>
    with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF09070A);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _primary = Color(0xFF9E38FF); // amber
  static const Color _secondary = Color(0xFFBB85FF); // deep orange
  static const Color _accent = Color(0xFF9E38FF); // magenta
  static const String _kvKey = 'mantra_counter_v1';
  static const String _kDays = 'mantra_practice_days_v1';
  static const String _kToday = 'mantra_today_v1';

  /// From here on a day counts as practised.
  static const int _dayGoal = 9;

  late final FlutterTts _tts;
  final SpiritSound _sound = SpiritSound();
  late final AnimationController _bgCtrl;
  late final AnimationController _pulseCtrl;

  _Mantra? _selected;
  int _beadCount = 0;
  bool _speaking = false;
  bool _loaded = false;
  List<String> _days = [];
  String _todayKey = '';
  int _today = 0;

  late final List<_Mantra> _all;
  late final _Mantra _dayMantra;

  // Speaking along: one syllable after the other in a steady rhythm.
  static const _tempoNamen = ['Langsam', 'Mittel', 'Zügig'];
  static const _tempoMs = [900, 700, 500];
  int _tempo = 0;
  Timer? _mitTakt;
  int _silbe = -1;

  // This visit, for "Deine Praxis".
  DateTime? _seit;
  int _wiederholt = 0;
  int? _vorher;
  bool _gefragt = false;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _setupTts();
    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);
    _pulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
    _loadCounter();
    final chosen = mantraToPractice;
    mantraToPractice = null;
    // The one list of the app, plus a mantra chosen from a theme.
    final known = <String>{};
    _all = [
      for (final m in [...mantraLibrary, if (chosen != null) chosen])
        if (known.add(m.id)) _Mantra.of(m),
    ];
    _dayMantra = _byId(mantraOfTheDay().id);
    _selected = chosen == null ? _dayMantra : _byId(chosen.id);
  }

  _Mantra _byId(String id) => _all.firstWhere((m) => m.id == id);

  Future<void> _setupTts() async {
    await _tts
        .setLanguage('en-IN'); // Indian English bessere Sanskrit-Annäherung
    await _tts.setSpeechRate(0.35);
    await _tts.setPitch(0.95);
    await _tts.setVolume(0.95);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
  }

  Future<void> _loadCounter() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _beadCount = prefs.getInt(_kvKey) ?? 0;
      _days = prefs.getStringList(_kDays) ?? [];
      // "2026-12-07 27"
      final today = (prefs.getString(_kToday) ?? '').split(' ');
      _todayKey = dayKey(DateTime.now());
      if (today.first == _todayKey) _today = int.tryParse(today.last) ?? 0;
      _loaded = true;
    });
  }

  Future<void> _saveCounter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kvKey, _beadCount);
    await prefs.setString(_kToday, '$_todayKey $_today');
    await prefs.setStringList(_kDays, _days);
  }

  Future<void> _speak() async {
    if (_selected == null) return;
    if (_speaking) {
      await _tts.stop();
      await _sound.stop();
      if (mounted) setState(() => _speaking = false);
      return;
    }
    setState(() => _speaking = true);
    final text = _selected!.ttsText;
    final recorded = await _sound.recorded(text, onDone: () {
      if (mounted) setState(() => _speaking = false);
    });
    if (recorded || !mounted || !_speaking) return;
    await _tts.speak(text);
  }

  Future<void> _tapBead() async {
    if (!_loaded) return;
    _seit ??= DateTime.now();
    _wiederholt++;
    setState(() {
      _beadCount++;
      final key = dayKey(DateTime.now());
      if (key != _todayKey) {
        _todayKey = key;
        _today = 0;
      }
      _today++;
      if (_today >= _dayGoal && !_days.contains(key)) _days = [..._days, key];
    });
    // Haptik alle 9 (Mala-Sub-Cycle)
    if (_beadCount % 9 == 0) {
      await HapticFeedback.mediumImpact();
    } else {
      await HapticFeedback.selectionClick();
    }
    // Bei 108: vollständige Runde — kräftiges Feedback + Reset-Option
    if (_beadCount >= 108) {
      await HapticFeedback.heavyImpact();
    }
    await _saveCounter();
  }

  Future<void> _resetCounter() async {
    setState(() => _beadCount = 0);
    await _saveCounter();
  }

  /// Starts or stops speaking along with the selected mantra.
  Future<void> _mitsprechen() async {
    if (_mitTakt != null) {
      _mitTakt?.cancel();
      setState(() {
        _mitTakt = null;
        _silbe = -1;
      });
      return;
    }
    if (!_gefragt) {
      _gefragt = true;
      _vorher = await frageStimmung(context, vorher: true);
      if (!mounted) return;
    }
    _seit ??= DateTime.now();
    final silben = (_selected ?? _all.first).silben;
    if (silben.isEmpty) return;
    setState(() => _silbe = 0);
    _mitTakt = Timer.periodic(Duration(milliseconds: _tempoMs[_tempo]), (_) {
      if (!mounted) return;
      final weiter = _silbe + 1;
      if (weiter >= silben.length) {
        // One whole repetition: it counts on the mala.
        unawaited(_tapBead());
        setState(() => _silbe = 0);
      } else {
        HapticFeedback.selectionClick();
        setState(() => _silbe = weiter);
      }
    });
  }

  void _mitsprechenStopp() {
    _mitTakt?.cancel();
    _mitTakt = null;
    _silbe = -1;
  }

  int get _geuebtMinuten {
    final seit = _seit;
    if (seit == null) return 0;
    final sek = DateTime.now().difference(seit).inSeconds;
    return sek < 30 ? 0 : (sek / 60).round().clamp(1, 600);
  }

  /// Ends this practice: asks how you feel and keeps it in "Deine Praxis".
  Future<void> _beenden() async {
    _mitsprechenStopp();
    final minuten = _geuebtMinuten;
    final nachher = await frageStimmung(context, vorher: false);
    if (minuten > 0) {
      await SpiritPraxis.eintragen(
        werkzeug: 'Mantra-Praxis',
        minuten: minuten,
        stimmungVorher: _vorher,
        stimmungNachher: nachher,
      );
    }
    if (!mounted) return;
    final n = _wiederholt;
    setState(() {
      _seit = null;
      _wiederholt = 0;
      _gefragt = false;
      _vorher = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(minuten > 0
            ? '$n Wiederholungen, ${minutenText(minuten)}. Steht in „Deine Praxis“.'
            : 'Gespeichert wird ab einer halben Minute Übung.')));
  }

  @override
  void dispose() {
    _mitTakt?.cancel();
    // Left without "Beenden": the time still counts, without a mood.
    final minuten = _geuebtMinuten;
    if (minuten > 0) {
      SpiritPraxis.eintragen(
        werkzeug: 'Mantra-Praxis',
        minuten: minuten,
        stimmungVorher: _vorher,
      ).ignore();
    }
    _tts.stop();
    _sound.dispose();
    _bgCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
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
        title: 'Mantra-Praxis',
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (_, child) => Stack(
          children: [
            // Layer 1: Radial Nebula
            Positioned.fill(
              child: DecoratedBox(
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: RadialGradient(
                    center: Alignment(
                        0.3 - _bgCtrl.value * 0.4, -0.5 + _bgCtrl.value * 0.3),
                    radius: 1.5,
                    colors: [
                      _primary.withValues(alpha: 0.18),
                      _accent.withValues(alpha: 0.08),
                      const Color(0xFF080609),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
            // Layer 2: CineOrbs
            Positioned(
              top: -120 + _bgCtrl.value * 60,
              right: -80,
              child: _CineOrb(
                  color: _primary,
                  size: 380,
                  opacity: 0.16 + _bgCtrl.value * 0.06),
            ),
            Positioned(
              bottom: -130 + _bgCtrl.value * 50,
              left: -70,
              child: _CineOrb(color: _secondary, size: 320, opacity: 0.14),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.5,
              left: MediaQuery.of(context).size.width * 0.3,
              child: _CineOrb(
                  color: _accent,
                  size: 240,
                  opacity: 0.10 + _bgCtrl.value * 0.04),
            ),
            // Layer 3: Particles
            const Positioned.fill(
              child: IgnorePointer(
                child: WBAmbientParticles(world: WBWorld.energie, count: 38),
              ),
            ),
            // Layer 4: Light-Beam Sweep
            Positioned.fill(
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.22,
                  child: Align(
                    alignment: Alignment(0, -0.6 + _bgCtrl.value * 1.2),
                    child: Container(
                      height: 1.2,
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        gradient: LinearGradient(colors: [
                          Colors.transparent,
                          _primary.withValues(alpha: 0.5),
                          Colors.transparent,
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Layer 5: Vignette
            const Positioned.fill(child: IgnorePointer(child: WBVignette())),
            // Layer 6: Content
            child!,
          ],
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            child: Column(
              children: [
                _buildTagesmantraHeader(),
                const SizedBox(height: 18),
                _buildSelectedCard(),
                const SizedBox(height: 18),
                _buildMitsprechen(),
                const SizedBox(height: 18),
                _buildMalaCounter(),
                const SizedBox(height: 18),
                if (_seit != null) ...[
                  OutlinedButton.icon(
                    onPressed: _beenden,
                    icon: const Icon(Icons.check),
                    label: const Text('Übung beenden'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _secondary,
                      side: BorderSide(color: _primary.withValues(alpha: 0.6)),
                      minimumSize: const Size(0, 48),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                if (_today >= _dayGoal) ...[
                  _buildForYou(),
                  const SizedBox(height: 18),
                ],
                _buildMantraGrid(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForYou() {
    final streak = practiceStreak(_days, DateTime.now());
    return SpiritForYou(
      meaning: streak > 1
          ? 'Du hast heute $_today-mal wiederholt und übst seit $streak Tagen '
              'ohne Pause. So wird aus dem Mantra eine Gewohnheit.'
          : 'Du hast heute $_today-mal wiederholt. Morgen noch einmal, und '
              'deine Reihe beginnt.',
      today: 'Nimm ${_selected!.translit} mit in den Tag: Denk es dreimal, '
          'wenn du das nächste Mal irgendwo wartest.',
      question: 'Wie fühlt sich dein Kopf jetzt an?',
      source: 'Mantra-Praxis',
    );
  }

  /// "Heute 27, 3 Tage in Folge, 12 Tage insgesamt"
  String get _daysLine {
    final streak = practiceStreak(_days, DateTime.now());
    return [
      _today < _dayGoal
          ? 'Heute $_today von $_dayGoal, dann zählt der Tag'
          : 'Heute $_today',
      if (streak > 0) '${daysText(streak)} in Folge',
      if (_days.isNotEmpty) '${daysText(_days.length)} insgesamt',
    ].join('\n');
  }

  Widget _buildTagesmantraHeader() {
    final dayMantra = _dayMantra;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(colors: [
          _primary.withValues(alpha: 0.35),
          _accent.withValues(alpha: 0.15)
        ]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Text('🕉️', style: TextStyle(fontSize: 26)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mantra des Tages',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        letterSpacing: 0,
                        fontWeight: FontWeight.bold)),
                Text(dayMantra.translit,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => setState(() {
              _mitsprechenStopp();
              _selected = dayMantra;
            }),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _primary.withValues(alpha: 0.6)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: const Size(60, 44),
            ),
            child: const Text('Wählen',
                style: TextStyle(color: _secondary, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedCard() {
    final m = _selected ?? _all.first;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _primary.withValues(alpha: 0.25),
                _accent.withValues(alpha: 0.12),
                Colors.black.withValues(alpha: 0.6),
              ],
              stops: const [0, 0.6, 1],
            ),
            border:
                Border.all(color: _primary.withValues(alpha: 0.45), width: 1.2),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _primary.withValues(alpha: 0.35),
                blurRadius: 32,
                spreadRadius: -8,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: _accent.withValues(alpha: 0.15),
                blurRadius: 18,
                spreadRadius: -4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (r) => LinearGradient(
                  colors: [_primary, _accent, _primary],
                ).createShader(r),
                child: Text(
                  m.sanskrit,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: m.sanskrit.length > 24 ? 24 : 42,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0,
                    shadows: const [
                      Shadow(
                          color: Colors.black87,
                          blurRadius: 18,
                          offset: Offset(0, 4)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(m.translit,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0)),
              const SizedBox(height: 8),
              Text(m.meaning,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14, height: 1.5)),
              if (m.day != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _chip('🌗 ${m.day}'),
                    _chip('${_elementEmoji(m.element!)} ${m.element}'),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _speak,
                  icon: Icon(_speaking ? Icons.stop : Icons.volume_up),
                  label: Text(_speaking ? 'Stopp' : 'AUSSPRACHE HÖREN',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, letterSpacing: 0)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMalaCounter() {
    final rounds = _beadCount ~/ 108;
    final inRound = _beadCount % 108;
    final progress = inRound / 108.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.black.withValues(alpha: 0.45),
            border: Border.all(color: _accent.withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: _accent.withValues(alpha: 0.2),
                  blurRadius: 22,
                  spreadRadius: -6,
                  offset: const Offset(0, 6)),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('108-Mala-Counter',
                      style: TextStyle(
                          color: wbReadable(_accent),
                          fontSize: 14,
                          letterSpacing: 0,
                          fontWeight: FontWeight.bold)),
                  if (_beadCount > 0)
                    IconButton(
                      tooltip: 'Runde neu beginnen',
                      onPressed: _resetCounter,
                      icon: Icon(Icons.refresh,
                          color: Colors.white.withValues(alpha: 0.6), size: 20),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) => GestureDetector(
                  onTap: _tapBead,
                  child: WBStoneBall(
                    size: 168 + _pulseCtrl.value * 8,
                    color: _primary,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('$inRound',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(color: Colors.black87, blurRadius: 16)
                              ],
                            )),
                        const Text('/108',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        const Text('Tippen',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                letterSpacing: 0)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation(_primary),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                rounds == 0
                    ? 'Erste Runde aktiv'
                    : '$rounds vollständige Runde${rounds == 1 ? "" : "n"} abgeschlossen',
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 10),
              Text(
                _daysLine,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white, fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMantraGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Alle Mantras',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in _all)
              GestureDetector(
                onTap: () => setState(() {
                  _mitsprechenStopp();
                  _selected = m;
                }),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: _selected?.id == m.id
                        ? _primary.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _selected?.id == m.id
                          ? _primary
                          : Colors.white.withValues(alpha: 0.15),
                      width: _selected?.id == m.id ? 1.5 : 1,
                    ),
                  ),
                  child: Text(m.translit,
                      style: TextStyle(
                        color: _selected?.id == m.id
                            ? Colors.white
                            : Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      )),
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// Speaking along: the syllables light up one after the other.
  Widget _buildMitsprechen() {
    final m = _selected ?? _all.first;
    final silben = m.silben;
    final an = _mitTakt != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.black.withValues(alpha: 0.45),
        border: Border.all(color: _accent.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Mitsprechen',
              style: TextStyle(
                  color: wbReadable(_accent),
                  fontSize: 14,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text(
              'Sprich die Silbe, die gerade leuchtet. Jede ganze Runde zählt '
              'auf der Mala.',
              style:
                  TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
          const SizedBox(height: 12),
          Semantics(
            label: an && _silbe >= 0 && _silbe < silben.length
                ? 'Jetzt: ${silben[_silbe]}'
                : silben.join(' '),
            excludeSemantics: true,
            child: Text.rich(
              TextSpan(children: [
                for (var i = 0; i < silben.length; i++)
                  TextSpan(
                    text: '${silben[i]} ',
                    style: TextStyle(
                      color: an && i == _silbe ? Colors.white : Colors.white38,
                      fontWeight:
                          an && i == _silbe ? FontWeight.w800 : FontWeight.w500,
                      fontSize: an && i == _silbe ? 26 : 22,
                    ),
                  ),
              ]),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (var i = 0; i < _tempoNamen.length; i++)
                ChoiceChip(
                  label: Text(_tempoNamen[i]),
                  selected: _tempo == i,
                  onSelected: an ? null : (_) => setState(() => _tempo = i),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: silben.isEmpty ? null : _mitsprechen,
            icon: Icon(an ? Icons.pause_rounded : Icons.play_arrow_rounded),
            label: Text(an ? 'Anhalten' : 'Mitsprechen starten',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.black,
              minimumSize: const Size(0, 48),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Text(text,
          style: const TextStyle(color: Colors.white70, fontSize: 14)),
    );
  }

  String _elementEmoji(String e) => switch (e) {
        'Feuer' => '🔥',
        'Wasser' => '💧',
        'Erde' => '🌍',
        'Luft' => '🌬️',
        _ => '✨',
      };
}

class _Mantra {
  final String id;
  final String sanskrit;
  final String translit;
  final String meaning;
  final String? day;
  final String? element;
  final String ttsText;

  /// Syllables for speaking along.
  final List<String> silben;
  const _Mantra({
    required this.id,
    required this.sanskrit,
    required this.translit,
    required this.meaning,
    this.day,
    this.element,
    required this.ttsText,
    this.silben = const [],
  });

  _Mantra.of(MantraEntry m)
      : this(
          id: m.id,
          sanskrit: m.sanskrit,
          translit: m.translit,
          meaning:
              m.kurzSinn ?? '${m.simpleTranslation}\n${m.beginnerExplanation}',
          day: m.wochentag,
          element: m.element,
          // Remarks in brackets are not spoken.
          ttsText: m.sprechText ?? m.pronunciation.split('(').first.trim(),
          silben: m.silben,
        );
}

// Cinematic glowing orb
class _CineOrb extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;
  const _CineOrb(
      {required this.color, required this.size, required this.opacity});
  @override
  Widget build(BuildContext context) {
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
