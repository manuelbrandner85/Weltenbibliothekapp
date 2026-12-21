// The altar as a picture: room, table, things in true size and perspective,
// their shadows, candle light and the light of this moment.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/altar.dart';
import '../../../services/energie/altar.dart';
import '../../../services/energie/altar_bilder.dart';
import '../../../widgets/energie/geburt_seite.dart';

/// Where a thing lies in the picture.
class AltarPlatz {
  const AltarPlatz(this.ding, this.fuss, this.rahmen, this.rx, this.ry);

  factory AltarPlatz.von(AltarDing d, AltarFlaeche f) {
    final fuss = f.bild(d.u, d.v);
    if (d.art.liegt) {
      final ecken = [
        for (final (a, b) in const [(-1, -1), (1, -1), (1, 1), (-1, 1)])
          f.bild(d.u + a * d.halbU, d.v + b * d.halbV),
      ];
      final r = Rect.fromPoints(ecken[0], ecken[2])
          .expandToInclude(Rect.fromPoints(ecken[1], ecken[3]));
      return AltarPlatz(d, fuss, r, r.width / 2, r.height / 2);
    }
    final foto = d.art == AltarArt.foto;
    final teil = AltarBilder.da(foto ? d.foto : d.art.bild);
    var hoehe = d.art.hoehe * f.massstab(d.v) * d.groesse;
    final v = teil?.verhaeltnis ?? (foto ? 1.4 : .7);
    // A photo is measured along its longer side.
    if (foto && v > 1) hoehe /= v;
    final breite = hoehe * v;
    final rx = breite / 2 * d.art.fuss;
    final ry = foto ? breite * .05 : rx * f.neigung(d.v);
    final unten = fuss.dy + ry * .85;
    return AltarPlatz(
        d,
        fuss,
        Rect.fromLTWH(fuss.dx - breite / 2, unten - hoehe, breite, hoehe),
        rx,
        ry);
  }

  final AltarDing ding;
  final Offset fuss;
  final Rect rahmen;

  /// Half axes of the foot on the table.
  final double rx;
  final double ry;

  /// Height of the wax that is left, see [AltarArt.wachs].
  double _weg(DateTime jetzt) {
    final w = ding.art.wachs;
    if (w.isEmpty) return 0;
    final rest = ding.licht?.wachs(jetzt) ?? 1;
    return (w[1] - w[0]) * (1 - (.25 + .75 * rest)) * rahmen.height;
  }

  /// Tip of the wick.
  Offset docht(DateTime jetzt) =>
      Offset(rahmen.center.dx, rahmen.top + _weg(jetzt));
}

class AltarSzene extends StatefulWidget {
  const AltarSzene(this.altar,
      {super.key, required this.breite, this.jetzt, this.gewaehlt});

  final Altar altar;
  final double breite;

  /// Fixed moment for pictures and tests.
  final DateTime? jetzt;
  final String? gewaehlt;

  static Size groesse(double breite) => Size(breite, breite * altarSeiten);

  static AltarFlaeche flaeche(Altar a, double breite) =>
      AltarFlaeche(altarRaum(a.raum).tisch, breite, breite * altarSeiten);

  /// The foremost thing under the finger.
  static AltarDing? treffer(Altar a, double breite, Offset p) {
    final f = flaeche(a, breite);
    for (final d in a.folge.reversed) {
      final r = AltarPlatz.von(d, f).rahmen;
      final gross = Rect.fromCenter(
          center: r.center,
          width: math.max(48, r.width),
          height: math.max(48, r.height));
      if (gross.contains(p)) return d;
    }
    return null;
  }

  @override
  State<AltarSzene> createState() => _AltarSzeneState();
}

