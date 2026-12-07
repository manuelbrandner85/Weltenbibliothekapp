part of '../new_spirit_tool_screens.dart';

class DnaActivationTrackerScreen extends StatefulWidget {
  const DnaActivationTrackerScreen({super.key});

  @override
  State<DnaActivationTrackerScreen> createState() =>
      _DnaActivationTrackerScreenState();
}

class _DnaActivationTrackerScreenState
    extends State<DnaActivationTrackerScreen> {
  final List<bool> _activatedStrands = List.filled(12, false);

  @override
  Widget build(BuildContext context) {
    final activatedCount = _activatedStrands.where((s) => s).length;

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '🧬 DNA-Aktivierung Tracker',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF00695C), Color(0xFF000000)],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // Progress Card
            Container(
              padding: EdgeInsets.all(24),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                gradient: LinearGradient(
                  colors: [Color(0xFF00897B), Color(0xFF00695C)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF00897B).withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'DNA-Stränge aktiviert',
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  SizedBox(height: 12),
                  Text(
                    '$activatedCount / 12',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: activatedCount / 12,
                    backgroundColor: Colors.white24,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 8,
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            Text(
              'Die 12 DNA-Stränge',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),

            ..._getDnaStrands().asMap().entries.map((entry) {
              final index = entry.key;
              final strand = entry.value;
              return _buildStrandCard(index, strand);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildStrandCard(int index, Map<String, String> strand) {
    final isActivated = _activatedStrands[index];

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: isActivated
            ? Color(0xFF00897B).withValues(alpha: 0.3)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActivated ? Color(0xFF00897B) : Colors.white24,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: isActivated ? Color(0xFF00897B) : Colors.white12,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strand['name']!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  strand['description']!,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isActivated,
            onChanged: (value) {
              setState(() {
                _activatedStrands[index] = value;
              });
            },
            activeTrackColor: Color(0xFF00897B),
            activeColor: Color(0xFF00897B),
          ),
        ],
      ),
    );
  }

  List<Map<String, String>> _getDnaStrands() {
    return [
      {
        'name': 'Strang 1 & 2',
        'description': 'Physischer Körper - Grundbedürfnisse'
      },
      {
        'name': 'Strang 3 & 4',
        'description': 'Emotionalkörper - Gefühle & Beziehungen'
      },
      {
        'name': 'Strang 5 & 6',
        'description': 'Mentalkörper - Gedanken & Glaubenssätze'
      },
      {
        'name': 'Strang 7 & 8',
        'description': 'Spiritueller Körper - Höheres Selbst'
      },
      {
        'name': 'Strang 9 & 10',
        'description': 'Kosmisches Bewusstsein - Einheit'
      },
      {
        'name': 'Strang 11 & 12',
        'description': 'Christus-Bewusstsein - Vollendung'
      },
    ];
  }
}

// ═══════════════════════════════════════════════════════════
// 7. 🎵 FREQUENZ-GENERATOR SCREEN (LEGACY - Deprecated)
// ═══════════════════════════════════════════════════════════
// NOTE: This is the OLD version. Use ../frequency_generator_screen.dart instead!
