import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:convert';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../services/bibliothek_suche.dart';
import '../wissen/buecher/buchseite.dart';

import '../../widgets/restriction_gate.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb_empty_text.dart';

// ═══════════════════════════════════════════════════════════════════════════
// MODELLE
// ═══════════════════════════════════════════════════════════════════════════

class _BookResult {
  final String title;
  final String author;
  final int? year;
  final String? key;
  final bool english;

  const _BookResult({
    required this.title,
    required this.author,
    this.year,
    this.key,
    this.english = false,
  });

  String get openLibUrl => key != null ? 'https://openlibrary.org$key' : '';
}

class _WikiResult {
  final String title;
  final String extract;
  final String url;

  const _WikiResult({
    required this.title,
    required this.extract,
    required this.url,
  });
}

class _PubMedResult {
  final String pmid;
  final String title;

  const _PubMedResult({required this.pmid, required this.title});

  String get url => 'https://pubmed.ncbi.nlm.nih.gov/$pmid/';
}

// ═══════════════════════════════════════════════════════════════════════════
// SPIRITUELLE KONTEXT-DATENBANK (lokal, kein API nötig)
// ═══════════════════════════════════════════════════════════════════════════

const Map<String, String> _spiritualContexts = {
  'meditation': 'Meditieren heißt, die Aufmerksamkeit zu sammeln. Buddhisten und '
      'Hindus kennen dafür viele Wege, Christen nennen es Kontemplation, und '
      'im Islam üben es die Sufis.',
  'manifestation':
      'Beim Manifestieren stellt man sich einen Wunsch so vor, als wäre er '
          'schon erfüllt. Die Idee kommt aus der Neugeist-Bewegung in Amerika im '
          '19. Jahrhundert. Anhänger nennen sie das Gesetz der Anziehung.',
  'karma': 'Karma ist Sanskrit und heißt Tat. Hindus, Buddhisten und Jainas '
      'lehren, dass jede Tat Folgen hat, in diesem oder in einem späteren '
      'Leben.',
  'chakren':
      'Chakra ist Sanskrit und heißt Rad. Indische Schriften beschreiben '
          'damit Punkte im Körper, an denen sich Energie sammelt. Bekannt sind '
          'heute vor allem sieben, von der Wurzel bis zum Scheitel.',
  'akasha': 'Akasha ist Sanskrit und heißt Äther oder Himmel. Theosophen und '
      'später Rudolf Steiner nannten so ein Gedächtnis der Welt, in dem '
      'alles aufgeschrieben ist, was je geschah.',
  'astralreise':
      'So nennen viele das Gefühl, den eigenen Körper zu verlassen und sich '
          'von außen zu sehen. Esoteriker sagen, der Astralleib gehe dabei auf '
          'Reisen. Forscher suchen die Erklärung im Gehirn.',
  'mondphasen':
      'Viele Bräuche richten sich nach dem Mond. Der Neumond gilt als guter '
          'Anfang, der Vollmond als Zeit der Fülle. Ebbe und Flut bewegt der '
          'Mond wirklich.',
  'heilung':
      'Gebet, Handauflegen und die Arbeit der Schamanen sollen heilen, so '
          'sehen es viele Traditionen. Dass man damit Krankheiten heilen kann, '
          'hat noch niemand nachgewiesen, auch nicht mit Quantenphysik. Geh mit '
          'Beschwerden zur Ärztin oder zum Arzt.',
  'quantenbewusstsein':
      'Der Physiker Roger Penrose und der Arzt Stuart Hameroff vermuten, '
          'dass Bewusstsein durch Quantenvorgänge in winzigen Röhren der '
          'Nervenzellen entsteht. Die meisten Hirnforscher halten das für '
          'unwahrscheinlich.',
  'dreifältige göttin':
      'Viele Anhänger von Wicca verehren eine Göttin als Jungfrau, Mutter '
          'und alte Weise. Bekannt machte dieses Bild der Dichter Robert Graves '
          '1948 mit seinem Buch „Die weiße Göttin“.',
  'reiki': 'Der Japaner Mikao Usui begründete Reiki um 1920. Durch '
      'aufgelegte Hände soll Lebensenergie fließen. Viele empfinden es als '
      'entspannend. Dass es Krankheiten heilt, ist nicht nachgewiesen.',
  'schamanismus':
      'Das Wort Schamane kommt aus Sibirien. Schamanen gehen mit Trommel und '
          'Gesang in Trance, um für ihre Gemeinschaft bei den Geistern Rat und '
          'Hilfe zu holen.',
  'numerologie':
      'In der Numerologie steht jede Zahl für eine Eigenschaft. Auch '
          'Buchstaben bekommen Zahlen, und daraus liest man etwas über einen '
          'Menschen und seinen Weg.',
  'astrologie':
      'Die Astrologie liest aus dem Stand von Sonne, Mond und Planeten. '
          'Grundlage ist das Geburtshoroskop, ein Bild des Himmels zum Zeitpunkt '
          'deiner Geburt.',
  'tarot': 'Tarot hat 78 Karten: 22 große und 56 kleine. Im 15. Jahrhundert '
      'spielte man damit in Norditalien. Zum Kartenlegen dienen sie erst '
      'seit dem 18. Jahrhundert.',
  'kristalle':
      'Seit Jahrtausenden tragen Menschen Steine als Schmuck und als Schutz. '
          'In der Esoterik hat jeder Stein seine eigene Schwingung und gehört zu '
          'einem Chakra. Messen konnte das bisher niemand.',
  'kabbala':
      'Die Kabbala ist die Mystik des Judentums. Ihr Lebensbaum zeigt zehn '
          'Sefirot und 22 Pfade. So beschreibt sie, wie Gott in der Welt wirkt.',
  'hermetik':
      'Die Hermetik beruft sich auf Hermes Trismegistos. In ihm verbinden '
          'sich der griechische Gott Hermes und der ägyptische Gott Thot. Die '
          'sieben Gesetze, die heute viele kennen, stammen aus dem Buch '
          '„Kybalion“ von 1908.',
  'yoga':
      'Yoga kommt aus Indien, und das Wort bedeutet Verbindung. Dazu gehören '
          'Körperhaltungen, Atemübungen und Meditation. Das alte Ziel war, sich '
          'vom Kreislauf der Wiedergeburt zu lösen.',
  'human design':
      'Human Design verbindet Astrologie, I-Ging, Kabbala und Chakren. Alan '
          'Robert Krakower nannte sich Ra Uru Hu und erzählte, er habe es 1987 '
          'von einer Stimme gehört. Dass Neutrinos aus dem All den Charakter '
          'prägen, wie er schrieb, hat niemand nachgewiesen.',
  'enneagramm':
      'Das Enneagramm ordnet Menschen neun Typen zu. Das Zeichen machte '
          'Georges Gurdjieff bekannt, die neun Typen stammen von Óscar Ichazo '
          'und Claudio Naranjo. Als Persönlichkeitstest ist es wissenschaftlich '
          'umstritten.',
  'mudras':
      'Mudras sind Gesten mit den Händen. Du kennst sie von Buddha-Statuen, '
          'aus dem indischen Tanz und aus dem Yoga. Die bekannteste ist Namaste, '
          'bei der man die Hände vor der Brust zusammenlegt.',
  'meridiane':
      'In der chinesischen Medizin sind Meridiane Bahnen, in denen die '
          'Lebensenergie Qi fließt. Es gibt zwölf Hauptbahnen, und auf ihnen '
          'liegen die Punkte der Akupunktur. Im Körper gefunden hat sie noch '
          'niemand.',
  'ikigai':
      'Ikigai ist japanisch und meint das, wofür es sich zu leben lohnt. In '
          'Japan können das auch kleine Dinge sein. Die vier Kreise, die man oft '
          'im Internet sieht, kamen erst später dazu und stammen nicht aus '
          'Japan.',
};

