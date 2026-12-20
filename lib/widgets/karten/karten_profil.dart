// Parts of the detail page of a place: a short profile (when, where, who,
// why it matters), a small time line, and links into the library and the
// podcast of the same world. Library texts are not copied, only linked.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/karten_modell.dart';
import '../../models/knowledge_extended_models.dart';
import '../../screens/shared/knowledge_reader_mode.dart';
import '../../screens/shared/podcast/podcast_screen.dart';
import '../../screens/wissen/cinematic_book_reader_screen.dart';
import '../../services/free_research_tools_service.dart';
import '../../services/podcast_service.dart';
import '../../services/unified_knowledge_service.dart';
import '../welten/wissen_bausteine.dart';
import 'karten_bausteine.dart';
import 'karten_logik.dart';

const _text = TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);

/// Words of a place that are worth looking for in other texts.
List<String> kartenOrtWoerter(KartenOrt o) {
  final roh = '${o.name} ${o.stichworte.join(' ')}'
      .toLowerCase()
      .split(RegExp(r'[^a-zäöüß0-9]+'));
  return {
    for (final w in roh)
      if (w.length >= 5 && !_allgemein.contains(w)) w,
  }.toList();
}

const _allgemein = {
  'kloster',
  'tempel',
  'schrein',
  'kirche',
  'insel',
  'stadt',
  'berlin',
  'zentrum',
  'institut',
  'stiftung',
  'gesellschaft',
  'universität',
  'national',
  'international',
  'world',
  'heute',
  'damals',
};

/// Library entries of a world that belong to a place: the name of the place
/// or one of its words appears in the title or the tags.
List<KnowledgeEntry> kartenArtikelZu(
    KartenOrt o, String welt, List<KnowledgeEntry> alle,
    {int max = 4}) {
  final woerter = kartenOrtWoerter(o);
  if (woerter.isEmpty) return const [];
  final treffer = <KnowledgeEntry, int>{};
  for (final e in alle) {
    if (e.world != welt) continue;
    final titel = e.title.toLowerCase();
    final tags = e.tags.map((t) => t.toLowerCase()).toList();
    var punkte = 0;
    if (titel.contains(o.name.toLowerCase())) punkte += 5;
    for (final w in woerter) {
      if (titel.contains(w)) punkte += 2;
      if (tags.any((t) => t.contains(w))) punkte += 1;
    }
    if (punkte >= 2) treffer[e] = punkte;
  }
  final liste = treffer.keys.toList()
    ..sort((a, b) => treffer[b]!.compareTo(treffer[a]!));
  return liste.take(max).toList();
}

/// Podcast episodes whose title or topic names the place.
List<PodcastEpisode> kartenFolgenZu(KartenOrt o, List<PodcastEpisode> alle,
    {int max = 3}) {
  final woerter = kartenOrtWoerter(o);
  return [
    for (final e in alle)
      if (woerter.any((w) => '${e.title} ${e.topic}'.toLowerCase().contains(w)))
        e,
  ].take(max).toList();
}

/// When, where, what and why in four short lines.
class KartenProfil extends StatelessWidget {
  const KartenProfil({
    super.key,
    required this.ort,
    required this.kategorie,
    required this.farbe,
  });

  final KartenOrt ort;
  final String kategorie;
  final Color farbe;

  @override
  Widget build(BuildContext context) {
    final jahr = kartenJahr(ort);
    final zeilen = <List<String>>[
      if (jahr != null) ['Wann', 'ab ${kartenJahrText(jahr)}'],
      [
        'Wo',
        [
          if (ort.land.isNotEmpty) ort.land,
          '${ort.lat.toStringAsFixed(2)}°, ${ort.lng.toStringAsFixed(2)}°',
        ].join(' · ')
      ],
      if (kategorie.isNotEmpty) ['Was', kategorie],
      if (ort.leute.isNotEmpty) ['Wer', ort.leute.take(2).join(', ')],
      if (ort.influence.isNotEmpty) ['Warum wichtig', ort.influence],
    ];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: farbe.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: farbe.withValues(alpha: 0.25)),
      ),
      child: Column(children: [
        for (final z in zeilen)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 110,
                child: Text(z[0],
                    style: TextStyle(
                        color: farbe,
                        fontSize: 14,
                        fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: Text(z[1],
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.4)),
              ),
            ]),
          ),
      ]),
    );
  }
}

/// The time line of a place, each line "year: what happened".
class KartenZeitleiste extends StatelessWidget {
  const KartenZeitleiste(this.zeilen, {super.key, required this.farbe});
  final List<String> zeilen;
  final Color farbe;

