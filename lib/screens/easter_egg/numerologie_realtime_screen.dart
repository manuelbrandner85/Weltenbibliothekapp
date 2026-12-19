// "Heute in Zahlen": day, hour, minute and "now" number (1 Hz update).
//
// Every number shows how it is computed (written-out digit sums) and, on tap,
// a plain-German explanation. The arithmetic lives in
// services/heute_in_zahlen.dart (tested); the meanings are the traditional
// numerology ones and are labelled as such, not as facts.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/heute_in_zahlen.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_ambient_particles.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/cinematic/wb_vignette.dart';

class NumerologieRealtimeScreen extends StatefulWidget {
  const NumerologieRealtimeScreen({super.key});

  @override
  State<NumerologieRealtimeScreen> createState() =>
      _NumerologieRealtimeScreenState();
}

class _NumerologieRealtimeScreenState extends State<NumerologieRealtimeScreen>
    with TickerProviderStateMixin {
  static const Color _bgDark = Color(0xFF0A0807);

  /// Theme-aware background. Light-Mode liefert helle `context.wb.bgVoid`,
  /// Dark-Mode behält den Original-Ton.
  Color _bg(BuildContext context) {
    final wb = Theme.of(context).extension<WBCinematic>();
    return wb?.bgVoid ?? _bgDark;
  }

  static const Color _primary = Color(0xFFCE31E8);
  static const Color _gold = Color(0xFFFFD54F);

  Timer? _tickTimer;
  DateTime _now = DateTime.now();
  late final AnimationController _glowCtrl;

  /// Which explanations are open (tap on a number).
  final Set<String> _open = <String>{};

  @override
  void initState() {
    super.initState();
    _glowCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..repeat(reverse: true);
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _glowCtrl.dispose();
    super.dispose();
  }

  void _toggle(String key) =>
      setState(() => _open.contains(key) ? _open.remove(key) : _open.add(key));

  @override
  Widget build(BuildContext context) {
    final dateNum = dayNumber(_now);
    final hourNum = hourNumber(_now);
    final minuteNum = minuteNumber(_now);
    final masterNum = nowNumber(_now);

    return WBScaffold(
      backgroundColor: _bg(context),
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        world: WBWorld.neutral,
        title: 'Heute in Zahlen',
      ),
      body: Stack(fit: StackFit.expand, children: [
        Container(
          decoration: const WBBoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.5,
              colors: [Color(0x554A148C), Color(0x331A0B33), _bgDark],
            ),
          ),
        ),
        const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.neutral, count: 40)),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
            child: Column(children: [
              // Master-Zahl prominent
              AnimatedBuilder(
                animation: _glowCtrl,
                builder: (_, __) => Container(
                  width: 180,
                  height: 180,
                  margin: const EdgeInsets.only(top: 8, bottom: 16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      _gold.withValues(alpha: 0.3 + 0.15 * _glowCtrl.value),
                      _primary.withValues(alpha: 0.18),
                      Colors.transparent,
                    ]),
                  ),
                  child: Center(
                    child: ShaderMask(
                      shaderCallback: (r) =>
                          const LinearGradient(colors: [_gold, _primary])
                              .createShader(r),
                      child: Text(
                        '$masterNum',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 100,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Text('JETZT',
                  style: TextStyle(
                      color: _gold.withValues(alpha: 0.8),
                      fontSize: 14,
                      letterSpacing: 4,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(meaningOf(masterNum),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center),
              const SizedBox(height: 6),
              Text(nowPath(_now),
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                  textAlign: TextAlign.center),
              TextButton.icon(
                onPressed: () => _toggle('now'),
                icon: Icon(
                    _open.contains('now')
                        ? Icons.expand_less_rounded
                        : Icons.info_outline_rounded,
                    size: 18),
                label: const Text('Was ist die Jetzt-Zahl?'),
                style: TextButton.styleFrom(foregroundColor: _gold),
              ),
              if (_open.contains('now'))
                const Text(nowExplanation,
                    style: TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.5),
                    textAlign: TextAlign.center),

              const SizedBox(height: 26),
              // Drei Komponenten
              _component(
                  'day',
                  '📅 TAG',
                  dateNum,
                  '${_now.day.toString().padLeft(2, '0')}.'
                      '${_now.month.toString().padLeft(2, '0')}.${_now.year}',
                  dayPath(_now),
                  dayExplanation),
              const SizedBox(height: 8),
              _component(
                  'hour',
                  '🕐 STUNDE',
                  hourNum,
                  '${_now.hour.toString().padLeft(2, '0')} Uhr',
                  hourPath(_now),
                  hourExplanation),
              const SizedBox(height: 8),
              _component(
                  'minute',
                  '⏱️ MINUTE',
                  minuteNum,
                  'Minute ${_now.minute.toString().padLeft(2, '0')}',
                  minutePath(_now),
                  minuteExplanation),

              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: WBBoxDecoration(
                      color: _primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border:
                          Border.all(color: _primary.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('ÜBERLIEFERTE DEUTUNG',
                              style: TextStyle(
                                  color: _gold,
                                  fontSize: 12,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(
                              _interpretation(
                                  dateNum, hourNum, minuteNum, masterNum),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  height: 1.6)),
                          const SizedBox(height: 10),
                          const Text(numerologyNote,
                              style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 13,
                                  height: 1.5)),
                        ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
        const IgnorePointer(child: WBVignette()),
      ]),
    );
  }

  Widget _component(String key, String label, int num, String detail,
      String path, String explanation) {
    final open = _open.contains(key);
    return Semantics(
      button: true,
      label: '$label $num. $path. '
          '${open ? explanation : 'Antippen für die Erklärung.'}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _toggle(key),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: WBBoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _primary.withValues(alpha: 0.25),
                    border: Border.all(color: _primary.withValues(alpha: 0.6)),
                  ),
                  child: Center(
                    child: Text('$num',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: const TextStyle(
                                color: _gold,
                                fontSize: 12,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(detail,
                            style: const TextStyle(
                                color: Colors.white60, fontSize: 14)),
                        Text(meaningOf(num),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('So gerechnet: $path',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13)),
                        if (open) ...[
                          const SizedBox(height: 6),
                          Text(explanation,
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                  height: 1.5)),
                        ],
                      ]),
                ),
                Icon(
                    open
                        ? Icons.expand_less_rounded
                        : Icons.info_outline_rounded,
                    color: Colors.white54,
                    size: 20),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  String _interpretation(int day, int hour, int min, int master) {
    return 'In der Zahlenlehre steht die Jetzt-Zahl $master für '
        '${meaningOf(master)}. Die Tageszahl $day steht für ${meaningOf(day)}, '
        'die Stundenzahl $hour für ${meaningOf(hour)} und die Minutenzahl '
        '$min für ${meaningOf(min)}.';
  }
}