/// What the topic means for the user, a step for today and the fitting tool.
const _topicSteps = {
  'meditation': [
    'Du brauchst dafür kein Vorwissen. Ein paar ruhige Minuten reichen.',
    'Setz dich drei Minuten hin und zähl deine Atemzüge.',
    'Meditation',
  ],
  'manifestation': [
    'Ein klarer Wunsch hilft dir, die passenden Schritte zu sehen.',
    'Schreib einen Wunsch auf und dazu einen ersten kleinen Schritt.',
    'Affirmationen',
  ],
  'karma': [
    'Was du tust, wirkt weiter. Darauf hast du jeden Tag Einfluss.',
    'Tu jemandem etwas Gutes, ohne es weiterzuerzählen.',
  ],
  'chakren': [
    'Die Chakren geben dir eine einfache Landkarte, um in dich hineinzuspüren.',
    'Leg eine Hand auf die Brust und atme zehnmal ruhig dorthin.',
    'Chakren',
  ],
  'akasha': [
    'Du kannst dein eigenes Gedächtnis pflegen, indem du aufschreibst, was dich bewegt.',
    'Schreib einen Eintrag über etwas, das du heute verstanden hast.',
    'Akasha-Chronik',
  ],
  'astralreise': [
    'Viele nähern sich dem Thema über ihre Träume. Das geht ganz in Ruhe.',
    'Leg Stift und Papier ans Bett und schreib morgen früh deinen Traum auf.',
    'Astralreisen',
  ],
  'mondphasen': [
    'Der Mond kann dir einen Rhythmus geben: anfangen, wachsen lassen, loslassen.',
    'Schau heute Abend, wie der Mond steht.',
    'Mondkalender',
  ],
  'heilung': [
    'Ruhe und Zuwendung können guttun. Bei Beschwerden gehört eine Ärztin oder ein Arzt dazu.',
    'Nimm dir zehn Minuten Ruhe und spür nach, was dir gerade guttut.',
    'Körperreise',
  ],
  'quantenbewusstsein': [
    'Was Bewusstsein ist, weiß noch niemand sicher. Dein eigenes kannst du aber beobachten.',
    'Schau eine Minute lang deinen Gedanken zu, ohne ihnen zu folgen.',
    'Meditation',
  ],
  'dreifältige göttin': [
    'Jede Lebensphase hat ihre eigene Kraft, auch deine jetzige.',
    'Sag oder schreib einer Frau Danke, von der du viel gelernt hast.',
    'Götter-Orakel',
  ],
  'reiki': [
    'Ruhig aufgelegte Hände empfinden viele als wohltuend. Das kannst du bei dir selbst probieren.',
    'Leg dir fünf Minuten lang die Hände auf den Bauch und atme ruhig.',
    'Chakren',
  ],
  'schamanismus': [
    'Im Schamanismus ist die Natur ein Gegenüber. Du kannst ihr heute zuhören.',
    'Geh raus und such einen Stein oder Zweig, der dir auffällt.',
    'Schamanen-Reise',
  ],
  'numerologie': [
    'Deine Zahlen geben dir Stichworte, über die du nachdenken kannst.',
    'Zähl die Ziffern deines Geburtsdatums zusammen, bis eine Zahl übrig bleibt.',
    'Numerologie',
  ],
  'astrologie': [
    'Dein Horoskop ist ein Bild, mit dem du über dich nachdenken kannst.',
    'Frag in deiner Familie nach deiner genauen Geburtszeit.',
    'Geburtshoroskop 360°',
  ],
  'tarot': [
    'Die Karten stellen dir Fragen. Die Antworten kommen von dir.',
    'Zieh eine Karte und schau das Bild eine Minute an, bevor du den Text liest.',
    'Tarot-Orakel',
  ],
  'kristalle': [
    'Ein Stein in der Hand kann dich daran erinnern, kurz innezuhalten.',
    'Nimm einen Stein in die Hand und spür, wie er langsam warm wird.',
    'Kristalle',
  ],
  'kabbala': [
    'Der Lebensbaum ordnet große Themen. Such dir davon erst einmal eines aus.',
    'Überleg, was du gerade mehr brauchst: Milde oder Strenge.',
    'Kabbala',
  ],
  'hermetik': [
    '„Wie oben, so unten“ heißt für dich: Im Kleinen zeigt sich oft das Große.',
    'Räum eine kleine Ecke auf und achte darauf, wie du dich danach fühlst.',
    'Hermetik',
  ],
  'yoga': [
    'Yoga beginnt mit Atem und Aufmerksamkeit, nicht mit Gelenkigkeit.',
    'Streck dich einmal lang nach oben und atme fünfmal tief durch.',
    'Yoga Asanas',
  ],
  'human design': [
    'Human Design lädt dich ein, deine eigene Art zu entscheiden ernst zu nehmen.',
    'Triff eine kleine Entscheidung erst morgen und achte auf dein Bauchgefühl.',
    'Human Design',
  ],
  'enneagramm': [
    'Die neun Typen zeigen dir, was dich antreibt und wo du dir selbst im Weg stehst.',
    'Achte heute darauf, was dich ärgert. Das verrät viel über dich.',
    'Enneagramm',
  ],
  'mudras': [
    'Deine Hände können dir helfen, dich zu sammeln.',
    'Leg die Hände vor der Brust zusammen und atme fünfmal ruhig.',
    'Mudras',
  ],
  'meridiane': [
    'Die Bahnen erinnern dich daran, dass im Körper alles zusammenhängt.',
    'Streich mit einer Hand langsam über den anderen Arm, von der Schulter bis zu den Fingern.',
    'Körperreise',
  ],
  'ikigai': [
    'Dein Grund aufzustehen muss nichts Großes sein.',
    'Schreib auf, worauf du dich morgen früh freust.',
    'Ikigai',
  ],
};

