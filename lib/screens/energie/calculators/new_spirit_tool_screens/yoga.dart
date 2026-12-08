part of '../new_spirit_tool_screens.dart';

class YogaAsanaGuideScreen extends StatefulWidget {
  const YogaAsanaGuideScreen({super.key});

  @override
  State<YogaAsanaGuideScreen> createState() => _YogaAsanaGuideScreenState();
}

class _YogaAsanaGuideScreenState extends State<YogaAsanaGuideScreen> {
  String? _selectedAsana;

  /// Index in [yogaGoals], -1 = all poses.
  int _goal = -1;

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
    {
      'name': 'Bhujangasana',
      'german': 'Kobra',
      'difficulty': 'Anfänger',
      'benefits': 'Stärkt den Rücken, öffnet die Brust',
      'emoji': '🐍',
      'description':
          'Lege dich auf den Bauch, Hände unter die Schultern. Hebe die Brust mit der Kraft des Rückens, die Ellbogen bleiben leicht gebeugt.',
      'chakra': 'Herzchakra',
    },
    {
      'name': 'Marjaryasana-Bitilasana',
      'german': 'Katze-Kuh',
      'difficulty': 'Anfänger',
      'benefits': 'Mobilisiert die Wirbelsäule',
      'emoji': '🐈',
      'description':
          'Im Vierfüßlerstand: Einatmen und den Rücken sanft senken, ausatmen und den Rücken rund machen. Im Atemrhythmus wiederholen.',
      'chakra': 'Sakralchakra',
    },
    {
      'name': 'Uttanasana',
      'german': 'Stehende Vorbeuge',
      'difficulty': 'Anfänger',
      'benefits': 'Dehnt die Beinrückseiten, beruhigt',
      'emoji': '🙇',
      'description':
          'Beuge dich aus der Hüfte nach vorne. Knie dürfen gebeugt sein, Kopf und Nacken hängen locker.',
      'chakra': 'Sakralchakra',
    },
    {
      'name': 'Virabhadrasana I',
      'german': 'Krieger 1',
      'difficulty': 'Anfänger',
      'benefits': 'Kräftigt Beine, öffnet die Brust',
      'emoji': '⚔️',
      'description':
          'Großer Schritt nach vorne, vorderes Knie über dem Knöchel beugen. Becken nach vorne richten, Arme nach oben strecken.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Virabhadrasana II',
      'german': 'Krieger 2',
      'difficulty': 'Anfänger',
      'benefits': 'Ausdauer, Stand und Fokus',
      'emoji': '🛡️',
      'description':
          'Beine weit, vorderes Knie beugen, Becken zur Seite öffnen. Arme waagerecht, Blick über die vordere Hand.',
      'chakra': 'Wurzelchakra',
    },
    {
      'name': 'Virabhadrasana III',
      'german': 'Krieger 3',
      'difficulty': 'Fortgeschritten',
      'benefits': 'Balance, kräftigt Beine und Rumpf',
      'emoji': '✈️',
      'description':
          'Verlagere das Gewicht auf ein Bein und kippe nach vorne, bis Oberkörper und hinteres Bein waagerecht sind.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Trikonasana',
      'german': 'Dreieck',
      'difficulty': 'Anfänger',
      'benefits': 'Dehnt Flanken und Beine',
      'emoji': '🔺',
      'description':
          'Beine weit und gestreckt. Schiebe den Oberkörper zur Seite, untere Hand zum Schienbein, oberer Arm zur Decke.',
      'chakra': 'Wurzelchakra',
    },
    {
      'name': 'Utthita Parsvakonasana',
      'german': 'Gestreckte Seitwinkelhaltung',
      'difficulty': 'Mittelstufe',
      'benefits': 'Dehnt die Flanken, kräftigt die Beine',
      'emoji': '📐',
      'description':
          'Aus Krieger 2 den Unterarm auf das vordere Bein legen. Den oberen Arm über das Ohr strecken, eine lange Linie bilden.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Utkatasana',
      'german': 'Stuhl',
      'difficulty': 'Anfänger',
      'benefits': 'Kräftigt Oberschenkel und Rücken',
      'emoji': '🪑',
      'description':
          'Füße zusammen oder hüftbreit. Setze dich nach hinten wie auf einen Stuhl, Arme nach oben, Rücken lang.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Phalakasana',
      'german': 'Brett',
      'difficulty': 'Anfänger',
      'benefits': 'Kräftigt Rumpf, Arme und Schultern',
      'emoji': '🪵',
      'description':
          'Hände unter den Schultern, Beine gestreckt. Körper in einer Linie halten, Bauch aktiv, ruhig atmen.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Vasisthasana',
      'german': 'Seitstütz',
      'difficulty': 'Mittelstufe',
      'benefits': 'Kräftigt Arme und seitlichen Rumpf',
      'emoji': '⭐',
      'description':
          'Drehe dich aus dem Brett auf eine Hand und die Fußaußenkante. Becken heben, oberen Arm strecken. Das untere Knie darf am Boden bleiben.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Setu Bandhasana',
      'german': 'Schulterbrücke',
      'difficulty': 'Anfänger',
      'benefits': 'Öffnet die Brust, kräftigt Gesäß und Rücken',
      'emoji': '🌉',
      'description':
          'Rückenlage, Füße hüftbreit aufstellen. Becken heben, Schultern und Arme bleiben am Boden. Den Kopf nicht drehen.',
      'chakra': 'Herzchakra',
    },
    {
      'name': 'Paschimottanasana',
      'german': 'Sitzende Vorbeuge',
      'difficulty': 'Anfänger',
      'benefits': 'Dehnt die Körperrückseite, beruhigt',
      'emoji': '🧎',
      'description':
          'Sitze mit gestreckten Beinen. Beuge dich mit langem Rücken aus der Hüfte nach vorne, Knie bei Bedarf beugen.',
      'chakra': 'Sakralchakra',
    },
    {
      'name': 'Janu Sirsasana',
      'german': 'Kopf-Knie-Haltung',
      'difficulty': 'Anfänger',
      'benefits': 'Dehnt Beine und Rücken',
      'emoji': '🦵',
      'description':
          'Ein Bein strecken, den anderen Fuß an die Innenseite des Oberschenkels. Mit langem Rücken über das gestreckte Bein beugen.',
      'chakra': 'Sakralchakra',
    },
    {
      'name': 'Baddha Konasana',
      'german': 'Schmetterling',
      'difficulty': 'Anfänger',
      'benefits': 'Öffnet Hüften und Leisten',
      'emoji': '🦋',
      'description':
          'Sitze aufrecht, Fußsohlen aneinander, Knie sinken zur Seite. Den Rücken lang halten, nicht federn.',
      'chakra': 'Sakralchakra',
    },
    {
      'name': 'Ardha Matsyendrasana',
      'german': 'Drehsitz',
      'difficulty': 'Mittelstufe',
      'benefits': 'Macht die Wirbelsäule beweglich',
      'emoji': '🌀',
      'description':
          'Einen Fuß über das andere Bein stellen. Einatmen und lang werden, ausatmen und sanft zum aufgestellten Knie drehen.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Navasana',
      'german': 'Boot',
      'difficulty': 'Mittelstufe',
      'benefits': 'Kräftigt Bauch und Hüftbeuger',
      'emoji': '⛵',
      'description':
          'Im Sitzen zurücklehnen und die Beine heben, Knie gebeugt oder gestreckt. Arme nach vorne, Rücken gerade.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Garudasana',
      'german': 'Adler',
      'difficulty': 'Mittelstufe',
      'benefits': 'Balance, dehnt Schultern und Hüften',
      'emoji': '🦅',
      'description':
          'Schlage ein Bein über das andere und die Arme umeinander. Standbein beugen, Blick auf einen Punkt.',
      'chakra': 'Stirnchakra',
    },
    {
      'name': 'Natarajasana',
      'german': 'Tänzer',
      'difficulty': 'Fortgeschritten',
      'benefits': 'Balance, öffnet Brust und Hüfte',
      'emoji': '💃',
      'description':
          'Im Stand einen Fuß hinter dir greifen. Fuß in die Hand drücken, das Bein heben und den Oberkörper leicht neigen.',
      'chakra': 'Herzchakra',
    },
    {
      'name': 'Ustrasana',
      'german': 'Kamel',
      'difficulty': 'Fortgeschritten',
      'benefits': 'Öffnet Brust und Vorderseite',
      'emoji': '🐫',
      'description':
          'Im Kniestand die Hände an den unteren Rücken legen. Brustbein heben und sanft zurückbeugen. Bei Nacken- oder Rückenproblemen auslassen.',
      'chakra': 'Herzchakra',
    },
    {
      'name': 'Dhanurasana',
      'german': 'Bogen',
      'difficulty': 'Mittelstufe',
      'benefits': 'Kräftigt den Rücken, öffnet die Brust',
      'emoji': '🏹',
      'description':
          'In Bauchlage die Knöchel greifen. Füße in die Hände drücken, Brust und Oberschenkel heben sich.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Salabhasana',
      'german': 'Heuschrecke',
      'difficulty': 'Anfänger',
      'benefits': 'Kräftigt den gesamten Rücken',
      'emoji': '🦗',
      'description':
          'In Bauchlage Brust, Arme und Beine gleichzeitig ein Stück anheben. Der Nacken bleibt lang.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Eka Pada Rajakapotasana (Vorstufe)',
      'german': 'Taube',
      'difficulty': 'Mittelstufe',
      'benefits': 'Dehnt Hüfte und Gesäß',
      'emoji': '🕊️',
      'description':
          'Aus dem Hund ein Knie nach vorne hinter das Handgelenk legen, das andere Bein nach hinten strecken. Bei Knieschmerzen lösen.',
      'chakra': 'Sakralchakra',
    },
    {
      'name': 'Malasana',
      'german': 'Tiefe Hocke',
      'difficulty': 'Anfänger',
      'benefits': 'Öffnet die Hüften, mobilisiert die Knöchel',
      'emoji': '🐸',
      'description':
          'Füße etwas weiter als hüftbreit, tief in die Hocke gehen. Hände vor der Brust, Ellbogen an den Knien. Fersen bei Bedarf unterlegen.',
      'chakra': 'Wurzelchakra',
    },
    {
      'name': 'Viparita Karani',
      'german': 'Beine an der Wand',
      'difficulty': 'Alle Stufen',
      'benefits': 'Entlastet die Beine, beruhigt',
      'emoji': '🦶',
      'description':
          'Lege dich auf den Rücken und strecke die Beine an einer Wand hoch. Arme locker, mehrere Minuten ruhig atmen.',
      'chakra': 'Alle Chakren',
    },
    {
      'name': 'Sukhasana',
      'german': 'Schneidersitz',
      'difficulty': 'Alle Stufen',
      'benefits': 'Aufrechter Sitz für Atem und Meditation',
      'emoji': '🧘',
      'description':
          'Beine kreuzen, Becken erhöht auf ein Kissen. Wirbelsäule aufrichten, Hände auf die Knie.',
      'chakra': 'Wurzelchakra',
    },
    {
      'name': 'Vajrasana',
      'german': 'Diamantsitz',
      'difficulty': 'Anfänger',
      'benefits': 'Aufrechte Haltung, dehnt die Fußrücken',
      'emoji': '💎',
      'description':
          'Knie zusammen, auf die Fersen setzen. Rücken aufrecht, Hände auf den Oberschenkeln. Ein Kissen entlastet die Knie.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Salamba Sarvangasana',
      'german': 'Schulterstand',
      'difficulty': 'Fortgeschritten',
      'benefits': 'Kräftigt den Rumpf, Umkehrhaltung',
      'emoji': '🕯️',
      'description':
          'Aus der Rückenlage Beine und Becken heben, Hände stützen den Rücken. Nicht bei Nackenproblemen, Bluthochdruck oder Augenleiden. Am besten mit Lehrkraft lernen.',
      'chakra': 'Halschakra',
    },
    {
      'name': 'Halasana',
      'german': 'Pflug',
      'difficulty': 'Fortgeschritten',
      'benefits': 'Dehnt Rücken und Schultern',
      'emoji': '🌾',
      'description':
          'Aus dem Schulterstand die Füße hinter den Kopf sinken lassen. Nicht bei Nackenproblemen. Am besten mit Lehrkraft lernen.',
      'chakra': 'Halschakra',
    },
    {
      'name': 'Matsyasana',
      'german': 'Fisch',
      'difficulty': 'Mittelstufe',
      'benefits': 'Öffnet Brust und Kehle',
      'emoji': '🐟',
      'description':
          'In Rückenlage die Hände unter das Gesäß legen, auf die Unterarme stützen und die Brust heben. Der Kopf trägt kaum Gewicht.',
      'chakra': 'Halschakra',
    },
    {
      'name': 'Bakasana',
      'german': 'Krähe',
      'difficulty': 'Fortgeschritten',
      'benefits': 'Kräftigt Arme und Rumpf, Balance',
      'emoji': '🐦‍⬛',
      'description':
          'Aus der Hocke die Hände aufsetzen, Knie an die Oberarme. Gewicht nach vorne verlagern, bis die Füße leicht werden.',
      'chakra': 'Solarplexus',
    },
    {
      'name': 'Anjaneyasana',
      'german': 'Tiefer Ausfallschritt',
      'difficulty': 'Anfänger',
      'benefits': 'Dehnt die Hüftbeuger',
      'emoji': '🌙',
      'description':
          'Schritt nach vorne, hinteres Knie ablegen. Becken sinken lassen, Oberkörper aufrichten, Arme nach oben.',
      'chakra': 'Sakralchakra',
    },
    {
      'name': 'Ananda Balasana',
      'german': 'Glückliches Baby',
      'difficulty': 'Anfänger',
      'benefits': 'Öffnet die Hüften, entspannt den unteren Rücken',
      'emoji': '👶',
      'description':
          'In Rückenlage die Außenseiten der Füße greifen, Knie Richtung Achseln. Das Kreuzbein bleibt am Boden.',
      'chakra': 'Sakralchakra',
    },
    {
      'name': 'Supta Matsyendrasana',
      'german': 'Liegende Drehung',
      'difficulty': 'Anfänger',
      'benefits': 'Entspannt Rücken und Flanken',
      'emoji': '🔄',
      'description':
          'In Rückenlage ein Knie anziehen und zur anderen Seite sinken lassen. Beide Schultern bleiben schwer am Boden.',
      'chakra': 'Solarplexus',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Yoga Asana Guide',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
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
                    'Klassische Yoga-Positionen',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Wähl, was dir guttun soll. Tippe auf eine Haltung für '
                    'die Anleitung.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            WBTabs(
              world: WBWorld.energie,
              labels: ['Alle', for (final g in yogaGoals) g.label],
              selected: _goal + 1,
              onSelected: (i) => setState(() => _goal = i - 1),
            ),

