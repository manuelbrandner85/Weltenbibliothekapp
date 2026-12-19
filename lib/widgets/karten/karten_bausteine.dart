// Parts shared by the detail panels of the world maps: sources, files,
// videos, bookmarks and search.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_katalog.dart';
import '../../data/akten/akten_modell.dart';
import '../../data/karten_modell.dart';
import '../../data/karten_videos.dart';
import '../../models/favorite.dart';
import '../../screens/shared/akten/akten_screen.dart';
import '../../services/favorites_service.dart';
import '../../services/youtube_service.dart';
import '../wb/wb_box_decoration.dart';
import '../wb_cached_image.dart';
import '../welten/wissen_bausteine.dart';
import '../youtube_player_inline.dart';
import 'karten_ort_seite.dart';

/// The file with this id, or null.
AktenThema? kartenAkte(String id) {
  for (final b in alleAktenBereiche) {
    for (final t in b.themen) {
      if (t.id == id) return t;
    }
  }
  return null;
}

/// Sources with a link, book titles as plain lines.
class KartenQuellen extends StatelessWidget {
  const KartenQuellen(this.zeilen, {super.key});
  final List<String> zeilen;

  @override
  Widget build(BuildContext context) {
    if (zeilen.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Selbst nachlesen'),
        for (final q in zeilen.map(KartenQuelle.lesen))
          if (q.url.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                q.name,
                style: const TextStyle(
                    color: Colors.white60, fontSize: 14, height: 1.4),
              ),
            )
          else
            QuelleLink(q.name, q.url),
      ],
    );
  }
}

/// Ways to the same place on the other world maps.
class KartenAuch extends StatelessWidget {
  const KartenAuch(this.auch, {super.key, required this.farbe});

  /// "world|name"
  final List<String> auch;
  final Color farbe;

  @override
  Widget build(BuildContext context) {
    if (auch.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Auch auf einer anderen Karte'),
        for (final a in auch)
          if (a.split('|') case [final String welt, final String name])
            KartenWeg(
              icon: Icons.map,
              titel: name,
              text: _kartenNamen[welt] ?? '',
              farbe: farbe,
              onTap: () => kartenOrtOeffnen(context, welt, name),
            ),
      ],
    );
  }
}

const _kartenNamen = {
  'materie': 'Karte der Welt Materie',
  'energie': 'Karte der Welt Energie',
  'vorhang': 'Karte der Welt Vorhang',
  'ursprung': 'Karte der Welt Ursprung',
};

/// Running text. Short lines without a full stop are shown as headings.
class KartenFliesstext extends StatelessWidget {
  const KartenFliesstext(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  static final _zwischentitel = RegExp(r'^[^•\-].{2,44}[^.:;,!?]$');

  @override
  Widget build(BuildContext context) {
    final zeilen = text.trim().split('\n');
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          for (final (i, z) in zeilen.indexed)
            TextSpan(
              text: i == zeilen.length - 1 ? z : '$z\n',
              style: i < zeilen.length - 1 &&
                      zeilen[i + 1].trim().isNotEmpty &&
                      (i == 0 || zeilen[i - 1].trim().isEmpty) &&
                      _zwischentitel.hasMatch(z)
                  ? const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)
                  : null,
            ),
        ],
      ),
    );
  }
}

/// Row with an icon that leads to another page.
class KartenWeg extends StatelessWidget {
  const KartenWeg({
    super.key,
    required this.icon,
    required this.titel,
    required this.text,
    required this.farbe,
    required this.onTap,
  });

  final IconData icon;
  final String titel;
  final String text;
  final Color farbe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
            ),
            child: Row(children: [
              Icon(icon, color: farbe, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titel,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                    if (text.isNotEmpty)
                      Text(text,
                          style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 14,
                              height: 1.35)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );
}

/// Ways to the files about a place.
class KartenAkten extends StatelessWidget {
  const KartenAkten(this.ids,
      {super.key, required this.world, required this.farbe});
  final List<String> ids;
  final WBWorld world;
  final Color farbe;

  @override
  Widget build(BuildContext context) {
    final themen = [
      for (final id in ids)
        if (kartenAkte(id) case final AktenThema t) t,
    ];
    if (themen.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Ausführlich in der Akte'),
        for (final t in themen)
          KartenWeg(
            icon: Icons.folder_open,
            titel: t.titel,
            text: t.kurz,
            farbe: farbe,
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                  builder: (_) => AktenThemaScreen(world: world, thema: t)),
            ),
          ),
      ],
    );
  }
}

/// Bookmark of a place. Bookmarks under an earlier name still count.
class KartenMerken extends StatefulWidget {
  const KartenMerken({
    super.key,
    required this.favorit,
    required this.farbe,
    this.alteIds = const [],
  });

  final Favorite favorit;
  final List<String> alteIds;
  final Color farbe;

  @override
  State<KartenMerken> createState() => _KartenMerkenState();
}

