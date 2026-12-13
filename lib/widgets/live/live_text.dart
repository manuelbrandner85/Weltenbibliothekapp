/// Shared text sizes for the live area (in-call chat, tool panels,
/// subtitles, co-watch, dates and the live head). One place, so every part
/// of the live room reads the same.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

/// Reading size for every body text in the live area.
const double kLiveTextSize = 16;

/// Headings stay a bit larger so the order stays visible.
const double kLiveTitleSize = 18;

/// Small side info (time stamps, counters) stays smaller on purpose.
const double kLiveMetaSize = 13;

/// Gives buttons, chips, menus and tooltips inside [child] the live
/// reading size, so their labels match the texts around them. Buttons that
/// set their own text style keep it.
class LiveTextTheme extends StatelessWidget {
  const LiveTextTheme({super.key, required this.child});

  final Widget child;

  /// The theme used by [LiveTextTheme], also for sheets and dialogs that
  /// are opened from the live area.
  static ThemeData of(BuildContext context) {
    final theme = Theme.of(context);
    final label = (theme.textTheme.labelLarge ?? const TextStyle())
        .copyWith(fontSize: kLiveTextSize);
    final button = ButtonStyle(textStyle: WidgetStatePropertyAll(label));
    return theme.copyWith(
      textButtonTheme: TextButtonThemeData(
        style: theme.textButtonTheme.style?.merge(button) ?? button,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: theme.filledButtonTheme.style?.merge(button) ?? button,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: theme.outlinedButtonTheme.style?.merge(button) ?? button,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: theme.elevatedButtonTheme.style?.merge(button) ?? button,
      ),
      chipTheme: theme.chipTheme.copyWith(
        labelStyle: (theme.chipTheme.labelStyle ?? label)
            .copyWith(fontSize: kLiveTextSize),
      ),
      popupMenuTheme: theme.popupMenuTheme.copyWith(
        textStyle: (theme.popupMenuTheme.textStyle ??
                theme.textTheme.bodyLarge ??
                const TextStyle())
            .copyWith(fontSize: kLiveTextSize),
      ),
      tooltipTheme: theme.tooltipTheme.copyWith(
        textStyle: (theme.tooltipTheme.textStyle ?? const TextStyle())
            .copyWith(fontSize: kLiveTextSize),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      Theme(data: LiveTextTheme.of(context), child: child);
}
