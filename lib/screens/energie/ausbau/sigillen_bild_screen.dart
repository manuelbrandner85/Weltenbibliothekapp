// A sigil as ink on paper, carved into wood or scratched into wax, and the
// page for drawing one by hand.

import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../services/energie/sigillen.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/energie/geburt_seite.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_remote_picture.dart';

/// The sign lying in its material.
class SigillenBild extends StatelessWidget {
  const SigillenBild({
    super.key,
    required this.striche,
    required this.material,
    required this.groesse,
    this.vonHand = false,
  });

  final List<Strich> striche;
  final SigillenMaterial material;
  final double groesse;
  final bool vonHand;

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: 'Deine Sigille, ${material.titel}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox.square(
            dimension: groesse,
            child: Stack(fit: StackFit.expand, children: [
              WBRemotePicture(
                'pages:energie/sigillen/${material.bild}.webp',
                width: groesse,
                height: groesse,
                fit: BoxFit.cover,
                fallback: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-.4, -.5),
                      radius: 1.2,
                      colors: switch (material) {
                        SigillenMaterial.tinte => const [
                            Color(0xFFEDE3CB),
                            Color(0xFFC9B893),
                          ],
                        SigillenMaterial.holz => const [
                            Color(0xFFA87B4F),
                            Color(0xFF6A4527),
                          ],
                        SigillenMaterial.wachs => const [
                            Color(0xFFE0B35C),
                            Color(0xFFA6722A),
                          ],
                      },
                    ),
                  ),
                ),
              ),
              CustomPaint(painter: _Maler(striche, material, !vonHand)),
            ]),
          ),
        ),
      );
}

class _Maler extends CustomPainter {
  const _Maler(this.striche, this.material, this.ringe);
  final List<Strich> striche;
  final SigillenMaterial material;
  final bool ringe;

  @override
  bool shouldRepaint(_Maler alt) =>
      alt.striche != striche || alt.material != material || alt.ringe != ringe;

  @override
  void paint(Canvas canvas, Size size) {
    if (striche.isEmpty) return;
    // The wax is a round plate, so the sign is smaller there.
    final rand = material == SigillenMaterial.wachs ? .3 : .22;
    final feld = size.shortestSide * (1 - 2 * rand);
    final ecke = Offset(size.width - feld, size.height - feld) / 2;
    final linien = [
      for (final s in striche) [for (final p in s) ecke + p * feld],
    ];
    final w = feld * .034;
    final kreise = <Offset>[];
    if (ringe) {
      for (final p in sigillenEnden(striche)) {
        kreise.add(ecke + (p + _nachAussen(p) * .026) * feld);
      }
    }
    final alles = Offset.zero & size;
    if (material == SigillenMaterial.tinte) {
      _tinte(canvas, alles, linien, kreise, w);
    } else {
      _kerbe(canvas, alles, linien, kreise, w);
    }
  }

  /// Direction in which the line leaves the sign at its free end [p].
  Offset _nachAussen(Offset p) {
    for (final s in striche) {
      if (s.length < 2) continue;
      final d = p == s.first
          ? s.first - s[1]
          : p == s.last
              ? s.last - s[s.length - 2]
              : null;
      if (d != null && d.distance > 0) return d / d.distance;
    }
    return Offset.zero;
  }

  static Path _pfad(List<List<Offset>> linien, List<Offset> kreise, double r) {
    final p = Path();
    for (final l in linien) {
      p.moveTo(l.first.dx, l.first.dy);
      if (l.length == 1) p.lineTo(l.first.dx + .1, l.first.dy);
      for (final q in l.skip(1)) {
        p.lineTo(q.dx, q.dy);
      }
    }
    for (final k in kreise) {
      p.addOval(Rect.fromCircle(center: k, radius: r));
    }
    return p;
  }

