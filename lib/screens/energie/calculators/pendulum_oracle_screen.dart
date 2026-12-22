import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/utils/saved_entries.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/spirit_diary.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_craft.dart';
import '../../../widgets/wb/wb_pictures.dart';
import '../../../widgets/restriction_gate.dart';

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
  static const _gold = Color(0xFFBB85FF);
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
  static const _kLog = 'pendel_fragen_v1';
  final List<_PendulumEntry> _log = [];

  @override
  void initState() {
    super.initState();
    _swing = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..addListener(() => setState(() {}));
    _loadLog();
  }

  Future<void> _loadLog() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = savedEntries(prefs, _kLog, _PendulumEntry.fromJson);
    if (mounted && saved.isNotEmpty) {
      setState(() => _log.addAll(saved.take(12 - _log.length)));
    }
  }

  Future<void> _saveLog() async {
    final text = jsonEncode([for (final e in _log) e.toJson()]);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLog, text);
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
    if (q.isNotEmpty) await _saveLog();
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
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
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
            maxLines: 1, overflow: TextOverflow.ellipsis),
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
              const SizedBox(height: 12),
              // Said first and clearly: this pendulum is a random draw.
              Container(
                padding: const EdgeInsets.all(12),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: _gold.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _gold.withValues(alpha: 0.4)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: _gold, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Gut zu wissen: Hier entscheidet der Zufall, nicht '
                        'deine Hand. Achte darauf, wie du dich mit der Antwort '
                        'fühlst. Wie ein echtes Pendel geht, steht ganz unten.',
                        style: TextStyle(
                            color: Colors.white, fontSize: 14, height: 1.5),
                      ),
                    ),
                  ],
                ),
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
                      TextStyle(color: Colors.white.withValues(alpha: 0.6)),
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
                child: WBCraftReady(
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _PendulumPainter(
                      // Sideways part and part towards the viewer.
                      side: math.sin(swingAngle) * math.sin(_axis),
                      depth: math.sin(swingAngle) * math.cos(_axis),
                    ),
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
              const _EchtesPendel(),
            ],
          ),
        ),
      ),
    );
  }
}

/// How to swing a pendulum of your own.
class _EchtesPendel extends StatelessWidget {
  const _EchtesPendel();

  static const _schritte = [
    'Bind einen Ring oder einen kleinen Anhänger an einen etwa 20 Zentimeter '
        'langen Faden.',
    'Stütz den Ellbogen auf den Tisch und halte den Faden locker zwischen '
        'Daumen und Zeigefinger.',
    'Lass das Pendel ruhig hängen. Frag dann nach etwas, das sicher stimmt, '
        'zum Beispiel nach deinem Namen. Diese Bewegung ist dein Ja.',
    'Frag nach etwas, das sicher falsch ist. Diese Bewegung ist dein Nein.',
    'Stell nun deine Frage und warte eine Minute, ohne die Hand zu bewegen.',
    'Schreib die Antwort auf und auch, ob sie dich gefreut hat.',
  ];

  @override
  Widget build(BuildContext context) {
    const text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      title: const Text('Mit einem echten Pendel üben', style: text),
      children: [
        for (final (i, s) in _schritte.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('${i + 1}. $s', style: text),
          ),
        const Text(
          'Deine Hand bewegt das Pendel mit winzigen Bewegungen, die du nicht '
          'spürst. Frag es deshalb nie nach Krankheiten, Medikamenten oder '
          'Geld.',
          style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
        ),
      ],
    );
  }
}

/// A brass plumb bob on a chain. It always hangs; a swing towards the viewer
/// makes it larger and lower, a swing away smaller and higher.
class _PendulumPainter extends CustomPainter {
  _PendulumPainter({required this.side, required this.depth})
      : super(repaint: WBPictures.changes);

  static const _bob = 'assets/craft/pendulum_bob.webp';
  static const _chain = 'assets/craft/chain.webp';

  final double side;
  final double depth;

  @override
  void paint(Canvas canvas, Size size) {
    final top = Offset(size.width / 2, 4);
    const length = 160.0;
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

    final span = (end - top).distance;
    canvas
      ..save()
      ..translate(top.dx, top.dy)
      ..rotate(math.atan2(dir.dy, dir.dx) - math.pi / 2);

    // Chain: the picture shows eight links and repeats.
    final chain = WBPictures.get(_chain);
    if (chain == null) {
      craftRod(canvas, Path()..lineTo(0, span), 1.6, step: 20);
    } else {
      const width = 5.0;
      final scale = width / chain.width;
      canvas.drawRect(
        Rect.fromLTWH(-width / 2, 0, width, span),
        Paint()
          ..shader = ui.ImageShader(
            chain,
            TileMode.clamp,
            TileMode.repeated,
            (Matrix4.translationValues(-width / 2, 0, 0)
                  ..multiply(Matrix4.diagonal3Values(scale, scale, 1)))
                .storage,
            filterQuality: FilterQuality.medium,
          ),
      );
    }

    // Bob, its ring hangs in the last link.
    canvas
      ..translate(0, span - 1.5)
      ..scale(zoom);
    final bob = WBPictures.get(_bob);
    if (bob != null) {
      const width = 37.0;
      craftPicture(canvas, bob,
          Rect.fromLTWH(-width / 2, 0, width, width * bob.height / bob.width));
    }
    canvas.restore();

    // Brass knob on the wall that holds the chain.
    craftBall(canvas, Rect.fromCircle(center: top, radius: 5),
        const Color(0xFFD9B36A));
  }

  @override
  bool shouldRepaint(_PendulumPainter old) =>
      old.side != side || old.depth != depth;
}

class _PendulumEntry {
  final String question;
  final String answer;
  const _PendulumEntry({required this.question, required this.answer});

  factory _PendulumEntry.fromJson(Map<String, dynamic> j) => _PendulumEntry(
      question: j['question'] as String, answer: j['answer'] as String);

  Map<String, dynamic> toJson() => {'question': question, 'answer': answer};
}
