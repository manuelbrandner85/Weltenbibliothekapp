import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/practice_audio.dart';
import '../../../services/spirit_praxis.dart';
import '../../../widgets/spirit/atem_wegweiser.dart';
import '../../../widgets/spirit/stimmung_check.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_ambient.dart';

/// Atemmeister: calm breathing rhythms with a moving stone ball. Every
/// change of phase can vibrate, ring a bowl or be spoken.
class BreathmasterScreen extends StatefulWidget {
  const BreathmasterScreen({super.key, this.startMuster});

  /// Rhythm chosen at the start, by its place in the list (preview pictures
  /// and links). 4 is 4-7-8.
  final int? startMuster;

  /// Place of 4-7-8 in the list.
  static const muster478 = 4;

  @override
  State<BreathmasterScreen> createState() => _BreathmasterScreenState();
}

class _BreathmasterScreenState extends State<BreathmasterScreen>
    with SingleTickerProviderStateMixin {
  static const _cyan = Color(0xFF00E9BB);
  static const _bgDeep = Color(0xFF090705);

  final List<_BreathPattern> _patterns = const [
    _BreathPattern(
      'Gleichmäßig atmen',
      '5 ein, 5 aus',
      'Sechs Atemzüge in der Minute. Früher hieß die Übung hier Resonant '
          'Tuning. So nennt das Monroe Institute aber etwas anderes: einen '
          'Ton, den man beim Ausatmen summt.',
      [_BreathStep('Einatmen', 5), _BreathStep('Ausatmen', 5)],
      Color(0xFF00E9BB),
    ),
    _BreathPattern(
      'Langsam atmen',
      '6 ein, 6 aus',
      'Fünf Atemzüge in der Minute. In den USA wurde dieser Rhythmus unter '
          'dem Namen Coherent Breathing bekannt.',
      [_BreathStep('Einatmen', 6), _BreathStep('Ausatmen', 6)],
      Color(0xFF00D3ED),
    ),
    _BreathPattern(
      'Zur Ruhe kommen',
      '4 ein, 4 halten, 8 aus',
      'Das Ausatmen dauert doppelt so lang wie das Einatmen. Viele empfinden '
          'das als beruhigend.',
      [
        _BreathStep('Einatmen', 4),
        _BreathStep('Halten', 4),
        _BreathStep('Ausatmen', 8),
      ],
      Color(0xFFFFD700),
    ),
    _BreathPattern(
      'Tief und lang atmen',
      '7 ein, 4 halten, 8 aus',
      'Gut drei Atemzüge in der Minute, das ist etwas für Geübte. In eine '
          'Trance versetzt dich der Rhythmus nicht.',
      [
        _BreathStep('Einatmen', 7),
        _BreathStep('Halten', 4),
        _BreathStep('Ausatmen', 8),
      ],
      Color(0xFF8A2BE2),
    ),
    _BreathPattern(
      'Einschlafen mit 4-7-8',
      '4 ein, 7 halten, 8 aus',
      'Der Arzt Andrew Weil hat diesen Rhythmus bekannt gemacht. Durch die '
          'Nase einatmen, hörbar durch den Mund ausatmen, die Zungenspitze '
          'hinter den oberen Zähnen. Am Anfang reichen vier Runden.',
      [
        _BreathStep('Einatmen', 4),
        _BreathStep('Halten', 7),
        _BreathStep('Ausatmen', 8),
      ],
      Color(0xFF9FA8FF),
      startRunden: 4,
    ),
    _BreathPattern(
      'Viereck-Atem',
      '4 ein, 4 halten, 4 aus, 4 halten',
      'Vier gleich lange Teile, wie die Seiten eines Vierecks. Auf Englisch '
          'heißt das Box Breathing.',
      [
        _BreathStep('Einatmen', 4),
        _BreathStep('Halten', 4),
        _BreathStep('Ausatmen', 4),
        _BreathStep('Halten', 4),
      ],
      Color(0xFF7FD48A),
    ),
  ];

  /// When the practice ends: 0 is open, a number of rounds, or minutes.
  static const _endeWahl = [
    _Ende('Offen', 0, 0),
    _Ende('4 Runden', 4, 0),
    _Ende('8 Runden', 8, 0),
    _Ende('3 Min', 0, 3),
    _Ende('5 Min', 0, 5),
    _Ende('10 Min', 0, 10),
  ];

  late int _patternIdx =
      (widget.startMuster ?? 0).clamp(0, _patterns.length - 1);
  late int _ende = _patterns[_patternIdx].startRunden == 4 ? 1 : 0;
  bool _running = false;
  bool _paused = false;
  int _stepIdx = 0;
  int _stepRemaining = 0;
  int _cycleCount = 0;
  int _secondsDone = 0;
  Timer? _timer;
  late final AnimationController _scaleCtrl;
  final _audio = PracticeAudio();

  bool _vibration = true;
  bool _voice = false;
  bool _bowl = false;

  int? _vorher;
  int? _nachher;

  /// Shown after the end: rounds and seconds.
  _AtemErgebnis? _ergebnis;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scaleCtrl.dispose();
    _audio.dispose();
    super.dispose();
  }

  void _choose(int i) => setState(() {
        _patternIdx = i;
        if (_patterns[i].startRunden == 4 && _ende == 0) _ende = 1;
      });

  Future<void> _start() async {
    final vorher = await frageStimmung(context, vorher: true);
    if (!mounted) return;
    final pattern = _patterns[_patternIdx];
    setState(() {
      _vorher = vorher;
      _nachher = null;
      _ergebnis = null;
      _running = true;
      _paused = false;
      _stepIdx = 0;
      _cycleCount = 0;
      _secondsDone = 0;
      _stepRemaining = pattern.steps[0].seconds;
    });
    _audio.begin();
    _signal();
    _animateStep();
    _tickStart();
  }

  void _tickStart() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _paused) return;
      setState(() {
        _stepRemaining--;
        _secondsDone++;
      });
      final e = _endeWahl[_ende];
      if (e.minuten > 0 && _secondsDone >= e.minuten * 60) {
        _stop();
        return;
      }
      if (_stepRemaining <= 0) _advance();
    });
  }

  /// Vibration, bowl or voice at the start of a phase.
  void _signal() {
    final step = _patterns[_patternIdx].steps[_stepIdx];
    if (_vibration) {
      switch (step.label) {
        case 'Einatmen':
          HapticFeedback.mediumImpact();
        case 'Ausatmen':
          HapticFeedback.lightImpact();
        default:
          HapticFeedback.selectionClick();
      }
    }
    if (_bowl && step.label == 'Einatmen') {
      _audio.strike(WBSound.klangschale).ignore();
    }
    if (_voice) _audio.speak(step.label).ignore();
  }

  void _animateStep() {
    final pattern = _patterns[_patternIdx];
    final step = pattern.steps[_stepIdx];
    _scaleCtrl.duration = Duration(seconds: step.seconds);
    if (step.label == 'Einatmen') {
      _scaleCtrl.forward(from: 0);
    } else if (step.label == 'Ausatmen') {
      _scaleCtrl.reverse(from: 1);
    } else {
      // Holding after breathing in stays full, after breathing out empty.
      _scaleCtrl.value =
          _stepIdx > 0 && pattern.steps[_stepIdx - 1].label == 'Ausatmen'
              ? 0
              : 1;
    }
  }

  void _advance() {
    final pattern = _patterns[_patternIdx];
    final nextIdx = (_stepIdx + 1) % pattern.steps.length;
    final runden = _endeWahl[_ende].runden;
    if (nextIdx == 0 && runden > 0 && _cycleCount + 1 >= runden) {
      setState(() => _cycleCount++);
      _stop();
      return;
    }
    setState(() {
      if (nextIdx == 0) _cycleCount++;
      _stepIdx = nextIdx;
      _stepRemaining = pattern.steps[nextIdx].seconds;
    });
    _signal();
    _animateStep();
  }

  void _togglePause() {
    HapticFeedback.selectionClick();
    if (_paused) {
      setState(() => _paused = false);
      _audio.begin();
      // Go on where the ball stood.
      final step = _patterns[_patternIdx].steps[_stepIdx];
      if (step.label == 'Einatmen') _scaleCtrl.forward();
      if (step.label == 'Ausatmen') _scaleCtrl.reverse();
    } else {
      _scaleCtrl.stop();
      _audio.hush();
      setState(() => _paused = true);
    }
  }

  Future<void> _stop() async {
    _timer?.cancel();
    _timer = null;
    _scaleCtrl.stop();
    final runden = _cycleCount;
    final sekunden = _secondsDone;
    setState(() {
      _running = false;
      _paused = false;
    });
    if (sekunden < 5) {
      _audio.hush();
      return;
    }
    _audio.finish().ignore();
    setState(() => _ergebnis = _AtemErgebnis(runden, sekunden));
    final nachher = await frageStimmung(context, vorher: false);
    if (sekunden >= 30) {
      await SpiritPraxis.eintragen(
        werkzeug: 'Atemmeister',
        minuten: (sekunden / 60).round().clamp(1, 600),
        stimmungVorher: _vorher,
        stimmungNachher: nachher,
      );
    }
    if (mounted) setState(() => _nachher = nachher);
  }

  String _dauerText(int s) {
    final m = s ~/ 60, r = s % 60;
    return m > 0 ? '$m min $r s' : '$r s';
  }

  Widget _summaryStat(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 26,
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 14,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }

  Widget _schalter(String text, bool wert, ValueChanged<bool> neu) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(text,
            style: const TextStyle(color: Colors.white, fontSize: 15)),
        value: wert,
        onChanged: neu,
      );

  List<Widget> _ergebnisTeil(_BreathPattern pattern) {
    final e = _ergebnis!;
    final v = _vorher, n = _nachher;
    final ruhig = pattern.steps.last.seconds >= pattern.steps.first.seconds * 2;
    return [
      const SizedBox(height: 8),
      Text('Übung beendet: ${pattern.name}',
          style: const TextStyle(
              color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600)),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _summaryStat('${e.runden}', 'Runden', pattern.color),
          _summaryStat(_dauerText(e.sekunden), 'Dauer', pattern.color),
        ],
      ),
      if (v != null && n != null) ...[
        const SizedBox(height: 12),
        Text('Stimmung vorher: ${stimmungName(v)}. Jetzt: ${stimmungName(n)}.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
      ],
      const SizedBox(height: 16),
      SpiritForYou(
        meaning: ruhig
            ? 'Du hast ${e.runden} Runden lang länger aus- als eingeatmet. '
                'Viele werden dabei ruhiger und schläfriger.'
            : 'Du hast ${_dauerText(e.sekunden)} in einem festen Takt '
                'geatmet. Ein gleichmäßiger Atem gibt dem Kopf etwas, an dem '
                'er sich festhalten kann.',
        today: pattern.name.contains('4-7-8')
            ? 'Mach heute im Bett noch einmal vier Runden 4-7-8, mit dem '
                'Licht schon aus.'
            : 'Nimm dir heute vor einem Gespräch oder Termin eine Minute für '
                'diesen Rhythmus: ${pattern.subtitle}.',
        question: 'Wann am Tag würde dir dieser Atem am meisten helfen?',
        source: 'Atemmeister',
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: () => setState(() => _ergebnis = null),
        style: OutlinedButton.styleFrom(
            foregroundColor: _cyan, minimumSize: const Size(0, 48)),
        child: const Text('Zurück zur Auswahl'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pattern = _patterns[_patternIdx];
    final step = _running ? pattern.steps[_stepIdx] : null;
    final ende = _endeWahl[_ende];

    final ball = Center(
      child: AnimatedBuilder(
        animation: _scaleCtrl,
        builder: (_, __) {
          final scale = _running ? (0.55 + 0.45 * _scaleCtrl.value) : 0.7;
          return WBStoneBall(
            size: 240 * scale,
            color: pattern.color,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _paused ? 'Pause' : step?.label ?? 'Bereit',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      letterSpacing: 0,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  if (_running) ...[
                    const SizedBox(height: 4),
                    Text(
                      '$_stepRemaining',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bgDeep,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _bgDeep,
        elevation: 0,
        iconTheme: const IconThemeData(color: _cyan),
        title: const Text('Atemmeister',
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _running
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: ball),
                    Text(
                      ende.runden > 0
                          ? 'Runde ${_cycleCount + 1} von ${ende.runden}'
                          : ende.minuten > 0
                              ? 'Runde ${_cycleCount + 1} · noch '
                                  '${clockText((ende.minuten * 60 - _secondsDone).clamp(0, 3600))}'
                              : 'Runde ${_cycleCount + 1} · '
                                  '${clockText(_secondsDone)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _togglePause,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: pattern.color,
                              foregroundColor: _bgDeep,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            icon: Icon(_paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded),
                            label: Text(_paused ? 'Weiter' : 'Pause',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _stop,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white38),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text(
                              'Beenden',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : ListView(
                  children: [
                    if (_ergebnis != null)
                      ..._ergebnisTeil(pattern)
                    else ...[
                      const AtemWegweiser(aktuell: 'Atemmeister'),
                      const SizedBox(height: 16),
                      ball,
                      const SizedBox(height: 16),
                      Text(
                        'Rhythmus',
                        style: TextStyle(
                          color: _cyan.withValues(alpha: 0.8),
                          letterSpacing: 0,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...List.generate(_patterns.length, (i) {
                        final p = _patterns[i];
                        final isSel = i == _patternIdx;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Semantics(
                            selected: isSel,
                            button: true,
                            child: GestureDetector(
                              onTap: () => _choose(i),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: WBBoxDecoration(
                                  world: WBWorld.energie,
                                  color: isSel
                                      ? p.color.withValues(alpha: 0.15)
                                      : Colors.white.withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSel
                                        ? p.color
                                        : Colors.white.withValues(alpha: 0.10),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: p.color,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.name,
                                            style: TextStyle(
                                              color: isSel
                                                  ? p.color
                                                  : Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                          Text(
                                            isSel
                                                ? '${p.subtitle}\n${p.herkunft}'
                                                : p.subtitle,
                                            style: TextStyle(
                                              color: Colors.white
                                                  .withValues(alpha: 0.7),
                                              fontSize: 14,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      Text(
                        'Wie lange',
                        style: TextStyle(
                          color: _cyan.withValues(alpha: 0.8),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (var i = 0; i < _endeWahl.length; i++)
                            ChoiceChip(
                              label: Text(_endeWahl[i].name),
                              selected: _ende == i,
                              onSelected: (_) => setState(() => _ende = i),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _schalter('Sanft vibrieren bei jedem Wechsel', _vibration,
                          (v) => setState(() => _vibration = v)),
                      _schalter('Klangschale bei jedem Einatmen', _bowl,
                          (v) => setState(() => _bowl = v)),
                      _schalter('Stimme sagt „Einatmen“, „Halten“, „Ausatmen“',
                          _voice, (v) => setState(() => _voice = v)),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _start,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _cyan,
                          foregroundColor: _bgDeep,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: WBSlabShape(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Übung starten',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Wenn dir schwindlig wird, hör auf und atme normal '
                        'weiter. Bei Herz- oder Lungenkrankheiten und in der '
                        'Schwangerschaft frag vorher deine Ärztin oder deinen '
                        'Arzt.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _Ende {
  const _Ende(this.name, this.runden, this.minuten);
  final String name;
  final int runden;
  final int minuten;
}

class _BreathStep {
  final String label;
  final int seconds;
  const _BreathStep(this.label, this.seconds);
}

class _BreathPattern {
  final String name;
  final String subtitle;

  /// Shown for the chosen rhythm: what it is and where the name comes from.
  final String herkunft;
  final List<_BreathStep> steps;
  final Color color;

  /// Suggested number of rounds, 0 for open.
  final int startRunden;
  const _BreathPattern(
      this.name, this.subtitle, this.herkunft, this.steps, this.color,
      {this.startRunden = 0});
}

class _AtemErgebnis {
  const _AtemErgebnis(this.runden, this.sekunden);
  final int runden;
  final int sekunden;
}
