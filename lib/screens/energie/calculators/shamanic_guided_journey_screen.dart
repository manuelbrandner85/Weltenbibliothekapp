// Guided shamanic journey in five parts with drum, voice and return signal.
// The texts are built in; the AI can write a journey for the question instead.
//
// Phasen:
//   1. Eingang  — Tor öffnet sich zur gewählten Welt
//   2. Reise    — Wesen/Landschaft erscheint
//   3. Begegnung — Krafttier / Mittel-Mensch / Spirit-Guide
//   4. Botschaft — Antwort auf die Frage
//   5. Rückkehr — Integration & Tagebuch
//
// Welten: Untere · Mittlere · Obere (klassische schamanische Kosmologie)
//
// Safety: "Zurück ins Hier"-Button immer sichtbar.

import 'package:weltenbibliothek/utils/saved_entries.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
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
import '../../../core/storage/unified_storage_service.dart';
import '../../../data/spirit_practice.dart';
import '../../../services/practice_audio.dart';
import '../../../services/reise_worte.dart';
import '../../../services/spirit_store.dart';
import '../../../services/spirit_reading_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_ambient.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../utils/wb_toast.dart';
import '../krafttiere_screen.dart';
import '../../../widgets/restriction_gate.dart';

class ShamanicGuidedJourneyScreen extends StatefulWidget {
  const ShamanicGuidedJourneyScreen({super.key, this.tier});

  /// Power animal that comes along, e.g. from its page in "Krafttiere".
  final String? tier;

  @override
  State<ShamanicGuidedJourneyScreen> createState() =>
      _ShamanicGuidedJourneyScreenState();
}

