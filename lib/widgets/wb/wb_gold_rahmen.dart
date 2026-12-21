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

/// The theme around [context] with gold in place of its main colour, for the
/// buttons and chips of a golden room.
ThemeData wbGoldThema(BuildContext context) {
  const gold = Color(0xFFE7C15A);
  const hell = Color(0xFFF6DE96);
  const tinte = Color(0xFF1C1405);
  final t = Theme.of(context);
  return t.copyWith(
    colorScheme: t.colorScheme.copyWith(
      primary: gold,
      onPrimary: tinte,
      secondary: gold,
      onSecondary: tinte,
      primaryContainer: gold,
      onPrimaryContainer: tinte,
      secondaryContainer: const Color(0xFF4A3A14),
      onSecondaryContainer: hell,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
          backgroundColor: gold, foregroundColor: tinte),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: hell,
        backgroundColor: const Color(0x66120D08),
        side: const BorderSide(color: Color(0x99E7C15A)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: hell)),
    chipTheme: t.chipTheme.copyWith(
      backgroundColor: const Color(0xB3120D08),
      selectedColor: const Color(0xFF4A3A14),
      checkmarkColor: hell,
      side: const BorderSide(color: Color(0x66E7C15A)),
    ),
  );
}
