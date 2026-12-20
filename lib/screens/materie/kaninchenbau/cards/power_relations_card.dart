/// 🕸️ MACHTBEZIEHUNGEN — wer kennt wen wirklich?
///
/// Quelle: LittleSis API (kein Key).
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

class PowerRelationsCard extends StatelessWidget {
  final List<PowerRelation> relations;
  final bool loading;

  const PowerRelationsCard({
    super.key,
    required this.relations,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: const Color(0xFFFF8A65)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.diversity_3, color: Color(0xFFFF8A65), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Machtbeziehungen',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (relations.isNotEmpty)
                Text(
                  '${kbCount(relations)} Verbindungen',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Aufsichtsräte · Spenden · Familie · Anstellungen',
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
              items: relations,
              builder: (r) => _buildRelation(context, r),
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
              color: const Color(0xFFFF8A65),
            ),
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: WBEmptyText(
          'Keine LittleSis-Beziehungen gefunden.\n'
          'Tipp: funktioniert am besten bei US-Personen/Organisationen.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            height: 1.4,
          ),
        ),
      );

  Widget _buildRelation(BuildContext context, PowerRelation r) {
    return InkWell(
      onTap: r.url == null ? null : () => _open(r.url!),
      borderRadius: BorderRadius.circular(KbDesign.radiusSm),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(KbDesign.radiusSm),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(
            color: const Color(0xFFFF8A65).withValues(alpha: 0.18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    r.entity1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    borderRadius: BorderRadius.circular(4),
                    color: const Color(0xFFFF8A65).withValues(alpha: 0.18),
                  ),
                  child: Text(
                    r.relationType,
                    style: const TextStyle(
                      color: Color(0xFFFF8A65),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    r.entity2,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (r.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              KbExpandableText(
                r.description,
                maxLines: 2,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  height: 1.3,
                ),
              ),
            ],
            if (r.amount != null && r.amount! > 0) ...[
              const SizedBox(height: 4),
              Text(
                kbMoney(r.amount!, r.currency),
                style: TextStyle(
                  color: KbDesign.goldAccent,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _open(String url) async {
    HapticFeedback.lightImpact();
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await kannOeffnen(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
