import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:math' as math;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/spirit_diary.dart';
import '../../../widgets/spirit_for_you.dart';

/// What relief or disappointment about an answer says, and a step for it.
const _feelings = {
  'Ja': [
    [
      'Du hast dir das Ja gewünscht. Dein Gefühl ist klar.',
      'Mach einen ersten kleinen Schritt in diese Richtung.',
    ],
    [
      'Eigentlich hast du auf ein Nein gehofft. Nimm das ernst.',
      'Schreib einen Grund auf, warum du lieber nicht willst.',
    ],
  ],
  'Nein': [
    [
      'Du wolltest es im Grunde nicht. Das darf so sein.',
      'Streich die Sache heute aus deinen Gedanken oder von deiner Liste.',
    ],
    [
      'Du willst es trotz des Neins. Die Antwort war Zufall, dein Wunsch ist '
          'keiner.',
      'Schreib auf, was du brauchst, damit aus dem Wunsch ein Plan wird.',
    ],
  ],
  'Vielleicht': [
    [
      'Du brauchst noch Zeit, und das ist in Ordnung.',
      'Leg einen Tag fest, an dem du dich entscheidest.',
    ],
    [
      'Du möchtest endlich Klarheit.',
      'Sag die Antwort, die du hören wolltest, einmal laut.',
    ],
  ],
};

/// E-X10 -- Pendel-Orakel (Ja/Nein-Befragung)
///
/// Geführte Pendel-Session: Frage eingeben, Pendel schwingt animiert aus und
/// liefert Ja / Nein / Vielleicht. Danach zählt das Gefühl zur Antwort; es
/// kommt ins Tagebuch. Reines On-Device-Tool, keine Server-Anbindung.
class PendulumOracleScreen extends StatefulWidget {
  const PendulumOracleScreen({super.key});

  @override
  State<PendulumOracleScreen> createState() => _PendulumOracleScreenState();
}

