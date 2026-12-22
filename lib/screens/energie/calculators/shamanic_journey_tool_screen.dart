import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'dart:async';
import 'package:flutter/services.dart';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/services/spirit_store.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:weltenbibliothek/widgets/wb/wb_ambient.dart';
import 'package:weltenbibliothek/utils/wb_toast.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../data/krafttiere.dart';
import '../../../data/meditation_zeiten.dart';
import '../../../data/spirit_practice.dart';
import '../../../data/spirit_tables.dart';
import '../../../services/practice_audio.dart';
import '../../../services/reise_worte.dart';
import '../../../widgets/spirit/stimmung_check.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../utils/wb_error_text.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../../../widgets/wb_empty_text.dart';
import '../krafttiere_screen.dart';
import '../../../widgets/restriction_gate.dart';
// ─────────────────────────────────────────────────────────────────────────────
// ShamanicJourneyToolScreen – 3 Tabs
//   Tab 0: Neu        (Reise starten: Guide wählen, Intention, Timer, Journal)
//   Tab 1: Verlauf    (frühere Reisen + Krafttiere)
//   Tab 2: Leitfäden  (6 öffentliche Guides)
// ─────────────────────────────────────────────────────────────────────────────

const _kPrimary = Color(0xFF9E38FF); // Braun
const _kSecondary = Color(0xFFBB85FF); // Orange
// Legacy alias so inner widgets still compile unchanged:
const _kDeep = _kPrimary;
const _kDarkBg = Color(0xFF070608);
const _kCardBg = Color(0xFF110E13);
const _kBorder = Color(0xFF241E29);

final _db = Supabase.instance.client;

class ShamanicJourneyToolScreen extends StatefulWidget {
  const ShamanicJourneyToolScreen({super.key});

  @override
  State<ShamanicJourneyToolScreen> createState() =>
      _ShamanicJourneyToolScreenState();
}