class _KartenMerkenState extends State<KartenMerken> {
  List<String> get _ids => [widget.favorit.id, ...widget.alteIds];
  bool get _da => _ids.any(FavoritesService.isFavorite);

  Future<void> _tippen() async {
    final war = _da;
    if (war) {
      for (final id in _ids) {
        if (FavoritesService.isFavorite(id)) {
          await FavoritesService.deleteFavorite(id);
        }
      }
    } else {
      await FavoritesService.addFavorite(widget.favorit);
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(
      duration: const Duration(seconds: 2),
      content: Text(war
          ? 'Ort aus den Lesezeichen entfernt'
          : '${widget.favorit.title} gemerkt'),
    ));
  }

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: _da ? 'Lesezeichen entfernen' : 'Ort merken',
        icon: Icon(_da ? Icons.bookmark : Icons.bookmark_border,
            color: widget.farbe),
        onPressed: _tippen,
      );
}

/// Checked videos of a place. More are searched only when asked for.
class KartenVideos extends StatefulWidget {
  const KartenVideos({
    super.key,
    required this.ids,
    required this.suche,
    required this.farbe,
    this.wahlId,
    this.wahl,
  });

  final List<String> ids;
  final String suche;
  final Color farbe;

  /// Video an admin chose for this place; it comes first.
  final String? wahlId;
  final KartenVideo? wahl;

  @override
  State<KartenVideos> createState() => _KartenVideosState();
}

class _KartenVideosState extends State<KartenVideos> {
  late List<YoutubeVideo> _fest;
  List<YoutubeVideo> _mehr = const [];
  bool _laedt = false;
  bool _gesucht = false;
  YoutubeVideo? _laeuft;

  @override
  void initState() {
    super.initState();
    final wahlId = widget.wahlId;
    final wahl = widget.wahl;
    _fest = [
      if (wahlId != null && wahl != null)
        YoutubeVideo(
          videoId: wahlId,
          title: wahl.titel,
          channel: wahl.kanal,
          thumbnail: '',
          published: '',
          description: '',
        ),
      for (final id in widget.ids)
        if (id != wahlId)
          if (kartenVideos[id] case final KartenVideo v)
            YoutubeVideo(
              videoId: id,
              title: v.titel,
              channel: v.kanal,
              thumbnail: '',
              published: '',
              description: '',
            ),
    ];
    _pruefen();
  }

  /// Drops videos that were deleted or locked since the last check.
  Future<void> _pruefen() async {
    final weg = <String>{};
    for (final v in _fest) {
      if (await YoutubeService.instance.istWeg(v.videoId)) weg.add(v.videoId);
    }
    if (!mounted || weg.isEmpty) return;
    setState(() => _fest = [
          for (final v in _fest)
            if (!weg.contains(v.videoId)) v,
        ]);
  }

  Future<void> _suchen() async {
    setState(() => _laedt = true);
    final neu =
        await YoutubeService.instance.searchVideos(widget.suche, max: 5);
    if (!mounted) return;
    setState(() {
      _laedt = false;
      _gesucht = true;
      _mehr = [
        for (final v in neu)
          if (_fest.every((f) => f.videoId != v.videoId)) v,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_laeuft != null) ...[
          YoutubePlayerInline(
            key: ValueKey(_laeuft!.videoId),
            video: _laeuft!,
            onClose: () => setState(() => _laeuft = null),
          ),
          const SizedBox(height: 12),
        ],
        if (_fest.isEmpty && !_gesucht)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Für diesen Ort ist noch kein Video fest ausgesucht.',
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),
          ),
        for (final v in _fest) _zeile(v),
        if (_mehr.isNotEmpty) ...[
          const WissenTitel('Auf YouTube gefunden'),
          for (final v in _mehr) _zeile(v),
        ],
        if (_gesucht && _mehr.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Gerade wurde nichts Weiteres gefunden.',
              style: TextStyle(color: Colors.white60, fontSize: 14),
            ),
          ),
        if (!_gesucht)
          TextButton.icon(
            onPressed: _laedt ? null : _suchen,
            icon: _laedt
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: widget.farbe),
                  )
                : const Icon(Icons.search),
            label: const Text('Weitere Videos suchen'),
            style: TextButton.styleFrom(
              foregroundColor: widget.farbe,
              minimumSize: const Size(48, 48),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _zeile(YoutubeVideo v) {
    final an = _laeuft?.videoId == v.videoId;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => setState(() => _laeuft = an ? null : v),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            Stack(alignment: Alignment.center, children: [
              WbCachedImage(
                v.thumbnail.isNotEmpty ? v.thumbnail : v.fallbackThumbnail,
                width: 104,
                height: 62,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(8),
                errorWidget: Container(
                  width: 104,
                  height: 62,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              Icon(an ? Icons.stop_circle : Icons.play_circle_fill,
                  color: Colors.white, size: 30),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14, height: 1.3)),
                  Text(v.channel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 14)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
