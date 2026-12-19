// "Das verborgene Archiv": the rare originals of lib/data/verborgenes_archiv.dart,
// each opens page by page.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/verborgenes_archiv.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';
import '../shared/erklaert/erklaert_screen.dart';
import '../vorhang/unseen/unseen_archive_screen.dart';

class VerborgenesArchivScreen extends StatelessWidget {
  const VerborgenesArchivScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Das verborgene Archiv',
      children: [
        const Text(
          'Seltene Originale aus Bibliotheken in Europa, gescannt Seite für '
          'Seite. Alle sind gemeinfrei. Zu jedem steht, was man heute darüber '
          'weiß.',
          style: erklaertText,
        ),
        const SizedBox(height: 12),
        for (final o in verborgenesArchiv)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 6),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                o.item.vorschau,
                width: 52,
                height: 70,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => const SizedBox(
                  width: 52,
                  height: 70,
                  child: ColoredBox(color: Color(0xFF1A1511)),
                ),
              ),
            ),
            title: Text(o.item.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
            subtitle: Text('${o.item.sub}\n${o.item.seiten} Seiten · ${o.ort}',
                style: erklaertSub),
            trailing: const Icon(Icons.chevron_right, color: Colors.white54),
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                  builder: (_) => ArchiveReadScreen(item: o.item)),
            ),
          ),
      ],
    );
  }
}
