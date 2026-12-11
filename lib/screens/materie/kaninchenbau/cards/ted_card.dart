/// Öffentliche Aufträge in der EU (TED), bei denen das Thema Auftraggeber
/// war oder den Zuschlag bekam.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../models/kb_sources.dart';
import '../widgets/kb_source_card.dart';

class TedCard extends StatelessWidget {
  final List<TedNotice> items;
  final bool loading;
  const TedCard({super.key, required this.items, required this.loading});

  @override
  Widget build(BuildContext context) => KbSourceCard<TedNotice>(
        title: 'EU-Aufträge (TED)',
        caption:
            'Öffentliche Ausschreibungen in der EU: wer kauft, wer liefert',
        icon: Icons.gavel_outlined,
        accent: const Color(0xFFFFB74D),
        items: items,
        loading: loading,
        emptyText: 'Keine EU-Aufträge zu diesem Namen gefunden.',
        line: (n) => KbCardLine(
          title: n.title,
          meta: n.meta,
          source: 'Quelle: TED, Amt für Veröffentlichungen der EU',
          url: n.url,
        ),
      );
}
