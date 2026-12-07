part of '../new_spirit_tool_screens.dart';

class GoddessOracleScreen extends StatefulWidget {
  const GoddessOracleScreen({super.key});
  @override
  State<GoddessOracleScreen> createState() => _GoddessOracleScreenState();
}

class _GoddessOracleScreenState extends State<GoddessOracleScreen> {
  Map<String, dynamic>? _selectedDeity;

  final List<Map<String, dynamic>> _deities = [
    {
      'name': 'Aphrodite',
      'culture': 'Griechisch',
      'domain': 'Liebe & Schönheit',
      'message':
          'Öffne dein Herz für die Liebe. Selbstliebe ist der Schlüssel.',
      'color': Color(0xFFE91E63),
    },
    {
      'name': 'Athena',
      'culture': 'Griechisch',
      'domain': 'Weisheit & Strategie',
      'message':
          'Vertraue deiner inneren Weisheit. Du kennst die Antwort bereits.',
      'color': Color(0xFF2196F3),
    },
    {
      'name': 'Isis',
      'culture': 'Ägyptisch',
      'domain': 'Magie & Heilung',
      'message': 'Deine Heilkraft ist erwacht. Nutze sie zum Wohle aller.',
      'color': Color(0xFF9C27B0),
    },
    {
      'name': 'Kali',
      'culture': 'Hinduistisch',
      'domain': 'Transformation & Macht',
      'message':
          'Lass los, was nicht mehr dient. Transformation ist Befreiung.',
      'color': Color(0xFF000000),
    },
    {
      'name': 'Quan Yin',
      'culture': 'Chinesisch',
      'domain': 'Mitgefühl & Barmherzigkeit',
      'message':
          'Sei sanft mit dir selbst. Mitgefühl beginnt im eigenen Herzen.',
      'color': Color(0xFF00BCD4),
    },
    {
      'name': 'Freyja',
      'culture': 'Nordisch',
      'domain': 'Liebe & Krieg',
      'message':
          'Kämpfe für das, was du liebst. Wahre Stärke kommt aus dem Herzen.',
      'color': Color(0xFFFF9800),
    },
  ];

  void _drawCard() {
    setState(() {
      _selectedDeity = (_deities..shuffle()).first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '🌺 Göttinnen & Götter Orakel',
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE91E63), Color(0xFF000000)],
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
                  Icon(Icons.auto_awesome, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Orakel der Gottheiten',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Empfange eine Botschaft von den göttlichen Archetypen',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Draw Button
            Center(
              child: ElevatedButton(
                onPressed: _drawCard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFE91E63),
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Karte ziehen',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            SizedBox(height: 24),

            // Selected Deity Card
            if (_selectedDeity != null)
              Container(
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _selectedDeity!['color'].withValues(alpha: 0.3),
                      _selectedDeity!['color'].withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _selectedDeity!['color'].withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      _selectedDeity!['name'],
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '${_selectedDeity!['culture']} • ${_selectedDeity!['domain']}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _selectedDeity!['message'],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            SizedBox(height: 24),

            // Available Deities
            Text(
              'Verfügbare Gottheiten',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),

            ..._deities.map((deity) => Container(
                  margin: EdgeInsets.only(bottom: 8),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: deity['color'].withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: deity['color'].withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.auto_awesome,
                            color: Colors.white, size: 20),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              deity['name'],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${deity['culture']} • ${deity['domain']}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 🆕 16. 📅 MOON CALENDAR SCREEN (30-DAY VIEW)
// ═══════════════════════════════════════════════════════════
