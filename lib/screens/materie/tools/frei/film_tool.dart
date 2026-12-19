// "Where does it run?" (Weltenbibliothek 7.0, item 5). JustWatch has no
// free interface, so this combines three free, legal sources: Wikidata for
// streaming catalogue links, the public broadcasters' media libraries and
// public domain films in the Internet Archive.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../services/frei/film_finder.dart';
import '../../../../services/frei/frei_quellen.dart';
import '../../../../services/osint_history_service.dart';
import '../../../../widgets/materie/osint_source_banner.dart';
import 'frei_ui.dart';

class FilmFinderTool extends StatefulWidget {
  const FilmFinderTool({super.key, this.query, this.finder});
  final String? query;

  /// For tests.
  final FilmFinder? finder;

  @override
  State<FilmFinderTool> createState() => _FilmFinderToolState();
}

class _FilmFinderToolState extends State<FilmFinderTool> {
  final _ctrl = TextEditingController();
  late final FilmFinder _finder = widget.finder ?? FilmFinder();
  bool _busy = false;
  String? _fehler;
  final List<String> _aus = [];
  List<FilmTitel>? _titel;
  List<MediathekSendung>? _mediathek;
  List<FreiTreffer>? _archiv;

  /// Links per Wikidata id once loaded, null entry = loading.
  final Map<String, List<StreamLink>?> _links = {};
  final Set<String> _linkFehler = {};

