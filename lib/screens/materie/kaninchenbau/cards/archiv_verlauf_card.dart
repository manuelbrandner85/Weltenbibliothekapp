/// Archiv-Verlauf einer Webadresse: gespeicherte Fassungen in der Wayback
/// Machine, neueste zuerst. Nur bei Themen wie "bundestag.de".
library;

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../models/thread.dart';
import '../services/kb_result.dart';
import '../widgets/kb_source_card.dart';

class ArchivVerlaufCard extends StatelessWidget {
  final List<WaybackSnapshot> items;
  final bool loading;
  const ArchivVerlaufCard(
      {super.key, required this.items, required this.loading});

  @override
  Widget build(BuildContext context) => KbSourceCard<WaybackSnapshot>(
        title: 'Archiv-Verlauf',
        caption: 'Wie die Webseite früher aussah: gespeicherte Fassungen',
        icon: Icons.history,
        accent: const Color(0xFF895AD9),
        items: items,
        loading: loading,
        emptyText: 'Keine gespeicherte Fassung dieser Webadresse gefunden.',
        line: (s) => KbCardLine(
          title: 'Fassung vom ${kbDay(s.date)}',
          meta: s.url,
          source: 'Quelle: Internet Archive, Wayback Machine',
          url: s.archiveUrl,
        ),
      );
}
