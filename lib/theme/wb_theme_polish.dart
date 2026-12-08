import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'wb_cinematic_tokens.dart';

/// Semantic signal colors shared by all worlds (success/warning/error/info).
///
/// Use these instead of ad-hoc `Colors.green` / `Color(0xFF...)` so status
/// feedback looks identical everywhere and stays readable in dark + light.
class WBSemantic {
  const WBSemantic._();

  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);
  static const Color info = Color(0xFF60A5FA);

  // Darker variants for light backgrounds (WCAG AA on white).
  static const Color successOnLight = Color(0xFF047857);
  static const Color warningOnLight = Color(0xFFB45309);
  static const Color errorOnLight = Color(0xFFB91C1C);
  static const Color infoOnLight = Color(0xFF1D4ED8);

  static bool _isLight(BuildContext c) =>
      Theme.of(c).brightness == Brightness.light;

  static Color successOf(BuildContext c) =>
      _isLight(c) ? successOnLight : success;
  static Color warningOf(BuildContext c) =>
      _isLight(c) ? warningOnLight : warning;
  static Color errorOf(BuildContext c) => _isLight(c) ? errorOnLight : error;
  static Color infoOf(BuildContext c) => _isLight(c) ? infoOnLight : info;
}

/// Maps the world identifiers used across the codebase ('materie',
/// 'energie', 'spirit', 'vorhang', 'ursprung') to [WBWorld].
WBWorld wbWorldFromString(String? world) {
  switch ((world ?? '').toLowerCase()) {
    case 'materie':
      return WBWorld.materie;
    case 'energie':
    case 'spirit':
      return WBWorld.energie;
    case 'vorhang':
      return WBWorld.vorhang;
    case 'ursprung':
      return WBWorld.ursprung;
    default:
      return WBWorld.neutral;
  }
}

/// Gradient helpers on a world palette.
extension WBWorldPaletteX on WBWorldPalette {
  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [deep, primary],
      );

  LinearGradient get softGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          primary.withValues(alpha: 0.28),
          primary.withValues(alpha: 0.06),
        ],
      );
}

/// Centralised haptic vocabulary. Keep it subtle: haptics should confirm,
/// never distract.
class WBHaptics {
  const WBHaptics._();

  /// Regular taps on cards, list tiles, chips.
  static void tap() {
    if (kIsWeb) return;
    HapticFeedback.selectionClick();
  }

  /// Tab / segment / world switches.
  static void select() {
    if (kIsWeb) return;
    HapticFeedback.lightImpact();
  }

  /// Confirmations (saved, unlocked, completed).
  static void success() {
    if (kIsWeb) return;
    HapticFeedback.mediumImpact();
  }

  /// Destructive or blocking feedback.
  static void warning() {
    if (kIsWeb) return;
    HapticFeedback.heavyImpact();
  }
}

/// Cinematic page transition: incoming page fades in while rising a few
/// pixels and settling from 98% scale; the outgoing page dims slightly.
/// Short (350ms) so navigation still feels instant.
class WBPageTransitionsBuilder extends PageTransitionsBuilder {
  const WBPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 350);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 280);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(
      parent: animation,
      curve: WBMotion.enterCurve,
      reverseCurve: Curves.easeInCubic,
    );
    final exit = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.6).animate(exit),
      child: FadeTransition(
        opacity: enter,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(enter),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1).animate(enter),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Raised key for all buttons, whatever their colour: lit upper edge, shaded
/// lower edge; turned round while pressed, so the key sinks in.
Widget wbKeyRelief(
    BuildContext context, Set<WidgetState> states, Widget? child) {
  if (states.contains(WidgetState.disabled)) {
    return child ?? const SizedBox.shrink();
  }
  final down = states.contains(WidgetState.pressed);
  const light = Color(0x38FFFFFF);
  const dark = Color(0x52000000);
  return DecoratedBox(
    decoration: const WBKeyFinish(),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: down
              ? const [dark, Color(0x1F000000), Color(0x14FFFFFF)]
              : const [light, Color(0x00FFFFFF), Color(0x00000000), dark],
          stops: down ? const [0, 0.5, 1] : const [0, 0.22, 0.6, 1],
        ),
      ),
      child: child,
    ),
  );
}

