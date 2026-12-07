/// 💰 GELDFLUSS-CARD — Sankey-ähnliche Flussvisualisierung.
///
/// Zeigt finanzielle Verbindungen rund um das Thema mit Beträgen.
/// Nur belegte Zahlungen: LittleSis (Spenden, Geschäfte) und USAspending
/// (US-Staatsaufträge), jede mit Link zur Quelle.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../models/thread.dart';
import '../services/kb_result.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import '../../../../widgets/wb_empty_text.dart';

class MoneyFlowCard extends StatelessWidget {
  final List<MoneyFlow> flows;
  final bool loading;

  const MoneyFlowCard({super.key, required this.flows, required this.loading});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: KbDesign.goldAccent),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.attach_money, color: KbDesign.goldAccent, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Geldfluss',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (flows.isNotEmpty)
                Text(
                  '${kbCount(flows)} Verbindungen',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (loading)
            _buildLoading()
          else
            KbResultList(
              items: flows,
              builder: _buildFlow,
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
              color: KbDesign.goldAccent,
            ),
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: WBEmptyText(
          'Keine belegten Zahlungen zu diesem Thema gefunden.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 14,
            height: 1.4,
          ),
        ),
      );

  Widget _buildFlow(MoneyFlow f) {
    final amountText = kbMoney(f.amount, f.currency);
    return InkWell(
      onTap: f.url.isEmpty ? null : () => openKbUrl(f.url),
      borderRadius: BorderRadius.circular(KbDesign.radiusSm),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(KbDesign.radiusSm),
          gradient: LinearGradient(
            colors: [
              KbDesign.goldAccent.withValues(alpha: 0.06),
              KbDesign.goldAccent.withValues(alpha: 0.0),
            ],
          ),
          border: Border.all(
            color: KbDesign.goldAccent.withValues(alpha: 0.18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    f.from,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward,
                    size: 16,
                    color: KbDesign.goldAccent.withValues(alpha: 0.85)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    f.to,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    borderRadius: BorderRadius.circular(6),
                    color: KbDesign.goldAccent.withValues(alpha: 0.15),
                  ),
                  child: Text(
                    amountText,
                    style: TextStyle(
                      color: KbDesign.goldAccent,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (f.year != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    '${f.year}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
            if (f.purpose != null) ...[
              const SizedBox(height: 6),
              KbExpandableText(
                f.purpose!,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (f.source.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Quelle: ${f.source}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
