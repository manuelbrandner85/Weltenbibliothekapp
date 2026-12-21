/// Quellenlage — Aggregierte Fact-Checks von Snopes/Politifact/Correctiv etc.
///
/// Quelle: Google Fact Check Tools API (mit Key) oder Fallback-Such-Links.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../services/claim_check.dart';
import '../models/thread.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import '../../../../widgets/wb_empty_text.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class FactCheckCard extends StatelessWidget {
  final List<FactCheck> checks;
  final bool loading;

  const FactCheckCard({
    super.key,
    required this.checks,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: const Color(0xFF66BB6A)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.fact_check, color: Color(0xFF66BB6A), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Quellenlage',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Was Prüfredaktionen dazu schreiben',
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
              items: checks,
              builder: (c) => _buildCheck(context, c),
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
              color: const Color(0xFF66BB6A),
            ),
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: WBEmptyText(
          'Keine Prüfungen gefunden.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );

  Widget _buildCheck(BuildContext context, FactCheck c) {
    final color = _verdictColor(c);
    final label = verdictLabel(c.verdict, claim: c.claim);
    return InkWell(
      onTap: c.url == null ? null : () => _open(c.url!),
      borderRadius: BorderRadius.circular(KbDesign.radiusSm),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(KbDesign.radiusSm),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(
            color: color.withValues(alpha: 0.18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    borderRadius: BorderRadius.circular(4),
                    color: color.withValues(alpha: 0.18),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  c.publisher,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 14,
                  ),
                ),
                if (c.url != null) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.open_in_new,
                      size: 13, color: Colors.white.withValues(alpha: 0.5)),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(
              c.claim,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.3,
              ),
            ),
            if (label != c.verdict) ...[
              const SizedBox(height: 4),
              Text(
                'Im Wortlaut: „${c.verdict}“',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
              ),
            ],
            if (c.claimant != null && c.claimant!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '— ${c.claimant!}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Red only where a clear warning is needed (health, hate).
  Color _verdictColor(FactCheck c) => switch (verdictSide(c.verdict)) {
        1 => const Color(0xFF66BB6A),
        -1 => brauchtKlareWarnung(c.claim)
            ? const Color(0xFFEF5350)
            : const Color(0xFF42A5F5),
        _ => const Color(0xFFFFB74D),
      };

  Future<void> _open(String url) async {
    HapticFeedback.lightImpact();
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (await kannOeffnen(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