/// Applies the shared component layer (chips, list tiles, switches, sliders,
/// tabs, progress, tooltips, menus, transitions, tap targets) on top of a
/// base theme so every screen gets a consistent premium look without being
/// edited individually.
ThemeData wbPolishTheme(ThemeData base) {
  final isDark = base.brightness == Brightness.dark;
  final tokens = isDark ? WBCinematic.dark : WBCinematic.light;
  final accent = base.colorScheme.primary;
  final onBg = isDark ? Colors.white : const Color(0xFF1A1A2E);
  final stroke = tokens.glassStroke;

  const pageTransitions = PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: WBPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: WBPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: WBPageTransitionsBuilder(),
      TargetPlatform.fuchsia: WBPageTransitionsBuilder(),
    },
  );

  return base.copyWith(
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: (base.elevatedButtonTheme.style ?? const ButtonStyle())
          .copyWith(backgroundBuilder: wbKeyRelief),
    ),
    pageTransitionsTheme: pageTransitions,
    // P5: guarantee 48dp touch targets for Material controls.
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    splashFactory: kIsWeb ? InkRipple.splashFactory : InkSparkle.splashFactory,
    chipTheme: ChipThemeData(
      backgroundColor: onBg.withValues(alpha: 0.06),
      selectedColor: accent.withValues(alpha: 0.22),
      side: BorderSide(color: stroke),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WBRadius.pill),
      ),
      labelStyle: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: onBg,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      showCheckmark: false,
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WBRadius.sm),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      minVerticalPadding: 10,
      iconColor: onBg.withValues(alpha: 0.8),
      titleTextStyle: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: onBg,
      ),
      subtitleTextStyle: GoogleFonts.inter(
        fontSize: 13,
        height: 1.35,
        color: onBg.withValues(alpha: 0.65),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? accent : null,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.transparent : stroke,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: accent,
      inactiveTrackColor: accent.withValues(alpha: 0.18),
      thumbColor: accent,
      overlayColor: accent.withValues(alpha: 0.14),
      trackHeight: 5,
      thumbShape: const WBKnobShape(),
      trackShape: const WBRodTrackShape(),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent,
      linearTrackColor: accent.withValues(alpha: 0.15),
      circularTrackColor: Colors.transparent,
      linearMinHeight: 4,
      borderRadius: BorderRadius.circular(WBRadius.pill),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: onBg,
      unselectedLabelColor: onBg.withValues(alpha: 0.55),
      indicatorColor: accent,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
      unselectedLabelStyle:
          GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: tokens.glassElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: stroke),
      ),
      textStyle: GoogleFonts.inter(fontSize: 12, color: onBg),
      waitDuration: const Duration(milliseconds: 400),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: isDark ? tokens.bgSurface : Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shape: WBSlabShape(
        borderRadius: BorderRadius.circular(WBRadius.md),
        side: BorderSide(color: stroke),
      ),
      textStyle: GoogleFonts.inter(fontSize: 14, color: onBg),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundBuilder: wbKeyRelief,
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: WBSlabShape(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        side: BorderSide(color: stroke, width: 1.2),
        shape: WBSlabShape(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: accent.withValues(alpha: 0.22),
        side: BorderSide(color: stroke),
        textStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? tokens.bgSurface : Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: accent.withValues(alpha: 0.22),
      elevation: 0,
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(
        GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    ),
    badgeTheme: BadgeThemeData(
      backgroundColor: isDark ? WBSemantic.error : WBSemantic.errorOnLight,
      textStyle: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w700),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(onBg.withValues(alpha: 0.25)),
      radius: const Radius.circular(8),
      thickness: const WidgetStatePropertyAll(4),
    ),
  );
}
