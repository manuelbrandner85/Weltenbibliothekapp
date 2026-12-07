part of '../new_spirit_tool_screens.dart';

// 10. Heilige Geometrie
class SacredGeometryScreen extends StatefulWidget {
  const SacredGeometryScreen({super.key});

  @override
  State<SacredGeometryScreen> createState() => _SacredGeometryScreenState();
}

class _SacredGeometryScreenState extends State<SacredGeometryScreen> {
  String? _selectedGeometry;

  final List<Map<String, String>> _geometries = [
    {
      'emoji': '🌸',
      'name': 'Blume des Lebens',
      'meaning': 'Symbol der Schöpfung und kosmischen Ordnung',
      'usage': 'Meditation, Energiearbeit, Raumharmonisierung',
    },
    {
      'emoji': '⭐',
      'name': 'Merkaba',
      'meaning': 'Lichtkörper-Aktivierung und dimensionale Reise',
      'usage': 'Spirituelle Transformation, Aufstieg',
    },
    {
      'emoji': '🔷',
      'name': 'Metatrons Würfel',
      'meaning': 'Vereinigung aller platonischen Körper',
      'usage': 'Schutz, Reinigung, spirituelle Geometrie',
    },
    {
      'emoji': '🔶',
      'name': 'Sri Yantra',
      'meaning': 'Manifestation göttlicher Energie',
      'usage': 'Fülle, Wohlstand, spirituelles Wachstum',
    },
    {
      'emoji': '🌀',
      'name': 'Fibonacci Spirale',
      'meaning': 'Natürliche Ordnung des Universums',
      'usage': 'Harmonie, Wachstum, universelle Balance',
    },
    {
      'emoji': '⬡',
      'name': 'Hexagon',
      'meaning': 'Stabilität und perfekte Balance',
      'usage': 'Erdung, Struktur, natürliche Ordnung',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '🔯 Heilige Geometrie',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [Color(0xFF5E35B1), Color(0xFF000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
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
                    Icon(Icons.hexagon_outlined, size: 48, color: Colors.white),
                    SizedBox(height: 12),
                    Text(
                      'Heilige Geometrie',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tippe auf ein Symbol für detaillierte Informationen',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // Grid View
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _geometries.length,
                itemBuilder: (context, index) {
                  final geometry = _geometries[index];
                  return _buildGeometryCard(geometry);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGeometryCard(Map<String, String> geometry) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGeometry = geometry['name'];
        });
        _showGeometryDetails(geometry);
      },
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: _selectedGeometry == geometry['name']
              ? Colors.purple.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _selectedGeometry == geometry['name']
                ? Colors.purpleAccent
                : Colors.white24,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            WBEmojiIcon(geometry['emoji']!, size: 64),
            SizedBox(height: 12),
            Text(
              geometry['name']!,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showGeometryDetails(Map<String, String> geometry) {
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: Color(0xFF1A1A2E),
        title: Row(
          children: [
            WBEmojiIcon(geometry['emoji']!, size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                geometry['name']!,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bedeutung:',
              style: TextStyle(
                color: Colors.purpleAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              geometry['meaning']!,
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 16),
            Text(
              'Anwendung:',
              style: TextStyle(
                color: Colors.purpleAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              geometry['usage']!,
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                Text('Schließen', style: TextStyle(color: Colors.purpleAccent)),
          ),
        ],
      ),
    );
  }
}