class _ShamanicJourneyToolScreenState extends State<ShamanicJourneyToolScreen>
    with TickerProviderStateMixin {
  late final TabController _tabs;
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 5, vsync: this);
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _tabs.dispose();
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
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
              colors: [_kPrimary, Color(0xFF4E342E)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        title: const Text('Schamanische Reise',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: _kSecondary,
          labelColor: _kSecondary,
          unselectedLabelColor: Colors.white54,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.play_circle_outline), text: 'Neu'),
            Tab(icon: Icon(Icons.history), text: 'Verlauf'),
            Tab(icon: Icon(Icons.menu_book), text: 'Leitfäden'),
            Tab(icon: Icon(Icons.music_note), text: 'Drums'),
            Tab(icon: Icon(Icons.pets), text: 'Krafttiere'),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) => Stack(
          children: [
            const Positioned.fill(child: WBAppBarWall(world: WBWorld.energie)),
            Positioned(
              top: -80 + _bgCtrl.value * 50,
              right: -60,
              child: _CineOrb(
                color: _kPrimary,
                size: 280,
                opacity: 0.10 + _bgCtrl.value * 0.05,
              ),
            ),
            Positioned(
              bottom: -80,
              left: -60 + _bgCtrl.value * 30,
              child: const _CineOrb(
                color: _kSecondary,
                size: 240,
                opacity: 0.08,
              ),
            ),
            Positioned(
              top: 300 + _bgCtrl.value * 40,
              left: 60,
              child: _CineOrb(
                color: _kPrimary,
                size: 160,
                opacity: 0.04 + _bgCtrl.value * 0.03,
              ),
            ),
            child!,
          ],
        ),
        child: TabBarView(
          controller: _tabs,
          children: const [
            _NewJourneyTab(),
            _JourneyHistoryTab(),
            _GuidesTab(),
            _DrumLibraryTab(),
            const KrafttierListe(),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 0: Neu  (Phase 2.2b)
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, String> _kWorldLabels = {
  'lower_world': 'Unterwelt',
  'upper_world': 'Oberwelt',
  'middle_world': 'Mittlere Welt',
};

const Map<String, String> _kMethodLabels = {
  'drum': 'Trommel',
  'rattle': 'Rassel',
  'breath': 'Atem',
  'silence': 'Stille',
  'guided': 'Geführt',
};

class _NewJourneyTab extends StatefulWidget {
  const _NewJourneyTab();
  @override
  State<_NewJourneyTab> createState() => _NewJourneyTabState();
}

class _NewJourneyTabState extends State<_NewJourneyTab> {
  final _intentionCtrl = TextEditingController();
  String _world = 'lower_world';
  String _method = 'drum';
  int _duration = 20;

  @override
  void dispose() {
    _intentionCtrl.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final intention = _intentionCtrl.text.trim();
    if (intention.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Bitte schreib auf, was du dir von der Reise wünschst')));
      return;
    }
    final vorher = await frageStimmung(context, vorher: true);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _JourneyTimerScreen(
          intention: intention,
          world: _world,
          method: _method,
          duration: _duration,
          vorher: vorher,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              gradient: const LinearGradient(
                colors: [Color(0xFF795548), Color(0xFF4E2B1A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _kSecondary.withValues(alpha: 0.45)),
              boxShadow: [
                BoxShadow(
                  color: _kPrimary.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(children: [
              const Text('🥁', style: TextStyle(fontSize: 36)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Eine neue Reise beginnt',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text(
                        'Schreib deine Absicht auf, wähle Welt und Methode, dann geht es los.',
                        style: TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.4)),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Deine Absicht',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _intentionCtrl,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Was willst du in dieser Reise erfahren?',
              hintStyle: const TextStyle(color: Colors.white60),
              prefixIcon: const Icon(Icons.flag_outlined, color: _kDeep),
              filled: true,
              fillColor: const Color(0x66000000),
              border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _kBorder)),
              enabledBorder: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _kBorder)),
              focusedBorder: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _kDeep)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Welt',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _kWorldLabels.entries
                .map((e) => ChoiceChip(
                      label: Text(e.value),
                      selected: _world == e.key,
                      backgroundColor: _kCardBg,
                      selectedColor: _kDeep,
                      labelStyle: TextStyle(
                          color:
                              _world == e.key ? Colors.white : Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                      side: BorderSide(
                          color: _world == e.key ? _kDeep : _kBorder),
                      onSelected: (_) => setState(() => _world = e.key),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          const Text('Methode',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _kMethodLabels.entries
                .map((e) => ChoiceChip(
                      label: Text(e.value),
                      selected: _method == e.key,
                      backgroundColor: _kCardBg,
                      selectedColor: _kDeep,
                      labelStyle: TextStyle(
                          color:
                              _method == e.key ? Colors.white : Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                      side: BorderSide(
                          color: _method == e.key ? _kDeep : _kBorder),
                      onSelected: (_) => setState(() => _method = e.key),
                    ))
                .toList(),
          ),
          const SizedBox(height: 20),
          Row(children: [
            const Text('Dauer',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const Spacer(),
            Text('$_duration Min',
                style: const TextStyle(
                    color: _kDeep, fontSize: 14, fontWeight: FontWeight.w700)),
          ]),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: _kDeep,
              inactiveTrackColor: _kBorder,
              thumbColor: _kDeep,
              overlayColor: _kDeep.withValues(alpha: 0.2),
              valueIndicatorColor: _kDeep,
            ),
            child: Slider(
              value: _duration.toDouble(),
              min: 5,
              max: 45,
              divisions: 8,
              label: '$_duration Min',
              onChanged: (v) => setState(() => _duration = v.round()),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 54,
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _start,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Reise starten',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kDeep,
                foregroundColor: Colors.white,
                shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// Timer-Screen während der Reise
class _JourneyTimerScreen extends StatefulWidget {
  final String intention;
  final String world;
  final String method;
  final int duration;

  /// Steps of a guided journey, spread over the time.
  final List<String> schritte;

  /// Mood before the journey, for "Deine Praxis".
  final int? vorher;
  const _JourneyTimerScreen({
    required this.intention,
    required this.world,
    required this.method,
    required this.duration,
    this.schritte = const [],
    this.vorher,
  });
  @override
  State<_JourneyTimerScreen> createState() => _JourneyTimerScreenState();
}

class _JourneyTimerScreenState extends State<_JourneyTimerScreen> {
  late final PracticeClock _clock =
      PracticeClock(Duration(minutes: widget.duration));
  final DateTime _startedAt = DateTime.now();
  final PracticeAudio _audio = PracticeAudio();
  Timer? _ticker;
  WBSound _sound = WBSound.trommel;
  bool _calling = false;
  bool _done = false;

  /// Seconds of each guided step.
  late final List<int> _zeiten =
      meditationsSchrittZeiten(widget.duration * 60, widget.schritte.length);
  int _schritt = 0;

  /// "lower_world" in the saved journeys, "lower" in the texts.
  String get _worldKey => widget.world.split('_').first;

  Future<void> _play(WBSound sound) async {
    setState(() => _sound = sound);
    final drum = sound == WBSound.trommel;
    final bpm = _calling ? returnBpm : journeyBpm[_worldKey]!;
    final ok = await _audio.loop(
      sound,
      volume: 0.8,
      speed: drum ? bpm / WBAmbient.drumBpm : 1,
    );
    if (!ok && mounted) {
      WBToast.error(context, 'Der Klang braucht beim ersten Mal Internet.');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _play(_sound);
    });
    _audio.begin();
    _clock.start();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
  }

  void _tick() {
    final left = _clock.secondsLeft();
    if (left == 0) {
      _end();
      return;
    }
    if (left <= 60 && !_calling) {
      _calling = true;
      if (_sound == WBSound.trommel) _play(_sound);
    }
    if (widget.schritte.isNotEmpty) {
      final nr = schrittBei(_zeiten, _clock.elapsed());
      if (nr != _schritt) HapticFeedback.selectionClick();
      _schritt = nr;
    }
    setState(() {});
  }

  void _end() {
    if (_done) return;
    _ticker?.cancel();
    _audio.finish().ignore();
    setState(() {
      _clock.pause();
      _done = true;
    });
    praxisAbschliessen(context,
            werkzeug: 'Trommel-Timer',
            sekunden: _clock.elapsed(),
            vorher: widget.vorher)
        .ignore();
  }

  Future<void> _openJournal() async {
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => _JourneyJournalScreen(
          intention: widget.intention,
          world: widget.world,
          method: widget.method,
          actualDuration: (_clock.elapsed() / 60).round().clamp(1, 999),
          startedAt: _startedAt,
          completed: _clock.secondsLeft() == 0,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _audio.dispose();
    super.dispose();
  }

  List<Widget> _runningPart() => [
        Center(
          child: SizedBox(
            height: 220,
            width: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 220,
                  height: 220,
                  child: CircularProgressIndicator(
                    value: _clock.progress(),
                    strokeWidth: 8,
                    backgroundColor: _kBorder,
                    color: _kDeep,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(clockText(_clock.secondsLeft()),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 44,
                                fontWeight: FontWeight.w300,
                                letterSpacing: 0)),
                        const SizedBox(height: 6),
                        Text(
                            '${_kWorldLabels[widget.world]} • '
                            '${_kMethodLabels[widget.method]}',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.schritte.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Schritt ${_schritt + 1} von ${widget.schritte.length}',
              style: const TextStyle(color: _kDeep, fontSize: 14)),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            child: Text(widget.schritte[_schritt],
                style: const TextStyle(
                    color: Colors.white, fontSize: 17, height: 1.5)),
          ),
        ],
        const SizedBox(height: 24),
        const Text(
          'In der letzten Minute ruft dich die Trommel schneller zurück. Am '
          'Ende klingt ein Gong, auch wenn der Bildschirm dunkel wird.',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 16),
        WBSoundPicker(
          world: WBWorld.energie,
          selected: _sound,
          onSelected: _play,
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _end,
          icon: const Icon(Icons.stop_circle_outlined),
          label: const Text('Reise beenden'),
          style: OutlinedButton.styleFrom(
            foregroundColor: _kSecondary,
            side: const BorderSide(color: _kDeep),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ];

  List<Widget> _donePart() {
    final words =
        reiseWorte(journeyWords[_worldKey]!, frage: widget.intention);
    return [
      const Text(
        'Du bist zurück. Atme tief und beweg deine Finger und Zehen.',
        style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
      ),
      const SizedBox(height: 16),
      SpiritForYou(meaning: words.meaning, today: words.today),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _openJournal,
        child: const Text('Reise aufschreiben'),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Schließen, ohne zu schreiben'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _kCardBg,
        title: Text(_done ? 'Reise beendet' : 'Reise läuft',
            style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: _kCardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _kDeep.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Deine Absicht',
                    style: TextStyle(
                        color: _kDeep,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0)),
                const SizedBox(height: 6),
                PlainText(widget.intention,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 16, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ...(_done ? _donePart() : _runningPart()),
        ],
      ),
    );
  }
}

/// After writing the journey down: the own words read back, and a power
/// animal from the lexicon that was met can join the own collection.
class _ReiseRueckblick extends StatefulWidget {
  const _ReiseRueckblick({
    required this.world,
    required this.intention,
    required this.beings,
    required this.message,
    required this.experience,
    required this.integration,
  });

  final String world;
  final String intention;
  final List<String> beings;
  final String? message;
  final String? experience;
  final String integration;

  @override
  State<_ReiseRueckblick> createState() => _ReiseRueckblickState();
}

class _ReiseRueckblickState extends State<_ReiseRueckblick> {
  Set<String> _sammlung = {};
  bool _geladen = false;

  List<Krafttier> get _tiere => krafttiereIn(widget.beings.join(', '));

  @override
  void initState() {
    super.initState();
    _lade();
  }

  Future<void> _lade() async {
    try {
      final rows = await SpiritStore.of('shamanic_power_animals').rows();
      if (!mounted) return;
      setState(() {
        _sammlung = {
          for (final r in rows) '${r['animal'] ?? ''}'.trim().toLowerCase()
        };
        _geladen = true;
      });
    } catch (e) {
      debugPrint('Krafttiere nicht geladen: $e');
      if (mounted) setState(() => _geladen = true);
    }
  }

  Future<void> _aufnehmen(Krafttier k) async {
    final melden = ScaffoldMessenger.of(context);
    try {
      await SpiritStore.of('shamanic_power_animals').insert({
        'animal': k.name,
        'qualities': k.eigenschaften,
        'message': widget.message,
        'gifts': null,
        'is_active': _sammlung.isEmpty,
        'updated_at': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      setState(() => _sammlung = {..._sammlung, k.name.toLowerCase()});
      melden.showSnackBar(SnackBar(
          content: Text('${k.name} steht jetzt bei deinen Krafttieren.')));
    } catch (e) {
      melden.showSnackBar(const SnackBar(
          content: Text('Das Krafttier ließ sich gerade nicht speichern. '
              'Versuch es noch einmal.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final basis = journeyWords[widget.world] ?? journeyWords['lower']!;
    final tiere = _tiere;
    final words = reiseWorte(
      basis,
      frage: widget.intention,
      tier: tiere.isEmpty ? '' : tiere.first.name,
      notiz: widget.message ?? widget.experience ?? '',
    );
    const head = TextStyle(
        color: _kSecondary, fontSize: 14, fontWeight: FontWeight.w700);
    const body = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _kCardBg,
        title: const Text('Deine Reise', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Deine Absicht', style: head),
          const SizedBox(height: 4),
          PlainText(widget.intention, style: body),
          if (widget.message != null) ...[
            const SizedBox(height: 14),
            const Text('Deine Botschaft', style: head),
            const SizedBox(height: 4),
            PlainText('„${widget.message}“', style: body),
          ],
          if (widget.integration.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Was du mitnimmst', style: head),
            const SizedBox(height: 4),
            PlainText('„${widget.integration}“', style: body),
          ],
          const SizedBox(height: 16),
          SpiritForYou(
            meaning: words.meaning,
            today: widget.integration.isNotEmpty
                ? 'Du wolltest mitnehmen: „${widget.integration}“. Mach heute '
                    'einen ersten kleinen Schritt dahin und hak ihn abends ab.'
                : words.today,
            question: words.question,
            source: 'Trommel-Reise',
          ),
          if (_geladen)
            for (final k in tiere)
              if (!_sammlung.contains(k.name.toLowerCase()))
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: OutlinedButton.icon(
                    onPressed: () => _aufnehmen(k),
                    icon: const Icon(Icons.pets_outlined),
                    label: Text('${k.name} zu meinen Krafttieren'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _kSecondary,
                      side: const BorderSide(color: _kDeep),
                      minimumSize: const Size(0, 48),
                    ),
                  ),
                ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fertig'),
          ),
        ],
      ),
    );
  }
}

// Journal-Screen nach der Reise
class _JourneyJournalScreen extends StatefulWidget {
  final String intention;
  final String world;
  final String method;
  final int actualDuration;
  final DateTime startedAt;
  final bool completed;
  const _JourneyJournalScreen({
    required this.intention,
    required this.world,
    required this.method,
    required this.actualDuration,
    required this.startedAt,
    required this.completed,
  });
  @override
  State<_JourneyJournalScreen> createState() => _JourneyJournalScreenState();
}

class _JourneyJournalScreenState extends State<_JourneyJournalScreen> {
  final _expCtrl = TextEditingController();
  final _beingsCtrl = TextEditingController();
  final _symbolsCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _integrationCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _expCtrl.dispose();
    _beingsCtrl.dispose();
    _symbolsCtrl.dispose();
    _messageCtrl.dispose();
    _integrationCtrl.dispose();
    super.dispose();
  }

  Future<void> _tierWaehlen() async {
    final tier = await waehleKrafttier(context);
    if (tier == null || !mounted) return;
    final bisher = _beingsCtrl.text.trim();
    setState(() => _beingsCtrl.text =
        bisher.isEmpty ? tier.name : '$bisher, ${tier.name}');
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final beings = _beingsCtrl.text
          .split(RegExp(r'[,\n]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final symbols = _symbolsCtrl.text
          .split(RegExp(r'[,\n]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final message =
          _messageCtrl.text.trim().isEmpty ? null : _messageCtrl.text.trim();
      final experience =
          _expCtrl.text.trim().isEmpty ? null : _expCtrl.text.trim();
      final integration = _integrationCtrl.text.trim();
      await SpiritStore.of('shamanic_journeys').insert({
        'world': widget.world,
        'intention': widget.intention,
        'method': widget.method,
        'duration_minutes': widget.actualDuration,
        'experience':
            _expCtrl.text.trim().isEmpty ? null : _expCtrl.text.trim(),
        'encountered_beings': beings,
        'symbols_received': symbols,
        'message':
            _messageCtrl.text.trim().isEmpty ? null : _messageCtrl.text.trim(),
        'integration': _integrationCtrl.text.trim().isEmpty
            ? null
            : _integrationCtrl.text.trim(),
        'journeyed_at': widget.startedAt.toUtc().toIso8601String(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Reise gespeichert')));
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(
          builder: (_) => _ReiseRueckblick(
            world: widget.world.split('_').first,
            intention: widget.intention,
            beings: beings,
            message: message,
            experience: experience,
            integration: integration,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _kDarkBg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _kCardBg,
        title:
            const Text('Reise-Journal', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: _kCardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _kDeep.withValues(alpha: 0.3))),
            child: Row(children: [
              Icon(
                widget.completed ? Icons.check_circle : Icons.stop_circle,
                color: _kDeep,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                    widget.completed
                        ? 'Reise vollständig (${widget.actualDuration} Min) – schreibe auf, solange alles frisch ist.'
                        : 'Reise beendet (${widget.actualDuration} Min). Notiere, was du erlebt hast.',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.4)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          _field(
              _expCtrl, 'Was hast du erlebt?', Icons.auto_stories_outlined, 5),
          const SizedBox(height: 12),
          _field(_beingsCtrl, 'Begegnete Wesen (kommagetrennt)',
              Icons.pets_outlined, 1),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _tierWaehlen,
              child: const Text('Tier aus dem Lexikon wählen'),
            ),
          ),
          const SizedBox(height: 12),
          _field(_symbolsCtrl, 'Empfangene Symbole (kommagetrennt)',
              Icons.star_border, 1),
          const SizedBox(height: 12),
          _field(
              _messageCtrl, 'Antwort / Botschaft', Icons.message_outlined, 3),
          const SizedBox(height: 12),
          _field(_integrationCtrl, 'Integration: was nimmst du mit?',
              Icons.integration_instructions_outlined, 3),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_outlined),
              label: const Text('Reise speichern',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _kDeep,
                foregroundColor: Colors.white,
                shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _field(
      TextEditingController c, String label, IconData icon, int maxLines) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: _kDeep),
        filled: true,
        fillColor: const Color(0x66000000),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        enabledBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kDeep)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 1: Verlauf  (Phase 2.2c) – Sub-Tabs: Reisen + Krafttiere
// ─────────────────────────────────────────────────────────────────────────────

class _JourneyHistoryTab extends StatefulWidget {
  const _JourneyHistoryTab();
  @override
  State<_JourneyHistoryTab> createState() => _JourneyHistoryTabState();
}

class _JourneyHistoryTabState extends State<_JourneyHistoryTab>
    with SingleTickerProviderStateMixin {
  late final TabController _sub;
  @override
  void initState() {
    super.initState();
    _sub = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _sub.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: _kCardBg,
          child: TabBar(
            controller: _sub,
            indicatorColor: _kDeep,
            labelColor: _kDeep,
            unselectedLabelColor: Colors.white54,
            tabs: const [
              Tab(text: 'Reisen'),
              Tab(text: 'Krafttiere'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _sub,
            children: const [
              _JourneysSubTab(),
              _PowerAnimalsSubTab(),
            ],
          ),
        ),
      ],
    );
  }
}

class _JourneysSubTab extends StatefulWidget {
  const _JourneysSubTab();
  @override
  State<_JourneysSubTab> createState() => _JourneysSubTabState();
}

class _JourneysSubTabState extends State<_JourneysSubTab> {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await SpiritStore.of('shamanic_journeys').rows();
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = wbErrorText(e);
      });
    }
  }

  Future<void> _delete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        backgroundColor: _kCardBg,
        title:
            const Text('Reise löschen?', style: TextStyle(color: Colors.white)),
        content: const Text('Dieser Eintrag wird unwiderruflich gelöscht.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Abbrechen',
                  style: TextStyle(color: Colors.white54))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Löschen', style: TextStyle(color: _kDeep))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await SpiritStore.of('shamanic_journeys').delete(id);
      if (!mounted) return;
      setState(() => _rows.removeWhere((r) => r['id'] == id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')));
    }
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return iso;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.day)}.${two(dt.month)}.${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const WBLoading(world: WBWorld.energie);
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_error!, style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 12),
            TextButton(
                onPressed: _load,
                child: const Text('Erneut versuchen',
                    style: TextStyle(color: _kDeep))),
          ]),
        ),
      );
    }
    if (_rows.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.nightlight_round, color: _kDeep, size: 48),
            SizedBox(height: 12),
            WBEmptyText(
                'Noch keine Reisen dokumentiert.\nStarte deine erste im Neu-Tab.',
                style: TextStyle(color: Colors.white54),
                textAlign: TextAlign.center),
          ]),
        ),
      );
    }
    return RefreshIndicator(
      color: _kDeep,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _rows.length,
        itemBuilder: (_, i) {
          final r = _rows[i];
          final beings =
              List<String>.from((r['encountered_beings'] as List?) ?? const []);
          final symbols =
              List<String>.from((r['symbols_received'] as List?) ?? const []);
          return Card(
            color: _kCardBg,
            margin: const EdgeInsets.only(bottom: 10),
            shape: WBSlabShape(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: _kDeep.withValues(alpha: 0.3))),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.nightlight_round, color: _kDeep),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r['intention'] as String? ?? '—',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(
                              '${_kWorldLabels[r['world']] ?? r['world']}  •  ${_kMethodLabels[r['method']] ?? r['method']}  •  ${r['duration_minutes']} Min  •  ${_formatDate(r['journeyed_at'] as String)}',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 14)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Löschen',
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.white60, size: 20),
                      onPressed: () => _delete(r['id'] as String),
                    ),
                  ]),
                  if ((r['experience'] as String?)?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 10),
                    Text(r['experience'] as String,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.4)),
                  ],
                  if (beings.isNotEmpty || symbols.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ...beings.map((b) => _chip('🐾 $b')),
                        ...symbols.map((s) => _chip('✨ $s')),
                      ],
                    ),
                  ],
                  if ((r['message'] as String?)?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: WBBoxDecoration(
                          world: WBWorld.energie,
                          color: _kDeep.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: _kDeep.withValues(alpha: 0.3))),
                      child: Row(children: [
                        const Icon(Icons.format_quote, color: _kDeep, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(r['message'] as String,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic)),
                        ),
                      ]),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: _kBorder,
            borderRadius: BorderRadius.circular(10)),
        child: Text(text,
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
      );
}

