/// Offene Studien aus CORE: wissenschaftliche Arbeiten mit freiem Volltext.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../models/kb_sources.dart';
import '../widgets/kb_source_card.dart';

class CoreCard extends StatelessWidget {
  final List<CorePaper> items;
  final bool loading;
  const CoreCard({super.key, required this.items, required this.loading});

  @override
  Widget build(BuildContext context) => KbSourceCard<CorePaper>(
        title: 'Offene Studien (CORE)',
        caption: 'Wissenschaftliche Arbeiten, die jeder kostenlos lesen kann',
        icon: Icons.menu_book_outlined,
        accent: const Color(0xFF26C6DA),
        items: items,
        loading: loading,
        emptyText: 'Keine offene Studie zu diesem Thema gefunden.',
        line: (p) => KbCardLine(
          title: p.title,
          meta: p.meta,
          detail: p.summary,
          source: 'Quelle: CORE · freier Volltext',
          url: p.url,
        ),
      );
}
