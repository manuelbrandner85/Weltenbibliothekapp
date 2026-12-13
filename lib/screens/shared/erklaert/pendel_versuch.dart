// Double pendulum to push. Two of them start with almost the same push, so
// that one can watch how a tiny difference grows.

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/wb/wb_craft.dart';
import '../../../widgets/welten/wissen_bausteine.dart';

/// Two rods of one metre with equal weights at their ends.
class DoppelPendel {
  DoppelPendel(this.a, this.b);

  double a;
  double b;
  double _va = 0;
  double _vb = 0;

  static const _g = 9.81;

  static List<double> _kraft(double a, double b, double va, double vb) {
    final d = a - b;
    final nenner = 3 - math.cos(2 * d);
    final aa = (-3 * _g * math.sin(a) -
            _g * math.sin(a - 2 * b) -
            2 * math.sin(d) * (vb * vb + va * va * math.cos(d))) /
        nenner;
    final ab = 2 *
        math.sin(d) *
        (2 * va * va + 2 * _g * math.cos(a) + vb * vb * math.cos(d)) /
        nenner;
    return [va, vb, aa, ab];
  }

  /// One step after Runge and Kutta.
  void schritt(double dt) {
    final y = [a, b, _va, _vb];
    List<double> f(List<double> s) => _kraft(s[0], s[1], s[2], s[3]);
    List<double> plus(List<double> k, double h) =>
        [for (var i = 0; i < 4; i++) y[i] + k[i] * h];
    final k1 = f(y);
    final k2 = f(plus(k1, dt / 2));
    final k3 = f(plus(k2, dt / 2));
    final k4 = f(plus(k3, dt));
    for (var i = 0; i < 4; i++) {
      y[i] += dt / 6 * (k1[i] + 2 * k2[i] + 2 * k3[i] + k4[i]);
    }
    a = y[0];
    b = y[1];
    _va = y[2];
    _vb = y[3];
  }

  /// Total energy per kilogram; stays the same without friction.
  double get energie {
    final va2 = _va * _va;
    final vb2 = _vb * _vb;
    return va2 +
        vb2 / 2 +
        _va * _vb * math.cos(a - b) -
        2 * _g * math.cos(a) -
        _g * math.cos(b);
  }
}

class PendelVersuch extends StatefulWidget {
  const PendelVersuch({super.key});

  @override
  State<PendelVersuch> createState() => _PendelVersuchState();
}

class _PendelVersuchState extends State<PendelVersuch>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _bild = ValueNotifier(0);
  Duration _zuletzt = Duration.zero;
  double _a = 2;
  late DoppelPendel _eins;
  late DoppelPendel _zwei;

  @override
  void initState() {
    super.initState();
    _stelle();
    _ticker = createTicker(_weiter);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _bild.dispose();
    super.dispose();
  }

  void _stelle() {
    _eins = DoppelPendel(_a, _a);
    // A thousandth of a radian, less than a tenth of a degree.
    _zwei = DoppelPendel(_a + 0.001, _a);
  }

  void _weiter(Duration t) {
    final dt = math.min((t - _zuletzt).inMicroseconds / 1e6, 0.05);
    _zuletzt = t;
    const teil = 1 / 480;
    for (var rest = dt; rest > 0; rest -= teil) {
      _eins.schritt(math.min(rest, teil));
      _zwei.schritt(math.min(rest, teil));
    }
    _bild.value++;
  }

  void _starte() {
    _zuletzt = Duration.zero;
    _ticker.start();
    setState(() {});
  }

  void _halte() {
    _ticker.stop();
    setState(() {});
  }

  void _ziehe(Offset p, Size s) {
    if (_ticker.isActive) _ticker.stop();
    final v = p - Offset(s.width / 2, s.height * 0.42);
    if (v.distance < 12) return;
    setState(() {
      _a = math.atan2(v.dx, v.dy);
      _stelle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final an = _ticker.isActive;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Doppelpendel zum Anstoßen'),
        const Text(
          'Zieh die Pendel mit dem Finger in eine Höhe und lass sie los. Das '
          'goldene und das silberne Pendel starten fast gleich. Der '
          'Unterschied ist kleiner als ein Zehntel Grad.',
          style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(builder: (context, box) {
            final s = box.biggest;
            return Semantics(
              label: 'Zwei Doppelpendel vor einer Schiefertafel',
              child: GestureDetector(
                onPanStart: (d) => _ziehe(d.localPosition, s),
                onPanUpdate: (d) => _ziehe(d.localPosition, s),
                child: WBBoard.slate(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: s,
                      painter: _PendelBild(_eins, _zwei, _bild),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 10, runSpacing: 8, children: [
          FilledButton(
            onPressed: an ? _halte : _starte,
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEBBE3A),
                foregroundColor: Colors.black),
            child: Text(an ? 'Anhalten' : 'Loslassen'),
          ),
          OutlinedButton(
            onPressed: () {
              if (an) _ticker.stop();
              setState(_stelle);
            },
            child: const Text('Noch einmal von vorn',
                style: TextStyle(color: Colors.white)),
          ),
        ]),
      ],
    );
  }
}

class _PendelBild extends CustomPainter {
  _PendelBild(this.eins, this.zwei, Listenable neu) : super(repaint: neu);
  final DoppelPendel eins;
  final DoppelPendel zwei;

  @override
  void paint(Canvas canvas, Size size) {
    final mitte = Offset(size.width / 2, size.height * 0.42);
    final l = size.width * 0.2;
    void male(DoppelPendel p, WBMetal metall, Color kugel) {
      final m = mitte + Offset(math.sin(p.a), math.cos(p.a)) * l;
      final u = m + Offset(math.sin(p.b), math.cos(p.b)) * l;
      craftRod(
          canvas,
          Path()
            ..moveTo(mitte.dx, mitte.dy)
            ..lineTo(m.dx, m.dy)
            ..lineTo(u.dx, u.dy),
          size.width * 0.014,
          metal: metall,
          step: 12);
      for (final o in [m, u]) {
        craftBall(canvas,
            Rect.fromCircle(center: o, radius: size.width * 0.035), kugel);
      }
    }

    male(zwei, WBMetal.silber, const Color(0xFFC8CDD4));
    male(eins, WBMetal.messing, const Color(0xFFD9A93A));
    craftBall(
        canvas,
        Rect.fromCircle(center: mitte, radius: size.width * 0.018),
        const Color(0xFF8D9096));
  }

  @override
  bool shouldRepaint(_PendelBild old) => old.eins != eins || old.zwei != zwei;
}