  void _tinte(Canvas canvas, Rect alles, List<List<Offset>> linien,
      List<Offset> kreise, double w) {
    canvas.saveLayer(alles, Paint()..blendMode = BlendMode.multiply);
    // The paper drinks a little ink beside the line.
    canvas.drawPath(
        _pfad(linien, kreise, w * .78),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = w * 1.15
          ..color = const Color(0x55362A3A)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .16));
    final tinte = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xF21B1622);
    // A broad nib: thin along its edge, wide across it, never quite even.
    var weg = 0.0;
    for (final l in linien) {
      for (var i = 1; i < l.length; i++) {
        final a = l[i - 1], d = l[i] - l[i - 1];
        if (d.distance == 0) continue;
        final feder = math.sin(d.direction - math.pi / 5).abs();
        final n = math.max(1, (d.distance / (w * .4)).round());
        for (var j = 0; j < n; j++) {
          weg += d.distance / n;
          tinte.strokeWidth = w *
              (.6 +
                  .42 * feder +
                  .05 * math.sin(weg / w * .7) +
                  .03 * math.sin(weg / w * 2.3));
          canvas.drawLine(a + d * (j / n), a + d * ((j + 1) / n), tinte);
        }
      }
      // Ink gathers where the pen stops.
      canvas.drawCircle(l.last, w * .56, Paint()..color = tinte.color);
    }
    tinte.strokeWidth = w * .52;
    for (final k in kreise) {
      canvas.drawCircle(k, w * .8, tinte);
    }
    canvas.restore();
  }

  /// A groove with light from the upper left: its near wall lies in shadow,
  /// the far wall and the rim behind it catch the light.
  void _kerbe(Canvas canvas, Rect alles, List<List<Offset>> linien,
      List<Offset> kreise, double w) {
    final wachs = material == SigillenMaterial.wachs;
    final pfad = _pfad(linien, kreise, w * .95);
    Paint linie(double breite, Color farbe, [double weich = 0]) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = breite
      ..color = farbe
      ..maskFilter =
          weich == 0 ? null : MaskFilter.blur(BlurStyle.normal, weich);
    final d = w * .2;
    canvas
      ..save()
      ..translate(d, d)
      ..drawPath(
          pfad,
          linie(w * 1.12,
              wachs ? const Color(0x88FFF3D2) : const Color(0x66FFE2B8), d))
      ..restore()
      ..save()
      ..translate(-d, -d)
      ..drawPath(
          pfad,
          linie(w * 1.12,
              wachs ? const Color(0x4DFFF3D2) : const Color(0x33000000), d))
      ..restore()
      ..saveLayer(alles, Paint()..blendMode = BlendMode.multiply)
      ..drawPath(pfad,
          linie(w, wachs ? const Color(0xFF8A5B22) : const Color(0xFF3A2212)))
      ..translate(d * 1.4, d * 1.4)
      ..drawPath(
          pfad,
          linie(w * .75,
              wachs ? const Color(0xFFD9A75A) : const Color(0xFF9A7148), d)
            ..blendMode = BlendMode.srcATop)
      ..restore();
  }
}

/// A sheet to draw the sign with the finger. Returns the lines, fitted in.
class SigilleZeichnenScreen extends StatefulWidget {
  const SigilleZeichnenScreen({super.key, required this.buchstaben});

  /// Shown as a reminder of what goes into the sign.
  final List<String> buchstaben;

  @override
  State<SigilleZeichnenScreen> createState() => _SigilleZeichnenScreenState();
}

class _SigilleZeichnenScreenState extends State<SigilleZeichnenScreen> {
  List<Strich> _striche = [];

  void _punkt(Offset p, {bool neu = false}) => setState(() {
        if (neu) {
          _striche = [
            ..._striche,
            [p]
          ];
        } else if (_striche.isNotEmpty &&
            (p - _striche.last.last).distance > 2) {
          _striche = [
            ..._striche.take(_striche.length - 1),
            [..._striche.last, p],
          ];
        }
      });

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBScaffold(
          world: WBWorld.energie,
          appBar: const WBGlassAppBar(
              world: WBWorld.energie, title: 'Selbst zeichnen'),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                      'Füge deine Buchstaben zu einem Zeichen zusammen: '
                      '${widget.buchstaben.join(' ')}. Sie müssen nicht mehr '
                      'lesbar sein.',
                      style: geburtText),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Semantics(
                          label: 'Zeichenfläche',
                          child: GestureDetector(
                            onPanDown: (d) =>
                                _punkt(d.localPosition, neu: true),
                            onPanUpdate: (d) => _punkt(d.localPosition),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              // Drawn on the same photographed paper the
                              // finished sign lies on.
                              child: Stack(fit: StackFit.expand, children: [
                                LayoutBuilder(
                                  builder: (_, box) => WBRemotePicture(
                                    'pages:energie/sigillen/papier.webp',
                                    width: box.maxWidth,
                                    height: box.maxHeight,
                                    fit: BoxFit.cover,
                                    fallback: const ColoredBox(
                                        color: Color(0xFFEDE3CB)),
                                  ),
                                ),
                                CustomPaint(
                                  painter: _Skizze(_striche),
                                  child: const SizedBox.expand(),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    IconButton(
                      tooltip: 'Letzten Strich zurücknehmen',
                      onPressed: _striche.isEmpty
                          ? null
                          : () => setState(() => _striche =
                              _striche.take(_striche.length - 1).toList()),
                      icon: const Icon(Icons.undo),
                    ),
                    IconButton(
                      tooltip: 'Alles löschen',
                      onPressed: _striche.isEmpty
                          ? null
                          : () => setState(() => _striche = []),
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: geburtAkzent,
                          foregroundColor: const Color(0xFF16121C),
                          minimumSize: const Size(0, 50),
                        ),
                        // A few dots are not a sign yet.
                        onPressed: _striche.any((s) => s.length > 3)
                            ? () => Navigator.pop(
                                context,
                                sigillenEinpassen([
                                  for (final s in _striche)
                                    if (s.length > 1) s,
                                ]))
                            : null,
                        child: const Text('Das ist mein Zeichen'),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Skizze extends CustomPainter {
  const _Skizze(this.striche);
  final List<Strich> striche;

  @override
  bool shouldRepaint(_Skizze alt) => alt.striche != striche;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawPath(
          _Maler._pfad(striche, const [], 0),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = size.width * .022
            ..color = const Color(0xFF1B1622));
  }
}
