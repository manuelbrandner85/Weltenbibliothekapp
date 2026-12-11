/// Heutige Mitglieder des Europäischen Parlaments mit diesem Namen.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../models/kb_sources.dart';
import '../widgets/kb_source_card.dart';

class EuAbgeordneteCard extends StatelessWidget {
  final List<EuAbgeordneter> items;
  final bool loading;
  const EuAbgeordneteCard(
      {super.key, required this.items, required this.loading});

  @override
  Widget build(BuildContext context) => KbSourceCard<EuAbgeordneter>(
        title: 'EU-Abgeordnete',
        caption: 'Heutige Mitglieder des Europäischen Parlaments',
        icon: Icons.account_balance_outlined,
        accent: const Color(0xFF42A5F5),
        items: items,
        loading: loading,
        emptyText: 'Kein heutiges Mitglied des EU-Parlaments mit diesem Namen.',
        line: (m) => KbCardLine(
          title: m.name,
          meta: m.meta,
          source: 'Quelle: Europäisches Parlament · Lizenz CC BY 4.0',
          url: m.url,
        ),
      );
}
