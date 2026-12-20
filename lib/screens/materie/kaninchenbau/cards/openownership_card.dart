/// 🌳 OpenOwnership — wirtschaftlich Berechtigte.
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

class OpenOwnershipCard extends StatelessWidget {
  final List<OpenOwnershipEntity> items;
  final bool loading;
  const OpenOwnershipCard(
      {super.key, required this.items, required this.loading});

  static const _accent = Color(0xFF1970FF);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: _accent, opacity: 0.10),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.account_tree, color: Color(0xFFBF73CC), size: 18),
          const SizedBox(width: 8),
          const Text('Wirtschaftlich Berechtigte',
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
        Text('LittleSis, GLEIF und Wikidata · Eigentümer und Beteiligungen',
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
                child: WBEmptyText('Keine Eigentums-Verflechtungen gefunden.',
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: 0.6)))),
          ),
      ]),
    );
  }

  /// Art der Verbindung, Land und Rechtsraum. LittleSis nennt die Art
  /// schon in der Kette darunter.
  String _meta(OpenOwnershipEntity e) => [
        if (e.source != 'LittleSis' && e.type.isNotEmpty) e.type,
        if (e.country.isNotEmpty) e.country,
        if (e.jurisdiction.isNotEmpty && e.jurisdiction != e.country)
          e.jurisdiction,
      ].join(' · ');

  Widget _buildItem(OpenOwnershipEntity e) {
    final iconData =
        e.type.toLowerCase().contains('person') ? Icons.person : Icons.business;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
              color: Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _accent.withValues(alpha: 0.22))),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(iconData, color: const Color(0xFFBF73CC), size: 15),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(e.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600))),
            ]),
            if (_meta(e).isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(_meta(e),
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 12)),
            ],
            if (e.controlChain.isNotEmpty) ...[
              const SizedBox(height: 4),
              KbExpandableText(e.controlChain,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 14,
                      height: 1.4),
                  maxLines: 3),
            ],
            if (e.source.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Quelle: ${e.source}',
                  style: TextStyle(
                      color: _accent.withValues(alpha: 0.85), fontSize: 12)),
            ],
          ]),
        ),
      ),
    );
  }
}
