// The book as an object: cover with stamped title, block of pages, spine and
// the shadow where it stands.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/buecher/buch_katalog.dart';
import '../../../services/buecher_service.dart';
import 'buch_schrift.dart';

/// A picture of the book folder. Shows [ersatz] until it is there.
class BuchBild extends StatefulWidget {
  const BuchBild(
    this.pfad, {
    super.key,
    required this.ersatz,
    this.pixel,
    this.fit = BoxFit.cover,
    this.ausrichtung = Alignment.center,
  });

  final String pfad;
  final Widget ersatz;

  /// Width to decode, in physical pixels.
  final int? pixel;
  final BoxFit fit;
  final Alignment ausrichtung;

  @override
  State<BuchBild> createState() => _BuchBildState();
}

class _BuchBildState extends State<BuchBild> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  @override
  void didUpdateWidget(BuchBild old) {
    super.didUpdateWidget(old);
    if (old.pfad != widget.pfad) {
      _bytes = null;
      _laden();
    }
  }

  Future<void> _laden() async {
    final pfad = widget.pfad;
    final bytes = await BuecherService.instance.bild(pfad);
    if (mounted && pfad == widget.pfad && bytes != null) {
      setState(() => _bytes = bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes == null) return widget.ersatz;
    return Image.memory(
      bytes,
      fit: widget.fit,
      alignment: widget.ausrichtung,
      cacheWidth: widget.pixel,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (_, __, ___) => widget.ersatz,
    );
  }
}

/// Foil pressed into the binding: a dark edge above, light on the lower one.
class _Praegetext extends StatelessWidget {
  const _Praegetext(this.text, this.stil, {this.zeilen});

  final String text;
  final TextStyle stil;
  final int? zeilen;

  @override
  Widget build(BuildContext context) {
    final hell = (stil.color ?? Colors.white).computeLuminance() > 0.3;
    final d = math.max(0.5, (stil.fontSize ?? 16) * 0.035);
    return PlainText(
      text,
      textAlign: TextAlign.center,
      maxLines: zeilen,
      textScaler: TextScaler.noScaling,
      style: stil.copyWith(
        shadows: hell
            ? [
                Shadow(
                  color: const Color(0xB3000000),
                  offset: Offset(0, -d),
                  blurRadius: d,
                ),
                Shadow(
                  color: const Color(0x66000000),
                  offset: Offset(0, d),
                  blurRadius: d * 3,
                ),
              ]
            : [
                Shadow(
                  color: const Color(0x59FFFFFF),
                  offset: Offset(0, d),
                ),
              ],
      ),
    );
  }
}

/// Largest size at which [text] fits without breaking a word.
double _passend(
  String text,
  TextStyle Function(double) stil,
  Size raum, {
  required double gross,
  required double klein,
  int zeilen = 5,
}) {
  final worte = text.split(RegExp(r'\s+'));
  double breite(String t, TextStyle s) {
    final p = TextPainter(
      text: TextSpan(text: t, style: s),
      textDirection: TextDirection.ltr,
    )..layout();
    final b = p.width;
    p.dispose();
    return b;
  }

  for (var g = gross; g > klein; g *= 0.94) {
    final s = stil(g);
    if (worte.any((w) => breite(w, s) > raum.width)) continue;
    final p = TextPainter(
      text: TextSpan(text: text, style: s),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: zeilen,
    )..layout(maxWidth: raum.width);
    final passt = !p.didExceedMaxLines && p.height <= raum.height;
    p.dispose();
    if (passt) return g;
  }
  return klein;
}

/// Front cover, [breite] wide and half as high again. Title and author sit in
/// the calm field of the picture, the emblem below stays free.
class Einband extends StatelessWidget {
  const Einband(this.buch, {super.key, required this.breite});

