/// 📂 DOKUMENT-ARCHIV — geleakte und FOIA-freigegebene Dokumente.
///
/// Quellen: Internet Archive (live), WikiLeaks-Suche, CIA Reading Room,
/// National Security Archive (GWU).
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

class DocumentsCard extends StatelessWidget {
  final List<LeakedDocument> docs;
  final bool loading;

  const DocumentsCard({super.key, required this.docs, required this.loading});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: const Color(0xFFFFB74D)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.folder_open, color: Color(0xFFFFB74D), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Dokument-Archiv',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (docs.isNotEmpty)
                Text(
                  '${kbCount(docs)} Quellen',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Geleakte & freigegebene Akten',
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
              items: docs,
              builder: (d) => _buildDoc(context, d),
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
              color: const Color(0xFFFFB74D),
            ),
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: WBEmptyText(
          'Keine Dokumente gefunden.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );

  Widget _buildDoc(BuildContext context, LeakedDocument d) {
    return InkWell(
      onTap: () => _open(context, d.url),
      borderRadius: BorderRadius.circular(KbDesign.radiusSm),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(KbDesign.radiusSm),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(
            color: const Color(0xFFFFB74D).withValues(alpha: 0.18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _archiveBadge(d.archive),
                if (d.date != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    d.date!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
                const Spacer(),
                Icon(Icons.open_in_new,
                    size: 14, color: Colors.white.withValues(alpha: 0.5)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              d.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
            if (d.snippet != null && d.snippet!.isNotEmpty) ...[
              const SizedBox(height: 6),
              KbExpandableText(
                d.snippet!,
                maxLines: 2,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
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

  Widget _archiveBadge(String archive) {
    final color = _archiveColor(archive);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: WBBoxDecoration(
        world: WBWorld.materie,
        borderRadius: BorderRadius.circular(4),
        color: color.withValues(alpha: 0.18),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 0.7),
      ),
      child: Text(
        archive,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Color _archiveColor(String archive) {
    switch (archive) {
      case 'WikiLeaks':
        return const Color(0xFFEF5350);
      case 'CIA Reading Room':
        return const Color(0xFF66BB6A);
      case 'NSA Archive':
        return const Color(0xFFCE31E8);
      case 'ICIJ Leaks':
        return const Color(0xFFFFD54F);
      case 'DDoSecrets':
        return const Color(0xFFFF7043);
      case 'Cryptome':
        return const Color(0xFF80CBC4);
      case 'Internet Archive':
      default:
        return const Color(0xFF42A5F5);
    }
  }

  Future<void> _open(BuildContext context, String url) async {
    HapticFeedback.lightImpact();
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await kannOeffnen(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
