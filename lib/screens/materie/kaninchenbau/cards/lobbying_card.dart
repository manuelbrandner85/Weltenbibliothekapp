/// 🏛️ LOBBYING — wer vertritt Interessen gegenüber dem Bundestag?
///
/// Quelle: Lobbyregister des Deutschen Bundestages (frei, ohne Schlüssel)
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

class LobbyingCard extends StatelessWidget {
  final List<LobbyEntry> entries;
  final bool loading;

  const LobbyingCard({
    super.key,
    required this.entries,
    required this.loading,
  });

  static const _accent = Color(0xFF1970FF);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: _accent),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.attach_money, color: _accent, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Lobbying · Bundestag',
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
                  '${kbCount(entries)} Akteure',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Lobbyregister des Deutschen Bundestages',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
          ),
          const SizedBox(height: 14),
          if (loading)
            _buildLoading()
          else
            KbResultList(
              items: entries,
              builder: _buildEntry,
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
            child: CircularProgressIndicator(color: _accent, strokeWidth: 2),
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: WBEmptyText(
          'Kein Eintrag im Lobbyregister gefunden.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      );

  Widget _buildEntry(LobbyEntry e) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: e.url.isEmpty
            ? null
            : () async {
                HapticFeedback.lightImpact();
                final uri = Uri.tryParse(e.url);
                if (uri != null && await kannOeffnen(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: WBBoxDecoration(
            world: WBWorld.materie,
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _accent.withValues(alpha: 0.2)),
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (e.country.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: WBBoxDecoration(
                        world: WBWorld.materie,
                        color: _accent.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        e.country,
                        style: const TextStyle(
                          color: _accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              if (e.category.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  e.category,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (e.budget != null)
                    _stat('Budget',
                        '€ ${_formatLargeNumber(e.budget!.toDouble())}'),
                  if (e.fullTimeStaff != null)
                    _stat('Vollzeit', '${e.fullTimeStaff}'),
                  if (e.lobbyists != null)
                    _stat('Lobbyisten', '${e.lobbyists}'),
                  if (e.meetings != null) _stat('Treffen', '${e.meetings}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6), fontSize: 12)),
            const SizedBox(width: 4),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      );

  String _formatLargeNumber(double n) {
    if (n >= 1e9) return '${(n / 1e9).toStringAsFixed(1)} Mrd.';
    if (n >= 1e6) return '${(n / 1e6).toStringAsFixed(1)} Mio.';
    if (n >= 1e3) return '${(n / 1e3).toStringAsFixed(0)} k';
    return n.toStringAsFixed(0);
  }
}
