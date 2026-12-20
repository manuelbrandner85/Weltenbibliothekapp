/// 📁 OCCRP ALEPH — 300+ investigative Dokument-Sammlungen
///
/// FinCEN Files, LuxLeaks, Suisse Secrets, Pandora Papers, ...
/// Quelle: aleph.occrp.org (kostenlos mit optionalem Key für mehr Requests)
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/thread.dart';
import '../services/kb_result.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class AlephCard extends StatelessWidget {
  final List<AlephDocument> documents;
  final bool loading;

  const AlephCard({super.key, required this.documents, required this.loading});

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
            const Icon(Icons.folder_special, color: _accent, size: 18),
            const SizedBox(width: 8),
            const Text('Investigativ-Archive',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    letterSpacing: 0,
                    fontWeight: FontWeight.bold)),
            const Spacer(),
            if (documents.isNotEmpty)
              Text(kbCount(documents),
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 14)),
          ]),
          const SizedBox(height: 4),
          Text(
              'OCCRP Aleph · 300+ Leak-Sammlungen · FinCEN · LuxLeaks · Suisse Secrets',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6), fontSize: 14)),
          const SizedBox(height: 14),
          if (loading)
            _buildLoading()
          else
            KbResultList(
              items: documents,
              builder: _buildDoc,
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
        child: Text('Kein Eintrag in investigativen Dokument-Archiven.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
      );

  Widget _buildDoc(AlephDocument d) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: d.url == null
            ? null
            : () async {
                HapticFeedback.lightImpact();
                final uri = Uri.tryParse(d.url!);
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
            Row(children: [
              Icon(_iconForSchema(d.schema), color: _accent, size: 15),
              const SizedBox(width: 8),
              Expanded(
                child: Text(d.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              if (d.collection.isNotEmpty) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: WBBoxDecoration(
                    world: WBWorld.materie,
                    color: _accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(d.collection,
                      style: const TextStyle(
                          color: _accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 6),
              ],
              if (d.country.isNotEmpty)
                Text(d.country,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12)),
              if (d.date != null) ...[
                const SizedBox(width: 8),
                Text(d.date!.length > 10 ? d.date!.substring(0, 10) : d.date!,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12)),
              ],
            ]),
            if (d.summary != null && d.summary!.isNotEmpty) ...[
              const SizedBox(height: 4),
              KbExpandableText(d.summary!,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 14,
                      height: 1.4),
                  maxLines: 2),
            ],
          ]),
        ),
      ),
    );
  }

  IconData _iconForSchema(String schema) {
    final s = schema.toLowerCase();
    if (s.contains('person')) return Icons.person;
    if (s.contains('company') || s.contains('legal')) return Icons.business;
    if (s.contains('document') || s.contains('email')) return Icons.description;
    if (s.contains('payment') || s.contains('asset')) {
      return Icons.account_balance_wallet;
    }
    return Icons.folder;
  }
}
