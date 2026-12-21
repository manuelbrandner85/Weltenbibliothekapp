// Golden frame around the one exclusive thing of a page.

import 'package:flutter/material.dart';

/// Polished gold: dark, bright, dark, like light on a metal edge.
const wbGoldVerlauf = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0xFF7A5518),
    Color(0xFFF6DE96),
    Color(0xFFB07E2A),
    Color(0xFFFBEBB4),
    Color(0xFF8A6420),
  ],
  stops: [0, 0.24, 0.5, 0.76, 1],
);

class WBGoldRahmen extends StatelessWidget {
  const WBGoldRahmen(
      {super.key, required this.child, this.radius = 18, this.breite = 3});
  final Widget child;
  final double radius;
  final double breite;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: wbGoldVerlauf,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(color: Color(0x55EBBE3A), blurRadius: 14),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(breite),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius - breite),
            child: child,
          ),
        ),
      );
}