/// Key of the built-in text that fits the search, or null.
String? spiritTopic(String query) {
  final q = query.trim().toLowerCase();
  for (final key in _spiritualContexts.keys) {
    if (q.contains(key) || (q.length >= 4 && key.contains(q))) return key;
  }
  // Other forms of the word, such as "Chakra" or "Schamane".
  for (final word in q.split(' ')) {
    if (word.length < 6) continue;
    for (final key in _spiritualContexts.keys) {
      if (!key.contains(' ') && key.startsWith(word.substring(0, 5))) {
        return key;
      }
    }
  }
  return null;
}

// ═══════════════════════════════════════════════════════════════════════════
// ENERGIE RECHERCHE SCREEN
// ═══════════════════════════════════════════════════════════════════════════

class EnergieRechercheScreen extends StatefulWidget {
  const EnergieRechercheScreen({super.key});

  @override
  State<EnergieRechercheScreen> createState() => _EnergieRechercheScreenState();
}

class _EnergieRechercheScreenState extends State<EnergieRechercheScreen>
    with TickerProviderStateMixin {
  // ── Animationen ──────────────────────────────────────────────────────────
  late final AnimationController _bgCtrl;
  late final AnimationController _entryCtrl;
  late final Animation<double> _entryAnim;

  // ── State ────────────────────────────────────────────────────────────────
  final _searchCtrl = TextEditingController();
  bool _isLoading = false;
  String? _currentQuery;

  List<_BookResult> _books = [];
  List<_WikiResult> _wikiResults = [];
  List<_PubMedResult> _pubmedResults = [];

  /// Books of the app's own library that fit the search.
  List<Buch> _eigeneBuecher = [];

  /// Adds "meditation spirituality" to the study search. Can be switched off.
  bool _studienEingrenzen = true;
  static const _kEingrenzen = 'recherche_studien_eingrenzen_v1';
  String? _topic;
  int _failed = 0;
  String? _error;

  // ── Farben ───────────────────────────────────────────────────────────────
  static const _bg = Color(0xFF070608);
  static const _card = Color(0xFF0E0C10);
  static const _purple = Color(0xFF9E38FF);
  static const _purpleD = Color(0xFF4A148C);
  static const _teal = Color(0xFF1EDCF4);
  static const _gold = Color(0xFFBB85FF);

  static const _suggestions = [
    'Meditation',
    'Manifestation',
    'Karma',
    'Chakren',
    'Akasha',
    'Astralreise',
    'Mondphasen',
    'Heilung',
    'Quantenbewusstsein',
    'Dreifältige Göttin',
    'Reiki',
    'Schamanismus',
    'Numerologie',
    'Astrologie',
    'Tarot',
    'Kristalle',
    'Kabbala',
    'Hermetik',
    'Yoga',
    'Human Design',
    'Enneagramm',
    'Mudras',
    'Meridiane',
    'Ikigai',
  ];

  @override
  void initState() {
    super.initState();
    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _entryAnim =
        CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic);
    _entryCtrl.forward();
    _ladeEinstellung();
  }

  Future<void> _ladeEinstellung() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final an = prefs.getBool(_kEingrenzen);
      if (an != null && mounted) setState(() => _studienEingrenzen = an);
    } catch (_) {
      // Default stays on.
    }
  }

  Future<void> _setzeEingrenzen(bool an) async {
    setState(() => _studienEingrenzen = an);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kEingrenzen, an);
    } catch (_) {
      // Works for this visit even if it is not remembered.
    }
    final q = _currentQuery;
    if (q != null) await _search(q);
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _entryCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Suche ─────────────────────────────────────────────────────────────────
  Future<void> _search(String query) async {
    if (query.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _currentQuery = query.trim();
      _books = [];
      _wikiResults = [];
      _pubmedResults = [];
      _eigeneBuecher = buecherZu(query);
      _topic = spiritTopic(query);
      _failed = 0;
      _error = null;
    });

    await Future.wait([
      _searchOpenLibrary(query.trim()),
      _searchWikipedia(query.trim()),
      _searchPubMed(query.trim()),
    ]);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (_failed == 3) {
        _error = 'Gerade keine Verbindung zum Internet. Bücher, Wikipedia und '
            'Studien findest du, sobald du wieder online bist.';
      }
    });
  }

  Future<void> _open(String url) async {
    var opened = false;
    try {
      opened =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (opened || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Die Seite lässt sich gerade nicht öffnen.')));
  }

  Widget _link(String url, Widget card) => url.isEmpty
      ? card
      : Semantics(
          link: true,
          child: GestureDetector(onTap: () => _open(url), child: card),
        );

  Future<void> _searchOpenLibrary(String query) async {
    try {
      var books = await _loadBooks('$query language:ger');
      if (books.isEmpty) {
        books = await _loadBooks('$query spirituality', english: true);
      }
      if (mounted) setState(() => _books = books);
    } catch (_) {
      _failed++;
    }
  }

  Future<List<_BookResult>> _loadBooks(String query,
      {bool english = false}) async {
    final uri = Uri.parse('https://openlibrary.org/search.json'
        '?q=${Uri.encodeComponent(query)}&limit=5');
    final resp = await http.get(uri).timeout(const Duration(seconds: 8));
    if (resp.statusCode != 200) return const [];
    final data = json.decode(resp.body) as Map<String, dynamic>;
    final docs = (data['docs'] as List<dynamic>?) ?? [];
    return docs.take(5).map((d) {
      final doc = d as Map<String, dynamic>;
      final authors =
          (doc['author_name'] as List<dynamic>?)?.cast<String>() ?? [];
      return _BookResult(
        title: (doc['title'] as String?) ?? 'Unbekannter Titel',
        author: authors.isNotEmpty ? authors.first : 'Unbekannt',
        year: doc['first_publish_year'] as int?,
        key: doc['key'] as String?,
        english: english,
      );
    }).toList();
  }

  Future<void> _searchWikipedia(String query) async {
    try {
      // Erst: Volltextsuche
      final searchUri = Uri.parse(
          'https://de.wikipedia.org/w/api.php?action=query&list=search'
          '&srsearch=${Uri.encodeComponent(query)}&srlimit=4&format=json&origin=*');
      final searchResp =
          await http.get(searchUri).timeout(const Duration(seconds: 8));

      if (searchResp.statusCode == 200) {
        final searchData = json.decode(searchResp.body) as Map<String, dynamic>;
        final queryNode = searchData['query'] as Map<String, dynamic>?;
        final hits = (queryNode?['search'] as List<dynamic>?) ?? [];

        final results = <_WikiResult>[];
        for (final hit in hits.take(3)) {
          final title = (hit as Map<String, dynamic>)['title'] as String? ?? '';
          if (title.isEmpty) continue;
          try {
            final summaryUri = Uri.parse(
                'https://de.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(title)}');
            final summaryResp =
                await http.get(summaryUri).timeout(const Duration(seconds: 6));
            if (summaryResp.statusCode == 200) {
              final s = json.decode(summaryResp.body) as Map<String, dynamic>;
              final extract = (s['extract'] as String?) ?? '';
              final contentUrls = s['content_urls'] as Map<String, dynamic>?;
              final desktop = contentUrls?['desktop'] as Map<String, dynamic>?;
              final url = (desktop?['page'] as String?) ?? '';
              if (extract.isNotEmpty) {
                results.add(_WikiResult(
                  title: title,
                  extract: extract.length > 350
                      ? '${extract.substring(0, 347)}…'
                      : extract,
                  url: url,
                ));
              }
            }
          } catch (_) {}
        }
        if (mounted) setState(() => _wikiResults = results);
      }
    } catch (_) {
      _failed++;
    }
  }

  Future<void> _searchPubMed(String query) async {
    try {
      final term = Uri.encodeComponent(
          studienSuchwort(query, eingrenzen: _studienEingrenzen));
      final uri =
          Uri.parse('https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esearch.fcgi'
              '?db=pubmed&term=$term&retmax=5&retmode=json');
      final resp = await http.get(uri).timeout(const Duration(seconds: 8));

      if (resp.statusCode == 200) {
        final data = json.decode(resp.body) as Map<String, dynamic>;
        final esearchResult = data['esearchresult'] as Map<String, dynamic>?;
        final ids =
            (esearchResult?['idlist'] as List<dynamic>?)?.cast<String>() ?? [];

        if (ids.isNotEmpty) {
          // Zusammenfassung per efetch
          final idsStr = ids.take(5).join(',');
          final fetchUri = Uri.parse(
              'https://eutils.ncbi.nlm.nih.gov/entrez/eutils/esummary.fcgi'
              '?db=pubmed&id=$idsStr&retmode=json');
          final fetchResp =
              await http.get(fetchUri).timeout(const Duration(seconds: 8));

          if (fetchResp.statusCode == 200) {
            final fData = json.decode(fetchResp.body) as Map<String, dynamic>;
            final result = (fData['result'] as Map<String, dynamic>?) ?? {};
            final uids =
                (result['uids'] as List<dynamic>?)?.cast<String>() ?? [];

            final results = <_PubMedResult>[];
            for (final uid in uids) {
              final entry = result[uid] as Map<String, dynamic>?;
              if (entry == null) continue;
              final title = (entry['title'] as String?) ?? '';
              if (title.isNotEmpty) {
                results.add(_PubMedResult(pmid: uid, title: title));
              }
            }
            if (mounted) setState(() => _pubmedResults = results);
          }
        }
      }
    } catch (_) {
      _failed++;
    }
  }

  Widget _forYou() {
    final step = _topicSteps[_topic];
    if (step == null) {
      return SpiritForYou(
        meaning: 'Zu „$_currentQuery“ gibt es etwas zu lesen. Du musst nicht '
            'alles wissen, ein guter Gedanke reicht.',
        today: 'Lies einen Beitrag und schreib einen Satz auf, der dir '
            'weiterhilft.',
        question: 'Was nimmst du daraus mit?',
        source: 'Spirituelle Recherche',
      );
    }
    return SpiritForYou(
      meaning: step[0],
      today: step[1],
      question: 'Was interessiert dich daran?',
      source: 'Spirituelle Recherche',
      tool: step.length > 2 ? step[2] : null,
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // v119: Recherche-Tools koennen vom Admin komplett gesperrt werden.
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      body: RestrictionGate(
        scope: 'research_tools',
        toolLabel: 'Recherche-Tools',
        child: Stack(children: [
          SafeArea(
            child: Column(children: [
              _buildHeader(),
              Expanded(
                child: _currentQuery == null
                    ? _buildEmptyState()
                    : _buildResults(),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  // ── Header mit Suchfeld ───────────────────────────────────────────────────
  Widget _buildHeader() {
    return FadeTransition(
      opacity: _entryAnim,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(children: [
          Row(children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.pop(context),
              child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15)),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white70, size: 16),
                  )),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Spirituelle Recherche',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
            ),
          ]),
          const SizedBox(height: 14),
          // Suchfeld
          AnimatedBuilder(
            animation: _bgCtrl,
            builder: (_, __) => Container(
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                gradient: LinearGradient(colors: [
                  _purple.withValues(alpha: 0.15 + _bgCtrl.value * 0.05),
                  _teal.withValues(alpha: 0.08),
                ]),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color:
                        _purple.withValues(alpha: 0.4 + _bgCtrl.value * 0.1)),
              ),
              child: Row(children: [
                const SizedBox(width: 14),
                const Text('🔍', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'z.B. Meditation, Chakren, Mondenergie …',
                      hintStyle: TextStyle(color: Colors.white60, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    onSubmitted: _search,
                    textInputAction: TextInputAction.search,
                  ),
                ),
                GestureDetector(
                  onTap: () => _search(_searchCtrl.text),
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      gradient:
                          const LinearGradient(colors: [_purple, _purpleD]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text('Suchen',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          // Vorschlags-Chips
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _suggestions.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () {
                  _searchCtrl.text = _suggestions[i];
                  _search(_suggestions[i]);
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(18),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.12)),
                  ),
                  child: Text(_suggestions[i],
                      style:
                          const TextStyle(color: Colors.white60, fontSize: 14)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }

  // ── Leerer Zustand ────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
          child: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (_, __) => Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  _purple.withValues(alpha: 0.3 + _bgCtrl.value * 0.1),
                  _teal.withValues(alpha: 0.1),
                  Colors.transparent,
                ]),
                boxShadow: [
                  BoxShadow(
                    color: _purple.withValues(alpha: 0.2 + _bgCtrl.value * 0.1),
                    blurRadius: 30,
                  )
                ],
              ),
              child: Center(
                child: Text('🔮',
                    style: TextStyle(fontSize: 44 + _bgCtrl.value * 4)),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Starte deine spirituelle Recherche',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Bücher, Wikipedia und Studien zu deinem Thema',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60, fontSize: 14)),
          ],
        ),
      )),
    );
  }

  // ── Ergebnisse ────────────────────────────────────────────────────────────
  Widget _buildResults() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        // Suche-Label
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(children: [
            Flexible(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: _purple.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _purple.withValues(alpha: 0.4)),
                ),
                child: PlainText('„$_currentQuery“',
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
              ),
            ),
          ]),
        ),

        // Built-in text first: it needs no connection.
        if (_topic != null) ...[
          _buildSectionHeader('Überlieferung'),
          _buildSpiritualCard(),
          const SizedBox(height: 16),
          _forYou(),
          const SizedBox(height: 16),
        ],

        // Own library: on the phone, no connection needed.
        if (_eigeneBuecher.isNotEmpty) ...[
          _buildSectionHeader('In deiner Bibliothek'),
          for (final b in _eigeneBuecher) _buildEigenesBuch(b),
          const SizedBox(height: 16),
        ],

        // Loading Shimmer
        if (_isLoading) ...[
          _buildShimmerSection('Bücher & Texte'),
          _buildShimmerSection('Wikipedia'),
          _buildShimmerSection('Studien'),
        ],

        // Fehler
        if (_error != null && !_isLoading) _buildErrorCard(),

        // Ergebnisse (immer sichtbar, auch während Nachladen)
        if (!_isLoading) ...[
          // Bücher
          if (_books.isNotEmpty) ...[
            _buildSectionHeader('Bücher & Texte'),
            ..._books.asMap().entries.map((e) => _AnimatedCard(
                delay: e.key * 80,
                child: _link(e.value.openLibUrl, _buildBookCard(e.value)))),
            const SizedBox(height: 16),
          ],

          // Wikipedia
          if (_wikiResults.isNotEmpty) ...[
            _buildSectionHeader('Wikipedia'),
            ..._wikiResults.asMap().entries.map((e) => _AnimatedCard(
                delay: e.key * 80,
                child: _link(e.value.url, _buildWikiCard(e.value)))),
            const SizedBox(height: 16),
          ],

          // PubMed
          if (_pubmedResults.isNotEmpty) ...[
            _buildSectionHeader('Studien'),
            ..._pubmedResults.asMap().entries.map((e) => _AnimatedCard(
                delay: e.key * 80,
                child: _link(e.value.url, _buildPubMedCard(e.value)))),
            const SizedBox(height: 16),
          ],

          if (_topic == null &&
              (_books.isNotEmpty ||
                  _wikiResults.isNotEmpty ||
                  _pubmedResults.isNotEmpty))
            _forYou(),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _studienEingrenzen,
            onChanged: _setzeEingrenzen,
            title: const Text(
                'Studien auf Meditation und Spiritualität eingrenzen',
                style: TextStyle(color: Colors.white, fontSize: 15)),
            subtitle: const Text(
                'Aus: Die Studiensuche nimmt nur dein Suchwort.',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
          ),

          // Keine Ergebnisse
          if (_eigeneBuecher.isEmpty &&
              _books.isEmpty &&
              _wikiResults.isEmpty &&
              _pubmedResults.isEmpty &&
              _topic == null &&
              _error == null)
            _buildNoResultsCard(),
        ],
      ],
    );
  }

  Widget _buildEigenesBuch(Buch b) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _gold.withValues(alpha: 0.35)),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          leading: const Icon(Icons.menu_book_rounded, color: _gold),
          title: Text(b.titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
          subtitle: Text('${b.autor} · ${b.lesezeit} · in der App lesen',
              style: const TextStyle(color: Colors.white70, fontSize: 14)),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => BuchAnsicht(b))),
        ),
      );

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title,
          style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5)),
    );
  }

  // ── Karten ────────────────────────────────────────────────────────────────
  Widget _buildSpiritualCard() {
    return AnimatedBuilder(
      animation: _bgCtrl,
      builder: (_, __) => Container(
        padding: const EdgeInsets.all(18),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _purple.withValues(alpha: 0.35 + _bgCtrl.value * 0.08),
              _teal.withValues(alpha: 0.15),
              _gold.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: _purple.withValues(alpha: 0.4 + _bgCtrl.value * 0.1)),
          boxShadow: [
            BoxShadow(
              color: _purple.withValues(alpha: 0.18 + _bgCtrl.value * 0.07),
              blurRadius: 20,
            )
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('✨', style: TextStyle(fontSize: 20 + _bgCtrl.value * 3)),
            const SizedBox(width: 10),
            const Text('Spirituelle Bedeutung',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 10),
          Text(_spiritualContexts[_topic]!,
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.6,
                  fontStyle: FontStyle.italic)),
        ]),
      ),
    );
  }

  Widget _buildBookCard(_BookResult book) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: const Color(0xFFBB85FF).withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xFFBB85FF).withValues(alpha: 0.12),
            border: Border.all(
                color: const Color(0xFFBB85FF).withValues(alpha: 0.3)),
          ),
          child:
              const Center(child: Text('📖', style: TextStyle(fontSize: 20))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(book.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text(
                '${book.author}${book.year != null ? "  ·  ${book.year}" : ""}'
                '${book.english ? "  ·  auf Englisch" : ""}',
                style: const TextStyle(color: Colors.white60, fontSize: 14)),
          ]),
        ),
        if (book.openLibUrl.isNotEmpty)
          Icon(Icons.open_in_new,
              color: _gold.withValues(alpha: 0.5), size: 16),
      ]),
    );
  }

  Widget _buildWikiCard(_WikiResult wiki) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _teal.withValues(alpha: 0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _teal.withValues(alpha: 0.12),
              border: Border.all(color: _teal.withValues(alpha: 0.3)),
            ),
            child:
                const Center(child: Text('🌐', style: TextStyle(fontSize: 16))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(wiki.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis),
          ),
          Icon(Icons.open_in_new,
              color: _teal.withValues(alpha: 0.5), size: 14),
        ]),
        const SizedBox(height: 8),
        Text(wiki.extract,
            style: const TextStyle(
                color: Colors.white54, fontSize: 14, height: 1.5)),
      ]),
    );
  }

  Widget _buildPubMedCard(_PubMedResult study) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _purple.withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        Container(
          width: 44,
          height: 44,
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            borderRadius: BorderRadius.circular(10),
            color: _purple.withValues(alpha: 0.12),
            border: Border.all(color: _purple.withValues(alpha: 0.3)),
          ),
          child:
              const Center(child: Text('🔬', style: TextStyle(fontSize: 20))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(study.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500),
                maxLines: 3,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            const Text('Studie auf Englisch',
                style: TextStyle(color: Colors.white60, fontSize: 14)),
          ]),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: _purple.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _purple.withValues(alpha: 0.4)),
          ),
          child: const Text('Ansehen',
              style: TextStyle(
                  color: Color(0xFFBB85FF),
                  fontSize: 14,
                  fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }

  Widget _buildShimmerSection(String title) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(title,
            style: const TextStyle(
                color: Colors.white60,
                fontSize: 14,
                fontWeight: FontWeight.bold)),
      ),
      ...List.generate(2, (_) => _ShimmerCard()),
      const SizedBox(height: 16),
    ]);
  }

  Widget _buildErrorCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: const Color(0xFFB71C1C).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: const Color(0xFFEF5350).withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.wifi_off, color: Color(0xFFEF9A9A), size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(_error!,
              style: const TextStyle(color: Color(0xFFEF9A9A), fontSize: 14)),
        ),
      ]),
    );
  }

  Widget _buildNoResultsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: const Column(children: [
        Text('🌌', style: TextStyle(fontSize: 40)),
        SizedBox(height: 12),
        WBEmptyText('Keine Ergebnisse gefunden',
            style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.bold)),
        SizedBox(height: 6),
        Text('Versuche einen anderen Begriff aus den Vorschlägen',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60, fontSize: 14)),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SHIMMER CARD
// ═══════════════════════════════════════════════════════════════════════════

class _ShimmerCard extends StatefulWidget {
  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        height: 64,
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: Colors.white.withValues(alpha: 0.04 + _anim.value * 0.03),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    Colors.white.withValues(alpha: 0.06 + _anim.value * 0.03),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 10,
                    width: double.infinity,
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.white
                          .withValues(alpha: 0.07 + _anim.value * 0.03),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 8,
                    width: 150,
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.white
                          .withValues(alpha: 0.04 + _anim.value * 0.02),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ANIMIERTE KARTE (Fade + Slide)
// ═══════════════════════════════════════════════════════════════════════════

class _AnimatedCard extends StatefulWidget {
  final Widget child;
  final int delay;

  const _AnimatedCard({required this.child, this.delay = 0});

  @override
  State<_AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<_AnimatedCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