class _AltarSzeneState extends State<AltarSzene>
    with SingleTickerProviderStateMixin {
  final _takt = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker((d) {
    // Twenty pictures a second are plenty for a quiet flame.
    final t = (d.inMilliseconds / 50).floor() / 20;
    if (t != _takt.value) _takt.value = t;
  });
  Timer? _uhr;

  DateTime get _jetzt => widget.jetzt ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _lade();
    if (widget.jetzt == null) {
      _uhr = Timer.periodic(const Duration(seconds: 20), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void didUpdateWidget(AltarSzene alt) {
    super.didUpdateWidget(alt);
    if (alt.altar != widget.altar) _lade();
  }

  @override
  void dispose() {
    _uhr?.cancel();
    _ticker.dispose();
    _takt.dispose();
    super.dispose();
  }

  void _lade() {
    void hole(String name, {int? breite, bool leuchtet = false}) {
      if (name.isEmpty || AltarBilder.da(name) != null) return;
      unawaited(
          AltarBilder.hole(name, breite: breite, leuchtet: leuchtet).then((s) {
        if (s != null && mounted) setState(() {});
      }));
    }

    hole(altarRaum(widget.altar.raum).bild);
    for (final d in widget.altar.dinge) {
      if (d.art.liegt) {
        hole(altarLeinen);
      } else {
        hole(d.art == AltarArt.foto ? d.foto : d.art.bild, breite: 640);
      }
      if (d.art.brennt) hole(altarFlamme, breite: 256, leuchtet: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final jetzt = _jetzt;
    final bewegt = widget.altar.brennen(jetzt) > 0 &&
        widget.jetzt == null &&
        !MediaQuery.disableAnimationsOf(context);
    if (bewegt != _ticker.isActive) {
      if (bewegt) {
        unawaited(_ticker.start());
      } else {
        _ticker.stop();
      }
    }
    return RepaintBoundary(
      child: CustomPaint(
        size: AltarSzene.groesse(widget.breite),
        painter: _Maler(widget.altar, jetzt, widget.gewaehlt, _takt),
      ),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.altar, this.jetzt, this.gewaehlt, this.takt)
      : super(repaint: takt);

  final Altar altar;
  final DateTime jetzt;
  final String? gewaehlt;
  final ValueNotifier<double> takt;

  @override
  bool shouldRepaint(_Maler alt) => true;

  static const _warm = Color(0xFFFFC07A);

  @override
  void paint(Canvas canvas, Size size) {
    final alles = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(alles);
    final raum = altarRaum(altar.raum);
    final f = AltarFlaeche(raum.tisch, size.width, size.height);
    final stimmung = AltarStimmung.jetzt(jetzt);
    final hell = (stimmung.r + stimmung.g + stimmung.b) / 3;

    final platte = Path()
      ..addPolygon(
          [f.bild(0, 0), f.bild(1, 0), f.bild(1, 1), f.bild(0, 1)], true);
    final bild = AltarBilder.da(raum.bild);
    if (bild == null) {
      canvas
        ..drawRect(alles, Paint()..color = const Color(0xFF3A3632))
        ..drawPath(platte, Paint()..color = const Color(0xFF7A5C42));
    } else {
      paintImage(
          canvas: canvas,
          rect: alles,
          image: bild.bild,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium);
    }

    final plaetze = [for (final d in altar.folge) AltarPlatz.von(d, f)];
    final flammen = [
      for (final p in plaetze)
        if (p.ding.licht?.brennt(jetzt) ?? false) p,
    ];

    for (final p in plaetze.where((p) => p.ding.art.liegt)) {
      _tuch(canvas, p, f);
    }
    canvas
      ..save()
      ..clipPath(platte);
    for (final p in plaetze.where((p) => !p.ding.art.liegt)) {
      _schlagschatten(canvas, p, flammen, f, 1 - hell);
    }
    canvas.restore();
    for (final p in plaetze) {
      if (p.ding.id == gewaehlt) {
        canvas.drawOval(
            Rect.fromCenter(
                center: p.fuss, width: p.rx * 2 + 18, height: p.ry * 2 + 12),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = geburtAkzent);
      }
      if (p.ding.art.liegt) continue;
      _kontakt(canvas, p);
      _ding(canvas, p);
      if (flammen.contains(p)) _flamme(canvas, p, f);
    }

    // One map of light over everything: the room by sun and moon, and warm
    // light around every flame.
    int k(double x) => (x * 255).round().clamp(0, 255);
    canvas
      ..saveLayer(alles, Paint()..blendMode = BlendMode.multiply)
      ..drawRect(
          alles,
          Paint()
            ..color = Color.fromARGB(
                255, k(stimmung.r), k(stimmung.g), k(stimmung.b)));
    for (final p in flammen) {
      final m = p.docht(jetzt);
      final r = f.massstab(p.ding.v) * 1.05 * _zittern(p);
      canvas.drawCircle(
          m,
          r,
          Paint()
            ..blendMode = BlendMode.plus
            ..shader = ui.Gradient.radial(m, r, [
              const Color(0xFFFFE2B8),
              _warm.withValues(alpha: .62),
              _warm.withValues(alpha: .24),
              _warm.withValues(alpha: 0),
            ], const [
              0,
              .16,
              .45,
              1
            ]));
    }
    canvas.restore();

    // The glow in the air around a flame, stronger in the dark.
    for (final p in flammen) {
      final m = p.docht(jetzt).translate(0, -f.massstab(p.ding.v) * .02);
      final r = f.massstab(p.ding.v) * .13;
      canvas.drawCircle(
          m,
          r,
          Paint()
            ..blendMode = BlendMode.screen
            ..shader = ui.Gradient.radial(m, r, [
              _warm.withValues(alpha: .34 * (1.1 - hell) * _zittern(p)),
              _warm.withValues(alpha: 0),
            ]));
    }
    canvas.restore();
  }

  /// Small, slow changes, every candle in its own time.
  double _zittern(AltarPlatz p) {
    final t = takt.value + p.ding.id.hashCode % 97;
    return 1 + .018 * math.sin(t * 2.3) + .012 * math.sin(t * 5.1 + 1);
  }

  void _tuch(Canvas canvas, AltarPlatz p, AltarFlaeche f) {
    final d = p.ding;
    const n = 14;
    final farbe = Color(altarStoffe[d.stoff] ?? altarStoffe.values.first);
    final stoff = AltarBilder.da(altarLeinen);
    // Woven edges are never quite straight.
    double welle(int i, int s) => .004 * math.sin(i * 1.7 + s * 2.1);
    final orte = <Offset>[], texte = <Offset>[], farben = <Color>[];
    final ecken = <int>[];
    for (var j = 0; j <= n; j++) {
      for (var i = 0; i <= n; i++) {
        final rx = i == 0 || i == n ? welle(j, i) : 0.0;
        final ry = j == 0 || j == n ? welle(i, j + 3) : 0.0;
        orte.add(f.bild(d.u + (i / n * 2 - 1) * d.halbU + rx,
            d.v + (j / n * 2 - 1) * d.halbV + ry));
        if (stoff != null) {
          texte
              .add(Offset(i / n * stoff.bild.width, j / n * stoff.bild.height));
        }
        // A seam a little darker than the cloth.
        final rand = i == 0 || j == 0 || i == n || j == n;
        farben.add(rand ? Color.lerp(farbe, Colors.black, .22)! : farbe);
        if (i < n && j < n) {
          final a = j * (n + 1) + i;
          ecken.addAll([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1]);
        }
      }
    }
    final rand = Path()
      ..addPolygon([
        for (var i = 0; i <= n; i++) orte[i],
        for (var j = 1; j <= n; j++) orte[j * (n + 1) + n],
        for (var i = n - 1; i >= 0; i--) orte[n * (n + 1) + i],
        for (var j = n - 1; j > 0; j--) orte[j * (n + 1)],
      ], true);
    canvas.drawPath(
        rand.shift(const Offset(0, 1.5)),
        Paint()
          ..color = const Color(0x8C000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5));
    if (stoff == null) {
      canvas.drawPath(rand, Paint()..color = farbe);
      return;
    }
    canvas.drawVertices(
        ui.Vertices(ui.VertexMode.triangles, orte,
            textureCoordinates: texte, colors: farben, indices: ecken),
        BlendMode.modulate,
        Paint()
          ..shader = ui.ImageShader(stoff.bild, TileMode.clamp, TileMode.clamp,
              Matrix4.identity().storage,
              filterQuality: FilterQuality.medium));
  }

  void _kontakt(Canvas canvas, AltarPlatz p) {
    void fleck(double breit, double alpha, double weich) => canvas.drawOval(
        Rect.fromCenter(
            center: p.fuss.translate(0, p.ry * .12),
            width: p.rx * 2 * breit,
            height: p.ry * 2 * breit),
        Paint()
          ..color = Colors.black.withValues(alpha: alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, weich));
    fleck(1.28, .3, math.max(2, p.rx * .16));
    fleck(1.02, .55, math.max(.8, p.rx * .04));
  }

  /// Shadows on the table, away from the nearest flames.
  void _schlagschatten(Canvas canvas, AltarPlatz p, List<AltarPlatz> flammen,
      AltarFlaeche f, double dunkel) {
    final d = p.ding;
    final nahe = <(double, AltarPlatz)>[];
    for (final k in flammen) {
      if (identical(k, p)) continue;
      final dx = (d.u - k.ding.u) * altarTischBreite;
      final dy = (d.v - k.ding.v) * altarTischTiefe;
      nahe.add((math.sqrt(dx * dx + dy * dy), k));
    }
    nahe.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (weit, k) in nahe.take(3)) {
      if (weit < .02) continue;
      final ex = (d.u - k.ding.u) * altarTischBreite / weit;
      final ey = (d.v - k.ding.v) * altarTischTiefe / weit;
      final hoch = d.art.hoehe * d.groesse;
      final licht = k.ding.art.hoehe * k.ding.groesse;
      // Rays over the top of the thing, down to the table.
      final lang =
          licht > hoch ? math.min(.4, weit * hoch / (licht - hoch)) : .4;
      final halb = p.rx / f.massstab(d.v);
      Offset ort(double a, double q) => f.bild(
          d.u + (ex * a - ey * q) / altarTischBreite,
          d.v + (ey * a + ex * q) / altarTischTiefe);
      final weg = Path()
        ..addPolygon([
          ort(0, -halb),
          ort(0, halb),
          ort(lang, halb * 1.35),
          ort(lang, -halb * 1.35),
        ], true);
      final staerke =
          (.62 * dunkel * (1 - weit / 1.1)).clamp(0.0, .6) / flammen.length;
      canvas.drawPath(
          weg,
          Paint()
            ..shader = ui.Gradient.linear(ort(0, 0), ort(lang, 0), [
              Colors.black.withValues(alpha: staerke),
              Colors.black.withValues(alpha: 0),
            ])
            ..maskFilter =
                MaskFilter.blur(BlurStyle.normal, math.max(1.5, p.rx * .1)));
    }
  }

  void _ding(Canvas canvas, AltarPlatz p) {
    final d = p.ding, r = p.rahmen;
    if (d.art == AltarArt.foto) return _foto(canvas, p);
    final s = AltarBilder.da(d.art.bild);
    if (s == null) return _ersatz(canvas, p);
    canvas.save();
    if (d.gespiegelt) {
      canvas
        ..translate(p.fuss.dx * 2, 0)
        ..scale(-1, 1);
    }
    final farbe = Paint()..filterQuality = FilterQuality.medium;
    void teil(double von, double bis, double unten) {
      final h = (bis - von) * r.height;
      canvas.drawImageRect(
          s.bild,
          Rect.fromLTRB(s.teil.left, s.teil.top + von * s.teil.height,
              s.teil.right, s.teil.top + bis * s.teil.height),
          Rect.fromLTWH(r.left, unten - h, r.width, h + .5),
          farbe);
    }

    final weg = p._weg(jetzt) / r.height;
    if (weg == 0) {
      teil(0, 1, r.bottom);
    } else {
      // Foot, what is left of the wax, and the top with the wick.
      final w = d.art.wachs;
      if (w[1] < 1) teil(w[1], 1, r.bottom);
      teil(w[0] + weg, w[1], r.bottom - (1 - w[1]) * r.height);
      teil(0, w[0], r.top + (w[0] + weg) * r.height);
    }
    canvas.restore();
  }

  /// A paper print with a white edge.
  void _foto(Canvas canvas, AltarPlatz p) {
    final r = p.rahmen;
    final s = AltarBilder.da(p.ding.foto);
    if (s == null) return _ersatz(canvas, p);
    final rand = r.shortestSide * .05;
    canvas
      ..drawRect(
          r.translate(rand * .22, 0), Paint()..color = const Color(0xFFB9B4AA))
      ..drawRect(r, Paint()..color = const Color(0xFFF4F1EA))
      ..drawImageRect(s.bild, s.teil, r.deflate(rand),
          Paint()..filterQuality = FilterQuality.medium)
      ..drawRect(
          r,
          Paint()
            ..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, const [
              Color(0x26FFFFFF),
              Color(0x00FFFFFF),
              Color(0x1F000000),
            ], const [
              0,
              .45,
              1
            ]));
  }

  /// Until the picture is here: only its name.
  void _ersatz(Canvas canvas, AltarPlatz p) {
    canvas.drawRRect(
        RRect.fromRectAndRadius(p.rahmen, const Radius.circular(8)),
        Paint()..color = const Color(0x59FFFFFF));
    final t = TextPainter(
      text: TextSpan(
          text: p.ding.art.titel,
          style: const TextStyle(color: Colors.white, fontSize: 14)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 2,
    )..layout(maxWidth: math.max(60, p.rahmen.width));
    t
      ..paint(canvas, p.rahmen.center - Offset(t.width / 2, t.height / 2))
      ..dispose();
  }

  void _flamme(Canvas canvas, AltarPlatz p, AltarFlaeche f) {
    final m = p.docht(jetzt);
    final z = _zittern(p);
    final h = f.massstab(p.ding.v) * .052 * z;
    final t = takt.value + p.ding.id.hashCode % 97;
    final s = AltarBilder.da(altarFlamme);
    canvas
      ..save()
      // The foot of the flame hides the tip of the wick.
      ..translate(m.dx, m.dy + h * .14)
      ..skew(.05 * math.sin(t * 1.1) + .02 * math.sin(t * 3.7), 0);
    if (s != null) {
      final b = h * s.verhaeltnis;
      canvas.drawImageRect(
          s.bild,
          s.teil,
          Rect.fromLTWH(-b / 2, -h, b, h),
          Paint()
            ..blendMode = BlendMode.screen
            ..filterQuality = FilterQuality.medium);
    } else {
      final b = h * .32;
      canvas.drawPath(
          Path()
            ..moveTo(0, -h)
            ..cubicTo(b * .35, -h * .6, b, -h * .35, b * .6, -h * .1)
            ..quadraticBezierTo(0, h * .06, -b * .6, -h * .1)
            ..cubicTo(-b, -h * .35, -b * .35, -h * .6, 0, -h),
          Paint()
            ..shader = ui.Gradient.linear(Offset(0, -h), Offset.zero, const [
              Color(0xFFFFB347),
              Color(0xFFFFF3C4),
              Color(0xFF8FA8E8),
            ], const [
              0,
              .55,
              1
            ])
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .8));
    }
    canvas.restore();
  }
}
