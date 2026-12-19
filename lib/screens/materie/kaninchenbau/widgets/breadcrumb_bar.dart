/// Smarte Breadcrumb-Bar oben — zeigt Recherche-Pfad.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'kb_design.dart';

class BreadcrumbBar extends StatelessWidget {
  final List<String> path;
  final void Function(int index) onJump;
  final VoidCallback onClose;
  final VoidCallback? onSave;
  final bool saved;
  final VoidCallback? onExport;

  /// Opens the trail tree with every branch of the dig (item 30).
  final VoidCallback? onSpur;

  const BreadcrumbBar({
    super.key,
    required this.path,
    required this.onJump,
    required this.onClose,
    this.onSave,
    this.saved = false,
    this.onExport,
    this.onSpur,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 6,
        bottom: 10,
        left: 8,
        right: 8,
      ),
      decoration: BoxDecoration(
        color: KbDesign.voidBlack.withValues(alpha: 0.85),
        border: Border(
          bottom: BorderSide(
            color: KbDesign.neonRed.withValues(alpha: 0.18),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            color: Colors.white70,
            onPressed: onClose,
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Row(
                children: [
                  for (var i = 0; i < path.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(Icons.chevron_right,
                            size: 16,
                            color: Colors.white.withValues(alpha: 0.3)),
                      ),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onJump(i);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: WBBoxDecoration(
                          world: WBWorld.materie,
                          color: i == path.length - 1
                              ? KbDesign.neonRed.withValues(alpha: 0.18)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: i == path.length - 1
                                ? KbDesign.neonRed.withValues(alpha: 0.5)
                                : Colors.transparent,
                          ),
                        ),
                        child: Text(
                          path[i],
                          style: TextStyle(
                            color: i == path.length - 1
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.55),
                            fontWeight: i == path.length - 1
                                ? FontWeight.w600
                                : FontWeight.w400,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (onSpur != null)
            IconButton(
              icon: const Icon(Icons.account_tree_rounded,
                  color: Colors.white70, size: 20),
              tooltip: 'Spurbaum: alle Wege dieser Recherche',
              onPressed: onSpur,
            ),
          if (onExport != null)
            IconButton(
              icon:
                  const Icon(Icons.ios_share, color: Colors.white70, size: 20),
              tooltip: 'Recherche exportieren / teilen',
              onPressed: onExport,
            ),
          if (onSave != null)
            IconButton(
              icon: Icon(
                saved ? Icons.bookmark : Icons.bookmark_outline,
                color: saved ? KbDesign.goldAccent : Colors.white70,
                size: 22,
              ),
              tooltip: saved ? 'Gespeichert' : 'Recherche speichern',
              onPressed: () {
                HapticFeedback.lightImpact();
                onSave!();
              },
            ),
        ],
      ),
    );
  }
}