  final Buch buch;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final b = breite;
    final h = b * 1.5;
    // Thickness of the block that shows at the side and below.
    final dicke = b * (0.018 + 0.03 * math.min(1, buch.zeichen / 1500000));
    final cover = Size(b - dicke, h - dicke * 0.7);
    final ecken = BorderRadius.horizontal(
      left: Radius.circular(b * 0.012),
      right: Radius.circular(b * 0.03),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: b,
        height: h,
        child: Stack(
          children: [
            Positioned.fill(
              left: b * 0.015,
              top: dicke * 0.6,
              child: CustomPaint(painter: _Buchblock(buch.grund, dicke)),
            ),
            Positioned(
              left: 0,
              top: 0,
              width: cover.width,
              height: cover.height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: ecken,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x59000000),
                      blurRadius: 1.5,
                      offset: Offset(1, 1),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: ecken,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      BuchBild(
                        'einband/${buch.id}.webp',
                        pixel: (b * MediaQuery.devicePixelRatioOf(context))
                            .clamp(80, 640)
                            .round(),
                        fit: BoxFit.fill,
                        ersatz: CustomPaint(
                          painter: _Gewebe(buch.grund, buch.praegung),
                        ),
                      ),
                      // The hinge beside the spine.
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0x40000000),
                              Color(0x1FFFFFFF),
                              Color(0x33000000),
                              Color(0x00000000),
                              Color(0x00000000),
                              Color(0x24000000),
                            ],
                            stops: [0, 0.025, 0.055, 0.085, 0.8, 1],
                          ),
                        ),
                      ),
                      _aufdruck(cover),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aufdruck(Size c) {
    TextStyle stil(double g) => BuchSchrift.einband(
          buch.schrift,
          g,
          buch.praegung,
        );
    final raum = Size(c.width * 0.66, c.height * 0.30);
    final titel = _passend(
      buch.titelOhneBand,
      stil,
      raum,
      gross: c.width * 0.135,
      klein: c.width * 0.05,
    );
    final autor = _passend(
      buch.autor,
      stil,
      Size(raum.width, c.height * 0.09),
      gross: math.min(titel * 0.72, c.width * 0.07),
      klein: c.width * 0.035,
      zeilen: 2,
    );
    return Positioned(
      left: c.width * 0.18,
      width: c.width * 0.67,
      top: c.height * 0.15,
      height: c.height * 0.46,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: _Praegetext(buch.titelOhneBand, stil(titel))),
          if (buch.band != null)
            Padding(
              padding: EdgeInsets.only(top: titel * 0.3),
              child: _Praegetext(buch.band!, stil(titel * 0.68), zeilen: 1),
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: c.height * 0.022,
              horizontal: raum.width * 0.36,
            ),
            child: ColoredBox(
              color: buch.praegung,
              child: SizedBox(height: math.max(0.6, c.width * 0.005)),
            ),
          ),
          _Praegetext(buch.autor, stil(autor), zeilen: 2),
        ],
      ),
    );
  }
}

/// Edges of the pages with the back cover behind them.
class _Buchblock extends CustomPainter {
  const _Buchblock(this.grund, this.dicke);

  final Color grund;
  final double dicke;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.width * 0.03);
    final hinten = RRect.fromRectAndCorners(
      Offset.zero & size,
      topRight: r,
      bottomRight: r,
    );
    canvas.drawRRect(
      hinten,
      Paint()..color = Color.lerp(grund, const Color(0xFF000000), 0.45)!,
    );
    final block = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, size.width - dicke * 0.22, size.height - dicke * 0.2),
      topRight: r * 0.7,
      bottomRight: r * 0.7,
    );
    canvas
      ..save()
      ..clipRRect(block)
      ..drawColor(const Color(0xFFD9CBA9), BlendMode.src);
    final linie = Paint()
      ..strokeWidth = 0.5
      ..color = const Color(0x668A774F);
    for (var d = dicke * 0.2; d < dicke * 1.2; d += 1.1) {
      canvas
        ..drawLine(
          Offset(size.width - d, 0),
          Offset(size.width - d, size.height - d),
          linie,
        )
        ..drawLine(
          Offset(0, size.height - d),
          Offset(size.width - d, size.height - d),
          linie,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Buchblock old) =>
      old.grund != grund || old.dicke != dicke;
}

