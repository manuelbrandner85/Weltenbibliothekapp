/// 💵 OpenSecrets — US-Lobbying & Spenden.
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

class OpenSecretsCard extends StatelessWidget {
  final List<OpenSecretsOrg> items;
  final bool loading;
  const OpenSecretsCard(
      {super.key, required this.items, required this.loading});

  static const _accent = Color(0xFF1970FF);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: _accent, opacity: 0.10),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.payments, color: _accent, size: 18),
          const SizedBox(width: 8),
          const Text('US-Lobbying & Spenden',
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
        Text('OpenSecrets · Politische Spenden & Lobbying-Profile',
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
                child: WBEmptyText('Keine OpenSecrets-Profile gefunden.',
                    style:
                        TextStyle(color: Colors.white.withValues(alpha: 0.6)))),
          ),
      ]),
    );
  }

  Widget _buildItem(OpenSecretsOrg o) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: o.url.isEmpty
            ? null
            : () async {
                HapticFeedback.lightImpact();
                final uri = Uri.tryParse(o.url);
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
          child: Row(children: [
            const Icon(Icons.business_center, color: _accent, size: 15),
            const SizedBox(width: 8),
            Expanded(
                child: Text(o.orgname,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600))),
            const Icon(Icons.open_in_new, color: _accent, size: 12),
          ]),
        ),
      ),
    );
  }
}
