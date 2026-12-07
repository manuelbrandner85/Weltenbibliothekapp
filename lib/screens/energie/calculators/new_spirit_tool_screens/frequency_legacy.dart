part of '../new_spirit_tool_screens.dart';

class FrequencyGeneratorScreenLegacy extends StatefulWidget {
  const FrequencyGeneratorScreenLegacy({super.key});

  @override
  State<FrequencyGeneratorScreenLegacy> createState() =>
      _FrequencyGeneratorScreenLegacyState();
}

class _FrequencyGeneratorScreenLegacyState
    extends State<FrequencyGeneratorScreenLegacy> {
  final Set<String> _selectedFrequencies = {};
  bool _isPlaying = false;

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '🎵 Frequenz-Generator',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD32F2F), Color(0xFF000000)],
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
                  Icon(Icons.graphic_eq, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Solfeggio Frequenzen',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Heilende Klangfrequenzen für Körper, Geist & Seele',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                  if (_selectedFrequencies.isNotEmpty) ...[
                    SizedBox(height: 16),
                    Text(
                      '${_selectedFrequencies.length} Frequenz${_selectedFrequencies.length > 1 ? "en" : ""} ausgewählt',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _isPlaying = !_isPlaying;
                        });
                      },
                      icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
                      label: Text(_isPlaying ? 'STOPPEN' : 'ABSPIELEN'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _isPlaying ? Colors.red : Color(0xFFD32F2F),
                        foregroundColor: Colors.white,
                        padding:
                            EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(height: 24),

            Text(
              'Wähle Frequenzen (Multi-Select)',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),

            ..._getSolfeggioFrequencies()
                .map((freq) => _buildFrequencyCard(freq)),
          ],
        ),
      ),
    );
  }

  Widget _buildFrequencyCard(Map<String, dynamic> freq) {
    final isSelected = _selectedFrequencies.contains(freq['hz']);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedFrequencies.remove(freq['hz']);
          } else {
            _selectedFrequencies.add(freq['hz']);
          }
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    freq['color'],
                    freq['color'].withValues(alpha: 0.5),
                  ],
                )
              : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? freq['color'] : Colors.white24,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: freq['color'].withValues(alpha: 0.5),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: freq['color'].withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: freq['color'],
                  width: 2,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isSelected ? Icons.music_note : Icons.graphic_eq,
                      color: Colors.white,
                      size: 24,
                    ),
                    Text(
                      '${freq['hz']} Hz',
                      style: TextStyle(
                        fontSize: 8,
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    freq['name'],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    freq['effect'],
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.pause_circle : Icons.play_circle,
              color: isSelected ? freq['color'] : Colors.white54,
              size: 40,
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getSolfeggioFrequencies() {
    return [
      {
        'hz': '174',
        'name': 'Schmerzlinderung',
        'effect': 'Natürliches Anästhetikum',
        'color': Color(0xFF8B4513),
      },
      {
        'hz': '285',
        'name': 'Geweberegenerierung',
        'effect': 'Zellheilung & Verjüngung',
        'color': Color(0xFFFF6347),
      },
      {
        'hz': '396',
        'name': 'Befreiung von Angst',
        'effect': 'Löst Schuldgefühle auf',
        'color': Color(0xFFFF0000),
      },
      {
        'hz': '417',
        'name': 'Veränderung',
        'effect': 'Löst blockierte Situationen',
        'color': Color(0xFFFF8C00),
      },
      {
        'hz': '528',
        'name': 'Transformation',
        'effect': 'DNA-Reparatur & Wunder',
        'color': Color(0xFFFFD700),
      },
      {
        'hz': '639',
        'name': 'Beziehungen',
        'effect': 'Harmonie & Liebe',
        'color': Color(0xFF00FF00),
      },
      {
        'hz': '741',
        'name': 'Erwachen',
        'effect': 'Intuition & Ausdruck',
        'color': Color(0xFF1E90FF),
      },
      {
        'hz': '852',
        'name': 'Spirituelle Ordnung',
        'effect': 'Rückkehr zur Quelle',
        'color': Color(0xFF4B0082),
      },
      {
        'hz': '963',
        'name': 'Göttliche Verbindung',
        'effect': 'Einheitsbewusstsein',
        'color': Color(0xFF9370DB),
      },
    ];
  }
}

// ═══════════════════════════════════════════════════════════
// 8. 🌌 AKASHA-CHRONIK JOURNAL SCREEN
// ═══════════════════════════════════════════════════════════