class _PowerAnimalsSubTab extends StatefulWidget {
  const _PowerAnimalsSubTab();
  @override
  State<_PowerAnimalsSubTab> createState() => _PowerAnimalsSubTabState();
}

class _PowerAnimalsSubTabState extends State<_PowerAnimalsSubTab> {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await SpiritStore.of('shamanic_power_animals').rows();
      if (!mounted) return;
      setState(() {
        _rows = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = wbErrorText(e);
      });
    }
  }

  Future<void> _openEditor({Map<String, dynamic>? existing}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PowerAnimalEditorSheet(existing: existing),
    );
    if (saved == true) _load();
  }

  Future<void> _delete(String id) async {
    try {
      await SpiritStore.of('shamanic_power_animals').delete(id);
      if (!mounted) return;
      setState(() => _rows.removeWhere((r) => r['id'] == id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _kDeep,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Krafttier'),
        onPressed: () => _openEditor(),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const WBLoading(world: WBWorld.energie);
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_error!, style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 12),
            TextButton(
                onPressed: _load,
                child: const Text('Erneut versuchen',
                    style: TextStyle(color: _kDeep))),
          ]),
        ),
      );
    }
    if (_rows.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.pets, color: _kDeep, size: 48),
            SizedBox(height: 12),
            WBEmptyText(
                'Noch keine Krafttiere eingetragen.\nFüge dein erstes Krafttier hinzu.',
                style: TextStyle(color: Colors.white54),
                textAlign: TextAlign.center),
          ]),
        ),
      );
    }
    return RefreshIndicator(
      color: _kDeep,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: _rows.length,
        itemBuilder: (_, i) {
          final r = _rows[i];
          final qualities =
              List<String>.from((r['qualities'] as List?) ?? const []);
          final active = r['is_active'] as bool? ?? true;
          return Card(
            color: _kCardBg,
            margin: const EdgeInsets.only(bottom: 10),
            shape: WBSlabShape(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                    color: active ? _kDeep.withValues(alpha: 0.4) : _kBorder)),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _openEditor(existing: r),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: active ? _kDeep : Colors.white24,
                        child: const Text('🐾', style: TextStyle(fontSize: 20)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r['animal'] as String? ?? '—',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                            if (!active)
                              const Text('(nicht mehr aktiv)',
                                  style: TextStyle(
                                      color: Colors.white60, fontSize: 14)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Löschen',
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.white60, size: 20),
                        onPressed: () => _delete(r['id'] as String),
                      ),
                    ]),
                    if (qualities.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: qualities
                            .map((q) => Chip(
                                  label: Text(q,
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 14)),
                                  backgroundColor: _kBorder,
                                ))
                            .toList(),
                      ),
                    ],
                    if ((r['message'] as String?)?.isNotEmpty ?? false) ...[
                      const SizedBox(height: 10),
                      Text(r['message'] as String,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14)),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PowerAnimalEditorSheet extends StatefulWidget {
  final Map<String, dynamic>? existing;
  const _PowerAnimalEditorSheet({this.existing});
  @override
  State<_PowerAnimalEditorSheet> createState() =>
      _PowerAnimalEditorSheetState();
}

