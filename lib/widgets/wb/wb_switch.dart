// Switch with a brass ball in a groove, in place of the flat Material one.
// Exported by wb_material.dart.

import 'package:flutter/material.dart' hide Switch, SwitchListTile;

import 'wb_craft.dart';

class Switch extends StatelessWidget {
  const Switch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
    this.activeTrackColor,
    this.inactiveThumbColor,
    this.inactiveTrackColor,
    this.materialTapTargetSize,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Colour of the groove while on, unless [activeTrackColor] is given.
  final Color? activeColor;
  final Color? activeTrackColor;
  final Color? inactiveThumbColor;
  final Color? inactiveTrackColor;
  final MaterialTapTargetSize? materialTapTargetSize;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final on = (activeTrackColor ??
            activeColor ??
            Theme.of(context).colorScheme.primary)
        .withValues(alpha: 1);
    final tight = materialTapTargetSize == MaterialTapTargetSize.shrinkWrap;
    return Semantics(
      toggled: value,
      enabled: change != null,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: change == null ? null : () => change(!value),
        child: Opacity(
          opacity: change == null ? 0.45 : 1,
          child: Padding(
            padding:
                EdgeInsets.symmetric(horizontal: 4, vertical: tight ? 4 : 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 50,
              height: 28,
              padding: const EdgeInsets.all(3),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                // Dark at the upper edge: the groove lies deeper than the page.
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: value
                      ? [
                          Color.lerp(on, Colors.black, 0.72)!,
                          Color.lerp(on, Colors.black, 0.35)!,
                        ]
                      : const [Color(0xFF060606), Color(0xFF24211F)],
                ),
                border: Border.all(color: const Color(0x4DFFFFFF), width: 0.6),
              ),
              child: WBStoneBall(
                color:
                    value ? const Color(0xFFF0C878) : const Color(0xFF9A948C),
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SwitchListTile extends StatelessWidget {
  const SwitchListTile({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.secondary,
    this.contentPadding,
    this.activeColor,
    this.activeThumbColor,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? title;
  final Widget? subtitle;
  final Widget? secondary;
  final EdgeInsetsGeometry? contentPadding;
  final Color? activeColor;
  final Color? activeThumbColor;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return MergeSemantics(
      child: ListTile(
        contentPadding: contentPadding,
        leading: secondary,
        title: title,
        subtitle: subtitle,
        enabled: change != null,
        onTap: change == null ? null : () => change(!value),
        trailing: ExcludeFocus(
          child: Switch(
            value: value,
            onChanged: change,
            activeColor: activeColor ?? activeThumbColor,
          ),
        ),
      ),
    );
  }
}
