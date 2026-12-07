part of '../new_spirit_tool_screens.dart';

class YogaAsanaGuideScreen extends StatefulWidget {
  const YogaAsanaGuideScreen({super.key});

  @override
  State<YogaAsanaGuideScreen> createState() => _YogaAsanaGuideScreenState();
}

class _YogaAsanaGuideScreenState extends State<YogaAsanaGuideScreen> {
  String? _selectedAsana;

  final List<Map<String, String>> _asanas = [
    {
      'name': 'Tadasana',
      'german': 'Berg-Haltung',
      'difficulty': 'Anfänger',
      'benefits': 'Verbessert Haltung & Balance',
      'emoji': '🧍',
      'description':
          'Stehe aufrecht mit geschlossenen Füßen. Verteile dein Gewicht gleichmäßig. Strecke die Wirbelsäule und entspanne die Schultern.',
      'chakra': 'Wurzelchakra',
    },
    {
      'name': 'Adho Mukha Svanasana',
      'german': 'Herabschauender Hund',
      'difficulty': 'Anfänger',
      'benefits': 'Stärkt Arme & Beine, dehnt Rücken',
      'emoji': '🐕',
      'description':
          'Beginne im Vierfüßlerstand. Hebe das Becken nach oben und strecke die Beine. Bilde ein umgekehrtes V.',
      'chakra': 'Herzchakra',
    },
    {
      'name': 'Vrikshasana',
      'german': 'Baum-Haltung',
      'difficulty': 'Mittelstufe',
      'benefits': 'Balance, Konzentration & Erdung',
      'emoji': '🌳',
      'description':
          'Stehe auf einem Bein. Platziere den anderen Fuß an der Innenseite des Oberschenkels. Hände vor der Brust oder nach oben.',
      'chakra': 'Wurzel- und Kronenchakra',
    },
    {
      'name': 'Balasana',
      'german': 'Kind-Haltung',
      'difficulty': 'Anfänger',
      'benefits': 'Tiefe Entspannung & Regeneration',
      'emoji': '🙏',
      'description':
          'Knie nieder, setze dich auf die Fersen zurück. Beuge dich nach vorne und lege die Stirn auf den Boden. Arme nach vorne oder seitlich.',
      'chakra': 'Drittes Auge',
    },
    {
      'name': 'Padmasana',
      'german': 'Lotus-Sitz',
      'difficulty': 'Fortgeschritten',
      'benefits': 'Meditation & Flexibilität',
      'emoji': '🪷',
      'description':
          'Setze dich aufrecht. Lege einen Fuß auf den gegenüberliegenden Oberschenkel, dann den anderen. Erfordert flexible Hüften.',
      'chakra': 'Kronenchakra',
    },
    {
      'name': 'Savasana',
      'german': 'Leichenstellung',
      'difficulty': 'Alle Stufen',
      'benefits': 'Vollständige Entspannung & Integration',
      'emoji': '😌',
      'description':
          'Liege flach auf dem Rücken. Arme und Beine leicht gespreizt. Schließe die Augen und atme ruhig. Lass komplett los.',
      'chakra': 'Alle Chakren',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '🧘‍♀️ Yoga Asana Guide',
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF7B1FA2), Color(0xFF000000)],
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
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(Icons.self_improvement, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Klassische Yoga-Positionen',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tippe auf eine Asana für detaillierte Anleitung',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            ..._asanas.map((asana) => _buildAsanaCard(asana)),
          ],
        ),
      ),
    );
  }

  Widget _buildAsanaCard(Map<String, String> asana) {
    final isSelected = _selectedAsana == asana['name'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAsana = asana['name'];
        });
        _showAsanaDetails(asana);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.purple.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.purple : Colors.white24,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Color(0xFF7B1FA2).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: WBEmojiIcon(asana['emoji']!, size: 32),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asana['german']!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    asana['name']!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.star, size: 12, color: Colors.amber),
                      SizedBox(width: 4),
                      Text(
                        asana['difficulty']!,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.amber,
                        ),
                      ),
                    ],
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

  void _showAsanaDetails(Map<String, String> asana) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF1A1A2E),
        title: Row(
          children: [
            WBEmojiIcon(asana['emoji']!, size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asana['german']!,
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    asana['name']!,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.star, size: 16, color: Colors.amber),
                  SizedBox(width: 8),
                  Text(
                    'Schwierigkeit: ${asana['difficulty']}',
                    style: TextStyle(
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Text(
                'Anleitung:',
                style: TextStyle(
                  color: Colors.purple.shade300,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                asana['description']!,
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
              SizedBox(height: 16),
              Text(
                'Vorteile:',
                style: TextStyle(
                  color: Colors.purple.shade300,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                asana['benefits']!,
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 16),
              Text(
                'Chakra-Verbindung:',
                style: TextStyle(
                  color: Colors.purple.shade300,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                asana['chakra']!,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              // YouTube-Suche nach 'asana name Tutorial deutsch'
              final query = Uri.encodeComponent(
                  '${asana['name']} ${asana['german']} Yoga Tutorial');
              final uri = Uri.parse(
                  'https://www.youtube.com/results?search_query=$query');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            icon:
                const Icon(Icons.play_circle_fill, color: Colors.red, size: 20),
            label: const Text('YouTube-Tutorial',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Schließen',
                style: TextStyle(color: Colors.purple.shade300)),
          ),
        ],
      ),
    );
  }
}
