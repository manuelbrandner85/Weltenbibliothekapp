// Free reading (Weltenbibliothek 7.0): free versions of articles (item 1),
// free books (2, 7), open studies (3), free PDFs (8), the Internet Archive
// (6) and audiobooks (9). Only legal open sources, see frei_quellen.dart.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../../services/frei/frei_quellen.dart';
import '../../../../services/osint_history_service.dart';
import '../../../../widgets/materie/osint_source_banner.dart';
import 'frei_ui.dart';

/// Search over several free sources with one field.
class FreiSuchWerkzeug extends StatefulWidget {
  const FreiSuchWerkzeug({
    super.key,
    required this.id,
    required this.titel,
    required this.erklaerung,
    required this.hinweis,
    required this.quellen,
    required this.banner,
    this.query,
    this.filter,
    this.arten,
  });

  /// Key of the search history.
  final String id;
  final String titel;
  final String erklaerung;
  final String hinweis;
  final Map<String, Future<List<FreiTreffer>> Function()> Function(
      String q, String? art) quellen;
  final OsintSourceBanner banner;
  final String? query;

  /// Keeps only some hits (e.g. those with a PDF).
  final bool Function(FreiTreffer t)? filter;

  /// Optional choice above the list, value -> label.
  final Map<String?, String>? arten;

  @override
  State<FreiSuchWerkzeug> createState() => _FreiSuchWerkzeugState();
}

