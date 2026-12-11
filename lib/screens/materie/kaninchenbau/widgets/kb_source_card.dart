/// Einheitliche Karte für Recherche-Quellen mit einfacher Trefferliste:
/// Titel, kurze Angaben, Quelle mit Lizenz. Ein Tipp öffnet den Treffer.
library;

import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../widgets/wb_empty_text.dart';
import '../services/kb_result.dart';
import 'kb_design.dart';
import 'kb_result_list.dart';

/// Eine Zeile der Trefferliste. Ohne [url] lässt sie sich nicht antippen.
class KbCardLine {
  final String title;
  final String meta;
  final String source;
  final String url;
  final String detail;
  const KbCardLine({
    required this.title,
    this.meta = '',
    this.source = '',
    this.url = '',
    this.detail = '',
  });
}

class KbSourceCard<T> extends StatelessWidget {
  final String title;
  final String caption;
  final IconData icon;
  final Color accent;
  final List<T> items;
  final bool loading;
  final String emptyText;
  final KbCardLine Function(T item) line;

  const KbSourceCard({
    super.key,
    required this.title,
    required this.caption,
    required this.icon,
    required this.accent,
    required this.items,
    required this.loading,
    required this.emptyText,
    required this.line,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: accent, opacity: 0.10),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: accent, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (items.isNotEmpty)
              Text(
                kbCount(items),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 14,
                ),
              ),
          ]),
          const SizedBox(height: 4),
          Text(
            caption,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 14),
          if (loading)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    color: accent,
                    strokeWidth: 2,
                  ),
                ),
              ),
            )
          else
            KbResultList<T>(
              items: items,
              builder: (item) => _buildItem(line(item)),
              empty: Padding(
                padding: const EdgeInsets.all(20),
                child: WBEmptyText(
                  emptyText,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildItem(KbCardLine l) {
    final open = l.url.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: open
            ? () {
                HapticFeedback.lightImpact();
                openKbUrl(l.url);
              }
            : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            world: WBWorld.materie,
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accent.withValues(alpha: 0.22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      l.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (open) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.open_in_new,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.5),
                      semanticLabel: 'Öffnet die Quelle',
                    ),
                  ],
                ],
              ),
              if (l.meta.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  l.meta,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
              if (l.detail.isNotEmpty) ...[
                const SizedBox(height: 4),
                KbExpandableText(
                  l.detail,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 14,
                    height: 1.4,
                  ),
                  maxLines: 2,
                ),
              ],
              if (l.source.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  l.source,
                  style: TextStyle(
                    color: accent.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