class _PowerAnimalEditorSheetState extends State<_PowerAnimalEditorSheet> {
  final _animalCtrl = TextEditingController();
  final _qualitiesCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  final _giftsCtrl = TextEditingController();
  bool _active = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _animalCtrl.text = e['animal'] as String? ?? '';
      _qualitiesCtrl.text =
          List<String>.from((e['qualities'] as List?) ?? const []).join(', ');
      _messageCtrl.text = e['message'] as String? ?? '';
      _giftsCtrl.text = e['gifts'] as String? ?? '';
      _active = e['is_active'] as bool? ?? true;
    }
  }

  @override
  void dispose() {
    _animalCtrl.dispose();
    _qualitiesCtrl.dispose();
    _messageCtrl.dispose();
    _giftsCtrl.dispose();
    super.dispose();
  }

  Future<void> _waehlen() async {
    final tier = await waehleKrafttier(context);
    if (tier == null || !mounted) return;
    setState(() {
      _animalCtrl.text = tier.name;
      if (_qualitiesCtrl.text.trim().isEmpty) {
        _qualitiesCtrl.text = tier.eigenschaften.join(', ');
      }
    });
  }

  Future<void> _save() async {
    final animal = _animalCtrl.text.trim();
    if (animal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Name des Krafttiers fehlt')));
      return;
    }
    setState(() => _saving = true);
    try {
      final qualities = _qualitiesCtrl.text
          .split(RegExp(r'[,\n]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final payload = {
        'animal': animal,
        'qualities': qualities,
        'message':
            _messageCtrl.text.trim().isEmpty ? null : _messageCtrl.text.trim(),
        'gifts': _giftsCtrl.text.trim().isEmpty ? null : _giftsCtrl.text.trim(),
        'is_active': _active,
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (widget.existing == null) {
        await SpiritStore.of('shamanic_power_animals').insert({
          ...payload,
        });
      } else {
        await SpiritStore.of('shamanic_power_animals')
            .update(widget.existing!['id'] as String, payload);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Etwas ist schiefgelaufen. Bitte erneut versuchen.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollCtrl) => Container(
          decoration: const WBBoxDecoration(
            world: WBWorld.energie,
            color: _kDarkBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(children: [
                const Icon(Icons.pets, color: _kDeep),
                const SizedBox(width: 8),
                Text(
                    widget.existing == null
                        ? 'Neues Krafttier'
                        : 'Krafttier bearbeiten',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const Spacer(),
                IconButton(
                  tooltip: 'Schließen',
                  icon: const Icon(Icons.close, color: Colors.white54),
                  onPressed: () => Navigator.pop(context, false),
                ),
              ]),
            ),
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  _field(_animalCtrl, 'Krafttier*', Icons.pets_outlined),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: _waehlen,
                      child: Text('Aus ${krafttiere.length} Tieren wählen'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _field(_qualitiesCtrl, 'Qualitäten (kommagetrennt)',
                      Icons.auto_awesome,
                      maxLines: 2),
                  const SizedBox(height: 12),
                  _field(_messageCtrl, 'Botschaft', Icons.message_outlined,
                      maxLines: 3),
                  const SizedBox(height: 12),
                  _field(_giftsCtrl, 'Gaben / Werkzeuge',
                      Icons.card_giftcard_outlined,
                      maxLines: 2),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: _kDeep,
                    title: const Text('Aktiver Begleiter',
                        style: TextStyle(color: Colors.white)),
                    subtitle: const Text('Noch in meinem Leben präsent',
                        style: TextStyle(color: Colors.white54, fontSize: 14)),
                    value: _active,
                    onChanged: (v) => setState(() => _active = v),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.save_outlined),
                      label: Text(widget.existing == null
                          ? 'Speichern'
                          : 'Aktualisieren'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kDeep,
                        foregroundColor: Colors.white,
                        shape: WBSlabShape(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {int maxLines = 1}) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: _kDeep),
        filled: true,
        fillColor: const Color(0x66000000),
        border: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        enabledBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kBorder)),
        focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _kDeep)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 2: Leitfäden  (Phase 2.2d)
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, String> _kGuideWorldLabels = {
  'lower': 'Unterwelt',
  'upper': 'Oberwelt',
  'middle': 'Mittlere Welt',
  'any': 'Alle Welten',
};

class _GuidesTab extends StatefulWidget {
  const _GuidesTab();
  @override
  State<_GuidesTab> createState() => _GuidesTabState();
}

class _GuidesTabState extends State<_GuidesTab> {
  List<Map<String, dynamic>> _rows = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await loadSpiritTable(
      'shamanic_journey_guides',
      () async => await _db
          .from('shamanic_journey_guides')
          .select()
          .order('sort_order', ascending: true),
    );
    if (!mounted) return;
    setState(() {
      _rows = rows;
      _loading = false;
    });
  }

  void _openDetail(Map<String, dynamic> g) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _GuideDetailSheet(guide: g),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const WBLoading(world: WBWorld.energie);
    }
    return RefreshIndicator(
      color: _kDeep,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
        itemCount: _rows.length,
        itemBuilder: (_, i) {
          final g = _rows[i];
          final steps = (g['steps'] as List?)?.length ?? 0;
          return Card(
            color: _kCardBg,
            margin: const EdgeInsets.only(bottom: 10),
            shape: WBSlabShape(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: _kDeep.withValues(alpha: 0.3))),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _openDetail(g),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text(g['emoji'] as String? ?? '🥁',
                          style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(g['title'] as String? ?? '—',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: WBBoxDecoration(
                                    world: WBWorld.energie,
                                    color: _kDeep.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10)),
                                child: Text(
                                    _kGuideWorldLabels[g['world']] ??
                                        g['world'],
                                    style: const TextStyle(
                                        color: _kDeep,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.schedule,
                                  color: Colors.white38, size: 12),
                              const SizedBox(width: 3),
                              Text('${g['duration_minutes']} Min',
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 14)),
                              const SizedBox(width: 10),
                              const Icon(Icons.format_list_numbered,
                                  color: Colors.white38, size: 12),
                              const SizedBox(width: 3),
                              Text('$steps Schritte',
                                  style: const TextStyle(
                                      color: Colors.white54, fontSize: 14)),
                            ]),
                          ],
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Text(g['description'] as String? ?? '',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14, height: 1.4)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Starts the journey of a guide: your own intention, then the drum with
/// the steps of the guide on the screen.
Future<void> _starteGefuehrteReise(
    NavigatorState nav, Map<String, dynamic> guide) async {
  final beispiele =
      List<String>.from((guide['sample_intentions'] as List?) ?? const []);
  final titel = guide['title'] as String? ?? 'Trommelreise';
  final welt = switch (guide['world']) {
    'lower' => 'lower_world',
    'upper' => 'upper_world',
    _ => 'middle_world',
  };
  final minuten = switch (guide['duration_minutes']) {
    final int m => m.clamp(5, 60),
    final num m => m.round().clamp(5, 60),
    _ => 20,
  };
  final schritte = List<String>.from((guide['steps'] as List?) ?? const []);
  nav.pop();
  final ctrl =
      TextEditingController(text: beispiele.isEmpty ? '' : beispiele.first);
  final absicht = await showDialog<String>(
    context: nav.context,
    builder: (c) => WBAlertDialog(
      title: Text(titel),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        maxLines: 3,
        decoration: const InputDecoration(
            labelText: 'Was wünschst du dir von der Reise?'),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
        FilledButton(
            onPressed: () => Navigator.pop(c, ctrl.text.trim()),
            child: const Text('Weiter')),
      ],
    ),
  );
  ctrl.dispose();
  if (absicht == null || absicht.isEmpty || !nav.mounted) return;
  final vorher = await frageStimmung(nav.context, vorher: true);
  if (!nav.mounted) return;
  await nav.push(MaterialPageRoute<void>(
    builder: (_) => _JourneyTimerScreen(
      intention: absicht,
      world: welt,
      method: 'drum',
      duration: minuten,
      schritte: schritte,
      vorher: vorher,
    ),
  ));
}

class _GuideDetailSheet extends StatelessWidget {
  final Map<String, dynamic> guide;
  const _GuideDetailSheet({required this.guide});

  @override
  Widget build(BuildContext context) {
    final steps = List<String>.from((guide['steps'] as List?) ?? const []);
    final intentions =
        List<String>.from((guide['sample_intentions'] as List?) ?? const []);
    final preparation = guide['preparation'] as String?;
    final safety = guide['safety_notes'] as String?;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Container(
        decoration: const WBBoxDecoration(
          world: WBWorld.energie,
          color: _kDarkBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(children: [
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 40,
            height: 4,
            decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(children: [
              Text(guide['emoji'] as String? ?? '🥁',
                  style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(guide['title'] as String? ?? '—',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Text(
                        '${_kGuideWorldLabels[guide['world']] ?? guide['world']}  •  ${guide['duration_minutes']} Minuten',
                        style: const TextStyle(
                            color: _kDeep,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Schließen',
                icon: const Icon(Icons.close, color: Colors.white54),
                onPressed: () => Navigator.pop(context),
              ),
            ]),
          ),
          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                Text(guide['description'] as String? ?? '',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.5)),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () =>
                      _starteGefuehrteReise(Navigator.of(context), guide),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Diese Reise starten'),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48)),
                ),
                if (intentions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Beispiel-Intentionen',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...intentions.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.arrow_right,
                                color: _kDeep, size: 18),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(t,
                                  style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                      fontStyle: FontStyle.italic)),
                            ),
                          ],
                        ),
                      )),
                ],
                if (preparation != null && preparation.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _infoBox('Vorbereitung', preparation,
                      Icons.checklist_outlined, _kDeep),
                ],
                if (safety != null && safety.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _infoBox('Sicherheit', safety, Icons.shield_outlined,
                      const Color(0xFFFFAB40)),
                ],
                if (steps.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text('Ablauf',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  for (int i = 0; i < steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            decoration:
                                const WBCoinDecoration(Color(0xFF8552CB)),
                            alignment: Alignment.center,
                            child: Text('${i + 1}',
                                style: const TextStyle(
                                    color: WBCoinDecoration.ink,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(steps[i],
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      height: 1.5)),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ]),
      ),
    );
  }

  Widget _infoBox(String title, String body, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0)),
              const SizedBox(height: 4),
              Text(body,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 14, height: 1.4)),
            ],
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Cinema Orb – ambient background glow element
// ─────────────────────────────────────────────────────────────────────────────

