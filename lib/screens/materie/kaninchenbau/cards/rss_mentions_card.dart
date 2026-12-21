/// 📰 ECHTE MEDIEN-MENTIONS — RSS aus über 20 Quellen, gefiltert nach Topic.
///
/// Quelle: Worker /api/rss/aggregate.
/// Lens-Tags: establishment, alt, stimmen, archiv, wire …
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/thread.dart';
import '../services/kb_result.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class RssMentionsCard extends StatelessWidget {
  final List<RssItem> items;
  final bool loading;

  const RssMentionsCard({
    super.key,
    required this.items,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: const Color(0xFF90CAF9)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.rss_feed, color: Color(0xFF90CAF9), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Aktuelle Medien',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (items.isNotEmpty)
                Text(
                  '${kbCount(items)} Artikel',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Live aus über 20 Quellen: große Medien, andere Stimmen und Archive',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 14),
          if (loading)
            _buildLoading()
          else
            KbResultList(
              items: items,
              first: 15,
              builder: (i) => _buildItem(context, i),
              empty: _buildEmpty(),
            ),
        ],
      ),
    );
  }

  Widget _buildLoading() => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: const Color(0xFF90CAF9),
            ),
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'Keine aktuellen Mentions in den überwachten Feeds.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );

  Widget _buildItem(BuildContext context, RssItem i) {
    final lensColor = _lensColor(i.lens);
    return InkWell(
      onTap: () async {
        HapticFeedback.lightImpact();
        final uri = Uri.tryParse(i.url);
        if (uri != null && await kannOeffnen(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      borderRadius: BorderRadius.circular(KbDesign.radiusSm),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(KbDesign.radiusSm),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border(
            left: BorderSide(color: lensColor, width: 3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  i.source,
                  style: TextStyle(
                    color: lensColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    borderRadius: BorderRadius.circular(3),
                    color: lensColor.withValues(alpha: 0.15),
                  ),
                  child: Text(
                    _lensLabel(i.lens),
                    style: TextStyle(
                      color: lensColor.withValues(alpha: 0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(Icons.open_in_new,
                    size: 12, color: Colors.white.withValues(alpha: 0.4)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              i.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _lensColor(String lens) {
    if (lens == 'archiv') return const Color(0xFFFFD54F);
    if (lens == 'stimmen' || lens.contains('alt')) {
      return const Color(0xFFFF7043);
    }
    if (lens.contains('state')) return const Color(0xFFEF5350);
    if (lens.contains('wire')) return const Color(0xFF80CBC4);
    return const Color(0xFF90CAF9);
  }

  String _lensLabel(String lens) {
    if (lens == 'archiv') return 'Archive';
    if (lens == 'stimmen' || lens.contains('alt')) return 'Andere Stimmen';
    if (lens.contains('state-russia')) return 'Staatsmedien';
    if (lens.contains('wire')) return 'Nachrichtenagentur';
    return 'Große Medien';
  }
}