  @override
  Widget build(BuildContext context) {
    if (zeilen.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Zeitleiste'),
        for (final (i, z) in zeilen.indexed) _zeile(z, i == zeilen.length - 1),
      ],
    );
  }

  Widget _zeile(String z, bool letzte) {
    final i = z.indexOf(':');
    final wann = i > 0 ? z.substring(0, i).trim() : '';
    final was = i > 0 ? z.substring(i + 1).trim() : z;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 18,
          child: Column(children: [
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(color: farbe, shape: BoxShape.circle),
            ),
            if (!letzte)
              Expanded(
                child:
                    Container(width: 2, color: farbe.withValues(alpha: 0.35)),
              ),
          ]),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text.rich(
              TextSpan(children: [
                if (wann.isNotEmpty)
                  TextSpan(
                      text: '$wann  ',
                      style:
                          TextStyle(color: farbe, fontWeight: FontWeight.w600)),
                TextSpan(text: was),
              ]),
              style: _text,
            ),
          ),
        ),
      ]),
    );
  }
}

/// Library entries and podcast episodes of the same world about this place.
class KartenMehrDazu extends StatefulWidget {
  const KartenMehrDazu({
    super.key,
    required this.ort,
    required this.welt,
    required this.farbe,
    this.artikel,
    this.folgen,
  });

  final KartenOrt ort;
  final String welt;
  final Color farbe;

  /// For tests and preview pictures: fixed lists instead of loading.
  final List<KnowledgeEntry>? artikel;
  final List<PodcastEpisode>? folgen;

  @override
  State<KartenMehrDazu> createState() => _KartenMehrDazuState();
}

class _KartenMehrDazuState extends State<KartenMehrDazu> {
  static List<PodcastEpisode>? _cache;
  static String? _cacheWelt;

  late final List<KnowledgeEntry> _artikel = kartenArtikelZu(
      widget.ort,
      widget.welt,
      widget.artikel ?? UnifiedKnowledgeService.mitgelieferteArtikel);
  List<PodcastEpisode> _folgen = const [];

  @override
  void initState() {
    super.initState();
    final fest = widget.folgen;
    if (fest != null) {
      _folgen = kartenFolgenZu(widget.ort, fest);
    } else {
      _laden();
    }
  }

  Future<void> _laden() async {
    try {
      if (_cacheWelt != widget.welt) {
        _cache = await PodcastService.instance.fetchReleased(widget.welt);
        _cacheWelt = widget.welt;
      }
      if (!mounted) return;
      setState(() => _folgen = kartenFolgenZu(widget.ort, _cache ?? const []));
    } catch (_) {
      // Without network the podcast links are left out; the rest works.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_artikel.isEmpty && _folgen.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Mehr dazu in der Weltenbibliothek'),
        for (final e in _artikel)
          KartenWeg(
            icon: e.type == 'book' ? Icons.menu_book : Icons.article_outlined,
            titel: e.title,
            text: e.type == 'book'
                ? 'Buch in der Bibliothek'
                : 'Artikel in der Bibliothek',
            farbe: widget.farbe,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => e.type == 'book'
                  ? CinematicBookReaderScreen(book: e)
                  : KnowledgeReaderMode(entry: e, world: widget.welt),
            )),
          ),
        for (final f in _folgen)
          KartenWeg(
            icon: Icons.headphones,
            titel: f.title,
            text: 'Podcast · ${f.topic}, Folge ${f.episodeNo}',
            farbe: widget.farbe,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) =>
                  PodcastPlayerScreen(episode: f, primary: widget.farbe),
            )),
          ),
      ],
    );
  }
}

/// Wikipedia article a place was taken from, or null.
String? kartenWikipediaArtikel(KartenOrt o) {
  if (o.quellen.isEmpty) return null;
  final q = KartenQuelle.lesen(o.quellen.first);
  const vorn = 'Wikipedia: ';
  return q.name.startsWith(vorn) ? q.name.substring(vorn.length) : null;
}

/// Beginning of the Wikipedia article, loaded when the place is opened.
/// Without network nothing is shown; the own text above stays.
class KartenWikipedia extends StatefulWidget {
  KartenWikipedia(this.ort, {required this.farbe, this.laden})
      : super(key: ValueKey('wiki_${ort.name}'));

  final KartenOrt ort;
  final Color farbe;

  /// For tests: replaces the network.
  final Future<WikipediaSummary?> Function(String artikel)? laden;

  @override
  State<KartenWikipedia> createState() => _KartenWikipediaState();
}

class _KartenWikipediaState extends State<KartenWikipedia> {
  WikipediaSummary? _text0;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  Future<void> _laden() async {
    final artikel = kartenWikipediaArtikel(widget.ort);
    if (artikel == null) return;
    final s = await (widget.laden ??
        FreeResearchToolsService().getWikipediaSummary)(artikel);
    if (s != null && s.extract.trim().isNotEmpty && mounted) {
      setState(() => _text0 = s);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _text0;
    if (s == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WissenTitel('Aus Wikipedia'),
        Text(s.extract.trim(), style: _text),
        QuelleLink('Wikipedia, CC BY-SA 4.0: ${s.title}', s.url),
      ],
    );
  }
}
