part of '../new_spirit_tool_screens.dart';

class LightLanguageDecoderScreen extends StatefulWidget {
  const LightLanguageDecoderScreen({super.key});

  @override
  State<LightLanguageDecoderScreen> createState() =>
      _LightLanguageDecoderScreenState();
}

class _LightLanguageDecoderScreenState
    extends State<LightLanguageDecoderScreen> {
  String? _selectedCode;

  final List<Map<String, String>> _codes = [
    {
      'symbol': '✧',
      'name': 'Stern-Code',
      'meaning': 'Verbindung zur Quelle',
      'activation':
          'Visualisiere einen strahlenden Stern über deinem Kronenchakra',
      'frequency': '963 Hz - Einheit',
    },
    {
      'symbol': '◈',
      'name': 'Diamant-Code',
      'meaning': 'Kristallklare Wahrheit',
      'activation': 'Atme weißes Licht ein und fühle kristalline Klarheit',
      'frequency': '852 Hz - Intuition',
    },
    {
      'symbol': '∞',
      'name': 'Unendlichkeit',
      'meaning': 'Ewiges Bewusstsein',
      'activation': 'Zeichne eine liegende Acht in die Luft',
      'frequency': '741 Hz - Bewusstsein',
    },
    {
      'symbol': '☉',
      'name': 'Sonnen-Code',
      'meaning': 'Göttliches Licht',
      'activation': 'Stell dir eine goldene Sonne in deinem Herzen vor',
      'frequency': '528 Hz - Liebe',
    },
    {
      'symbol': '☽',
      'name': 'Mond-Code',
      'meaning': 'Intuitive Weisheit',
      'activation': 'Verbinde dich mit dem Mond und empfange seine Botschaft',
      'frequency': '417 Hz - Veränderung',
    },
    {
      'symbol': '◎',
      'name': 'Kreis-Code',
      'meaning': 'Ganzheit & Vollendung',
      'activation': 'Zeichne einen Kreis um dich herum - du bist geschützt',
      'frequency': '396 Hz - Befreiung',
    },
    {
      'symbol': '△',
      'name': 'Dreieck-Code',
      'meaning': 'Aufstieg & Transformation',
      'activation': 'Visualisiere ein aufwärts zeigendes Dreieck',
      'frequency': '639 Hz - Verbindung',
    },
    {
      'symbol': '✦',
      'name': 'Viereck-Stern',
      'meaning': 'Stabilität in Transformation',
      'activation': 'Erden und gleichzeitig aufsteigen',
      'frequency': '174 Hz - Fundament',
    },
    {
      'symbol': '⚛',
      'name': 'Atom-Code',
      'meaning': 'Schöpfungskraft',
      'activation': 'Erkenne dich als Schöpfer deiner Realität',
      'frequency': '285 Hz - Heilung',
    },
    {
      'symbol': '❂',
      'name': 'Blüten-Code',
      'meaning': 'Entfaltung des Potenzials',
      'activation': 'Öffne dich wie eine Blume dem Licht',
      'frequency': '963 Hz - Erleuchtung',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Lichtsprache Decoder',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [Color(0xFFFFA000), Color(0xFF000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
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
                  Icon(Icons.auto_awesome, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Heilige Lichtcodes',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tippe auf einen Code für Aktivierungsanleitung',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            ..._codes.map((code) => _buildCodeCard(code)),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeCard(Map<String, String> code) {
    final isSelected = _selectedCode == code['name'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCode = code['name'];
        });
        _showCodeDetails(code);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: isSelected
              ? Color(0xFFC79AFF).withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Color(0xFFC79AFF) : Colors.white24,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Color(0xFFC79AFF).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: WBEmojiIcon(code['symbol']!, size: 32),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    code['name']!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    code['meaning']!,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white54,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _showCodeDetails(Map<String, String> code) {
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: Color(0xFF1E1922),
        title: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Color(0xFFC79AFF).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: WBEmojiIcon(code['symbol']!, size: 28),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                code['name']!,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bedeutung:',
                style: TextStyle(
                  color: Color(0xFFC79AFF),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                code['meaning']!,
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 16),
              Text(
                'Aktivierung:',
                style: TextStyle(
                  color: Color(0xFFC79AFF),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                code['activation']!,
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 16),
              Text(
                'Frequenz:',
                style: TextStyle(
                  color: Color(0xFFC79AFF),
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                code['frequency']!,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                Text('Schließen', style: TextStyle(color: Color(0xFFC79AFF))),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 14. 🧘‍♀️ YOGA ASANA GUIDE SCREEN (VOLLSTÄNDIG)
// ═══════════════════════════════════════════════════════════