class _ShamanicGuidedJourneyScreenState
    extends State<ShamanicGuidedJourneyScreen> with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF050406);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _gold = Color(0xFFFFB74D);
  static const String _kvKey = 'shamanic_journeys_v1';

  _Phase _phase = _Phase.pickWorld;
  _World _world = _worlds[0];
  String _question = '';

  /// Power animal that comes along, empty without one.
  String _tier = '';

  /// True if [_tier] was taken from the own collection of power animals.
  bool _tierAusSammlung = false;

  /// Names in the own collection of power animals, lower case.
  Set<String> _sammlung = {};
  final _notiz = TextEditingController();
  List<String> _narration = [];
  int _currentNarrationIndex = 0;
  List<_JourneyHistory> _history = [];

  /// Time for listening and looking around, before it goes on by itself.
  static const _partTime = Duration(seconds: 90);
  final PracticeAudio _audio = PracticeAudio();
  bool _drum = true;
  bool _aloud = true;
  bool _ai = false;
  PracticeClock? _clock;
  Timer? _ticker;
  int _request = 0;

  late final AnimationController _drumCtrl;
  late final AnimationController _ambientCtrl;
  late final AnimationController _fadeCtrl;

  // 5 Phasen-Titel
  static const _phaseLabels = [
    '🌑 EINGANG',
    '🌊 REISE',
    '🦅 BEGEGNUNG',
    '✨ BOTSCHAFT',
    '🌅 RÜCKKEHR',
  ];

  @override
  void initState() {
    super.initState();
    // Theta-Drum-Beat ~4 Hz → 250ms cycle. Etwas langsamer für Visual: 280ms.
    _drumCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 280))
      ..repeat(reverse: true);
    _ambientCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..repeat();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500));
    _loadHistory();
    final mit = widget.tier?.trim() ?? '';
    if (mit.isNotEmpty) _tier = mit;
    _ladeSammlung();
  }

  /// Own power animals; the active one comes along unless one was chosen.
  Future<void> _ladeSammlung() async {
    try {
      final rows = await SpiritStore.of('shamanic_power_animals').rows();
      if (!mounted) return;
      final aktiv = rows
          .where((r) => r['is_active'] == true)
          .map((r) => '${r['animal'] ?? ''}'.trim())
          .where((n) => n.isNotEmpty)
          .firstOrNull;
      setState(() {
        _sammlung = {
          for (final r in rows) '${r['animal'] ?? ''}'.trim().toLowerCase()
        };
        if (_tier.isEmpty && aktiv != null) {
          _tier = aktiv;
          _tierAusSammlung = true;
        }
      });
    } catch (e) {
      debugPrint('Krafttiere nicht geladen: $e');
    }
  }

  Future<void> _inSammlung() async {
    final name = _tier.trim();
    if (name.isEmpty) return;
    final k = krafttierNamens(name);
    try {
      await SpiritStore.of('shamanic_power_animals').insert({
        'animal': k?.name ?? name,
        'qualities': k?.eigenschaften ?? const <String>[],
        'message': _notiz.text.trim().isEmpty ? null : _notiz.text.trim(),
        'gifts': null,
        'is_active': _sammlung.isEmpty,
        'updated_at': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      setState(() => _sammlung = {..._sammlung, name.toLowerCase()});
      WBToast.info(context, '$name steht jetzt bei deinen Krafttieren.');
    } catch (e) {
      if (!mounted) return;
      WBToast.info(
          context,
          'Das Krafttier ließ sich gerade nicht speichern. Versuch es noch '
          'einmal.');
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _audio.dispose();
    _drumCtrl.dispose();
    _ambientCtrl.dispose();
    _fadeCtrl.dispose();
    _notiz.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final out = savedEntries(prefs, _kvKey, _JourneyHistory.fromJson);
    if (mounted) setState(() => _history = out);
  }

  Future<void> _persistHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _history.take(30).map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_kvKey, list);
  }

  Future<void> _startJourney() async {
    if (!mounted || _phase != _Phase.pickWorld) return;
    HapticFeedback.mediumImpact();
    final builtIn = builtInJourneys[_world.code]!;
    if (!_ai) {
      _begin(builtIn);
      return;
    }
    final request = ++_request;
    setState(() => _phase = _Phase.generating);
    final written = await _askAi();
    // Left in the meantime.
    if (!mounted || request != _request) return;
    if (written == null) {
      WBToast.info(context,
          'Die KI ist gerade nicht erreichbar. Du reist mit dem festen Text.');
    }
    _begin(written ?? builtIn);
  }

  void _begin(List<String> narration) {
    setState(() {
      _narration = narration;
      _currentNarrationIndex = 0;
      _phase = _Phase.journeying;
    });
    _audio.begin();
    _playPart();
    _playDrum();
  }

  bool get _lastPart => _currentNarrationIndex == _narration.length - 1;

  Future<void> _playDrum() async {
    final bpm = _lastPart ? returnBpm : journeyBpm[_world.code]!;
    final ok = await _audio.loop(
      _drum ? WBSound.trommel : WBSound.stille,
      volume: 0.35,
      speed: bpm / WBAmbient.drumBpm,
    );
    if (!ok && mounted) {
      WBToast.info(context, 'Die Trommel braucht beim ersten Mal Internet.');
    }
  }

  /// Shows the current part and, if wanted, reads it and goes on by itself.
  void _playPart() {
    _fadeCtrl.forward(from: 0);
    _ticker?.cancel();
    _clock = null;
    if (!_aloud) return;
    final clock = _clock = PracticeClock(_partTime)..start();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (clock.secondsLeft() == 0) {
        _nextPhase();
      } else {
        setState(() {});
      }
    });
    _speakPart();
  }

  Future<void> _speakPart() async {
    final text = _narration[_currentNarrationIndex]
        .replaceAll('#', '')
        .replaceAll('*', '');
    if (await _audio.speak(text) || !mounted) return;
    _setAloud(false);
    WBToast.info(context, 'Auf diesem Gerät gibt es keine Vorlesestimme.');
  }

  void _setAloud(bool on) {
    setState(() => _aloud = on);
    if (_phase != _Phase.journeying) return;
    if (!on) _audio.silenceVoice();
    _playPart();
  }

  void _setDrum(bool on) {
    setState(() => _drum = on);
    if (_phase == _Phase.journeying) _playDrum();
  }

  /// Null if the AI is not reachable.
  Future<List<String>?> _askAi() async {
    try {
      final prompt = StringBuffer()
        ..writeln('Führe eine schamanische ${_world.label}-Reise in 5 Phasen.')
        ..writeln(
            'Frage: "${_question.isEmpty ? "Was darf ich heute wissen?" : _question}"')
        ..writeln('Welt: ${_world.label} — ${_world.description}')
        ..writeln(_tier.isEmpty ? '' : 'Begleitet von: $_tier')
        ..writeln('')
        ..writeln(
            'Schreibe genau 5 Absätze, JEDER GENAU MIT EINER ÜBERSCHRIFT:')
        ..writeln(
            '1. EINGANG: Beschreibe wie sich das Tor zur ${_world.label} öffnet (60-90 Wörter)')
        ..writeln('2. REISE: Was sieht/hört/spürt der Reisende? (60-90 Wörter)')
        ..writeln(
            '3. BEGEGNUNG: ${_world.beingType} erscheint — beschreibe es lebendig (60-90 Wörter)')
        ..writeln(
            '4. BOTSCHAFT: Die direkte Antwort auf die Frage durch das Wesen (60-90 Wörter)')
        ..writeln('5. RÜCKKEHR: Sanfter Weg zurück, Integration (40-60 Wörter)')
        ..writeln('')
        ..writeln('Format pro Phase: "## PHASEN-TITEL\\n\\n[Text...]"')
        ..writeln('Du-Form. Lebendig, bildreich, mythologisch geerdet. '
            'Keine Disclaimer, keine Esoterik-Klischees. Keine Liste, sondern fließende Prosa.');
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
          .timeout(const Duration(seconds: 50));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final answer = ((data['reply'] ??
                data['answer'] ??
                data['response'] ??
                data['message'] ??
                '') as String)
            .trim();
        final phases = _parsePhases(answer);
        if (phases.length >= 3) return phases;
      }
    } catch (_) {
      // Offline: the built-in journey takes over.
    }
    return null;
  }

  List<String> _parsePhases(String text) {
    // Splittet bei "##" headers oder "1." / "2." Marken
    final lines = text.split('\n');
    final out = <String>[];
    var buf = StringBuffer();
    for (final l in lines) {
      final tr = l.trim();
      final isHeader = tr.startsWith('##') ||
          RegExp(r'^[1-5][\.\)]\s').hasMatch(tr) ||
          (tr.toUpperCase() == tr &&
              tr.length > 4 &&
              tr.length < 50 &&
              !tr.contains(',') &&
              tr.contains(':'));
      if (isHeader) {
        if (buf.isNotEmpty) {
          out.add(buf.toString().trim());
          buf = StringBuffer();
        }
        // Header-Zeile mit reinnehmen (entfernt ## und Zahl-Prefix)
        var header = tr.replaceAll('##', '').trim();
        header = header.replaceFirst(RegExp(r'^[1-5][\.\)]\s*'), '');
        buf.writeln(header);
      } else if (tr.isNotEmpty) {
        buf.writeln(tr);
      } else if (buf.isNotEmpty) {
        buf.writeln('');
      }
    }
    if (buf.isNotEmpty) out.add(buf.toString().trim());
    return out;
  }

  void _nextPhase() {
    HapticFeedback.selectionClick();
    _audio.silenceVoice();
    if (!_lastPart) {
      setState(() => _currentNarrationIndex++);
      if (_lastPart) _playDrum();
      _playPart();
    } else {
      _ticker?.cancel();
      _audio.finish().ignore();
      setState(() => _phase = _Phase.complete);
    }
  }

  void _tagOut() {
    HapticFeedback.heavyImpact();
    _request++;
    _ticker?.cancel();
    _audio.hush();
    _notiz.clear();
    setState(() {
      _phase = _Phase.pickWorld;
      _narration = [];
      _currentNarrationIndex = 0;
    });
  }

  Future<void> _save() async {
    if (_narration.isEmpty) return;
    final username = UnifiedStorageService().getUsername('energie');
    final userId = await UnifiedStorageService().getCurrentUserId() ?? 'anonym';
    final saved = await SpiritReadingService.instance.save(
      userId: userId,
      username: username,
      tool: 'shamanic_journey',
      summary:
          '🥁 ${_world.label} · ${_question.isEmpty ? "Reise" : _question.substring(0, math.min(50, _question.length))}',
      result: {
        'world': _world.code,
        'question': _question,
        if (_tier.isNotEmpty) 'animal': _tier,
        if (_notiz.text.trim().isNotEmpty) 'note': _notiz.text.trim(),
        'narration': _narration,
      },
    );
    _history.insert(
        0,
        _JourneyHistory(
          world: _world.code,
          question: _question,
          createdAt: DateTime.now().toIso8601String(),
        ));
    if (_history.length > 30) _history = _history.sublist(0, 30);
    await _persistHistory();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(saved != null
          ? 'Deine Reise ist gespeichert.'
          : 'Deine Reise ist auf diesem Gerät gespeichert.'),
      backgroundColor: _world.color,
    ));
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
        title: 'Schamanische Reise',
        actions: [
          if (_phase == _Phase.complete)
            IconButton(
              icon: const Icon(Icons.bookmark_added_rounded, color: _gold),
              tooltip: 'Speichern',
              onPressed: _save,
            ),
          if (_phase != _Phase.pickWorld)
            IconButton(
              icon: const Icon(Icons.home_rounded, color: Colors.redAccent),
              tooltip: 'Zurück ins Hier',
              onPressed: _tagOut,
            ),
          if (_phase == _Phase.pickWorld && _history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.history_rounded, color: Colors.white),
              tooltip: 'Reise-Verlauf',
              onPressed: _showHistory,
            ),
        ],
      ),
      body: Stack(fit: StackFit.expand, children: [
        Container(
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: RadialGradient(
              center: const Alignment(0, -0.2),
              radius: 1.5,
              colors: [
                _world.color.withValues(alpha: 0.3),
                _world.color.withValues(alpha: 0.08),
                _bg(context),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
        // Drum-Pulse-BG (Theta-Beat-Visual)
        if (_phase != _Phase.pickWorld)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _drumCtrl,
              builder: (_, __) => CustomPaint(
                painter: _DrumPulsePainter(
                  t: _drumCtrl.value,
                  color: _world.color,
                ),
                size: Size.infinite,
              ),
            ),
          ),
        const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.energie, count: 32)),
        SafeArea(child: _content()),
        const IgnorePointer(child: WBVignette()),
      ]),
    );
  }

  Widget _content() {
    switch (_phase) {
      case _Phase.pickWorld:
        return _pickWorldPhase();
      case _Phase.generating:
        return _generatingPhase();
      case _Phase.journeying:
        return _journeyingPhase();
      case _Phase.complete:
        return _completePhase();
    }
  }

  Widget _pickWorldPhase() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Frage an den Geist',
                        style: TextStyle(
                            color: _gold,
                            fontSize: 14,
                            letterSpacing: 0,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    TextField(
                      maxLines: 3,
                      maxLength: 200,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText:
                            'Optional — was möchtest du auf der Reise erfahren?',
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
                    TextButton(
                      onPressed: () async {
                        final tier = await waehleKrafttier(context);
                        if (tier != null && mounted) {
                          setState(() {
                            _tier = tier.name;
                            _tierAusSammlung = false;
                          });
                        }
                      },
                      child: Text(_tier.isEmpty
                          ? 'Krafttier mitnehmen'
                          : _tierAusSammlung
                              ? 'Dein Krafttier begleitet dich: $_tier '
                                  '(ändern)'
                              : 'Es begleitet dich: $_tier'),
                    ),
                  ]),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _switch('Trommel', _drum, _setDrum),
        _switch('Vorlesen und von selbst weitergehen', _aloud, _setAloud),
        _switch('Die KI schreibt die Reise zu deiner Frage (braucht Internet)',
            _ai, (on) => setState(() => _ai = on)),
        const SizedBox(height: 12),
        const Text('Wähle deine Welt',
            style: TextStyle(
                color: _gold,
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.w700),
            textAlign: TextAlign.center),
        const SizedBox(height: 14),
        ..._worlds.map(_worldCard),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.redAccent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
          ),
          child: Row(children: [
            const Icon(Icons.shield_rounded, color: Colors.redAccent, size: 16),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Sicherheit · Der "Zurück ins Hier"-Button bringt dich jederzeit zurück. Verlasse eine Reise, wenn sie unangenehm wird.',
                style:
                    TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
              ),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _switch(String label, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 16)),
        value: value,
        onChanged: onChanged,
      );

  Widget _worldCard(_World w) {
    final sel = w.code == _world.code;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _world = w);
            Future.delayed(const Duration(milliseconds: 200), _startJourney);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: sel
                  ? LinearGradient(colors: [
                      w.color.withValues(alpha: 0.35),
                      w.color.withValues(alpha: 0.12)
                    ])
                  : null,
              color: sel ? null : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sel ? w.color : Colors.white12),
              boxShadow: sel
                  ? [
                      BoxShadow(
                          color: w.color.withValues(alpha: 0.4),
                          blurRadius: 14,
                          spreadRadius: 1)
                    ]
                  : null,
            ),
            child: Row(children: [
              WBEmojiIcon(w.emoji, size: 36),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.label,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 3),
                      Text(w.description,
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 14, height: 1.3),
                          maxLines: 3),
                    ]),
              ),
              Icon(Icons.arrow_forward_rounded, color: w.color),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _generatingPhase() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedBuilder(
          animation: _drumCtrl,
          builder: (_, __) {
            final pulse = 1.0 + 0.3 * _drumCtrl.value;
            return Transform.scale(
              scale: pulse,
              child: Container(
                width: 120,
                height: 120,
                decoration: WBCoinDecoration(_world.color),
                child: Center(
                  child: WBEmojiIcon(_world.emoji, size: 56),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Text('Trommel ruft die ${_world.label}…',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Der Pfad öffnet sich',
            style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
                fontStyle: FontStyle.italic)),
      ]),
    );
  }

  Widget _journeyingPhase() {
    if (_narration.isEmpty) return const SizedBox.shrink();
    final idx = _currentNarrationIndex.clamp(0, _narration.length - 1);
    final text = _narration[idx];
    final label =
        idx < _phaseLabels.length ? _phaseLabels[idx] : '✨ PHASE ${idx + 1}';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      child: Column(children: [
        // Phasen-Indikator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_narration.length, (i) {
            final active = i <= idx;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == idx ? 24 : 8,
              height: 8,
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: active ? _world.color : Colors.white24,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
        Text(label,
            style: TextStyle(
                color: _gold,
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.w800)),
        if (_tier.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('Es begleitet dich: $_tier',
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
        const SizedBox(height: 16),
        FadeTransition(
          opacity: _fadeCtrl,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _world.color.withValues(alpha: 0.2),
                      Colors.white.withValues(alpha: 0.04),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border:
                      Border.all(color: _world.color.withValues(alpha: 0.3)),
                ),
                child: SelectableText(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.8,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _nextPhase,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(
                idx < _narration.length - 1
                    ? 'WEITER · NÄCHSTE PHASE'
                    : 'REISE BEENDEN',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, letterSpacing: 0)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _world.color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        if (_clock != null) ...[
          const SizedBox(height: 10),
          Text('Geht in ${clockText(_clock!.secondsLeft())} von selbst weiter',
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
        const SizedBox(height: 12),
        _switch('Trommel', _drum, _setDrum),
        _switch('Vorlesen und von selbst weitergehen', _aloud, _setAloud),
      ]),
    );
  }

  Widget _completePhase() {
    final words = reiseWorte(journeyWords[_world.code]!,
        frage: _question, tier: _tier, notiz: _notiz.text);
    final neuesTier =
        _tier.isNotEmpty && !_sammlung.contains(_tier.trim().toLowerCase());
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          AnimatedBuilder(
            animation: _ambientCtrl,
            builder: (_, __) => Container(
              width: 100,
              height: 100,
              decoration: WBCoinDecoration(_gold),
              child: const Center(
                  child: Text('🌅', style: TextStyle(fontSize: 50))),
            ),
          ),
          const SizedBox(height: 18),
          ShaderMask(
            shaderCallback: (r) =>
                LinearGradient(colors: [_gold, _world.color]).createShader(r),
            child: const Text('Reise vollendet',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0)),
          ),
          const SizedBox(height: 8),
          const Text('Du bist zurück. Atme tief, fühle den Boden unter dir.',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontStyle: FontStyle.italic),
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          TextField(
            controller: _notiz,
            minLines: 2,
            maxLines: 6,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(color: Colors.white, fontSize: 16),
            decoration: InputDecoration(
              labelText: 'Was hast du gesehen, gehört, gespürt?',
              labelStyle: const TextStyle(color: Colors.white70),
              helperText: 'Deine Worte erscheinen unten in deiner Deutung '
                  'und werden mit der Reise gespeichert.',
              helperMaxLines: 2,
              helperStyle: const TextStyle(color: Colors.white60),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SpiritForYou(
            meaning: words.meaning,
            today: words.today,
            question: words.question,
            source: 'Schamanen-Reise',
          ),
          if (neuesTier) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _inSammlung,
              icon: const Icon(Icons.pets_rounded),
              label: Text('$_tier zu meinen Krafttieren'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                side: const BorderSide(color: _gold),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.bookmark_added_rounded, size: 18),
              label: const Text('Reise speichern',
                  style:
                      TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _tagOut,
            icon: const Icon(Icons.replay_rounded),
            label: const Text('Neue Reise'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ]),
      ),
    );
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0B090C),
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
            const Text('Reise-Verlauf',
                style: TextStyle(
                    color: _gold,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
            const SizedBox(height: 14),
            if (_history.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Text('Noch keine Reisen.',
                    style: TextStyle(color: Colors.white54),
                    textAlign: TextAlign.center),
              )
            else
              ..._history.map((h) {
                final w = _worlds.firstWhere((w) => w.code == h.world,
                    orElse: () => _worlds[0]);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: w.color.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          WBEmojiIcon(w.emoji, size: 18),
                          const SizedBox(width: 6),
                          Text(w.label,
                              style: TextStyle(
                                  color: w.color,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700)),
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
                );
              }),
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

enum _Phase { pickWorld, generating, journeying, complete }

class _World {
  final String code;
  final String label;
  final String emoji;
  final String description;
  final Color color;
  final String beingType;
  const _World(this.code, this.label, this.emoji, this.description, this.color,
      this.beingType);
}

const List<_World> _worlds = [
  _World(
      'lower',
      'Untere Welt',
      '🌳',
      'Erde, Wurzeln, Krafttiere. Hier triffst du verkörperte Weisheit der Natur — Tiere, Pflanzen, Steine sprechen zu dir.',
      Color(0xFF6D4C41),
      'Ein Krafttier'),
  _World(
      'middle',
      'Mittlere Welt',
      '🌅',
      'Alltägliche Realität, Menschen, konkrete Lösungen. Hier suchst du Hilfe für hier-und-jetzt Fragen.',
      Color(0xFFFFB300),
      'Ein weiser Mensch oder Berater'),
  _World(
      'upper',
      'Obere Welt',
      '✨',
      'Himmel, Sterne, Spirit-Guides, Ahnen. Hier empfängst du transpersonelle Botschaften und kosmische Perspektiven.',
      Color(0xFF895AD9),
      'Ein Spirit-Guide oder Ahn'),
];

class _JourneyHistory {
  final String world;
  final String question;
  final String createdAt;
  const _JourneyHistory({
    required this.world,
    required this.question,
    required this.createdAt,
  });
  Map<String, dynamic> toJson() => {
        'world': world,
        'question': question,
        'createdAt': createdAt,
      };
  factory _JourneyHistory.fromJson(Map<String, dynamic> j) => _JourneyHistory(
        world: j['world'] as String? ?? 'lower',
        question: j['question'] as String? ?? '',
        createdAt: j['createdAt'] as String? ?? '',
      );
}

// ── PAINTER: Theta-Drum-Pulse (~4 Hz) ────────────────────────────────────────
class _DrumPulsePainter extends CustomPainter {
  final double t; // 0..1, pulsiert mit drumCtrl
  final Color color;
  _DrumPulsePainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.4);
    // 3 konzentrische Pulse-Ringe
    for (int i = 0; i < 3; i++) {
      final phase = ((t + i / 3.0) % 1.0);
      final r = 60 + phase * 200;
      final alpha = (1 - phase) * 0.15;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = color.withValues(alpha: alpha);
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(_DrumPulsePainter old) => old.t != t;
}

// ── PAINTER: Welt-Orbs ───────────────────────────────────────────────────────
