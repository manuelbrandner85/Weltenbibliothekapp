part of '../new_spirit_tool_screens.dart';

class MantraLibraryScreen extends StatefulWidget {
  const MantraLibraryScreen({super.key});

  @override
  State<MantraLibraryScreen> createState() => _MantraLibraryScreenState();
}

class _MantraLibraryScreenState extends State<MantraLibraryScreen> {
  static const _kCounters = 'mantra_zaehler_v1';
  final Map<String, int> _mantraCounters = {};
  late final Future<void> _loaded;

  @override
  void initState() {
    super.initState();
    _loaded = _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kCounters);
      if (raw == null) return;
      (jsonDecode(raw) as Map).forEach((text, n) {
        // Taps from before loading count too.
        _mantraCounters['$text'] =
            (_mantraCounters['$text'] ?? 0) + (n as num).toInt();
      });
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Mantra-Zähler: $e');
    }
  }

  Future<void> _setCounter(String text, int Function(int old) change) async {
    setState(() => _mantraCounters[text] = change(_mantraCounters[text] ?? 0));
    await _loaded;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCounters, jsonEncode(_mantraCounters));
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Mantra-Bibliothek',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE65100), Color(0xFF000000)],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // Info Card
            Container(
              padding: EdgeInsets.all(20),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(Icons.self_improvement, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Heilige Mantras',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Wiederhole Mantras für spirituelle Transformation',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            const MantraThemePicker(),

            SizedBox(height: 28),
            Text(
              'Alle Mantras',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12),

            ..._getMantras().map((mantra) => _buildMantraCard(mantra)),
          ],
        ),
      ),
    );
  }

  Widget _buildMantraCard(Map<String, String> mantra) {
    final counter = _mantraCounters[mantra['text']!] ?? 0;

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Text(
            mantra['text']!,
            style: TextStyle(
              fontSize: mantra['text']!.length > 40 ? 17 : 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            mantra['translation']!,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            mantra['meaning']!,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white54,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Zähler: $counter',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 20),
              ElevatedButton(
                onPressed: () => _setCounter(mantra['text']!, (n) => n + 1),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFE65100),
                  shape: CircleBorder(),
                  padding: EdgeInsets.all(20),
                ),
                child: Icon(Icons.add, size: 24),
              ),
            ],
          ),
          if (counter > 0)
            TextButton(
              onPressed: () => _setCounter(mantra['text']!, (_) => 0),
              child: Text('Von vorn zählen',
                  style: TextStyle(color: Colors.white70)),
            ),
          SizedBox(height: 12),
          PractiseMantraButton(_entryOf(mantra)),
        ],
      ),
    );
  }

  /// The entry of the guide if it knows this mantra.
  MantraEntry _entryOf(Map<String, String> mantra) {
    final text = mantra['text']!;
    return mantraLibrary.firstWhere(
      (m) => m.translit.toUpperCase() == text,
      orElse: () => MantraEntry(
        id: text,
        sanskrit: text,
        translit: text,
        pronunciation: text.toLowerCase(),
        simpleTranslation: mantra['translation']!,
        beginnerExplanation: mantra['meaning']!,
        effects: const [],
        situations: const [],
      ),
    );
  }

  List<Map<String, String>> _getMantras() {
    return [
      {
        'text': 'OM',
        'translation': 'Der Urklang',
        'meaning': 'Das universelle Mantra der Einheit',
      },
      {
        'text': 'OM MANI PADME HUM',
        'translation': 'Om Juwel in der Lotusblüte',
        'meaning': 'Mitgefühl und Weisheit',
      },
      {
        'text': 'SO HAM',
        'translation': 'Ich bin Das',
        'meaning': 'Einheit mit dem Göttlichen',
      },
      {
        'text': 'OM NAMAH SHIVAYA',
        'translation': 'Verneigung vor Shiva',
        'meaning': 'Transformation und Erneuerung',
      },
      {
        'text': 'LOKAH SAMASTAH SUKHINO BHAVANTU',
        'translation': 'Mögen alle Wesen glücklich sein',
        'meaning': 'Universelles Mitgefühl',
      },
      {
        'text': 'OM GAM GANAPATAYE NAMAHA',
        'translation': 'Verneigung vor Ganesha',
        'meaning': 'Hindernisse überwinden, guter Anfang',
      },
      {
        'text': 'OM SHANTI SHANTI SHANTI',
        'translation': 'Om Frieden, Frieden, Frieden',
        'meaning': 'Frieden in Körper, Geist und Seele',
      },
      {
        'text': 'OM SHRIM MAHALAKSHMIYEI NAMAHA',
        'translation': 'Verneigung vor Lakshmi',
        'meaning': 'Fülle und Dankbarkeit',
      },
      {
        'text': 'OM AIM SARASVATYEI NAMAHA',
        'translation': 'Verneigung vor Sarasvati',
        'meaning': 'Lernen, Sprache und Kunst',
      },
      {
        'text': 'OM DUM DURGAYEI NAMAHA',
        'translation': 'Verneigung vor Durga',
        'meaning': 'Schutz und Mut',
      },
      {
        'text': 'OM KRIM KALIKAYEI NAMAHA',
        'translation': 'Verneigung vor Kali',
        'meaning': 'Loslassen und Wandlung',
      },
      {
        'text': 'OM NAMO NARAYANAYA',
        'translation': 'Verneigung vor Narayana (Vishnu)',
        'meaning': 'Vertrauen und Geborgenheit',
      },
      {
        'text': 'OM NAMO BHAGAVATE VASUDEVAYA',
        'translation': 'Verneigung vor dem göttlichen Vasudeva (Krishna)',
        'meaning': 'Hingabe und Freiheit',
      },
      {
        'text':
            'HARE KRISHNA HARE KRISHNA, KRISHNA KRISHNA HARE HARE, HARE RAMA HARE RAMA, RAMA RAMA HARE HARE',
        'translation': 'Anrufung von Hari, Krishna und Rama',
        'meaning': 'Freude und Hingabe',
      },
      {
        'text': 'OM SRI RAMAYA NAMAHA',
        'translation': 'Verneigung vor Rama',
        'meaning': 'Aufrichtigkeit und innere Kraft',
      },
      {
        'text': 'OM SRI HANUMATE NAMAHA',
        'translation': 'Verneigung vor Hanuman',
        'meaning': 'Ausdauer, Treue und Kraft',
      },
      {
        'text': 'OM SURYAYA NAMAHA',
        'translation': 'Verneigung vor der Sonne',
        'meaning': 'Lebenskraft am Morgen',
      },
      {
        'text': 'OM CHANDRAYA NAMAHA',
        'translation': 'Verneigung vor dem Mond',
        'meaning': 'Ruhe und Gefühl',
      },
      {
        'text':
            'OM BHUR BHUVAH SVAHA, TAT SAVITUR VARENYAM, BHARGO DEVASYA DHIMAHI, DHIYO YO NAH PRACHODAYAT',
        'translation':
            'Gayatri-Mantra: Möge das göttliche Licht unseren Geist leiten',
        'meaning': 'Klarheit und Erkenntnis',
      },
      {
        'text':
            'OM TRYAMBAKAM YAJAMAHE, SUGANDHIM PUSHTIVARDHANAM, URVARUKAMIVA BANDHANAN, MRITYOR MUKSHIYA MAMRITAT',
        'translation':
            'Mahamrityunjaya-Mantra: Anrufung des dreiäugigen Shiva um Befreiung',
        'meaning': 'Heilung und Zuversicht',
      },
      {
        'text':
            'ASATO MA SAD GAMAYA, TAMASO MA JYOTIR GAMAYA, MRITYOR MA AMRITAM GAMAYA',
        'translation':
            'Führe mich vom Unwirklichen zum Wirklichen, vom Dunkel zum Licht, vom Tod zur Unsterblichkeit',
        'meaning': 'Innere Führung',
      },
      {
        'text': 'AHAM BRAHMASMI',
        'translation': 'Ich bin Brahman',
        'meaning': 'Einheit von Selbst und Ganzem',
      },
      {
        'text': 'TAT TVAM ASI',
        'translation': 'Das bist du',
        'meaning': 'Sich selbst im anderen erkennen',
      },
      {
        'text': 'OM TARE TUTTARE TURE SOHA',
        'translation': 'Anrufung der Grünen Tara',
        'meaning': 'Schutz und tatkräftiges Mitgefühl',
      },
      {
        'text': 'OM AH HUM VAJRA GURU PADMA SIDDHI HUM',
        'translation': 'Anrufung von Padmasambhava',
        'meaning': 'Kraft auf dem spirituellen Weg',
      },
      {
        'text': 'OM A RA PA TSA NA DHIH',
        'translation': 'Mantra des Manjushri',
        'meaning': 'Weisheit und klares Denken',
      },
      {
        'text':
            'TAYATA OM BEKANDZE BEKANDZE MAHA BEKANDZE RADZA SAMUDGATE SOHA',
        'translation': 'Mantra des Medizinbuddha',
        'meaning': 'Heilung und Mitgefühl',
      },
      {
        'text': 'GATE GATE PARAGATE PARASAMGATE BODHI SVAHA',
        'translation':
            'Gegangen, gegangen, hinübergegangen, ganz hinübergegangen, Erwachen',
        'meaning': 'Herz-Sutra: Loslassen und Einsicht',
      },
      {
        'text': 'NAMU AMIDA BUTSU',
        'translation': 'Ich nehme Zuflucht zu Amida Buddha',
        'meaning': 'Vertrauen und Dankbarkeit',
      },
      {
        'text': 'NAMU MYOHO RENGE KYO',
        'translation': 'Hingabe an das Lotos-Sutra',
        'meaning': 'Entschlossenheit und Lebensmut',
      },
      {
        'text': 'SAT NAM',
        'translation': 'Wahrheit ist der Name',
        'meaning': 'Aufrichtigkeit zu sich selbst',
      },
      {
        'text': 'WAHE GURU',
        'translation': 'Wunderbarer Lehrer',
        'meaning': 'Staunen und Freude',
      },
    ];
  }
}

// ═══════════════════════════════════════════════════════════
// 10-15: WEITERE SCREENS (Kompakt)
// ═══════════════════════════════════════════════════════════