  @override
  void initState() {
    super.initState();
    if (widget.query != null) {
      _ctrl.text = widget.query!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _suche();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _suche() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty) {
      setState(
          () => _fehler = 'Gib den Titel eines Films oder einer Serie ein.');
      return;
    }
    FocusScope.of(context).unfocus();
    OsintHistoryService.instance.add('filme', q);
    setState(() {
      _busy = true;
      _fehler = null;
      _aus.clear();
      _titel = null;
      _mediathek = null;
      _archiv = null;
      _links.clear();
      _linkFehler.clear();
    });
    Future<void> versuch(String name, Future<void> Function() f) async {
      try {
        await f();
      } catch (_) {
        _aus.add(name);
      }
    }

    await Future.wait([
      versuch('Wikidata', () async => _titel = await _finder.titel(q)),
      versuch(
          'Mediatheken', () async => _mediathek = await _finder.mediathek(q)),
      versuch(
          'Internet Archive',
          () async => _archiv = await FreiQuellenService.instance
              .archiv(q, typ: 'movies', sammlung: 'feature_films')),
    ]);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (_aus.length == 3) {
        _fehler = 'Die Quellen antworten gerade nicht. Bitte später noch '
            'einmal versuchen.';
      }
    });
    // The first match is usually the one meant: show its links at once.
    final erster = _titel?.isNotEmpty == true ? _titel!.first : null;
    if (erster != null) _ladeLinks(erster.id);
  }

  Future<void> _ladeLinks(String id) async {
    if (_links.containsKey(id)) return;
    setState(() {
      _links[id] = null;
      _linkFehler.remove(id);
    });
    try {
      final l = await _finder.links(id);
      if (mounted) setState(() => _links[id] = l);
    } catch (_) {
      if (mounted) {
        setState(() {
          _links.remove(id);
          _linkFehler.add(id);
        });
      }
    }
  }

  String _datum(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  Widget _ueberschrift(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
        child: Text(text,
            style: const TextStyle(
                color: kFreiText, fontSize: 17, fontWeight: FontWeight.w600)),
      );

  Widget _titelKarte(FilmTitel t) {
    final geladen = _links.containsKey(t.id);
    final links = _links[t.id];
    return FreiKarte(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.name,
              style: const TextStyle(
                  color: kFreiText, fontSize: 16, fontWeight: FontWeight.w600)),
          if (t.beschreibung.isNotEmpty)
            Text(t.beschreibung,
                style: const TextStyle(color: kFreiLeise, fontSize: 14)),
          const SizedBox(height: 6),
          if (_linkFehler.contains(t.id))
            TextButton(
              onPressed: () => _ladeLinks(t.id),
              child: const Text('Nicht geladen. Noch einmal versuchen'),
            )
          else if (!geladen)
            TextButton.icon(
              onPressed: () => _ladeLinks(t.id),
              icon: const Icon(Icons.live_tv_rounded, size: 18),
              label: const Text('Wo läuft das?'),
            )
          else if (links == null)
            const Padding(
              padding: EdgeInsets.all(8),
              child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (links.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                  'Wikidata kennt dafür keinen Streamingdienst. Schau unten in '
                  'den Mediatheken.',
                  style: TextStyle(color: kFreiLeise, fontSize: 14)),
            )
          else ...[
            Wrap(spacing: 4, children: [
              for (final l in links)
                TextButton.icon(
                  onPressed: () => freiExtern(context, l.url),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(l.anbieter),
                ),
            ]),
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Laut Wikidata im Angebot (gewesen). Ob es in deinem Land '
                'gerade läuft und was es kostet, zeigt der Dienst selbst.',
                style: TextStyle(color: kFreiLeise, fontSize: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titel = _titel;
    final med = _mediathek;
    final arch = _archiv;
    return FreiSeite(
      titel: 'Wo läuft der Film?',
      kinder: [
        const FreiErklaerung(
          'Gib einen Film oder eine Serie ein. Du siehst, bei welchen '
          'Streamingdiensten es ihn laut Wikidata gibt, was in den '
          'Mediatheken von ARD, ZDF, arte und anderen läuft und welche '
          'alten Filme frei im Internet Archive liegen.',
        ),
        FreiSuche(
          controller: _ctrl,
          hinweis: 'Titel, z. B. Das Boot',
          onSuche: _suche,
          busy: _busy,
          icon: Icons.movie,
        ),
        const OsintSourceBanner(
          source: 'Wikidata und MediathekViewWeb sind frei und ohne Konto. '
              'Gesehen wird beim Anbieter selbst.',
          accent: kFreiAkzent,
          sources: [
            OsintSource('Wikidata', 'https://www.wikidata.org'),
            OsintSource('MediathekViewWeb', 'https://mediathekviewweb.de'),
            OsintSource('Internet Archive',
                'https://archive.org/details/feature_films'),
          ],
        ),
        if (_fehler != null) FreiMeldung(_fehler!),
        if (_fehler == null && _aus.isNotEmpty)
          FreiMeldung(freiAusfallText(_aus)!,
              farbe: kFreiWarn, icon: Icons.cloud_off),
        if (titel != null) ...[
          _ueberschrift('Streamingdienste'),
          if (titel.isEmpty)
            const FreiMeldung(
                'Keinen Film und keine Serie mit diesem Namen '
                'gefunden.',
                farbe: kFreiLeise,
                icon: Icons.info_outline),
          for (final t in titel.take(6)) _titelKarte(t),
        ],
        if (med != null) ...[
          _ueberschrift('In den Mediatheken'),
          if (med.isEmpty)
            const FreiMeldung('Gerade nichts in den Mediatheken.',
                farbe: kFreiLeise, icon: Icons.info_outline),
          for (final m in med.take(15))
            FreiKarte(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.titel,
                      style: const TextStyle(
                          color: kFreiText,
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                  Text(
                    [
                      m.sender,
                      if (m.thema.isNotEmpty && m.thema != m.titel) m.thema,
                      if (m.minuten != null) '${m.minuten} Min.',
                      if (m.datum != null) _datum(m.datum!),
                    ].join(' · '),
                    style: const TextStyle(color: kFreiLeise, fontSize: 14),
                  ),
                  TextButton.icon(
                    onPressed: () => freiImApp(context, m.titel, m.url),
                    icon: const Icon(Icons.play_circle_outline, size: 18),
                    label: const Text('In der Mediathek ansehen'),
                  ),
                ],
              ),
            ),
        ],
        if (arch != null && arch.isNotEmpty) ...[
          _ueberschrift('Frei im Internet Archive'),
          for (final a in arch.take(10)) FreiTrefferKarte(a),
        ],
      ],
    );
  }
}
