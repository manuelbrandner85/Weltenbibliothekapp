import 'dart:ui';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../wb/wb_box_decoration.dart';
import '../world_switcher_pill.dart';
import '../wissen/mentor_begleiter.dart';

/// Glassmorphic Welt-AppBar mit subtiler Welt-Akzent-Linie unten.
///
/// Höhe = kToolbarHeight (56) + Statusbar (+ optional `bottom`).
/// Implementiert `PreferredSizeWidget`, kann direkt in `Scaffold(appBar:)`.
class WBGlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final List<Widget> actions;
  final Widget? leading;
  final WBWorld world;
  final bool centerTitle;
  final bool showAccentLine;

  /// Optionaler Bottom-Slot (z.B. `TabBar`). Erweitert `preferredSize`
  /// um die Höhe des Widgets — analog zum Material-`AppBar.bottom`.
  final PreferredSizeWidget? bottom;

  /// Wenn true und `world` ist konkret (materie/energie/vorhang/ursprung),
  /// wird ein 4-Quadrant-Pill in den Actions-Slot eingefügt mit dem
  /// User direkt zwischen den Welten springen kann.
  final bool showWorldSwitcher;

  /// The world's mentor is one tap away on every page of a world. Pages that
  /// already are a conversation with him turn this off.
  final bool showMentor;

  const WBGlassAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions = const [],
    this.leading,
    this.world = WBWorld.neutral,
    this.centerTitle = false,
    this.showAccentLine = true,
    this.bottom,
    this.showWorldSwitcher = false,
    this.showMentor = true,
  });

  /// World names stay on one line next to the world switcher. Without room
  /// for readable letters the name is left out, the switcher marks the world.
  Widget? _oneLine(Widget? title) => title == null || !showWorldSwitcher
      ? title
      : LayoutBuilder(
          builder: (_, box) => box.maxWidth < 48
              ? const SizedBox.shrink()
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: title,
                ),
        );

  String? get _worldKey {
    switch (world) {
      case WBWorld.materie:
        return 'materie';
      case WBWorld.energie:
        return 'energie';
      case WBWorld.vorhang:
        return 'vorhang';
      case WBWorld.ursprung:
        return 'ursprung';
      case WBWorld.neutral:
        return null;
    }
  }

  @override
  Size get preferredSize {
    final bottomHeight = bottom?.preferredSize.height ?? 0.0;
    return Size.fromHeight(kToolbarHeight + bottomHeight);
  }

  @override
  Widget build(BuildContext context) {
    final wb = context.wb;
    final bottomHeight = bottom?.preferredSize.height ?? 0.0;
    // v5.44.6: theme-aware Title/Icon-Farbe. Im Dark-Mode weiss,
    // im Light-Mode dunkel (sonst unsichtbar auf weiss-frosted Glas).
    final isLight = Theme.of(context).brightness == Brightness.light;
    final onGlassColor = isLight ? const Color(0xFF1A1A2E) : Colors.white;
    final titleArea = Align(
      alignment: centerTitle ? Alignment.center : Alignment.centerLeft,
      child: _oneLine(titleWidget) ??
          (title == null
              ? const SizedBox.shrink()
              : Text(
                  title!,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    color: onGlassColor,
                  ),
                )),
    );
    final trailing = <Widget>[
      ...actions,
      if (showMentor && _worldKey != null) MentorKnopf(world: world),
      if (showWorldSwitcher && _worldKey != null)
        WorldSwitcherPill(currentWorld: _worldKey!),
      const SizedBox(width: WBSpace.sm),
    ];

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: wb.blurMedium, sigmaY: wb.blurMedium),
        child: Container(
          decoration: BoxDecoration(color: wb.glassElevated),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration:
                      WBPageDecoration(world == WBWorld.neutral ? null : world),
                ),
              ),
              SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: kToolbarHeight,
                      child: Row(
                        children: [
                          if (leading != null)
                            leading!
                          else if (Navigator.of(context).canPop())
                            IconButton(
                              tooltip: 'Zurück',
                              icon: Icon(Icons.arrow_back, color: onGlassColor),
                              onPressed: () => Navigator.of(context).maybePop(),
                            )
                          else
                            const SizedBox(width: WBSpace.lg),
                          Expanded(
                            child: showWorldSwitcher && _worldKey != null
                                ? _TitleAndTrailing(
                                    title: titleArea,
                                    trailing: trailing,
                                  )
                                : Row(
                                    children: [
                                      Expanded(child: titleArea),
                                      ...trailing,
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                    if (bottom != null)
                      SizedBox(
                        height: bottomHeight,
                        child: bottom!,
                      ),
                  ],
                ),
              ),
              if (showAccentLine)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 1,
                  child: IgnorePointer(
                    child: Container(
                      color: onGlassColor.withValues(alpha: 0.07),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Title on the left, actions + mentor + world switcher on the right. The
/// right group keeps its natural size and is only scaled down as a whole on
/// phones too narrow for it, so the head bar never overflows; the title
/// takes what is left (and is hidden by [WBGlassAppBar._oneLine] when tiny).
class _TitleAndTrailing extends StatelessWidget {
  final Widget title;
  final List<Widget> trailing;

  const _TitleAndTrailing({required this.title, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => Row(
        children: [
          Expanded(child: title),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(mainAxisSize: MainAxisSize.min, children: trailing),
            ),
          ),
        ],
      ),
    );
  }
}
