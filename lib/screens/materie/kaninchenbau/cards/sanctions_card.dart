/// 🚫 SANKTIONEN — Sanktionsliste der Vereinten Nationen.
///
/// Quelle: UN Security Council Consolidated List. EU, USA und UK als Suchlinks.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/thread.dart';
import '../services/kb_result.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import '../../../../widgets/wb_empty_text.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class SanctionsCard extends StatelessWidget {
  final List<SanctionEntry> entries;
  final bool loading;

  const SanctionsCard({
    super.key,
    required this.entries,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: const Color(0xFFEF5350)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.gpp_bad, color: Color(0xFFEF5350), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Sanktionen',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (entries.isNotEmpty)
                Text(
                  '${kbCount(entries)} Treffer',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Sanktionsliste der Vereinten Nationen',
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
              items: entries,
              builder: (e) => _buildEntry(context, e),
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
              color: const Color(0xFFEF5350),
            ),
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: WBEmptyText(
          'Kein Eintrag auf der UN-Liste. Andere Listen sind damit nicht geprüft.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );

  Widget _buildEntry(BuildContext context, SanctionEntry e) {
    return InkWell(
      onTap: e.url == null ? null : () => _open(e.url!),
      borderRadius: BorderRadius.circular(KbDesign.radiusSm),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(KbDesign.radiusSm),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(
            color: const Color(0xFFEF5350).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    e.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (e.url != null)
                  Icon(Icons.open_in_new,
                      size: 14, color: Colors.white.withValues(alpha: 0.5)),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (e.type != null && e.type!.isNotEmpty)
                  _badge(e.type!, Colors.white.withValues(alpha: 0.5)),
                if (e.country != null && e.country!.isNotEmpty)
                  _badge(e.country!.toUpperCase(),
                      Colors.white.withValues(alpha: 0.5)),
                ...e.sanctioningAuthorities
                    .map((a) => _badge(a, const Color(0xFFEF5350))),
              ],
            ),
            if (e.reason != null && e.reason!.isNotEmpty) ...[
              const SizedBox(height: 6),
              KbExpandableText(
                e.reason!,
                maxLines: 2,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  height: 1.3,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(4),
          color: color.withValues(alpha: 0.18),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 0.7),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      );

  Future<void> _open(String url) async {
    HapticFeedback.lightImpact();
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await kannOeffnen(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