            SizedBox(height: 16),

            if (_goal >= 0) ...[
              _buildFlowPanel(yogaGoals[_goal]),
              SizedBox(height: 16),
            ],

            ..._asanas
                .where((a) =>
                    _goal < 0 || yogaGoals[_goal].poses.contains(a['german']))
                .map((asana) => _buildAsanaCard(asana)),
          ],
        ),
      ),
    );
  }

  List<PracticeStep> _steps(YogaGoal goal) => [
        for (final name in goal.flow)
          PracticeStep(
            name,
            [
              _asanas.firstWhere((a) => a['german'] == name)['description']!,
              if (yogaBothSides.contains(name))
                'Nach der Hälfte der Zeit wechselst du die Seite.',
            ].join(' '),
            name == goal.flow.last
                ? 90
                : yogaBothSides.contains(name)
                    ? 60
                    : 45,
          ),
      ];

  Widget _buildFlowPanel(YogaGoal goal) {
    final steps = _steps(goal);
    final minutes = (steps.fold(0, (s, e) => s + e.seconds) / 60).ceil();
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Kurze Folge, $minutes Minuten',
            style: TextStyle(
              color: Color(0xFFF3ECE0),
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '${goal.flow.join(', ')}.\n'
            'Geh nur so weit, wie es sich gut anfühlt. Bei Schmerzen hörst '
            'du auf.',
            style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.4),
          ),
          SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SpiritPracticeScreen(
                  title: 'Yoga: ${goal.label}',
                  steps: steps,
                  closing: SpiritForYou(
                    meaning: goal.words.meaning,
                    today: goal.words.today,
                    question: goal.words.question,
                    source: 'Yoga Asanas',
                  ),
                ),
              ),
            ),
            icon: Icon(Icons.play_arrow_rounded),
            label: Text('Folge starten'),
          ),
        ],
      ),
    );
  }

  /// Photo of the pose. Poses without a checked photo keep their object.
  Widget _asanaPicture(Map<String, String> asana, double size) {
    final icon = Center(child: WBEmojiIcon(asana['emoji']!, size: 56));
    final name = asana['name']!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: size,
        child: yogaPhotos.contains(name)
            ? WBRemotePicture(
                yogaPhoto(name),
                width: size,
                height: size,
                semanticLabel: asana['german'],
                fallback: icon,
              )
            : icon,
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
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: isSelected
              ? Color(0xFFA855F7).withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Color(0xFFA855F7) : Colors.white24,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            _asanaPicture(asana, 112),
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
                      fontSize: 14,
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.star, size: 12, color: Color(0xFFC79AFF)),
                      SizedBox(width: 4),
                      Text(
                        asana['difficulty']!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFFC79AFF),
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
      builder: (context) => WBAlertDialog(
        backgroundColor: Color(0xFF1E1922),
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asana['german']!,
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  Text(
                    asana['name']!,
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 14,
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
              if (yogaPhotos.contains(asana['name'])) ...[
                _asanaPicture(asana, 320),
                SizedBox(height: 16),
              ],
              Row(
                children: [
                  Icon(Icons.star, size: 16, color: Color(0xFFC79AFF)),
                  SizedBox(width: 8),
                  Text(
                    'Schwierigkeit: ${asana['difficulty']}',
                    style: TextStyle(
                      color: Color(0xFFC79AFF),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Text(
                'Anleitung:',
                style: TextStyle(
                  color: Color(0xFFC79AFF),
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
                  color: Color(0xFFC79AFF),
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
                  color: Color(0xFFC79AFF),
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
            child:
                Text('Schließen', style: TextStyle(color: Color(0xFFC79AFF))),
          ),
        ],
      ),
    );
  }
}