class _PendulumOracleScreenState extends State<PendulumOracleScreen>
    with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFF0A080B);
  static const _surface = Color(0xFF131015);
  static const _gold = Color(0xFFCB8CFF);
  static const _purple = Color(0xFF8E5BD0);

  final _questionCtrl = TextEditingController();
  final _rng = math.Random();

  late final AnimationController _swing;
  bool _running = false;
  // Schwing-Achse in Radiant: 0 = horizontal (Ja), pi/2 = vertikal (Nein),
  // pi/4 = diagonal (Vielleicht). Bestimmt die Pendelrichtung.
  double _axis = math.pi / 2;
  String? _answer;
  String _asked = '';

  /// How the answer felt; null until the user has chosen.
  bool? _relieved;
  final List<_PendulumEntry> _log = [];

  @override
  void initState() {
    super.initState();
    _swing = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _swing.dispose();
    _questionCtrl.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final q = _questionCtrl.text.trim();
    if (_running) return;
    setState(() {
      _running = true;
      _answer = null;
      _relieved = null;
    });
    // Zufalls-Ergebnis bestimmt die Schwing-Achse.
    final roll = _rng.nextInt(100);
    final String result;
    if (roll < 45) {
      result = 'Ja';
      _axis = 0; // horizontal
    } else if (roll < 90) {
      result = 'Nein';
      _axis = math.pi / 2; // vertikal
    } else {
      result = 'Vielleicht';
      _axis = math.pi / 4; // diagonal
    }

    // Mehrere Schwünge, dann ausklingen.
    _swing
      ..reset()
      ..repeat(reverse: true);
    await Future<void>.delayed(const Duration(milliseconds: 3000));
    if (!mounted) return;
    _swing.stop();
    _swing.animateTo(0.5, duration: const Duration(milliseconds: 500));
    setState(() {
      _running = false;
      _answer = result;
      _asked = q;
      if (q.isNotEmpty) {
        _log.insert(0, _PendulumEntry(question: q, answer: result));
        if (_log.length > 12) _log.removeLast();
      }
    });
  }

  Future<void> _feel(bool relieved) async {
    final answer = _answer!;
    final asked = _asked;
    setState(() => _relieved = relieved);
    try {
      await SpiritDiary.saveNote(
        tool: 'Pendel',
        result: [
          if (asked.isNotEmpty) 'Frage: $asked',
          'Antwort: $answer',
        ].join('\n'),
        note: '${relieved ? 'Ich war erleichtert.' : 'Ich war enttäuscht.'} '
            '${_feelings[answer]![relieved ? 0 : 1][0]}',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _relieved = null);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das Speichern hat nicht geklappt. Tipp noch einmal '
              'auf dein Gefühl.')));
    }
  }

  List<Widget> _feelingPart() {
    final relieved = _relieved;
    if (relieved != null) {
      final text = _feelings[_answer]![relieved ? 0 : 1];
      return [
        SpiritForYou(meaning: text[0], today: text[1]),
        const SizedBox(height: 8),
        const Text('Steht in deinem Tagebuch.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 14)),
      ];
    }
    return [
      const Text('Bist du erleichtert oder enttäuscht?',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFFF3ECE0), fontSize: 16)),
      const SizedBox(height: 10),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          for (final r in const [true, false])
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: _gold,
                minimumSize: const Size(130, 48),
                side: BorderSide(color: _gold.withValues(alpha: 0.5)),
              ),
              onPressed: () => _feel(r),
              child: Text(r ? 'Erleichtert' : 'Enttäuscht'),
            ),
        ],
      ),
    ];
  }

  Color _answerColor(String a) {
    switch (a) {
      case 'Ja':
        return const Color(0xFF66BB6A);
      case 'Nein':
        return const Color(0xFFEF5350);
      default:
        return _gold;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Oszillation: -1..1 abhaengig vom Controller-Wert.
    final phase = _running ? math.sin(_swing.value * math.pi * 2) : 0.0;
    const maxAngle = 0.5; // Radiant Auslenkung
    final swingAngle = phase * maxAngle;

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _gold),
        title: const Text('Pendel-Orakel',
            style: TextStyle(color: Colors.white, fontSize: 16)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Formuliere eine Ja/Nein-Frage, atme ruhig und lass das '
                'Pendel antworten.',
                style:
                    TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _questionCtrl,
                style: const TextStyle(color: Colors.white),
                minLines: 1,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Deine Frage ...',
                  hintStyle:
                      TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                  filled: true,
                  fillColor: const Color(0x66000000),
                  border: WBInsetBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: _purple.withValues(alpha: 0.4)),
                  ),
                  enabledBorder: WBInsetBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: _purple.withValues(alpha: 0.4)),
                  ),
                  focusedBorder: WBInsetBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _gold),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Pendel-Visualisierung
              SizedBox(
                height: 260,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _PendulumPainter(
                    // Sideways part and part towards the viewer.
                    side: math.sin(swingAngle) * math.sin(_axis),
                    depth: math.sin(swingAngle) * math.cos(_axis),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_answer != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: _answerColor(_answer!).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: _answerColor(_answer!).withValues(alpha: 0.5)),
                  ),
                  child: Center(
                    child: Text(
                      _answer!,
                      style: TextStyle(
                        color: _answerColor(_answer!),
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ..._feelingPart(),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _running ? null : _ask,
                  icon: _running
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.touch_app_rounded, size: 18),
                  label: Text(
                      _running ? 'Pendel schwingt ...' : 'Pendel befragen'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _gold,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: WBSlabShape(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              if (_log.isNotEmpty) ...[
                const SizedBox(height: 28),
                const Text('Letzte Fragen',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                        letterSpacing: 0,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                for (final e in _log)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: _surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _purple.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: PlainText(e.question,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                        ),
                        const SizedBox(width: 10),
                        Text(e.answer,
                            style: TextStyle(
                                color: _answerColor(e.answer),
                                fontSize: 14,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              Text(
                'Zur Reflexion und Intuitionsschulung gedacht - keine '
                'Wahrsagung.',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 14,
                    fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A brass plumb bob on a chain. It always hangs; a swing towards the viewer
/// makes it larger and lower, a swing away smaller and higher.
class _PendulumPainter extends CustomPainter {
  _PendulumPainter({required this.side, required this.depth});

  final double side;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final top = Offset(size.width / 2, 4);
    const length = 170.0;
    final zoom = 1 + depth * 0.35;
    final down = math.sqrt(math.max(0, 1 - side * side - depth * depth));
    final end =
        top + Offset(side * length * zoom, length * down * (1 + depth * 0.22));
    final dir = (end - top) / (end - top).distance;

    // Contact shadow on the wall behind.
    canvas.drawOval(
      Rect.fromCenter(
          center: end + Offset(12, 34 * zoom), width: 34, height: 60),
      Paint()
        ..color = const Color(0x66000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // Chain
    final link = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = const Color(0xFFB08D4F);
    final span = (end - top).distance;
    canvas
      ..save()
      ..translate(top.dx, top.dy)
      ..rotate(math.atan2(dir.dy, dir.dx) - math.pi / 2);
    for (var y = 0.0, i = 0; y < span; y += 5, i++) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(0, y + 2.5),
              width: i.isEven ? 3.4 : 1.2,
              height: 6),
          link);
    }

    // Bob
    canvas
      ..translate(0, span)
      ..scale(zoom);
    final body = Path()
      ..moveTo(-4, 0)
      ..lineTo(4, 0)
      ..lineTo(5, 7)
      ..cubicTo(18, 12, 17, 28, 10, 38)
      ..lineTo(0, 62)
      ..lineTo(-10, 38)
      ..cubicTo(-17, 28, -18, 12, -5, 7)
      ..close();
    const box = Rect.fromLTRB(-17, 0, 17, 62);
    canvas
      ..drawPath(
        body,
        Paint()
          ..shader = const LinearGradient(
            colors: [
              Color(0xFF4A3516),
              Color(0xFFB98F4A),
              Color(0xFFF3DDA6),
              Color(0xFF9C7433),
              Color(0xFF3A280F),
              Color(0xFF6B5025),
            ],
            stops: [0, 0.2, 0.34, 0.55, 0.88, 1],
          ).createShader(box),
      )
      ..drawPath(
        body,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x26FFFFFF), Color(0x00000000), Color(0x80000000)],
          ).createShader(box),
      );
    final groove = Paint()
      ..color = const Color(0x8C2A1C08)
      ..strokeWidth = 1;
    canvas
      ..drawLine(const Offset(-5, 7), const Offset(5, 7), groove)
      ..drawLine(const Offset(-10, 38), const Offset(10, 38), groove)
      ..restore();
    canvas.drawCircle(top, 4, Paint()..color = const Color(0xFFB08D4F));
  }

  @override
  bool shouldRepaint(_PendulumPainter old) =>
      old.side != side || old.depth != depth;
}

class _PendulumEntry {
  final String question;
  final String answer;
  const _PendulumEntry({required this.question, required this.answer});
}
