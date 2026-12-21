// Additional-Sources (R3): erweiterte Quellenliste mit In-App-Browser,
// Lesezeichen-System (SharedPreferences) und optionaler Auto-Translation
// via Google Translate Wrapper.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../data/erklaert/archiv_beispiel.dart';
import '../shared/akten/akten_screen.dart';
import '../../widgets/restriction_gate.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class _Source {
  final String title;
  final String description;
  final String url;
  final IconData icon;
  final String category;
  const _Source({
    required this.title,
    required this.description,
    required this.url,
    required this.icon,
    required this.category,
  });
}

const _accent = Color(0xFF1970FF);
const _bg = Color(0xFF0A0A0A);
const _surface = Color(0xFF0D0B0A);

const _sources = <_Source>[
  // Germany
  _Source(
    title: 'Bundesarchiv',
    description: 'Akten von Kaiserreich, NS-Zeit, DDR und Bundesrepublik',
    url: 'https://invenio.bundesarchiv.de/',
    icon: Icons.account_balance,
    category: 'Deutschland',
  ),
  _Source(
    title: 'Stasi-Unterlagen-Archiv',
    description: 'Akten der Stasi, auch Antrag auf die eigene Akte',
    url: 'https://www.stasi-unterlagen-archiv.de/',
    icon: Icons.folder_open,
    category: 'Deutschland',
  ),
  _Source(
    title: 'FragDenStaat',
    description: 'Behörden kostenlos nach Dokumenten fragen',
    url: 'https://fragdenstaat.de/',
    icon: Icons.article,
    category: 'Deutschland',
  ),
  _Source(
    title: 'Politisches Archiv',
    description: 'Verträge und Akten des Auswärtigen Amts',
    url: 'https://politisches-archiv.diplo.de/',
    icon: Icons.public,
    category: 'Deutschland',
  ),
  _Source(
    title: 'Protokolle des RKI-Krisenstabs',
    description: 'Die Sitzungen der Corona-Zeit, 2024 veröffentlicht',
    url:
        'https://www.rki.de/DE/Themen/Infektionskrankheiten/Infektionskrankheiten-A-Z/C/COVID-19-Pandemie/Protokolle/COVID-19-Krisenstabsprotokolle.html',
    icon: Icons.biotech,
    category: 'Deutschland',
  ),
  _Source(
    title: 'Bundestag, Dokumente',
    description: 'Gesetze, Anfragen und Protokolle',
    url: 'https://dip.bundestag.de',
    icon: Icons.gavel,
    category: 'Deutschland',
  ),
  _Source(
    title: 'Archivportal-D',
    description: 'Sucht in vielen deutschen Archiven zugleich',
    url: 'https://www.archivportal-d.de/',
    icon: Icons.search,
    category: 'Deutschland',
  ),
  _Source(
    title: 'Deutsche Digitale Bibliothek',
    description: 'Bücher, Bilder und alte Zeitungen',
    url: 'https://www.deutsche-digitale-bibliothek.de/',
    icon: Icons.library_books,
    category: 'Deutschland',
  ),

  // Leaks and investigations
  _Source(
    title: 'WikiLeaks, Suche',
    description: 'Durchsucht alle veröffentlichten Dokumente',
    url: 'https://search.wikileaks.org',
    icon: Icons.search,
    category: 'Enthüllungen',
  ),
  _Source(
    title: 'WikiLeaks',
    description: 'Veröffentlicht geheime Dokumente',
    url: 'https://wikileaks.org',
    icon: Icons.shield_outlined,
    category: 'Enthüllungen',
  ),
  _Source(
    title: 'ProPublica',
    description: 'Gemeinnützige Redaktion in den USA',
    url: 'https://www.propublica.org',
    icon: Icons.article,
    category: 'Enthüllungen',
  ),
  _Source(
    title: 'ICIJ (Panama Papers)',
    description: 'Netz von Reportern, mit Suche in den Offshore-Daten',
    url: 'https://www.icij.org',
    icon: Icons.public,
    category: 'Enthüllungen',
  ),
  _Source(
    title: 'The Black Vault',
    description: 'Freigegebene US-Akten, viele zu Ufos',
    url: 'https://www.theblackvault.com',
    icon: Icons.lock_open,
    category: 'Enthüllungen',
  ),

  // Government Archives - US
  _Source(
    title: 'Lesesaal der CIA',
    description: 'Freigegebene Dokumente der CIA',
    url: 'https://www.cia.gov/readingroom/',
    icon: Icons.folder_open,
    category: 'USA',
  ),
  _Source(
    title: 'Lesesaal des FBI',
    description: 'Freigegebene Akten des FBI',
    url: 'https://vault.fbi.gov',
    icon: Icons.account_balance,
    category: 'USA',
  ),
  _Source(
    title: 'Epstein-Akten',
    description: 'Veröffentlichungen des US-Justizministeriums',
    url: 'https://www.justice.gov/epstein',
    icon: Icons.folder_open,
    category: 'USA',
  ),
  _Source(
    title: 'National Security Archive',
    description: 'Freigegebene US-Dokumente mit Erklärung',
    url: 'https://nsarchive.gwu.edu',
    icon: Icons.security,
    category: 'USA',
  ),
  _Source(
    title: 'CourtListener',
    description: 'Urteile und Prozessakten aus den USA',
    url: 'https://www.courtlistener.com',
    icon: Icons.gavel,
    category: 'USA',
  ),
  _Source(
    title: 'PACER',
    description: 'Amtliches Portal der US-Gerichte, teils mit Gebühr',
    url: 'https://pacer.uscourts.gov',
    icon: Icons.balance,
    category: 'USA',
  ),
  _Source(
    title: 'Government Attic',
    description: 'Antworten von US-Behörden im Original',
    url: 'https://www.governmentattic.org',
    icon: Icons.inventory_2_outlined,
    category: 'USA',
  ),

  _Source(
    title: 'Mary Ferrell Foundation',
    description: 'Akten zu den Morden an Kennedy und Martin Luther King',
    url: 'https://www.maryferrell.org',
    icon: Icons.folder_outlined,
    category: 'USA',
  ),
  _Source(
    title: 'MuckRock',
    description: 'Fragt US-Behörden und veröffentlicht die Antworten',
    url: 'https://www.muckrock.com',
    icon: Icons.mark_email_read_rounded,
    category: 'USA',
  ),

  // Government Archives - International
  _Source(
    title: 'Britisches Nationalarchiv',
    description: 'Staatsakten aus fast tausend Jahren',
    url: 'https://discovery.nationalarchives.gov.uk',
    icon: Icons.account_balance_outlined,
    category: 'International',
  ),
  _Source(
    title: 'Europäisches Parlament',
    description: 'Dokumente und Anfragen',
    url: 'https://www.europarl.europa.eu',
    icon: Icons.flag,
    category: 'International',
  ),
  _Source(
    title: 'Europarat',
    description: 'Verträge und Beschlüsse',
    url: 'https://www.coe.int',
    icon: Icons.gavel_outlined,
    category: 'International',
  ),

  // Libraries / Open Knowledge
  _Source(
    title: 'Internet Archive',
    description: 'Digitale Bibliothek mit historischen Dokumenten',
    url: 'https://archive.org',
    icon: Icons.library_books,
    category: 'Bibliotheken',
  ),
  _Source(
    title: 'arXiv',
    description: 'Neue Arbeiten aus Physik, Mathematik und Informatik',
    url: 'https://arxiv.org',
    icon: Icons.science,
    category: 'Bibliotheken',
  ),
  _Source(
    title: 'PubMed',
    description: 'Biomedizinische Literatur-Datenbank',
    url: 'https://pubmed.ncbi.nlm.nih.gov',
    icon: Icons.biotech,
    category: 'Bibliotheken',
  ),
  _Source(
    title: 'OpenLibrary',
    description: 'Verzeichnis und Ausleihe von Millionen Büchern',
    url: 'https://openlibrary.org',
    icon: Icons.menu_book,
    category: 'Bibliotheken',
  ),
  _Source(
    title: 'BASE',
    description: 'Wissenschaftliche Suchmaschine der Universität Bielefeld',
    url: 'https://www.base-search.net',
    icon: Icons.school,
    category: 'Bibliotheken',
  ),

  // Science & Research
  _Source(
    title: 'Semantic Scholar',
    description: 'Sucht in über 200 Millionen Studien',
    url: 'https://www.semanticscholar.org',
    icon: Icons.psychology,
    category: 'Wissenschaft',
  ),
  _Source(
    title: 'CORE.ac.uk',
    description: 'Frei lesbare Forschung aus aller Welt',
    url: 'https://core.ac.uk',
    icon: Icons.hub,
    category: 'Wissenschaft',
  ),
  _Source(
    title: 'OpenAlex',
    description: 'Offenes Verzeichnis von über 250 Millionen Arbeiten',
    url: 'https://openalex.org',
    icon: Icons.auto_stories,
    category: 'Wissenschaft',
  ),
  _Source(
    title: 'PubChem',
    description: 'Chemische Stoffe und ihre Wirkung',
    url: 'https://pubchem.ncbi.nlm.nih.gov',
    icon: Icons.biotech,
    category: 'Wissenschaft',
  ),
  _Source(
    title: 'NASA, Berichte',
    description: 'Technische Berichte der NASA',
    url: 'https://ntrs.nasa.gov',
    icon: Icons.rocket_launch,
    category: 'Wissenschaft',
  ),

  // Fact-Checking
  _Source(
    title: 'Correctiv',
    description: 'Deutsches gemeinnütziges Recherchezentrum',
    url: 'https://correctiv.org',
    icon: Icons.fact_check,
    category: 'Faktencheck',
  ),
  _Source(
    title: 'ARD Faktenfinder',
    description: 'Faktencheck des ARD-Nachrichtenportals',
    url: 'https://www.tagesschau.de/faktenfinder',
    icon: Icons.verified,
    category: 'Faktencheck',
  ),
  _Source(
    title: 'Snopes',
    description: 'Prüft seit 1994 Geschichten aus dem Netz',
    url: 'https://www.snopes.com',
    icon: Icons.search_off,
    category: 'Faktencheck',
  ),
  _Source(
    title: 'PolitiFact',
    description: 'Prüft Aussagen von US-Politikern',
    url: 'https://www.politifact.com',
    icon: Icons.how_to_vote,
    category: 'Faktencheck',
  ),
  _Source(
    title: 'Full Fact (UK)',
    description: 'Gemeinnützige Prüfer aus Großbritannien',
    url: 'https://fullfact.org',
    icon: Icons.check_circle_outline,
    category: 'Faktencheck',
  ),

  // Open Data
  _Source(
    title: 'Eurostat',
    description: 'Amtliche Zahlen der EU',
    url: 'https://ec.europa.eu/eurostat',
    icon: Icons.bar_chart,
    category: 'Offene Daten',
  ),
  _Source(
    title: 'Destatis',
    description: 'Statistisches Bundesamt Deutschland',
    url: 'https://www.destatis.de',
    icon: Icons.analytics,
    category: 'Offene Daten',
  ),
  _Source(
    title: 'Weltbank, offene Daten',
    description: 'Zahlen zu Wirtschaft und Armut weltweit',
    url: 'https://data.worldbank.org',
    icon: Icons.public,
    category: 'Offene Daten',
  ),
  _Source(
    title: 'Our World in Data',
    description: 'Große Entwicklungen in Kurven erklärt, auf Englisch',
    url: 'https://ourworldindata.org',
    icon: Icons.insights,
    category: 'Offene Daten',
  ),
  _Source(
    title: 'Govdata.de',
    description: 'Offizielle offene Daten der deutschen Verwaltung',
    url: 'https://www.govdata.de',
    icon: Icons.dataset,
    category: 'Offene Daten',
  ),

  // Investigative Media
  _Source(
    title: 'Bellingcat',
    description: 'Recherchiert mit Fotos, Karten und offenen Daten',
    url: 'https://www.bellingcat.com',
    icon: Icons.search,
    category: 'Redaktionen',
  ),
  _Source(
    title: 'The Intercept',
    description: 'Berichte über Macht und Überwachung',
    url: 'https://theintercept.com',
    icon: Icons.newspaper,
    category: 'Redaktionen',
  ),
  _Source(
    title: 'Forbidden Stories',
    description: 'Führt Recherchen bedrohter Journalisten weiter',
    url: 'https://forbiddenstories.org',
    icon: Icons.crisis_alert,
    category: 'Redaktionen',
  ),
  _Source(
    title: 'OCCRP',
    description: 'Recherchen zu Korruption und Verbrechen',
    url: 'https://www.occrp.org',
    icon: Icons.visibility,
    category: 'Redaktionen',
  ),

  // Other voices
  _Source(
    title: 'Multipolar',
    description: 'Deutsches Online-Magazin, klagte die RKI-Protokolle frei',
    url: 'https://multipolar-magazin.de',
    icon: Icons.article,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'Overton-Magazin',
    description: 'Beiträge zu Politik und Gesellschaft',
    url: 'https://overton-magazin.de',
    icon: Icons.article,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'NachDenkSeiten',
    description: 'Tägliche Hinweise und Kommentare zur Politik',
    url: 'https://www.nachdenkseiten.de',
    icon: Icons.lightbulb_outline,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'Manova',
    description: 'Artikel und Essays, früher Rubikon',
    url: 'https://www.manova.news',
    icon: Icons.edit_note,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'Apolut',
    description: 'Nachrichten, Interviews und Podcasts',
    url: 'https://apolut.net',
    icon: Icons.headphones,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'Nexus-Magazin',
    description: 'Grenzwissen, Medizin und Geschichte',
    url: 'https://www.nexus-magazin.de',
    icon: Icons.auto_awesome,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'uncut-news',
    description: 'Tägliche Meldungen aus der Schweiz',
    url: 'https://uncut-news.ch',
    icon: Icons.newspaper,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'WhoWhatWhy',
    description: 'Recherchen aus den USA, getragen von Spenden',
    url: 'https://whowhatwhy.org',
    icon: Icons.help_outline,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'Kennedys and King',
    description: 'Forschung zu den politischen Morden der 1960er-Jahre',
    url: 'https://www.kennedysandking.com',
    icon: Icons.history_edu,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'The Corbett Report',
    description: 'Sendungen und Dokumentarfilme mit Quellenliste',
    url: 'https://corbettreport.com',
    icon: Icons.mic_none,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'AE911Truth',
    description: 'Architekten und Ingenieure zu Gebäude 7 in New York',
    url: 'https://www.ae911truth.org',
    icon: Icons.business_rounded,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'Graham Hancock',
    description: 'Autor zu versunkenen Kulturen, mit Gastbeiträgen',
    url: 'https://grahamhancock.com',
    icon: Icons.travel_explore,
    category: 'Andere Stimmen',
  ),
  _Source(
    title: 'MUFON',
    description: 'Sammelt seit 1969 Berichte über Ufo-Sichtungen',
    url: 'https://mufon.com',
    icon: Icons.nights_stay_outlined,
    category: 'Andere Stimmen',
  ),
];

