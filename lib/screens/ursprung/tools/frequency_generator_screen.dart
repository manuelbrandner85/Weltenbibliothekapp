import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../services/tone_wav.dart';

/// 🎵 Frequenz-Generator — Brainwave Entrainment Tool
///
/// Slider 1–40 Hz mit 7 Presets:
///   Delta 2.0 · Theta 6.0 · Schumann 7.83 · Alpha 10.0
///   Beta 18.0 · Gamma 40.0 · Solfeggio 528.0
/// Visualisierung der Welle, optional Ton (audioplayers).
class FrequencyGeneratorScreen extends StatefulWidget {
  const FrequencyGeneratorScreen({super.key});

  @override
  State<FrequencyGeneratorScreen> createState() =>
      _FrequencyGeneratorScreenState();
}

class _FrequencyGeneratorScreenState extends State<FrequencyGeneratorScreen>
    with SingleTickerProviderStateMixin {
  static const _cyan = Color(0xFF00E9BB);
  static const _bgDeep = Color(0xFF090705);

  double _frequency = 7.83;
  bool _playing = false;
  final AudioPlayer _player = AudioPlayer();
  late final AnimationController _waveCtrl;

  final List<_Preset> _presets = const [
    _Preset('Delta', 2.0, 'Tiefschlaf · Heilung', Color(0xFF3F54CB)),
    _Preset('Theta', 6.0, 'Tiefe Meditation', Color(0xFF8A2BE2)),
    _Preset('Schumann', 7.83, 'Erd-Resonanz', Color(0xFF00E9BB)),
    _Preset('Alpha', 10.0, 'Entspannte Wachheit', Color(0xFF00D3ED)),
    _Preset('Beta', 18.0, 'Aktives Denken', Color(0xFFFFD700)),
    _Preset('Gamma', 40.0, 'Einsicht & Flow', Color(0xFFFF4081)),
    _Preset('Solfeggio', 528.0, 'Ton der Liebe (Hz)', Color(0xFFFFAB40)),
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
    _waveCtrl.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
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

  String _waveName(double f) {
    if (f < 4) return 'DELTA';
    if (f < 8) return 'THETA';
    if (f < 13) return 'ALPHA';
    if (f < 30) return 'BETA';
    if (f < 100) return 'GAMMA';
    return 'SOLFEGGIO';
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.ursprung,
      backgroundColor: _bgDeep,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.ursprung),
        backgroundColor: _bgDeep,
        elevation: 0,
        iconTheme: const IconThemeData(color: _cyan),
        title: const Text(
          'Frequenz-Generator',
          style: TextStyle(color: _cyan, letterSpacing: 0, fontSize: 16),
        ),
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
                  world: WBWorld.ursprung,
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
              _sectionLabel('FREQUENZ (1 – 40 Hz)'),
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
              _sectionLabel('Presets'),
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
                        world: WBWorld.ursprung,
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
                  _playing ? 'STOPP' : 'TON ABSPIELEN',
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
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Kopfhörer empfohlen für binauralen Effekt',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 14,
                  ),
                ),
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
