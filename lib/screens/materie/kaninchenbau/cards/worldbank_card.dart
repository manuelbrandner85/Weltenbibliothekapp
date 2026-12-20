/// 🌍 Weltbank — Projekt-Datenbank.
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

class WorldBankCard extends StatelessWidget {
  final List<WorldBankProject> items;
  final bool loading;
  const WorldBankCard({super.key, required this.items, required this.loading});

  static const _accent = Color(0xFF1970FF);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: _accent, opacity: 0.10),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.public, color: _accent, size: 18),
          const SizedBox(width: 8),
          const Text('Weltbank-Projekte',
              style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold)),
          const Spacer(),
          if (items.isNotEmpty)
            Text(kbCount(items),
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5), fontSize: 14)),
        ]),
        const SizedBox(height: 4),
        Text('World Bank · Entwicklungsprojekte weltweit',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6), fontSize: 14)),
        const SizedBox(height: 14),
        if (loading)
          const Center(
              child: Padding(
                  padding: EdgeInsets.all(24),
                  child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                          color: _accent, strokeWidth: 2))))
        else
          KbResultList(
            items: items,
            builder: _buildItem,
            empty: Padding(
                padding: const EdgeInsets.all(20),
                child: WBEmptyText(
                    'Keine Weltbank-Projekte zum Thema gefunden.',
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: 0.6)))),
          ),
      ]),
    );
  }

  String _money(num n) {
    if (n >= 1e9) return '${(n / 1e9).toStringAsFixed(1)} Mrd \$';
    if (n >= 1e6) return '${(n / 1e6).toStringAsFixed(1)} Mio \$';
    if (n >= 1e3) return '${(n / 1e3).toStringAsFixed(0)} Tsd \$';
    return n > 0 ? '${n.toStringAsFixed(0)} \$' : '';
  }

  Widget _buildItem(WorldBankProject p) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: p.url.isEmpty
            ? null
            : () async {
                HapticFeedback.lightImpact();
                final uri = Uri.tryParse(p.url);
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
              border: Border.all(color: _accent.withValues(alpha: 0.22))),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.account_balance, color: _accent, size: 15),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(p.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600))),
            ]),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 4, children: [
              if (p.country.isNotEmpty)
                Text(p.country,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 12)),
              if (p.amount > 0)
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: WBBoxDecoration(
                        world: WBWorld.materie,
                        color: _accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(4)),
                    child: Text(_money(p.amount),
                        style: const TextStyle(
                            color: _accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700))),
              if (p.status.isNotEmpty)
                Text(p.status,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12)),
              if (p.approved.isNotEmpty)
                Text(
                    p.approved.length > 10
                        ? p.approved.substring(0, 10)
                        : p.approved,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12)),
            ]),
            if (p.sector.isNotEmpty) ...[
              const SizedBox(height: 4),
              KbExpandableText(p.sector,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 14),
                  maxLines: 2),
            ],
          ]),
        ),
      ),
    );
  }
}
