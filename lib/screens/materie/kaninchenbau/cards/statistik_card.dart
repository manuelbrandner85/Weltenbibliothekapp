/// Amtliche Zahlen: passende Tabellen von Destatis und Eurostat.
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../models/kb_sources.dart';
import '../widgets/kb_source_card.dart';

class StatistikCard extends StatelessWidget {
  final List<StatTable> items;
  final bool loading;
  const StatistikCard({super.key, required this.items, required this.loading});

  @override
  Widget build(BuildContext context) => KbSourceCard<StatTable>(
        title: 'Amtliche Zahlen',
        caption: 'Tabellen der Statistikämter Deutschlands und der EU',
        icon: Icons.bar_chart_rounded,
        accent: const Color(0xFF66BB6A),
        items: items,
        loading: loading,
        emptyText: 'Keine amtliche Tabelle zu diesem Thema gefunden.',
        line: (t) => KbCardLine(
          title: t.title,
          meta: t.meta,
          source: [
            if (t.source.isNotEmpty) 'Quelle: ${t.source}',
            if (t.license.isNotEmpty) 'Lizenz ${t.license}',
          ].join(' · '),
          url: t.url,
        ),
      );
}
