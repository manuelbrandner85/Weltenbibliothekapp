// Vorhang tool: "Koerpersprache-Decoder".
// Interactive curated catalog of nonverbal signals with categories, search,
// and a context-based interpretation helper.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../services/haptic_service.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';

const Color _kGold = Color(0xFFE0C872);
const Color _kBg = Color(0xFF000000);
const Color _kSurface = Color(0xFF0F0809);

// ── Data model ───────────────────────────────────────────────────────────────

class _Signal {
  final String name;
  final String emoji;
  final String category;
  final String shortDesc;
  final List<String> interpretations;
  final String context;
  final String tip;

  const _Signal({
    required this.name,
    required this.emoji,
    required this.category,
    required this.shortDesc,
    required this.interpretations,
    required this.context,
    required this.tip,
  });
}

const List<_Signal> _signals = [
  // ── Gesicht ──────────────────────────────────────────────────────────────
  _Signal(
    name: 'Mikroausdrücke',
    emoji: '😶',
    category: 'Gesicht',
    shortDesc: 'Kurze, unwillkürliche Gesichtsausdrücke (< 0,5 Sek.).',
    interpretations: [
      'Kurze Anspannung um Augen und Stirn zeigt versteckten Stress oder Ärger.',
      'Blitzschnelles Lächeln, das nicht die Augen erreicht, signalisiert soziale Höflichkeit statt echter Freude.',
      'Kurzes Hochziehen einer Augenbraue (Verachtung) deutet auf Überlegenheitsgefühl hin.',
    ],
    context:
        'Besonders aufleuchtend in Verhandlungen, wenn die Gegenseite eine unerwartete Information erhält.',
    tip:
        'Beobachte das Gesicht in den ersten 0,2 Sekunden nach einer Aussage -- danach setzt bewusste Kontrolle ein.',
  ),
  _Signal(
    name: 'Echtes Lächeln (Duchenne)',
    emoji: '😊',
    category: 'Gesicht',
    shortDesc: 'Lächeln, das die Augenwinkel (Orbicularis oculi) einbezieht.',
    interpretations: [
      'Echter Krähenfüße-Effekt an den Augenwinkeln -- nicht willkürlich kontrollierbar.',
      'Wangen werden angehoben, Lippen dehnen sich natürlich.',
      'Fehlen dieser Zeichen bei einem Lächeln deutet auf Sozialmaske hin.',
    ],
    context:
        'Entscheidend beim Erstgespräch oder nach einer eigenen Aussage, um echte Zustimmung zu erkennen.',
    tip:
        'Vergleiche mehrere Lächeln einer Person im Gesprächsverlauf -- konsistente Augen-Beteiligung ist das Kriterium.',
  ),
  _Signal(
    name: 'Naserrümpfen',
    emoji: '😤',
    category: 'Gesicht',
    shortDesc: 'Kurzes Zusammenziehen der Nasenflügelmuskulatur.',
    interpretations: [
      'Unbewusste Ablehnung oder Ekel gegenüber einem Vorschlag.',
      'Kann auf versteckte Verachtung gegenüber einer Person hinweisen.',
      'Bei Fragen oft sichtbar, wenn die Antwort unerwünscht ist.',
    ],
    context: 'Tritt häufig auf, wenn jemand eine Option verbäpfeln muss, '
        'die er eigentlich ablehnt, aber nicht laut sagen will.',
    tip:
        'Kombiniere es mit dem Zurückweichen des Kopfes -- beides zusammen ist ein starkes Ablehnungssignal.',
  ),

  // ── Augen ────────────────────────────────────────────────────────────────
  _Signal(
    name: 'Blickkontakt-Intensität',
    emoji: '👁️',
    category: 'Augen',
    shortDesc: 'Wie lange und wie direkt Augenkontakt gehalten wird.',
    interpretations: [
      'Zu wenig Blickkontakt (< 30 %): Unsicherheit, Desinteresse oder Lüge.',
      'Normaler Blickkontakt (60-70 %): Aufmerksamkeit und Vertrauen.',
      'Erzwungener Dauerkontakt (> 90 %): Dominanzversuch oder Einschüchterung.',
    ],
    context:
        'Kulturgefärbt: In manchen asiatischen Kulturen gilt gesenkter Blick als Respekt, nicht als Schwäche.',
    tip:
        'Die "Dreieckmethode": Wechsle den Blick zwischen Augen und Mund in einem Dreieck -- wirkt natürlich und verbindend.',
  ),
  _Signal(
    name: 'Pupillenerweiterung',
    emoji: '🔮',
    category: 'Augen',
    shortDesc: 'Erweiterung der Pupillen als Reaktion auf Reize.',
    interpretations: [
      'Grosse Pupillen signalisieren Interesse, Aufregung oder Anziehung.',
      'Zusammengezogene Pupillen bei normalem Licht deuten auf Stressreaktion hin.',
      'Pupillen weiten sich auch beim Erkennen einer vertrauten Person.',
    ],
    context:
        'In Verhandlungen: Wenn du ein Angebot präsentierst und Pupillen sich weiten, ist echtes Interesse vorhanden.',
    tip: 'Helle Umgebung halten, um Lichteinfluss zu minimieren und echte '
        'emotionale Pupillenreaktionen leichter zu lesen.',
  ),
  _Signal(
    name: 'Blickrichtung beim Erinnern',
    emoji: '↖️',
    category: 'Augen',
    shortDesc: 'Augenbewegungen beim Erinnern vs. Konstruieren.',
    interpretations: [
      'Oben-links (Rechtsh.): visuelles Erinnern -- Person ruft echte Bilder ab.',
      'Oben-rechts (Rechtsh.): visuelles Konstruieren -- Person entwirft ein neues Bild.',
      'Seitenlinks: auditives Erinnern; Seitenrechts: auditives Konstruieren.',
    ],
    context:
        'NLP-Theorie, wissenschaftlich nicht abgesichert -- als Hypothese nutzen, nicht als Beweis.',
    tip:
        'Beobachte erst die Basislinie: Frage nach einer bekannten, wahren Erinnerung und notiere das Blickmuster der Person.',
  ),

  // ── Haende ───────────────────────────────────────────────────────────────
  _Signal(
    name: 'Offene Handflächen',
    emoji: '🤲',
    category: 'Hände',
    shortDesc: 'Handflächenzeigen beim Sprechen oder Begrüßen.',
    interpretations: [
      'Offene, sichtbare Handflächen signalisieren Offenheit, Ehrlichkeit und Kooperation.',
      'Hände mit Handflächenzeigen nach unten drücken Beherrschung und Autorität aus.',
      'Hände hinter dem Rücken halten kann Zurückhaltung oder Anspannung anzeigen.',
    ],
    context:
        'In Präsentationen steigern offene Gesten die wahrgenommene Glaubwürdigkeit beim Publikum.',
    tip:
        'Übt gezielt, Aussagen mit offenen Handgesten zu begleiten -- das wirkt sofort vertrauensbildend.',
  ),
  _Signal(
    name: 'Kirchturmhände (Steepling)',
    emoji: '⛪',
    category: 'Hände',
    shortDesc: 'Fingerspitzen beider Hände berühren sich nach oben zeigend.',
    interpretations: [
      'Signalisiert Selbstvertrauen, Kompetenz und Kontrollgefühl.',
      'Häufig zu beobachten bei Experten, die sicher über ihr Fachgebiet sprechen.',
      'Steepling nach unten (Spitze zeigt bodenwarts) deutet auf defensiveres Selbstvertrauen hin.',
    ],
    context:
        'Manager nutzen Steepling bewusst als Machtgeste -- beobachte es, wenn jemand eine Entscheidung bekanntgibt.',
    tip:
        'Wenn eine Person mitten im Satz von offenen Gesten zu Steepling wechselt, hat sie vermutlich eine klare innere Entscheidung getroffen.',
  ),
  _Signal(
    name: 'Hände reiben',
    emoji: '🤝',
    category: 'Hände',
    shortDesc: 'Schnelles oder langsames Reiben der Handflächen aneinander.',
    interpretations: [
      'Schnelles Reiben: Vorfreude auf ein positives Ergebnis (für beide Seiten).',
      'Langsames Reiben: kann Kalkulation oder manipulative Erwartungshaltung andeuten.',
      'Hände reiben bei Kälte vs. Erregung -- Kontext beachten.',
    ],
    context:
        'In Verkaufsgesprächen oft sichtbar, wenn ein Abschluss nahe ist -- sowohl beim Käfer als auch beim Verkäufer.',
    tip:
        'Tempo ist entscheidend: Schnell = freudige Erwartung, langsam = eher taktisches Kalkül.',
  ),

  // ── Koerperhaltung ────────────────────────────────────────────────────────
  _Signal(
    name: 'Zuwendung / Abwendung des Torsos',
    emoji: '🔄',
    category: 'Körperhaltung',
    shortDesc: 'Wohin der Oberkörper im Gespräch zeigt.',
    interpretations: [
      'Torso zeigt direkt auf Person: hohes Interesse und Engagement.',
      'Torso dreht sich weg: beginnendes Desinteresse oder Fluchtimpuls.',
      'Füße zeigen zur Tür, während der Kopf noch zugewandt ist: Wunsch das Gespräch zu beenden.',
    ],
    context:
        'In Gruppengesprächen zeigen Fuss- und Torso-Richtung oft, wem die Person tatsächlich am meisten Aufmerksamkeit schenkt.',
    tip:
        'Beachte: Kopfnicken allein kann Höflichkeit sein -- erster Indikator für echtes Interesse ist der Torso.',
  ),
  _Signal(
    name: 'Spiegeln (Mirroring)',
    emoji: '🪞',
    category: 'Körperhaltung',
    shortDesc: 'Unbewusstes Nachahmen von Körperhaltung, Gestik oder Tempo.',
    interpretations: [
      'Gegenseitiges Spiegeln signalisiert Rapport, Sympatie und Vertrauen.',
      'Einseitiges Spiegeln (du spiegelst, die andere Person nicht) kann auf Dominanz oder Desinteresse hinweisen.',
      'Platzendes Spiegeln nach einem Kommentar zeigt oft Ablehnung des Gesagten.',
    ],
    context:
        'Rapport-Technik: Bewusstes Spiegeln der Körperhaltung erhöhrt die wahrgenommene Verbundenheit.',
    tip:
        'Beginne mit subtilen Elementen (Atemtakt, Sitzhaltung) -- zu offensichtliches Spiegeln wirkt manipulativ.',
  ),
  _Signal(
    name: 'Geschlossene Körperhaltung',
    emoji: '🚫',
    category: 'Körperhaltung',
    shortDesc: 'Verschränkte Arme, Beine, Abwenden des Körpers.',
    interpretations: [
      'Armverschränken deutet auf Schutz, Ablehnung oder Unbehagen hin.',
      'Beine übereinanderschlagen kann Barriere oder bequeme Gewohnheit sein -- Kontext wichtig.',
      'Kombination aus verschränkten Armen + Beinbarriere + Kopf zurück: starkes Ablehnungssignal.',
    ],
    context:
        'Vorsicht: Armverschränken kann auch Kälte oder einfach Gewoohnheit bedeuten -- immer den Gesamtkontext lesen.',
    tip:
        'Löse eine Barriere auf, indem du etwas in die Hände gibst (Stift, Broschüre) -- der Körper öffnet sich oft automatisch.',
  ),

  // ── Stimme ───────────────────────────────────────────────────────────────
  _Signal(
    name: 'Stimmmodulation',
    emoji: '🎵',
    category: 'Stimme',
    shortDesc: 'Veränderung von Tonhöhe, Lautstärke und Sprechtempo.',
    interpretations: [
      'Steigende Tonhöhe am Satzende (Aufwärtsintonation) wirkt unsicher oder fragestellend.',
      'Gleichmäßiges, tiefes Sprechtempo wirkt autoritär und überzeugt.',
      'Sehr schnelles Sprechen kann Nervosität oder den Wunsch anzeigen, keine Fragen zu bekommen.',
    ],
    context:
        'In Prasentationen und Verhandlungen: Bewusstes Absenken der Stimme bei Kernaussagen verstärkt deren Wirkung.',
    tip:
        'Übe die "Abwartsintonation": Wichtige Aussagen mit leichtem Absenkender Stimme enden lassen -- das signalisiert Gewissheit.',
  ),
  _Signal(
    name: 'Füllwörter und Pausen',
    emoji: '💬',
    category: 'Stimme',
    shortDesc: '"Ähm", "ähhh", unnatürliche Pausen beim Sprechen.',
    interpretations: [
      'Häufige Füllwörter vor spezifischen Aussagen können auf Unsicherheit oder Nachdenken hindeuten.',
      'Bewusste Pausen (statt Füllwörtern) wirken selbstsicher und nachdenklich.',
      'Pausen direkt nach einer Frage des Gegenüber: Person verarbeitet noch oder sucht die richtige Antwort.',
    ],
    context:
        'Füllwörter allein sind kein Lügenindikator -- sie zeigen kognitiven Aufwand, mehr nicht.',
    tip:
        'Ersetze Füllwörter durch kurze Pausen: "Ich denke... (3 Sekunden) das ist richtig" wirkt stärker.',
  ),

  // ── Beruehrung ────────────────────────────────────────────────────────────
  _Signal(
    name: 'Selbstberührungen (Adapter)',
    emoji: '✋',
    category: 'Berührung',
    shortDesc: 'Berühren des eigenen Gesichts, Halses oder Arme im Gespräch.',
    interpretations: [
      'Hals-Berühren (Halsgrube, Krawattengriff): Anspannung, Unsicherheit oder Stress.',
      'Ohrläppchen-Ziehen oder Ohr-Berühren: Person hört lieber nicht, was gerade gesagt wird.',
      'Nasen-Reiben: oft mit kognitiver Last verbunden -- kann aber auch einfach jucken.',
    ],
    context:
        'Häufig nach direkten Fragen oder bei heiklen Themen sichtbar -- erst dann ist der Kontext signifikant.',
    tip:
        'Beobachte Steigerungen: Wenn Adapter-Frequenz im Gesprächsverlauf zunimmt, steigt die innere Anspannung.',
  ),
  _Signal(
    name: 'Schulterklopfen / Arm-Berühren',
    emoji: '🤜',
    category: 'Berührung',
    shortDesc: 'Berühren des Gegenüber an Schulter oder Arm.',
    interpretations: [
      'Kurzes Schulter-Berühren drückt Solidarität, Zustimmung oder Dominanzgeste aus.',
      'Hält jemand den Unterarm der anderen Person fest: will Aufmerksamkeit sichern.',
      'Berühren zuerst initiiert oft die Person mit höherem Status oder größerer Vertrautheit.',
    ],
    context:
        'Kulturell sehr unterschiedlich: In Deutschland eher selten, in südlichen Kulturen alltäglich.',
    tip:
        'Wer zuerst berührt, nimmt oft die Dominanzposition ein -- beobachte, wer in einer Gruppe den Erstkontakt initiiert.',
  ),

  // ── Raum ─────────────────────────────────────────────────────────────────
  _Signal(
    name: 'Proximik (Raumnutzung)',
    emoji: '📏',
    category: 'Raum',
    shortDesc: 'Abstand, den Menschen im Gespräch halten.',
    interpretations: [
      '0-45 cm (intime Zone): Familie, enge Freunde, Partner.',
      '45-120 cm (persönliche Zone): Freunde, Bekanntschaften.',
      '120-360 cm (soziale Zone): formelle Gespräche, Berufskontext.',
    ],
    context:
        'Eindringen in eine nähere Zone als erlaubt löst Stress aus; bewusstes Zurückweichen kann Dominanz-Verschiebung anzeigen.',
    tip:
        'In Verhandlungen: Wenn die andere Seite den Tisch überquert oder näher rückt, signalisiert sie entweder Rapport oder Druckaufbau.',
  ),
  _Signal(
    name: 'Territoriales Verhalten',
    emoji: '🏳️',
    category: 'Raum',
    shortDesc: 'Ausbreiten auf Stühlen, Tischen oder im Raum.',
    interpretations: [
      'Sich breit auf einem Stuhl ausdehnen: Dominanz und Selbstvertrauen demonstrieren.',
      'Eigene Gegenstände auf dem Tisch des anderen ausbreiten: territoriales Eindringen.',
      'Aufrecht sitzen ohne Rückenlehne: Wachsamkeit, erhohte Aufmerksamkeit.',
    ],
    context:
        'In Konferenzräumen setzen Dominanzpersonen häufig frühzeitig Marker (Laptop, Akten) auf dem Tisch, um Raum zu beanspruchen.',
    tip:
        'Halte deinen Raum: Ordne deine Gegenstände ruhig und besetzt deinen Platz voll -- das signalisiert Präsenz ohne Aggression.',
  ),
];

