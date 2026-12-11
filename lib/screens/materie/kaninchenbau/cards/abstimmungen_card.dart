/// Namentliche Abstimmungen eines Abgeordneten laut abgeordnetenwatch.de.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../models/kb_sources.dart';
import '../widgets/kb_source_card.dart';

class AbstimmungenCard extends StatelessWidget {
  final List<AwVote> items;
  final bool loading;
  const AbstimmungenCard(
      {super.key, required this.items, required this.loading});

  @override
  Widget build(BuildContext context) => KbSourceCard<AwVote>(
        title: 'Abstimmungen',
        caption: 'Wie die Person im Parlament abgestimmt hat, neueste zuerst',
        icon: Icons.how_to_vote_outlined,
        accent: const Color(0xFF5C6BC0),
        items: items,
        loading: loading,
        emptyText: 'Keine namentlichen Abstimmungen gefunden.',
        line: (v) => KbCardLine(
          title: v.title,
          meta: v.meta,
          source: 'Quelle: abgeordnetenwatch.de · Lizenz CC0',
          url: v.url,
        ),
      );
}
