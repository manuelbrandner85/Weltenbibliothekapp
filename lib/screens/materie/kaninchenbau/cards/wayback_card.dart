/// 📜 WAYBACK-CARD — historische Snapshots der Webseite/Wikipedia.
///
/// Zeigt was über das Thema im Lauf der Zeit geschrieben wurde.
/// Quelle: Wayback Machine CDX API.
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../recherche_tief/aenderungen_screen.dart';
import '../models/thread.dart';
import '../services/kb_result.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class WaybackCard extends StatelessWidget {
  final List<WaybackSnapshot> snapshots;
  final bool loading;

  const WaybackCard({
    super.key,
    required this.snapshots,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: const Color(0xFF895AD9)),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history, color: Color(0xFF895AD9), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Historische Versionen',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (snapshots.isNotEmpty)
                Text(
                  '${kbCount(snapshots)} Snapshots',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Was wurde im Lauf der Zeit gelöscht oder geändert?',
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
              items: snapshots,
              builder: (s) => _buildSnapshot(context, s),
              empty: _buildEmpty(),
            ),
          if (!loading && snapshots.length > 1) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _compare(context),
                icon: const Icon(Icons.compare_arrows,
                    size: 18, color: Color(0xFF895AD9)),
                label: const Text('Zwei Stände vergleichen'),
              ),
            ),
          ],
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
              color: const Color(0xFF895AD9),
            ),
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          'Keine archivierten Snapshots gefunden.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );

  Widget _buildSnapshot(BuildContext context, WaybackSnapshot s) {
    final d = s.date;
    final dateStr =
        '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
    return InkWell(
      onTap: () => _open(s.archiveUrl),
      borderRadius: BorderRadius.circular(KbDesign.radiusSm),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(KbDesign.radiusSm),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(
            color: const Color(0xFF895AD9).withValues(alpha: 0.18),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: WBBoxDecoration(
                world: WBWorld.materie,
                borderRadius: BorderRadius.circular(6),
                color: const Color(0xFF895AD9).withValues(alpha: 0.18),
              ),
              child: Text(
                dateStr,
                style: TextStyle(
                  color: const Color(0xFF895AD9),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                s.url,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(Icons.open_in_new,
                size: 14, color: Colors.white.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }

  /// Sentence-by-sentence comparison of two versions of the same page.
  void _compare(BuildContext context) {
    final url = snapshots.first.url;
    final versions = [
      for (final s in snapshots)
        if (s.url == url && s.timestamp.length == 14)
          RtVersion(s.timestamp, s.date),
    ];
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => AenderungenScreen(url: url, versions: versions),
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
