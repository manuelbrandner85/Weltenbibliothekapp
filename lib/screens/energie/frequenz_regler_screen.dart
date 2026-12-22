import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../services/spirit_praxis.dart';
import '../../services/tone_wav.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/lektion/lektion_quellen.dart';
import '../../widgets/restriction_gate.dart';

/// Frequenz-Generator: one tone, freely set with a slider.
///
/// Slider 1–40 Hz mit 7 Presets:
///   Delta 2.0 · Theta 6.0 · Schumann 7.83 · Alpha 10.0
///   Beta 18.0 · Gamma 40.0 · Solfeggio 528.0
/// Visualisierung der Welle, optional Ton (audioplayers).
class FrequenzReglerScreen extends StatefulWidget {
  const FrequenzReglerScreen({super.key});

  @override
  State<FrequenzReglerScreen> createState() => _FrequenzReglerScreenState();
}

class _FrequenzReglerScreenState extends State<FrequenzReglerScreen>
    with SingleTickerProviderStateMixin {
  static const _cyan = Color(0xFF00E9BB);
  static const _bgDeep = Color(0xFF090705);

  double _frequency = 7.83;
  bool _playing = false;
  final AudioPlayer _player = AudioPlayer();
  late final AnimationController _waveCtrl;

  /// Listening time for "Deine Praxis", saved when the page closes.
  DateTime? _seit;
  int _gehoert = 0;

  void _zaehlen() {
    final seit = _seit;
    if (seit == null) return;
    _gehoert += DateTime.now().difference(seit).inSeconds;
    _seit = null;
  }

  final List<_Preset> _presets = const [
    _Preset('Delta', 2.0, 'Tiefschlaf', Color(0xFF3F54CB)),
    _Preset('Theta', 6.0, 'Dösen, leichter Schlaf', Color(0xFF8A2BE2)),
    _Preset('Schumann', 7.83, 'Grundton der Erdatmosphäre', Color(0xFF00E9BB)),
    _Preset('Alpha', 10.0, 'Entspannte Wachheit', Color(0xFF00D3ED)),
    _Preset('Beta', 18.0, 'Waches Denken', Color(0xFFFFD700)),
    _Preset('Gamma', 40.0, 'Hohe Aufmerksamkeit', Color(0xFFFF4081)),
    _Preset('Solfeggio', 528.0, 'Gilt als Ton der Liebe', Color(0xFFFFAB40)),
  ];

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _zaehlen();
    if (_gehoert >= 60) {
      SpiritPraxis.eintragen(
        werkzeug: 'Frequenz-Generator',
        minuten: (_gehoert / 60).round(),
      ).ignore();
    }
    _waveCtrl.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      _zaehlen();
      await _player.stop();
      if (mounted) setState(() => _playing = false);
    } else {
      await _start();
    }
  }

  // Before, "Play" only set the loop mode and never played a sound.
  // Brainwave range (1-40 Hz): binaural beat on a 200 Hz carrier, needs
  // headphones. Solfeggio (528 Hz): plain tone.
  Future<void> _start() async {
    final f = _frequency;
    final wav = f > 100 ? binauralWav(0, base: f) : binauralWav(f);
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(BytesSource(wav, mimeType: 'audio/wav'));
      _seit ??= DateTime.now();
      if (mounted) setState(() => _playing = true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _playing = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Ton lässt sich nicht abspielen. Versuche es nochmal.')));
    }
  }

  /// A new frequency while playing: play the new tone.
  void _setFrequency(double f) {
    setState(() => _frequency = f);
    if (_playing) _start();
  }

  /// Where the chosen tone comes from and what it can and cannot do.
  String get _herkunft => _frequency > 100
      ? 'Die Solfeggio-Reihe mit 528 Hz geht auf Joseph Puleo zurück, der sie '
          'in den 1970er Jahren mit Zahlenmystik aus der Bibel ableitete. '
          'Anhänger nennen 528 Hz den Ton der Liebe und schreiben ihm '
          'Heilkraft zu. Nachgewiesen ist das nicht. Mittelalterliche Mönche '
          'kannten keine Tonhöhen in Hertz, von ihnen stammen nur die Silben '
          'Ut, Re, Mi. Wenn dir der Ton gefällt, hör ihn einfach zum '
          'Entspannen.'
      : 'Setz Kopfhörer auf. Links und rechts hörst du zwei fast gleiche Töne, '
          'und dein Gehirn macht daraus ein leises Pulsieren im eingestellten '
          'Tempo. Delta, Theta, Alpha, Beta und Gamma sind Namen für Bereiche '
          'der Hirnströme. Der Ton kann beim Entspannen helfen, er ersetzt '
          'aber keine Behandlung.';

  List<Map<String, String>> get _quellen => _frequency > 100
      ? const [
          {
            'title': 'Discovery UK: What are Solfeggio Frequencies?',
            'url': 'https://www.discoveryuk.com/?p=23456027',
          },
          {
            'title': 'Wikipedia: Solmisation, die Tonsilben des Mittelalters',
            'url': 'https://de.wikipedia.org/wiki/Solmisation',
          },
        ]
      : const [
          {
            'title': 'Wikipedia: Hirnströme und ihre Bereiche',
            'url': 'https://de.wikipedia.org/wiki/Elektroenzephalografie',
          },
          {
            'title': 'Wikipedia: Schumann-Resonanz (englisch)',
            'url': 'https://en.wikipedia.org/wiki/Schumann_resonances',
          },
        ];

  String _waveName(double f) {
    if (f < 4) return 'Delta';
    if (f < 8) return 'Theta';
    if (f < 13) return 'Alpha';
    if (f < 30) return 'Beta';
    if (f < 100) return 'Gamma';
    return 'Solfeggio';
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
      backgroundColor: _bgDeep,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _bgDeep,
        elevation: 0,
        iconTheme: const IconThemeData(color: _cyan),
        title: const Text('Frequenz-Generator',
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      _cyan.withValues(alpha: 0.10),
                      _bgDeep,
                    ],
                  ),
                  border: Border.all(color: _cyan.withValues(alpha: 0.30)),
                ),
                child: Column(
                  children: [
                    Text(
                      _waveName(_frequency),
                      style: const TextStyle(
                        color: _cyan,
                        letterSpacing: 0,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _frequency.toStringAsFixed(2),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 64,
                        fontWeight: FontWeight.w200,
                        letterSpacing: 0,
                      ),
                    ),
                    Text(
                      'Hz',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 16,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 120,
                      child: WBBoard.scope(
                          child: AnimatedBuilder(
                        animation: _waveCtrl,
                        builder: (_, __) => CustomPaint(
                          painter: _WavePainter(
                            phase: _waveCtrl.value,
                            frequency: _frequency,
                            color: _cyan,
                          ),
                          size: const Size(double.infinity, 120),
                        ),
                      )),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _sectionLabel('Frequenz von 1 bis 40 Hz'),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: _cyan,
                  inactiveTrackColor: _cyan.withValues(alpha: 0.15),
                  thumbColor: _cyan,
                  overlayColor: _cyan.withValues(alpha: 0.20),
                  trackHeight: 4,
                ),
                child: Slider(
                  value: _frequency.clamp(1.0, 40.0),
                  min: 1.0,
                  max: 40.0,
                  divisions: 390,
                  onChanged: (v) => setState(() => _frequency = v),
                  onChangeEnd: (v) => _setFrequency(v),
                ),
              ),
              const SizedBox(height: 8),
              _sectionLabel('Vorlagen'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _presets.map((p) {
                  final isSel = (_frequency - p.hz).abs() < 0.05;
                  return GestureDetector(
                    onTap: () => _setFrequency(p.hz),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        color: isSel
                            ? p.color.withValues(alpha: 0.20)
                            : Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSel
                              ? p.color
                              : Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p.name} · ${p.hz} Hz',
                            style: TextStyle(
                              color: isSel ? p.color : Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p.description,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _toggle,
                icon: Icon(_playing ? Icons.stop : Icons.play_arrow),
                label: Text(
                  _playing ? 'Anhalten' : 'Ton abspielen',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _playing
                      ? Colors.redAccent.withValues(alpha: 0.8)
                      : _cyan,
                  foregroundColor: _bgDeep,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: WBSlabShape(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _herkunft,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              LektionQuellen(_quellen, farbe: _cyan),
              const SizedBox(height: 16),
              SpiritForYou(
                meaning: _frequency > 100
                    ? 'Du hast einen hellen, gleichmäßigen Ton gewählt. Ob er '
                        'dir guttut, merkst nur du selbst: Achte auf Schultern '
                        'und Atem.'
                    : 'Du hast den Bereich ${_waveName(_frequency)} eingestellt. Mit '
                        'Kopfhörern hörst du ein leises Pulsieren in diesem '
                        'Tempo. Viele nutzen das, um leichter zur Ruhe zu '
                        'kommen.',
                today: 'Hör heute fünf Minuten mit geschlossenen Augen zu und '
                    'stell dir vorher die Lautstärke leise.',
                question: 'Wie fühlt sich dein Körper nach dem Zuhören an?',
                source: 'Frequenz-Generator',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String s) => Text(
        s,
        style: TextStyle(
          color: _cyan.withValues(alpha: 0.7),
          fontSize: 12,
          letterSpacing: 0,
          fontWeight: FontWeight.w700,
        ),
      );
}

class _Preset {
  final String name;
  final double hz;
  final String description;
  final Color color;
  const _Preset(this.name, this.hz, this.description, this.color);
}

class _WavePainter extends CustomPainter {
  final double phase;
  final double frequency;
  final Color color;

  _WavePainter({
    required this.phase,
    required this.frequency,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    final h = size.height / 2;
    // At most 40 waves, so that they can be told apart.
    final cycles = frequency.clamp(1.0, 40.0);
    for (double x = 0; x <= size.width; x += 1) {
      final t = (x / size.width) * cycles * 2 * math.pi + phase * 2 * math.pi;
      final y = h + h * 0.6 * math.sin(t);
      x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    craftTrace(canvas, path, color);
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.phase != phase || old.frequency != frequency || old.color != color;
}