class _CineOrb extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;
  const _CineOrb({
    required this.color,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: WBBoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ]),
        ),
      );
}

// ═══════════════════════════════════════════════════════════
// 🥁 DRUM-BIBLIOTHEK · 5 BPM-Beats für Trommel-Reisen
// ═══════════════════════════════════════════════════════════
// dart2js-Bug-Workaround: Named Records kompilieren nicht zuverlaessig.
class _DrumBeat {
  final String name;
  final int bpm;
  final String use;
  const _DrumBeat({required this.name, required this.bpm, required this.use});
}

class _DrumLibraryTab extends StatefulWidget {
  const _DrumLibraryTab();

  @override
  State<_DrumLibraryTab> createState() => _DrumLibraryTabState();
}

class _DrumLibraryTabState extends State<_DrumLibraryTab> {
  final WBAmbient _ambient = WBAmbient();
  int? _playing;

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  Future<void> _toggle(int bpm) async {
    final on = _playing != bpm;
    setState(() => _playing = on ? bpm : null);
    final ok = await _ambient.play(
      on ? WBSound.trommel : WBSound.stille,
      volume: 0.8,
      speed: bpm / WBAmbient.drumBpm,
    );
    if (!ok && mounted) {
      setState(() => _playing = null);
      WBToast.error(context, 'Der Klang braucht beim ersten Mal Internet.');
    }
  }

