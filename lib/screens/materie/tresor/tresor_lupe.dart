// The magnifier and the slider: a photo or a page to zoom into with two
// fingers or a double tap, and two releases of the same page on top of each
// other, the older one pushed aside by a handle.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_mappe.dart';

/// Zoom a double tap goes to.
const tresorLupeStufe = 3.0;

/// Target of a double tap at [stelle]: in when not zoomed, else back.
Matrix4 tresorLupeZiel(Matrix4 jetzt, Offset stelle) {
  if (jetzt.getMaxScaleOnAxis() > 1.01) return Matrix4.identity();
  return Matrix4.identity()
    ..translateByDouble(-stelle.dx * (tresorLupeStufe - 1),
        -stelle.dy * (tresorLupeStufe - 1), 0, 1)
    ..scaleByDouble(tresorLupeStufe, tresorLupeStufe, 1, 1);
}

/// [child] zoomable with two fingers; a double tap zooms in at that spot
/// and the next one back out.
class TresorLupe extends StatefulWidget {
  const TresorLupe({super.key, required this.child, this.maxScale = 8});
  final Widget child;
  final double maxScale;

  @override
  State<TresorLupe> createState() => _TresorLupeState();
}

class _TresorLupeState extends State<TresorLupe>
    with SingleTickerProviderStateMixin {
  final _zoom = TransformationController();
  late final _flug = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 260));
  Animation<Matrix4>? _weg;
  Offset _stelle = Offset.zero;

  @override
  void initState() {
    super.initState();
    _flug.addListener(() {
      final w = _weg;
      if (w != null) _zoom.value = w.value;
    });
  }

  @override
  void dispose() {
    _flug.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _doppelt() {
    final z = tresorLupeZiel(_zoom.value, _stelle);
    if (MediaQuery.disableAnimationsOf(context)) {
      _zoom.value = z;
      return;
    }
    _weg = Matrix4Tween(begin: _zoom.value, end: z)
        .animate(CurvedAnimation(parent: _flug, curve: Curves.easeOutCubic));
    unawaited(_flug.forward(from: 0));
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onDoubleTapDown: (d) => _stelle = d.localPosition,
        onDoubleTap: _doppelt,
        child: InteractiveViewer(
          transformationController: _zoom,
          maxScale: widget.maxScale,
          child: widget.child,
        ),
      );
}

/// A picture on its own screen, zoomable.
class TresorLupeScreen extends StatelessWidget {
  const TresorLupeScreen(this.titel, this.url, {super.key, this.nachweis = ''});
  final String titel;
  final String url;
  final String nachweis;

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: WBWorld.materie,
        appBar: WBGlassAppBar(world: WBWorld.materie, title: titel),
        body: Column(children: [
          Expanded(
            child: Semantics(
              image: true,
              label: '$titel. Mit zwei Fingern oder doppeltem Tippen '
                  'vergrößern.',
              child: TresorLupe(
                child: SizedBox.expand(
                    child:
                        tresorNetzBild(url, fit: BoxFit.contain, scharf: true)),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Text(
                  [
                    'Doppelt tippen oder mit zwei Fingern ziehen zum Vergrößern.',
                    if (nachweis.isNotEmpty) 'Bild: $nachweis',
                  ].join('\n'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ),
          ),
        ]),
      );
}

/// Two pictures on top of each other: left of the handle the older one,
/// right of it the newer one.
class TresorVorherNachher extends StatelessWidget {
  const TresorVorherNachher(
      {super.key,
      required this.vorher,
      required this.nachher,
      required this.anteil,
      this.onAnteil,
      this.vorherText = 'Vorher',
      this.nachherText = 'Nachher'});
  final String vorher;
  final String nachher;

  /// Share of the width the older picture covers, 0 to 1.
  final double anteil;
  final ValueChanged<double>? onAnteil;
  final String vorherText;
  final String nachherText;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final x = (anteil.clamp(0.0, 1.0) * w).toDouble();
        void setze(Offset p) => onAnteil?.call((p.dx / w).clamp(0.0, 1.0));
        Widget marke(String t, Alignment a) => Align(
              alignment: a,
              child: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: const Color(0xCC000000),
                    borderRadius: BorderRadius.circular(6)),
                child: Text(t,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ),
            );
        return GestureDetector(
          onTapDown: onAnteil == null ? null : (d) => setze(d.localPosition),
          onHorizontalDragUpdate:
              onAnteil == null ? null : (d) => setze(d.localPosition),
          child: Stack(fit: StackFit.expand, children: [
            ColoredBox(
                color: const Color(0xFFE9DCBE),
                child: tresorNetzBild(nachher, fit: BoxFit.contain)),
            ClipRect(
              clipper: _Links(x),
              child: ColoredBox(
                  color: const Color(0xFFE9DCBE),
                  child: tresorNetzBild(vorher, fit: BoxFit.contain)),
            ),
            if (x > 70) marke(vorherText, Alignment.topLeft),
            if (w - x > 70) marke(nachherText, Alignment.topRight),
            Positioned(
              left: x - 1.5,
              top: 0,
              bottom: 0,
              child: Container(width: 3, color: const Color(0xFFEBBE3A)),
            ),
            Positioned(
              left: x - 20,
              top: 0,
              bottom: 0,
              child: const Center(
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: Color(0xFFEBBE3A),
                  child: Icon(Icons.swap_horiz_rounded,
                      color: Color(0xFF1A140D)),
                ),
              ),
            ),
          ]),
        );
      });
}

