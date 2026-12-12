/// Nebentätigkeiten eines Abgeordneten laut abgeordnetenwatch.de.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../models/kb_sources.dart';
import '../widgets/kb_source_card.dart';

class NebentaetigkeitenCard extends StatelessWidget {
  final List<AwSidejob> items;
  final bool loading;
  const NebentaetigkeitenCard(
      {super.key, required this.items, required this.loading});

  @override
  Widget build(BuildContext context) => KbSourceCard<AwSidejob>(
        title: 'Nebentätigkeiten',
        caption: 'Was Abgeordnete neben dem Mandat tun und angeben',
        icon: Icons.business_center,
        accent: const Color(0xFF22BAAC),
        items: items,
        loading: loading,
        emptyText: 'Keine angegebenen Nebentätigkeiten gefunden.',
        // Alle Einträge führen zum selben Profil, der Link steht einmal
        // unter der Liste.
        line: (s) => KbCardLine(
          title: s.organization.isEmpty || s.title.contains(s.organization)
              ? s.title
              : '${s.title}, ${s.organization}',
          meta: s.meta,
          source: 'Quelle: abgeordnetenwatch.de · Lizenz CC0',
        ),
      );
}
