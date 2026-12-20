import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../services/andere_videoquellen.dart';
import 'welten/wissen_bausteine.dart';

/// "Also at: Odysee · Rumble · BitChute", and for a known YouTube video the
/// Wayback Machine, in case it was deleted.
class AndereVideoquellenLeiste extends StatelessWidget {
  const AndereVideoquellenLeiste(
      {super.key, required this.suche, this.youtubeId = '', this.farbe});

  final String suche;
  final String youtubeId;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final erlaubt = sucheErlaubt(suche);
    if (!erlaubt && youtubeId.isEmpty) return const SizedBox.shrink();
    final f = farbe ?? Colors.white70;
    Widget chip(IconData icon, String text, String url) => Padding(
          padding: const EdgeInsets.only(right: 8, bottom: 8),
          child: ActionChip(
            avatar: Icon(icon, size: 16, color: f),
            label: Text(text,
                style: const TextStyle(color: Colors.white, fontSize: 14)),
            backgroundColor: const Color(0xFF1B1714),
            side: BorderSide(color: f.withValues(alpha: 0.35)),
            onPressed: () => oeffneQuelle(context, url),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          youtubeId.isEmpty
              ? 'Auch auf anderen Plattformen suchen'
              : 'Gelöscht oder gesperrt? Hier weitersuchen',
          style: const TextStyle(color: Colors.white60, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Wrap(children: [
          if (youtubeId.isNotEmpty)
            chip(Icons.history_rounded, 'Webarchiv',
                webarchivFuerVideo(youtubeId)),
          if (erlaubt)
            for (final q in andereVideoquellen)
              chip(Icons.travel_explore_rounded, q.name, q.sucheNach(suche)),
        ]),
      ],
    );
  }
}