// ── Screen ───────────────────────────────────────────────────────────────────

class KoerperspracheDecoderScreen extends StatefulWidget {
  const KoerperspracheDecoderScreen({super.key});

  @override
  State<KoerperspracheDecoderScreen> createState() =>
      _KoerperspracheDecoderScreenState();
}

class _KoerperspracheDecoderScreenState
    extends State<KoerperspracheDecoderScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _activeCategory;

  List<String> get _categories {
    final cats = <String>{};
    for (final s in _signals) cats.add(s.category);
    return cats.toList()..sort();
  }

  List<_Signal> get _filtered {
    Iterable<_Signal> items = _signals;
    if (_activeCategory != null) {
      items = items.where((s) => s.category == _activeCategory);
    }
    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      items = items.where((s) =>
          s.name.toLowerCase().contains(q) ||
          s.category.toLowerCase().contains(q) ||
          s.shortDesc.toLowerCase().contains(q));
    }
    return items.toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openDetail(_Signal signal) {
    HapticService.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _SignalDetailSheet(signal: signal),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return WBScaffold(
      world: WBWorld.vorhang,
      backgroundColor: _kBg,
      appBar: WBGlassAppBar(
        world: WBWorld.vorhang,
        titleWidget: Row(children: [
          const Text('\u{1F440}', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Text(
            'Körpersprache-Decoder',
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w300,
              fontSize: 14,
              letterSpacing: 0,
              color: Colors.white,
            ),
          ),
        ]),
      ),
      body: Column(
        children: [
          _buildIntro(),
          _buildSearchBar(),
          _buildCategoryChips(),
          Expanded(child: _buildList(filtered)),
        ],
      ),
    );
  }

  Widget _buildIntro() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.vorhang,
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _kGold.withValues(alpha: 0.12),
            _kSurface,
          ],
        ),
        border: Border.all(color: _kGold.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _kGold.withValues(alpha: 0.15),
              border: Border.all(color: _kGold.withValues(alpha: 0.45)),
            ),
            child: const Text('\u{1F9E0}', style: TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Wähl ein nonverbales Signal, um mögliche Bedeutungen, '
              'typische Kontexte und praktische Tipps zur Entschlüsselung zu sehen.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(color: Colors.white),
        cursorColor: _kGold,
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: 'Signal oder Kategorie suchen ...',
          hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
          prefixIcon: const Icon(Icons.search, color: _kGold),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  tooltip: 'Leeren',
                  icon: const Icon(Icons.clear, color: _kGold),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _query = '');
                  },
                )
              : null,
          filled: true,
          fillColor: const Color(0x66000000),
          border: WBInsetBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _kGold.withValues(alpha: 0.2)),
          ),
          enabledBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _kGold.withValues(alpha: 0.2)),
          ),
          focusedBorder: WBInsetBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _kGold.withValues(alpha: 0.6)),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _chip(null, 'Alle'),
          for (final c in _categories) _chip(c, c),
        ],
      ),
    );
  }

  Widget _chip(String? value, String label) {
    final active = _activeCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => setState(() => _activeCategory = value),
        backgroundColor: _kSurface,
        selectedColor: _kGold.withValues(alpha: 0.22),
        labelStyle: TextStyle(
          color: active ? _kGold : Colors.white.withValues(alpha: 0.7),
          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          fontSize: 14,
        ),
        side: BorderSide(
          color: active
              ? _kGold.withValues(alpha: 0.6)
              : _kGold.withValues(alpha: 0.15),
        ),
      ),
    );
  }

  Widget _buildList(List<_Signal> items) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off,
                color: _kGold.withValues(alpha: 0.4), size: 48),
            const SizedBox(height: 12),
            Text(
              'Kein Signal gefunden.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _tile(items[i]),
    );
  }

  Widget _tile(_Signal s) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openDetail(s),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.vorhang,
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_kSurface, _kGold.withValues(alpha: 0.05)],
            ),
            border: Border.all(color: _kGold.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _kGold.withValues(alpha: 0.12),
                  border: Border.all(color: _kGold.withValues(alpha: 0.35)),
                ),
                child: WBEmojiIcon(s.emoji, size: 22),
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
                            s.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: WBBoxDecoration(
                            world: WBWorld.vorhang,
                            color: _kGold.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s.category,
                            style: const TextStyle(
                              color: _kGold,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.shortDesc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  color: _kGold.withValues(alpha: 0.5), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Detail Sheet ─────────────────────────────────────────────────────────────

class _SignalDetailSheet extends StatelessWidget {
  final _Signal signal;
  const _SignalDetailSheet({required this.signal});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, controller) => Container(
        decoration: const WBBoxDecoration(
          world: WBWorld.vorhang,
          color: _kSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  world: WBWorld.vorhang,
                  color: _kGold.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Header
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _kGold.withValues(alpha: 0.12),
                    border: Border.all(color: _kGold.withValues(alpha: 0.4)),
                  ),
                  child: WBEmojiIcon(signal.emoji, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        signal.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: WBBoxDecoration(
                          world: WBWorld.vorhang,
                          color: _kGold.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          signal.category,
                          style: const TextStyle(
                            color: _kGold,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              signal.shortDesc,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.65),
                fontSize: 14,
                fontStyle: FontStyle.italic,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            // Interpretations
            _label('Mögliche Bedeutungen'),
            const SizedBox(height: 10),
            for (final m in signal.interpretations) _bullet(m),
            const SizedBox(height: 20),
            // Context
            _label('Typischer Kontext'),
            const SizedBox(height: 10),
            _infoBox(
              icon: Icons.location_on_outlined,
              text: signal.context,
              color: const Color(0xFF3B82F6),
            ),
            const SizedBox(height: 20),
            // Tip
            _label('Praxis-Tipp'),
            const SizedBox(height: 10),
            _infoBox(
              icon: Icons.lightbulb_outline,
              text: signal.tip,
              color: _kGold,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _label(String s) => Text(
        s,
        style: const TextStyle(
          color: _kGold,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
      );

  Widget _bullet(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: _kGold,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _infoBox({
    required IconData icon,
    required String text,
    required Color color,
  }) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          world: WBWorld.vorhang,
          borderRadius: BorderRadius.circular(12),
          color: color.withValues(alpha: 0.08),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
            ),
          ],
        ),
      );
}
