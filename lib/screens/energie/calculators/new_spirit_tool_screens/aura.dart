part of '../new_spirit_tool_screens.dart';

class AuraColorReaderScreen extends StatefulWidget {
  const AuraColorReaderScreen({super.key});

  @override
  State<AuraColorReaderScreen> createState() => _AuraColorReaderScreenState();
}

class _AuraColorReaderScreenState extends State<AuraColorReaderScreen> {
  Map<String, dynamic>? _result;

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '🌈 Aura-Farben Reader',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFAD1457), Color(0xFF000000)],
          ),
        ),
        child: _result == null ? _buildQuiz() : _buildResult(),
      ),
    );
  }

  Widget _buildQuiz() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Entdecke deine Aura-Farbe',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 40),
            ElevatedButton(
              onPressed: _analyzeAura,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFE91E63),
                padding: EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                shape: WBSlabShape(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                'ANALYSE STARTEN',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    return ListView(
      padding: EdgeInsets.all(20),
      children: [
        // Aura-Visualisierung
        Container(
          height: 200,
          decoration: WBBoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                _result!['color'],
                _result!['color'].withValues(alpha: 0.5),
                Colors.transparent,
              ],
            ),
          ),
          child: Center(
            child: WBEmojiIcon(_result!['emoji'], size: 80),
          ),
        ),

        SizedBox(height: 24),

        Text(
          'Deine Aura-Farbe',
          style: TextStyle(
            fontSize: 18,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 8),

        Text(
          _result!['name'],
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 24),

        Container(
          padding: EdgeInsets.all(20),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bedeutung',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _result!['color'],
                ),
              ),
              SizedBox(height: 12),
              Text(
                _result!['meaning'],
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 16),

        ElevatedButton(
          onPressed: () => setState(() => _result = null),
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFFE91E63),
            padding: EdgeInsets.symmetric(vertical: 16),
            shape: WBSlabShape(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'Neue Analyse',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }

  void _analyzeAura() {
    final random = math.Random();
    final auras = _getAuraColors();

    setState(() {
      _result = auras[random.nextInt(auras.length)];
    });
  }

  List<Map<String, dynamic>> _getAuraColors() {
    return [
      {
        'name': 'Rote Aura',
        'emoji': '❤️',
        'color': Color(0xFFF44336),
        'meaning':
            'Leidenschaft, Energie, Willenskraft. Du bist voller Lebenskraft und Durchsetzungsvermögen.',
      },
      {
        'name': 'Blaue Aura',
        'emoji': '💙',
        'color': Color(0xFF2196F3),
        'meaning':
            'Wahrheit, Kommunikation, Frieden. Du sprichst mit Klarheit und Weisheit.',
      },
      {
        'name': 'Grüne Aura',
        'emoji': '💚',
        'color': Color(0xFF4CAF50),
        'meaning':
            'Heilung, Harmonie, Liebe. Du bist ein natürlicher Heiler und Friedensstifter.',
      },
      {
        'name': 'Gelbe Aura',
        'emoji': '💛',
        'color': Color(0xFFFFEB3B),
        'meaning':
            'Freude, Optimismus, Intellekt. Du strahlst Sonnenschein und Inspiration aus.',
      },
      {
        'name': 'Violette Aura',
        'emoji': '💜',
        'color': Color(0xFF9C27B0),
        'meaning':
            'Spiritualität, Intuition, Magie. Du bist tief verbunden mit dem Göttlichen.',
      },
      {
        'name': 'Weiße Aura',
        'emoji': '🤍',
        'color': Color(0xFFFFFFFF),
        'meaning':
            'Reinheit, Klarheit, Erleuchtung. Du verkörperst spirituelle Reinheit.',
      },
    ];
  }
}

// ═══════════════════════════════════════════════════════════
// 6. 🧬 DNA-AKTIVIERUNG TRACKER SCREEN
// ═══════════════════════════════════════════════════════════
