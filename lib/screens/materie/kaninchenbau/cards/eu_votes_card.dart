/// 🇪🇺 EU-ABSTIMMUNGEN — HowTheyVote.eu · Europaparlament-Votes (kostenlos, kein Key)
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

class EuVotesCard extends StatelessWidget {
  final List<EuVote> votes;
  final bool loading;

  const EuVotesCard({super.key, required this.votes, required this.loading});

  static const _accent = Color(0xFF1970FF);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: _accent, opacity: 0.10),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.how_to_vote, color: Color(0xFF838FCF), size: 18),
            const SizedBox(width: 8),
            const Text('EU-Parlament · Abstimmungen',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.bold)),
            const Spacer(),
            if (votes.isNotEmpty)
              Text(kbCount(votes),
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 14)),
          ]),
          const SizedBox(height: 4),
          Text('HowTheyVote.eu · Europaparlament · Transparenz-Datenbank',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6), fontSize: 14)),
          const SizedBox(height: 14),
          if (loading)
            _buildLoading()
          else
            KbResultList(
              items: votes,
              first: 6,
              builder: _buildVote,
              empty: _buildEmpty(),
            ),
        ],
      ),
    );
  }

  Widget _buildLoading() => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(color: _accent, strokeWidth: 2)),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: WBEmptyText('Keine EU-Parlamentsabstimmungen gefunden.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
      );

  Widget _buildVote(EuVote v) {
    final yes = v.forCount ?? 0;
    final no = v.againstCount ?? 0;
    final abstain = v.abstainCount ?? 0;
    final total = yes + no + abstain;
    // Ohne Angabe der Quelle bleibt das Ergebnis offen.
    final known = v.result == 'ADOPTED' || v.result == 'REJECTED';
    final passed = v.result == 'ADOPTED';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () async {
          HapticFeedback.lightImpact();
          final uri = Uri.tryParse(v.url);
          if (uri != null && await kannOeffnen(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            world: WBWorld.materie,
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _accent.withValues(alpha: 0.22)),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Text(v.title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              if (known)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    color: (passed ? Colors.green : Colors.red)
                        .withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: (passed ? Colors.greenAccent : Colors.redAccent)
                          .withValues(alpha: 0.4),
                      width: 0.8,
                    ),
                  ),
                  child: Text(passed ? 'ANGENOMMEN' : 'ABGELEHNT',
                      style: TextStyle(
                        color: passed ? Colors.greenAccent : Colors.redAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      )),
                ),
            ]),
            const SizedBox(height: 8),
            if (total > 0) ...[
              _buildVoteBar(yes / total, no / total),
              const SizedBox(height: 4),
            ],
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              if (total > 0) ...[
                _voteCount('✓ $yes', Colors.greenAccent),
                _voteCount('✗ $no', Colors.redAccent),
                _voteCount('○ $abstain', Colors.white60),
              ],
              Text(v.date.length > 10 ? v.date.substring(0, 10) : v.date,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 12)),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _buildVoteBar(double forPct, double againstPct) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        height: 6,
        child: Row(children: [
          Expanded(
            flex: (forPct * 100).round(),
            child: Container(color: Colors.greenAccent.withValues(alpha: 0.7)),
          ),
          Expanded(
            flex: (againstPct * 100).round(),
            child: Container(color: Colors.redAccent.withValues(alpha: 0.7)),
          ),
          Expanded(
            flex: ((1 - forPct - againstPct).clamp(0.0, 1.0) * 100).round(),
            child: Container(color: Colors.white12),
          ),
        ]),
      ),
    );
  }

  Widget _voteCount(String label, Color color) => Text(label,
      style:
          TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700));
}
