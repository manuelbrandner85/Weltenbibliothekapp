// Two pictures of the same size, one over the other, with a line to move.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

/// Shows [oben] left of the line and [unten] right of it. The line follows
/// the finger and a slider below, which a screen reader can move too.
class SchieberVergleich extends StatefulWidget {
  const SchieberVergleich({
    super.key,
    required this.oben,
    required this.unten,
    required this.links,
    required this.rechts,
    required this.beschreibung,
    required this.verhaeltnis,
    this.ziehen = true,
    this.start = 0.5,
  });

  final Widget oben;
  final Widget unten;

  /// Names of the two states.
  final String links;
  final String rechts;

  /// Read out by a screen reader.
  final String beschreibung;

  /// Width divided by height.
  final double verhaeltnis;

  /// False when the picture itself needs the finger, such as a map.
  final bool ziehen;
  final double start;

  @override
  State<SchieberVergleich> createState() => _SchieberVergleichState();
}

class _SchieberVergleichState extends State<SchieberVergleich> {
  late double _bei = widget.start;

  void _setze(double v) => setState(() => _bei = v.clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(
          label: widget.beschreibung,
          image: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: widget.verhaeltnis,
              child: LayoutBuilder(builder: (context, c) {
                final w = c.maxWidth;
                final flaeche = Stack(fit: StackFit.expand, children: [
                  widget.unten,
                  ClipRect(clipper: _LinkeSeite(_bei), child: widget.oben),
                  Positioned(
                    left: w * _bei - 1.5,
                    top: 0,
                    bottom: 0,
                    width: 3,
                    child: const IgnorePointer(
                        child: ColoredBox(color: Color(0xFFEBBE3A))),
                  ),
                ]);
                if (!widget.ziehen) return flaeche;
                return GestureDetector(
                  excludeFromSemantics: true,
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => _setze(d.localPosition.dx / w),
                  onHorizontalDragUpdate: (d) =>
                      _setze(d.localPosition.dx / w),
                  child: flaeche,
                );
              }),
            ),
          ),
        ),
        Slider(
          value: _bei,
          onChanged: _setze,
          semanticFormatterCallback: (v) =>
              '${(v * 100).round()} Prozent ${widget.links}',
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(widget.links, style: _name)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(widget.rechts,
                  textAlign: TextAlign.end, style: _name)),
        ]),
      ]);
}

const _name =
    TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600);

class _LinkeSeite extends CustomClipper<Rect> {
  const _LinkeSeite(this.anteil);
  final double anteil;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * anteil, size.height);

  @override
  bool shouldReclip(_LinkeSeite alt) => alt.anteil != anteil;
}