class AdditionalSourcesScreen extends StatefulWidget {
  const AdditionalSourcesScreen({super.key});

  @override
  State<AdditionalSourcesScreen> createState() =>
      _AdditionalSourcesScreenState();
}

class _AdditionalSourcesScreenState extends State<AdditionalSourcesScreen> {
  static const _bookmarksKey = 'research_bookmarks_v1';

  Set<String> _bookmarks = {};
  String _filterCategory = 'all';
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_bookmarksKey) ?? [];
      if (!mounted) return;
      setState(() => _bookmarks = list.toSet());
    } catch (e) {
      if (kDebugMode)
        debugPrint('additional_sources_screen: silent catch -> $e');
    }
  }

  Future<void> _toggleBookmark(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final next = Set<String>.from(_bookmarks);
      if (next.contains(url)) {
        next.remove(url);
      } else {
        next.add(url);
      }
      await prefs.setStringList(_bookmarksKey, next.toList());
      if (!mounted) return;
      setState(() => _bookmarks = next);
    } catch (e) {
      if (kDebugMode)
        debugPrint('additional_sources_screen: silent catch -> $e');
    }
  }

  List<_Source> get _filtered {
    final q = _search.trim().toLowerCase();
    return _sources.where((s) {
      if (_filterCategory == 'bookmarks' && !_bookmarks.contains(s.url)) {
        return false;
      }
      if (_filterCategory != 'all' &&
          _filterCategory != 'bookmarks' &&
          s.category != _filterCategory) {
        return false;
      }
      if (q.isNotEmpty &&
          !s.title.toLowerCase().contains(q) &&
          !s.description.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  List<String> get _categories {
    final set = <String>{};
    for (final s in _sources) {
      set.add(s.category);
    }
    return set.toList();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'research_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final filtered = _filtered;
    return WBScaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _buildSearchBar(),
          _buildFilterChips(),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Dazu ist nichts dabei.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length + 1,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      if (i == 0) return const _Beispiel();
                      final s = filtered[i - 1];
                      return _SourceCard(
                        source: s,
                        bookmarked: _bookmarks.contains(s.url),
                        onTap: () => _openSource(s),
                        onBookmark: () => _toggleBookmark(s.url),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: TextField(
        onChanged: (v) => setState(() => _search = v),
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Archiv oder Quelle suchen',
          hintStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 14,
          ),
          prefixIcon:
              const Icon(Icons.search, color: Color(0xFF1970FF), size: 20),
          filled: true,
          fillColor: const Color(0x66000000),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 0,
          ),
          enabledBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: _accent.withValues(alpha: 0.3)),
          ),
          focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _accent),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final cats = [
      const MapEntry('all', 'Alle'),
      const MapEntry('bookmarks', 'Lesezeichen'),
      ..._categories.map((c) => MapEntry(c, c)),
    ];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final e = cats[i];
          final sel = _filterCategory == e.key;
          return ChoiceChip(
            label: Text(e.value),
            selected: sel,
            onSelected: (_) => setState(() => _filterCategory = e.key),
            labelStyle: TextStyle(
              color: sel ? Colors.white : Colors.white70,
              fontSize: 14,
              fontWeight: sel ? FontWeight.bold : FontWeight.normal,
            ),
            backgroundColor: _surface,
            selectedColor: _accent,
            side: BorderSide(
              color: sel ? _accent : _accent.withValues(alpha: 0.3),
            ),
          );
        },
      ),
    );
  }

  void _openSource(_Source source) {
    if (kIsWeb) {
      // Auf Web direkt extern oeffnen (WebView-Plugin verhaelt sich anders).
      _launchExternal(source.url);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _SourceWebViewScreen(source: source)),
    );
  }

  Future<void> _launchExternal(String url) async {
    final uri = Uri.parse(url);
    if (await kannOeffnen(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

/// What can lie in such an archive: one famous page as an example.
class _Beispiel extends StatelessWidget {
  const _Beispiel();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AktenBildKarte(WBWorld.materie, archivBeispiel),
          const SizedBox(height: 8),
          const Text(
            'Hier liegen Originale, die jeder ansehen darf. Seiten in fremden '
            'Sprachen kannst du oben rechts übersetzen lassen.',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
        ],
      );
}

class _SourceCard extends StatelessWidget {
  final _Source source;
  final bool bookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmark;

  const _SourceCard({
    required this.source,
    required this.bookmarked,
    required this.onTap,
    required this.onBookmark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: WBBoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accent.withValues(alpha: 0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: WBBoxDecoration(
                    color: _accent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(source.icon, color: _accent, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              source.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: WBBoxDecoration(
                              color: _accent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              source.category,
                              style: TextStyle(
                                color: _accent,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        source.description,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: bookmarked ? 'Gemerkt' : 'Merken',
                  icon: Icon(
                    bookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: bookmarked ? _accent : Colors.white54,
                  ),
                  onPressed: onBookmark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SourceWebViewScreen extends StatefulWidget {
  final _Source source;
  const _SourceWebViewScreen({required this.source});

  @override
  State<_SourceWebViewScreen> createState() => _SourceWebViewScreenState();
}

class _SourceWebViewScreenState extends State<_SourceWebViewScreen> {
  late final WebViewController _controller;
  bool _translateEnabled = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _loading = true),
          onPageFinished: (_) => setState(() => _loading = false),
          onNavigationRequest: (req) {
            if (_translateEnabled &&
                req.url.startsWith('http') &&
                !req.url.contains('translate.google.com')) {
              final translated =
                  'https://translate.google.com/translate?sl=auto&tl=de&u=${Uri.encodeComponent(req.url)}';
              _controller.loadRequest(Uri.parse(translated));
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.source.url));
  }

  void _toggleTranslate() {
    setState(() => _translateEnabled = !_translateEnabled);
    final current = _translateEnabled
        ? 'https://translate.google.com/translate?sl=auto&tl=de&u=${Uri.encodeComponent(widget.source.url)}'
        : widget.source.url;
    _controller.loadRequest(Uri.parse(current));
  }

  Future<void> _openExternal() async {
    final uri = Uri.parse(widget.source.url);
    if (await kannOeffnen(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(),
        backgroundColor: _surface,
        title: Text(widget.source.title,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        iconTheme: const IconThemeData(color: _accent),
        actions: [
          IconButton(
            icon: Icon(
              _translateEnabled ? Icons.translate : Icons.g_translate_outlined,
              color: _translateEnabled ? _accent : Colors.white70,
            ),
            tooltip: _translateEnabled
                ? 'Übersetzung aus'
                : 'Auf Deutsch übersetzen',
            onPressed: _toggleTranslate,
          ),
          IconButton(
            tooltip: 'Aktualisieren',
            icon: const Icon(Icons.refresh, color: Colors.white70),
            onPressed: () => _controller.reload(),
          ),
          IconButton(
            tooltip: 'Im Browser öffnen',
            icon: const Icon(Icons.open_in_browser, color: Colors.white70),
            onPressed: _openExternal,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_loading)
            const LinearProgressIndicator(
              color: _accent,
              backgroundColor: _surface,
              minHeight: 2,
            ),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}