class _Links extends CustomClipper<Rect> {
  const _Links(this.x);
  final double x;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, 0, x, size.height);

  @override
  bool shouldReclip(_Links old) => old.x != x;
}

/// The slider with a real slider below it, so it also works without
/// dragging on the picture.
class TresorSchieber extends StatefulWidget {
  const TresorSchieber(
      {super.key,
      required this.vorher,
      required this.nachher,
      this.vorherText = 'Vorher',
      this.nachherText = 'Nachher',
      this.hoehe = 360,
      this.start = 0.5,
      this.gross});
  final String vorher;
  final String nachher;
  final String vorherText;
  final String nachherText;
  final double hoehe;
  final double start;

  /// Opens the big view; null hides the button.
  final VoidCallback? gross;

  @override
  State<TresorSchieber> createState() => _TresorSchieberState();
}

class _TresorSchieberState extends State<TresorSchieber> {
  late double _anteil = widget.start;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: widget.hoehe,
            child: ExcludeSemantics(
              child: TresorVorherNachher(
                vorher: widget.vorher,
                nachher: widget.nachher,
                anteil: _anteil,
                vorherText: widget.vorherText,
                nachherText: widget.nachherText,
                onAnteil: (v) => setState(() => _anteil = v),
              ),
            ),
          ),
        ),
        Row(children: [
          Expanded(
            child: Slider(
              value: _anteil,
              label: '${(_anteil * 100).round()} %',
              semanticFormatterCallback: (v) =>
                  '${(v * 100).round()} Prozent ${widget.vorherText}',
              onChanged: (v) => setState(() => _anteil = v),
            ),
          ),
          if (widget.gross != null)
            IconButton(
              tooltip: 'Groß ansehen',
              onPressed: widget.gross,
              icon: const Icon(Icons.zoom_in, color: Colors.white70),
            ),
        ]),
      ]);
}

/// The slider over the whole screen, zoomable.
class TresorSchieberScreen extends StatefulWidget {
  const TresorSchieberScreen(
      {super.key,
      required this.titel,
      required this.vorher,
      required this.nachher,
      this.vorherText = 'Vorher',
      this.nachherText = 'Nachher'});
  final String titel;
  final String vorher;
  final String nachher;
  final String vorherText;
  final String nachherText;

  @override
  State<TresorSchieberScreen> createState() => _TresorSchieberScreenState();
}

class _TresorSchieberScreenState extends State<TresorSchieberScreen> {
  double _anteil = 0.5;

  @override
  Widget build(BuildContext context) => WBScaffold(
        world: WBWorld.materie,
        appBar: WBGlassAppBar(world: WBWorld.materie, title: widget.titel),
        body: Column(children: [
          Expanded(
            child: ExcludeSemantics(
              child: TresorLupe(
                child: TresorVorherNachher(
                    vorher: widget.vorher,
                    nachher: widget.nachher,
                    anteil: _anteil,
                    vorherText: widget.vorherText,
                    nachherText: widget.nachherText),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Row(children: [
                Text(widget.vorherText,
                    style: const TextStyle(color: Colors.white70)),
                Expanded(
                  child: Slider(
                    value: _anteil,
                    semanticFormatterCallback: (v) =>
                        '${(v * 100).round()} Prozent ${widget.vorherText}',
                    onChanged: (v) => setState(() => _anteil = v),
                  ),
                ),
                Text(widget.nachherText,
                    style: const TextStyle(color: Colors.white70)),
              ]),
            ),
          ),
        ]),
      );
}
