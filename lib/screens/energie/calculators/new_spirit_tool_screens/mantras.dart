part of '../new_spirit_tool_screens.dart';

class MantraLibraryScreen extends StatefulWidget {
  const MantraLibraryScreen({super.key});

  @override
  State<MantraLibraryScreen> createState() => _MantraLibraryScreenState();
}

class _MantraLibraryScreenState extends State<MantraLibraryScreen> {
  final Map<String, int> _mantraCounters = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '🕉️ Mantra-Bibliothek',
      ),
      body: Container(
        decoration: BoxDecoration(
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
              decoration: BoxDecoration(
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
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Text(
            mantra['text']!,
            style: TextStyle(
              fontSize: 24,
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
              fontSize: 12,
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
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 20),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _mantraCounters[mantra['text']!] = counter + 1;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFE65100),
                  shape: CircleBorder(),
                  padding: EdgeInsets.all(20),
                ),
                child: Icon(Icons.add, size: 24),
              ),
            ],
          ),
        ],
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
    ];
  }
}

// ═══════════════════════════════════════════════════════════
// 10-15: WEITERE SCREENS (Kompakt)
// ═══════════════════════════════════════════════════════════