class _FreiSuchWerkzeugState extends State<FreiSuchWerkzeug> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  String? _fehler;
  String? _ausfall;
  List<FreiTreffer>? _treffer;
  String? _art;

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
      setState(() => _fehler = 'Gib zuerst einen Titel, einen Namen oder ein '
          'Thema ein.');
      return;
    }
    FocusScope.of(context).unfocus();
    OsintHistoryService.instance.add(widget.id, q);
    setState(() {
      _busy = true;
      _fehler = null;
      _ausfall = null;
    });
    final quellen = widget.quellen(q, _art);
    final r = await FreiQuellenService.instance.zusammen(quellen);
    if (!mounted) return;
    final liste = widget.filter == null
        ? r.treffer
        : r.treffer.where(widget.filter!).toList();
    setState(() {
      _busy = false;
      if (r.ausgefallen.length == quellen.length) {
        _fehler = 'Die Quellen antworten gerade nicht. Es wurde nichts '
            'gefunden, weil nichts geprüft werden konnte. Bitte später noch '
            'einmal versuchen.';
        _treffer = null;
      } else {
        _ausfall = freiAusfallText(r.ausgefallen);
        _treffer = liste;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = _treffer;
    return FreiSeite(
      titel: widget.titel,
      kinder: [
        FreiErklaerung(widget.erklaerung),
        FreiSuche(
          controller: _ctrl,
          hinweis: widget.hinweis,
          onSuche: _suche,
          busy: _busy,
        ),
        if (widget.arten != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in widget.arten!.entries)
                  ChoiceChip(
                    label: Text(e.value),
                    selected: _art == e.key,
                    onSelected: (_) {
                      setState(() => _art = e.key);
                      if (_ctrl.text.trim().isNotEmpty) _suche();
                    },
                  ),
              ],
            ),
          ),
        widget.banner,
        if (_fehler != null) FreiMeldung(_fehler!),
        if (_ausfall != null)
          FreiMeldung(_ausfall!, farbe: kFreiWarn, icon: Icons.cloud_off),
        if (t != null && t.isEmpty)
          const FreiMeldung(
            'Dazu habe ich nichts Freies gefunden. Versuch andere Wörter, '
            'oft hilft der englische Titel.',
            farbe: kFreiLeise,
            icon: Icons.info_outline,
          ),
        if (t != null) ...[
          if (t.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('${t.length} freie Treffer',
                  style: const TextStyle(color: kFreiLeise, fontSize: 14)),
            ),
          for (final x in t) FreiTrefferKarte(x),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// The tools
// ---------------------------------------------------------------------------

/// Item 2 and 7: whole books that may be read for free.
class FreieBuecherTool extends StatelessWidget {
  const FreieBuecherTool({super.key, this.query});
  final String? query;

  @override
  Widget build(BuildContext context) => FreiSuchWerkzeug(
        id: 'frei_buecher',
        titel: 'Freie Bücher',
        query: query,
        erklaerung: 'Sucht ganze Bücher, die du kostenlos und erlaubt lesen '
            'darfst: gemeinfreie Klassiker bei Project Gutenberg, freie und '
            'ausleihbare Bücher bei Open Library und Texte im Internet '
            'Archive.',
        hinweis: 'Titel oder Name, z. B. Faust Goethe',
        banner: const OsintSourceBanner(
          source: 'Nur Bücher, die frei sind oder kostenlos ausgeliehen werden '
              'dürfen. Keine Raubkopien.',
          accent: kFreiAkzent,
          sources: [
            OsintSource('Project Gutenberg', 'https://www.gutenberg.org'),
            OsintSource('Open Library', 'https://openlibrary.org'),
            OsintSource('Internet Archive', 'https://archive.org'),
          ],
        ),
        quellen: (q, _) => {
          'Project Gutenberg': () => FreiQuellenService.instance.gutenberg(q),
          'Open Library': () => FreiQuellenService.instance.openLibrary(q),
          'Internet Archive': () =>
              FreiQuellenService.instance.archiv(q, typ: 'texts'),
        },
      );
}

/// Item 3: open journals and preprints. OpenAlex is searched by the
/// existing "Ganz lesbar" tool next to this one, so it is not repeated here.
class FreieStudienTool extends StatelessWidget {
  const FreieStudienTool({super.key, this.query});
  final String? query;

  @override
  Widget build(BuildContext context) => FreiSuchWerkzeug(
        id: 'frei_studien',
        titel: 'Offene Zeitschriften',
        query: query,
        erklaerung: 'Sucht in offenen Fachzeitschriften (DOAJ) und bei '
            'Vorabdrucken (arXiv). Alles ist ganz und erlaubt frei lesbar. '
            'Weitere freie Studien findest du unter „Ganz lesbar“. Englische '
            'Wörter finden mehr.',
        hinweis: 'Thema oder Titel',
        banner: const OsintSourceBanner(
          source: 'Nur Open Access: Die Texte liegen bei den Zeitschriften '
              'oder bei arXiv (Cornell University).',
          accent: kFreiAkzent,
          sources: [
            OsintSource('DOAJ', 'https://doaj.org'),
            OsintSource('arXiv', 'https://arxiv.org'),
          ],
        ),
        quellen: (q, _) => {
          'DOAJ': () => FreiQuellenService.instance.doaj(q),
          'arXiv': () => FreiQuellenService.instance.arxiv(q),
        },
      );
}

/// Item 8: free PDFs of books and studies.
class FreiePdfTool extends StatelessWidget {
  const FreiePdfTool({super.key, this.query});
  final String? query;

  @override
  Widget build(BuildContext context) => FreiSuchWerkzeug(
        id: 'frei_pdf',
        titel: 'Freie PDFs',
        query: query,
        erklaerung: 'Zeigt nur Treffer, die du direkt als PDF laden darfst: '
            'freie Studien, Vorabdrucke und gemeinfreie Bücher aus dem '
            'Internet Archive.',
        hinweis: 'Titel oder Thema',
        filter: (t) => t.pdf != null,
        banner: const OsintSourceBanner(
          source: 'Jede PDF kommt von der Stelle, die sie frei weitergeben '
              'darf.',
          accent: kFreiAkzent,
          sources: [
            OsintSource('OpenAlex', 'https://openalex.org'),
            OsintSource('arXiv', 'https://arxiv.org'),
            OsintSource('Open Library', 'https://openlibrary.org'),
            OsintSource('DOAJ', 'https://doaj.org'),
          ],
        ),
        quellen: (q, _) => {
          'OpenAlex': () =>
              FreiQuellenService.instance.openAlex(q, nurPdf: true),
          'arXiv': () => FreiQuellenService.instance.arxiv(q),
          'Open Library': () => FreiQuellenService.instance.openLibrary(q),
          'DOAJ': () => FreiQuellenService.instance.doaj(q),
        },
      );
}

/// Item 6: everything in the Internet Archive.
class ArchivSucheTool extends StatelessWidget {
  const ArchivSucheTool({super.key, this.query});
  final String? query;

  @override
  Widget build(BuildContext context) => FreiSuchWerkzeug(
        id: 'archiv',
        titel: 'Internet Archive',
        query: query,
        erklaerung: 'Durchsucht das Internet Archive: Bücher, alte Filme, '
            'Tonaufnahmen und Software, die dort öffentlich liegen. Alte '
            'Fassungen einer Webseite findest du unter „Artikel frei“.',
        hinweis: 'Suchwort, z. B. Mondlandung',
        arten: const {
          null: 'Alles',
          'texts': 'Texte',
          'movies': 'Filme',
          'audio': 'Ton',
        },
        banner: const OsintSourceBanner(
          source: 'Gemeinnützige Bibliothek in San Francisco. Prüfe bei jedem '
              'Stück die Rechteangabe auf der Seite.',
          accent: kFreiAkzent,
          sources: [OsintSource('Internet Archive', 'https://archive.org')],
        ),
        quellen: (q, art) => {
          'Internet Archive': () =>
              FreiQuellenService.instance.archiv(q, typ: art),
        },
      );
}

/// Item 9: free culture to listen to, instead of Open Culture.
class HoerbuecherTool extends StatelessWidget {
  const HoerbuecherTool({super.key, this.query});
  final String? query;

  @override
  Widget build(BuildContext context) => FreiSuchWerkzeug(
        id: 'hoerbuecher',
        titel: 'Hörbücher',
        query: query,
        erklaerung: 'Gemeinfreie Bücher, von Freiwilligen vorgelesen, viele '
            'auch auf Deutsch. Bei LibriVox sucht der Anfang des Titels, im '
            'Internet Archive jedes Wort.',
        hinweis: 'Titel, z. B. Der Schimmelreiter',
        banner: const OsintSourceBanner(
          source: 'Alle Aufnahmen sind gemeinfrei und dürfen frei gehört und '
              'weitergegeben werden.',
          accent: kFreiAkzent,
          sources: [
            OsintSource('LibriVox', 'https://librivox.org'),
            OsintSource('Internet Archive',
                'https://archive.org/details/librivoxaudio'),
          ],
        ),
        quellen: (q, _) => {
          'LibriVox': () => FreiQuellenService.instance.librivox(q),
          'Internet Archive': () => FreiQuellenService.instance
              .archiv(q, typ: 'audio', sammlung: 'librivoxaudio'),
        },
      );
}

// ---------------------------------------------------------------------------
// Item 1: free version of an article
// ---------------------------------------------------------------------------

class ArtikelFreiTool extends StatefulWidget {
  const ArtikelFreiTool({super.key, this.query});
  final String? query;

  @override
  State<ArtikelFreiTool> createState() => _ArtikelFreiToolState();
}

class _ArtikelFreiToolState extends State<ArtikelFreiTool> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  String? _fehler;
  FreieFassung? _fassung;
  bool _fassungFehlt = false;
  ArchivKopie? _kopie;
  bool _kopieGeprueft = false;
  List<FreiTreffer>? _titel;
  final List<String> _aus = [];

  @override
  void initState() {
    super.initState();
    if (widget.query != null) {
      _ctrl.text = widget.query!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pruefen();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _pruefen() async {
    final q = _ctrl.text.trim();
    if (q.isEmpty) {
      setState(() => _fehler =
          'Füge den Link eines Artikels, eine DOI oder einen Titel ein.');
      return;
    }
    FocusScope.of(context).unfocus();
    OsintHistoryService.instance.add('frei_artikel', q);
    setState(() {
      _busy = true;
      _fehler = null;
      _fassung = null;
      _fassungFehlt = false;
      _kopie = null;
      _kopieGeprueft = false;
      _titel = null;
      _aus.clear();
    });
    final s = FreiQuellenService.instance;
    final doi = doiAus(q);
    final istLink = RegExp(r'^https?://', caseSensitive: false).hasMatch(q);
    Future<void> versuch(String name, Future<void> Function() f) async {
      try {
        await f();
      } catch (_) {
        _aus.add(name);
      }
    }

    final arbeit = <Future<void>>[
      if (doi != null)
        versuch('Unpaywall', () async => _fassung = await s.unpaywall(doi)),
      if (istLink)
        versuch('Internet Archive', () async {
          _kopie = await s.wayback(q);
          _kopieGeprueft = true;
        }),
      if (doi == null && !istLink)
        versuch('OpenAlex',
            () async => _titel = (await s.openAlex(q)).take(8).toList()),
    ];
    await Future.wait(arbeit);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _fassungFehlt = doi != null && _fassung != null && !_fassung!.frei;
      if (_aus.length == arbeit.length) {
        _fehler = 'Die Quellen antworten gerade nicht. Es wurde nichts '
            'geprüft. Bitte später noch einmal versuchen.';
      }
    });
  }

  String _datum(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final f = _fassung;
    final k = _kopie;
    return FreiSeite(
      titel: 'Artikel frei lesen',
      kinder: [
        const FreiErklaerung(
          'Steht ein Artikel hinter einer Bezahlschranke, gibt es oft eine '
          'freie, erlaubte Fassung: bei einer Hochschule, beim Verlag selbst '
          'oder als Kopie im Internet-Archiv. Eine Bezahlschranke wird hier '
          'nicht umgangen.',
        ),
        FreiSuche(
          controller: _ctrl,
          hinweis: 'Link, DOI oder Titel',
          knopf: 'Freie Fassung suchen',
          icon: Icons.lock_open_rounded,
          onSuche: _pruefen,
          busy: _busy,
          tastatur: TextInputType.url,
        ),
        const OsintSourceBanner(
          source: 'Unpaywall kennt freie Fassungen von Studien, das Internet '
              'Archive gespeicherte Kopien von Webseiten. Beides ist legal.',
          accent: kFreiAkzent,
          sources: [
            OsintSource('Unpaywall', 'https://unpaywall.org'),
            OsintSource('Wayback Machine', 'https://web.archive.org'),
            OsintSource('OpenAlex', 'https://openalex.org'),
          ],
        ),
        if (_fehler != null) FreiMeldung(_fehler!),
        if (_fehler == null && _aus.isNotEmpty)
          FreiMeldung(freiAusfallText(_aus)!,
              farbe: kFreiWarn, icon: Icons.cloud_off),
        if (f != null && f.frei)
          FreiKarte(
            rand: kFreiGut.withValues(alpha: 0.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.verified_rounded, color: kFreiGut, size: 22),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('Es gibt eine freie Fassung',
                        style: TextStyle(
                            color: kFreiGut,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                  ),
                ]),
                const SizedBox(height: 8),
                if (f.titel.isNotEmpty)
                  Text(f.titel,
                      style: const TextStyle(color: kFreiText, fontSize: 15)),
                const SizedBox(height: 6),
                Text(
                  [
                    if (f.ort != null) 'Liegt ${f.ort}',
                    if (f.fassung != null) f.fassung!,
                    if (f.lizenz != null) 'Lizenz: ${f.lizenz}',
                  ].join(' · '),
                  style: const TextStyle(color: kFreiLeise, fontSize: 14),
                ),
                Wrap(spacing: 4, children: [
                  if (f.link != null)
                    TextButton.icon(
                      onPressed: () => freiImApp(context, f.titel, f.link!),
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text('Lesen'),
                    ),
                  if (f.pdf != null)
                    TextButton.icon(
                      onPressed: () => freiExtern(context, f.pdf!),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('PDF'),
                    ),
                ]),
              ],
            ),
          ),
        if (_fassungFehlt)
          const FreiMeldung(
            'Zu dieser DOI ist keine freie Fassung bekannt. Du darfst die '
            'Autorinnen und Autoren per E-Mail um eine Kopie bitten, das '
            'klappt oft. Viele Bibliotheken leihen den Artikel auch aus.',
            farbe: kFreiLeise,
            icon: Icons.info_outline,
          ),
        if (k != null)
          FreiKarte(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  k.zeit == null
                      ? 'Das Internet-Archiv hat eine Kopie dieser Seite.'
                      : 'Das Internet-Archiv hat eine Kopie vom ${_datum(k.zeit!)}.',
                  style: const TextStyle(
                      color: kFreiText, fontSize: 15, height: 1.4),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Was beim Speichern hinter einer Bezahlschranke lag, fehlt '
                  'auch in der Kopie.',
                  style: TextStyle(color: kFreiLeise, fontSize: 14),
                ),
                TextButton.icon(
                  onPressed: () => freiImApp(context, 'Archiv-Kopie', k.url),
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: const Text('Kopie öffnen'),
                ),
              ],
            ),
          ),
        if (_kopieGeprueft && k == null)
          const FreiMeldung(
            'Im Internet-Archiv liegt keine Kopie dieser Seite. Gib den '
            'Titel des Artikels ein, dann suche ich nach einer freien '
            'Fassung.',
            farbe: kFreiLeise,
            icon: Icons.info_outline,
          ),
        if (_titel != null && _titel!.isEmpty)
          const FreiMeldung(
            'Zu diesem Titel kenne ich keine freie Fassung.',
            farbe: kFreiLeise,
            icon: Icons.info_outline,
          ),
        if (_titel != null)
          for (final t in _titel!) FreiTrefferKarte(t),
      ],
    );
  }
}
