// Pages on a wide window (PC, tablet on its side): the content stays in a
// column that is pleasant to read, photos and films fill the window.

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show BoxHitTestResult;
import 'package:flutter/widgets.dart';

const double kWbColumn = 860;

bool wbIsWide(BuildContext context) => MediaQuery.sizeOf(context).width > 900;

/// Side margin that centres content of [width] on a wide window.
double wbSide(BuildContext context, double margin, {double width = 1120}) =>
    math.max(margin, (MediaQuery.sizeOf(context).width - width) / 2 + margin);

class WbColumn extends StatefulWidget {
  const WbColumn({super.key, this.fullWidth = false, required this.child});

  /// For maps and pages that arrange themselves.
  final bool fullWidth;
  final Widget child;

  @override
  State<WbColumn> createState() => _WbColumnState();
}

class _WbColumnState extends State<WbColumn> {
  final _column = GlobalKey();

  /// The mouse wheel beside the column scrolls the column.
  void _scroll(PointerSignalEvent event) {
    final box = _column.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final at = box.globalToLocal(event.position);
    if (at.dx >= 0 && at.dx <= box.size.width) return;
    final hits = BoxHitTestResult();
    box.hitTest(hits, position: Offset(box.size.width / 2, at.dy));
    for (final hit in hits.path) {
      hit.target.handleEvent(event.transformed(hit.transform), hit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final wide = !widget.fullWidth && media.size.width > 900;
    // The same tree for both sizes, so resizing keeps the open page.
    return Listener(
      behavior:
          wide ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
      onPointerSignal: wide ? _scroll : null,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          key: _column,
          width: wide ? kWbColumn : double.infinity,
          child: MediaQuery(
            data: wide
                ? media.copyWith(size: Size(kWbColumn, media.size.height))
                : media,
            child: Align(alignment: Alignment.topLeft, child: widget.child),
          ),
        ),
      ),
    );
  }
}

/// App bar whose buttons line up with the column.
class WbColumnBar extends StatelessWidget implements PreferredSizeWidget {
  const WbColumnBar({super.key, required this.bar, this.wall});

  final PreferredSizeWidget bar;
  final Decoration? wall;

  @override
  Size get preferredSize => bar.preferredSize;

  @override
  Widget build(BuildContext context) {
    if (!wbIsWide(context)) return bar;
    final row = Center(
      child: SizedBox(width: kWbColumn, height: double.infinity, child: bar),
    );
    return wall == null ? row : DecoratedBox(decoration: wall!, child: row);
  }
}