  static final List<_DrumBeat> _drums = const [
    _DrumBeat(
        name: 'Langsam',
        bpm: 180,
        use: 'Für die untere Welt und das Krafttier.'),
    _DrumBeat(
        name: 'Klassisch',
        bpm: 210,
        use: 'Für die mittlere Welt und Heilarbeit.'),
    _DrumBeat(
        name: 'Lebhaft', bpm: 240, use: 'Für die obere Welt und klare Sicht.'),
    _DrumBeat(name: 'Schnell', bpm: 270, use: 'Zum Bewegen und Tanzen.'),
    _DrumBeat(
        name: 'Sehr schnell',
        bpm: 300,
        use: 'Für tiefe Reisen und den Rückruf.'),
  ];

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Für Trommelreisen sind 180 bis 300 Schläge pro Minute üblich. '
            'Tippe auf ein Tempo, um es zu hören.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 8),
          for (final d in _drums)
            ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => _toggle(d.bpm),
              title: Text(
                d.name,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              subtitle: Text(
                '${d.bpm} Schläge pro Minute. ${d.use}',
                style: const TextStyle(color: Colors.white60, fontSize: 14),
              ),
              trailing: Icon(
                _playing == d.bpm
                    ? Icons.stop_rounded
                    : Icons.play_arrow_rounded,
                color: context.wb.palette(WBWorld.energie).primary,
              ),
            ),
        ],
      );
}