/// Plain cloth with a stamped frame while the photographed binding is missing.
class _Gewebe extends CustomPainter {
  const _Gewebe(this.grund, this.folie);

  final Color grund;
  final Color folie;

  @override
  void paint(Canvas canvas, Size size) {
    final flaeche = Offset.zero & size;
    canvas.drawRect(
      flaeche,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(grund, const Color(0xFFFFFFFF), 0.10)!,
            grund,
            Color.lerp(grund, const Color(0xFF000000), 0.22)!,
          ],
        ).createShader(flaeche),
    );
    final faden = Paint()
      ..strokeWidth = 0.6
      ..color = const Color(0x12000000);
    for (var y = 0.0; y < size.height; y += 2) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), faden);
    }
    for (var x = 0.0; x < size.width; x += 2) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), faden);
    }
    if (size.width > size.height * 0.5) {
      final rand = size.width * 0.09;
      canvas.drawRect(
        Rect.fromLTRB(
          rand * 1.2,
          rand,
          size.width - rand,
          size.height - rand,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.006
          ..color = folie,
      );
    } else {
      final band = Paint()
        ..strokeWidth = 1.2
        ..color = folie;
      for (final y in [0.06, 0.085, 0.915, 0.94]) {
        canvas.drawLine(
          Offset(0, size.height * y),
          Offset(size.width, size.height * y),
          band,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Gewebe old) => old.grund != grund || old.folie != folie;
}

/// Spine as it stands on the shelf.
class Buchruecken extends StatelessWidget {
  const Buchruecken(
    this.buch, {
    super.key,
    required this.breite,
    required this.hoehe,
  });

  final Buch buch;
  final double breite;
  final double hoehe;

  @override
  Widget build(BuildContext context) {
    TextStyle stil(double g) =>
        BuchSchrift.einband(buch.schrift, g, buch.praegung);
    // The lettering runs upwards, as usual on German spines. The picture is
    // cut to its middle, where no raised bands cross the letters.
    final raum = Size(hoehe * 0.72, breite * 0.84);
    final groesse = _passend(
      buch.ruecken,
      stil,
      raum,
      gross: math.min(21, breite * 0.42),
      klein: 14,
      zeilen: 3,
    );
    return SizedBox(
      width: breite,
      height: hoehe,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: Radius.elliptical(breite * 0.14, 3),
          bottom: const Radius.circular(1.5),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            BuchBild(
              'ruecken/${buch.id}.webp',
              pixel: 160,
              ersatz:
                  CustomPaint(painter: _Gewebe(buch.grund, buch.praegung)),
            ),
            // Rounded towards both joints, light from above left.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x99000000),
                    Color(0x26000000),
                    Color(0x24FFFFFF),
                    Color(0x00000000),
                    Color(0x40000000),
                    Color(0xA6000000),
                  ],
                  stops: [0, 0.12, 0.34, 0.55, 0.86, 1],
                ),
              ),
            ),
            Center(
              child: RotatedBox(
                quarterTurns: 3,
                child: SizedBox.fromSize(
                  size: raum,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: raum.width),
                        child: _Praegetext(buch.ruecken, stil(groesse)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dark where the book touches the ground, fading out around it.
class Bodenschatten extends StatelessWidget {
  const Bodenschatten({super.key, required this.breite, this.hoehe = 14});

  final double breite;
  final double hoehe;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(breite, hoehe),
        painter: const _Schatten(),
      );
}

class _Schatten extends CustomPainter {
  const _Schatten();

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.height / 2;
    canvas
      ..drawOval(
        Rect.fromLTRB(0, 0, size.width, size.height),
        Paint()
          ..color = const Color(0x8C000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, m * 0.7),
      )
      ..drawRect(
        Rect.fromLTRB(size.width * 0.04, m - 2, size.width * 0.96, m + 1.5),
        Paint()
          ..color = const Color(0xCC000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
  }

  @override
  bool shouldRepaint(_Schatten old) => false;
}
