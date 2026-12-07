part of '../new_spirit_tool_screens.dart';

class GuidedMeditationsScreen extends StatefulWidget {
  const GuidedMeditationsScreen({super.key});

  @override
  State<GuidedMeditationsScreen> createState() =>
      _GuidedMeditationsScreenState();
}

class _GuidedMeditationsScreenState extends State<GuidedMeditationsScreen> {
  // UNUSED FIELD: final _storageService = StorageService();
  List<String> _favorites = [];
  String _selectedCategory = 'Alle';

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    // Load from storage
    setState(() {
      _favorites = []; // Will be loaded from Hive
    });
  }

  List<Map<String, dynamic>> _getMeditationSessions() {
    return [
      {
        'id': 'body_scan',
        'title': 'Body Scan',
        'duration': 10,
        'category': 'Entspannung',
        'icon': '🧘',
        'color': 0xFF4A148C,
        'description': 'Achtsame Körperwahrnehmung von Kopf bis Fuß',
        'steps': [
          'Finde eine bequeme Position',
          'Schließe deine Augen',
          'Beginne bei deinem Kopf',
          'Wandere langsam durch deinen Körper',
          'Nimm jede Empfindung wahr',
          'Keine Bewertung, nur Beobachtung',
        ],
      },
      {
        'id': 'breath_meditation',
        'title': 'Atem-Meditation',
        'duration': 5,
        'category': 'Fokus',
        'icon': '🌬️',
        'color': 0xFF1976D2,
        'description': 'Konzentration auf den natürlichen Atemfluss',
        'steps': [
          'Setze dich aufrecht hin',
          'Atme natürlich',
          'Beobachte deinen Atem',
          'Einatmen... Ausatmen...',
          'Kehre sanft zum Atem zurück',
          'Bleibe präsent im Moment',
        ],
      },
      {
        'id': 'chakra_journey',
        'title': 'Chakra-Reise',
        'duration': 15,
        'category': 'Energie',
        'icon': '🌈',
        'color': 0xFF9C27B0,
        'description': 'Reise durch alle 7 Chakren',
        'steps': [
          'Wurzelchakra: Rote Energie',
          'Sakralchakra: Orange Energie',
          'Solarplexus: Gelbe Energie',
          'Herzchakra: Grüne Energie',
          'Halschakra: Blaue Energie',
          'Stirnchakra: Indigo Energie',
          'Kronenchakra: Violette Energie',
        ],
      },
      {
        'id': 'loving_kindness',
        'title': 'Liebende Güte',
        'duration': 10,
        'category': 'Herz',
        'icon': '💖',
        'color': 0xFFE91E63,
        'description': 'Kultiviere Liebe und Mitgefühl',
        'steps': [
          'Möge ich glücklich sein',
          'Möge ich gesund sein',
          'Möge ich in Frieden leben',
          'Sende diese Wünsche an geliebte Menschen',
          'Sende sie an neutrale Menschen',
          'Sende sie an alle Wesen',
        ],
      },
      {
        'id': 'visualization',
        'title': 'Visualisierung',
        'duration': 12,
        'category': 'Manifestation',
        'icon': '✨',
        'color': 0xFFFFB300,
        'description': 'Erschaffe deine Realität durch innere Bilder',
        'steps': [
          'Stelle dir deinen idealen Tag vor',
          'Visualisiere deine Ziele',
          'Fühle die Emotionen',
          'Sehe dich erfolgreich',
          'Glaube an die Möglichkeit',
          'Verankere die Vision',
        ],
      },
      {
        'id': 'mountain_meditation',
        'title': 'Berg-Meditation',
        'duration': 8,
        'category': 'Stabilität',
        'icon': '⛰️',
        'color': 0xFF5D4037,
        'description': 'Finde innere Stabilität wie ein Berg',
        'steps': [
          'Stelle dir einen majestätischen Berg vor',
          'Fühle seine Stabilität',
          'Du BIST dieser Berg',
          'Wetter kommt und geht',
          'Der Berg bleibt stehen',
          'Unerschütterlich und präsent',
        ],
      },
      {
        'id': 'gratitude_meditation',
        'title': 'Dankbarkeit',
        'duration': 7,
        'category': 'Herz',
        'icon': '🙏',
        'color': 0xFF00897B,
        'description': 'Kultiviere ein dankbares Herz',
        'steps': [
          'Was kannst du heute sehen?',
          'Wofür bist du dankbar?',
          'Spüre die Dankbarkeit',
          'Lass sie dein Herz füllen',
          'Danke für die kleinen Dinge',
          'Danke für dein Leben',
        ],
      },
      {
        'id': 'walking_meditation',
        'title': 'Geh-Meditation',
        'duration': 10,
        'category': 'Bewegung',
        'icon': '🚶',
        'color': 0xFF43A047,
        'description': 'Achtsames Gehen in der Natur',
        'steps': [
          'Gehe langsam und bewusst',
          'Spüre jeden Schritt',
          'Fühle den Boden unter dir',
          'Nimm deine Umgebung wahr',
          'Bleibe im Moment',
          'Jeder Schritt eine Meditation',
        ],
      },
      {
        'id': 'sound_meditation',
        'title': 'Klang-Meditation',
        'duration': 12,
        'category': 'Sinne',
        'icon': '🔔',
        'color': 0xFFD32F2F,
        'description': 'Tauche ein in heilende Klänge',
        'steps': [
          'Höre aufmerksam',
          'Folge dem Klang',
          'Spüre die Vibrationen',
          'Lass dich tragen',
          'Verschmelze mit dem Klang',
          'Kehre gestärkt zurück',
        ],
      },
      {
        'id': 'sleep_meditation',
        'title': 'Einschlaf-Meditation',
        'duration': 20,
        'category': 'Schlaf',
        'icon': '🌙',
        'color': 0xFF283593,
        'description': 'Sanfter Übergang in den Schlaf',
        'steps': [
          'Lege dich bequem hin',
          'Entspanne jeden Muskel',
          'Atme tief und langsam',
          'Lass alle Gedanken ziehen',
          'Sinke tiefer und tiefer',
          'Gleite in den Schlaf',
        ],
      },
    ];
  }

  List<String> _getCategories() {
    return [
      'Alle',
      'Entspannung',
      'Fokus',
      'Energie',
      'Herz',
      'Manifestation',
      'Stabilität',
      'Bewegung',
      'Sinne',
      'Schlaf'
    ];
  }

  List<Map<String, dynamic>> _getFilteredSessions() {
    final sessions = _getMeditationSessions();
    if (_selectedCategory == 'Alle') return sessions;
    return sessions.where((s) => s['category'] == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF050310),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '🧘 Geführte Meditationen',
        actions: [
          IconButton(
            tooltip: 'Favorit entfernen',
            icon: const Icon(Icons.favorite),
            onPressed: () {
              // Show favorites
            },
          ),
        ],
      ),
      body: Container(
        decoration: const WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4527A0), Color(0xFF000000)],
          ),
        ),
        child: Column(
          children: [
            // Category Filter
            _buildCategoryFilter(),

            // Sessions List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: _getFilteredSessions()
                    .map((session) => _buildSessionCard(session))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _getCategories().length,
        itemBuilder: (context, index) {
          final category = _getCategories()[index];
          final isSelected = _selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = category;
                });
              },
              selectedColor: const Color(0xFF6A1B9A),
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSessionCard(Map<String, dynamic> session) {
    final isFavorite = _favorites.contains(session['id']);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.transparent,
      child: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [
              Color(session['color']).withValues(alpha: 0.3),
              const Color(0xFF1E1E1E),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Color(session['color']).withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Container(
            width: 60,
            height: 60,
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Color(session['color']),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: WBEmojiIcon(session['icon'], size: 32),
            ),
          ),
          title: Text(
            session['title'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                session['description'],
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.timer, color: Colors.white54, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${session['duration']} Min',
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Color(session['color']).withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      session['category'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.white54,
                ),
                onPressed: () {
                  setState(() {
                    if (isFavorite) {
                      _favorites.remove(session['id']);
                    } else {
                      _favorites.add(session['id']);
                    }
                  });
                },
              ),
              const Icon(
                Icons.play_circle_filled,
                color: Colors.white,
                size: 32,
              ),
            ],
          ),
          onTap: () {
            _startSession(session);
          },
        ),
      ),
    );
  }

  void _startSession(Map<String, dynamic> session) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MeditationSessionPlayer(session: session),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎵 MEDITATION SESSION PLAYER
// ═══════════════════════════════════════════════════════════════

class MeditationSessionPlayer extends StatefulWidget {
  final Map<String, dynamic> session;

  const MeditationSessionPlayer({super.key, required this.session});

  @override
  State<MeditationSessionPlayer> createState() =>
      _MeditationSessionPlayerState();
}

class _MeditationSessionPlayerState extends State<MeditationSessionPlayer> {
  final _storageService = StorageService();

  int _currentStep = 0;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.session['duration'] * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    setState(() {
      _isRunning = !_isRunning;
    });

    if (_isRunning) {
      _startTimer();
    } else {
      _timer?.cancel();
    }
  }

  void _startTimer() {
    final totalSteps = (widget.session['steps'] as List).length;
    final secondsPerStep = (_remainingSeconds / totalSteps).floor();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
          _currentStep =
              (widget.session['duration'] * 60 - _remainingSeconds) ~/
                  secondsPerStep;
          if (_currentStep >= totalSteps) _currentStep = totalSteps - 1;
        });
      } else {
        _completeSession();
      }
    });
  }

  Future<void> _completeSession() async {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });

    // Save to stats
    await _storageService.saveMeditationSessionComplete({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'duration': widget.session['duration'] ?? 0,
      'title': widget.session['title'] ?? 'Meditation',
      'timestamp': DateTime.now().toIso8601String(),
    });

    // FIX v5.28.0: mounted-Check nach async gap
    if (!mounted) return;

    // Show completion dialog
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          '🎉 Session Abgeschlossen!',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Du hast die "${widget.session['title']}" Session erfolgreich abgeschlossen.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('FERTIG'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.session['steps'] as List;

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        titleWidget: Text(widget.session['title']),
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(widget.session['color']),
              const Color(0xFF000000),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Timer Circle
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 8,
                  ),
                ),
                child: Center(
                  child: Text(
                    _formatTime(_remainingSeconds),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Current Step
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Schritt ${_currentStep + 1} von ${steps.length}',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Step Text
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  steps[_currentStep],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w300,
                    height: 1.5,
                  ),
                ),
              ),

              const Spacer(),

              // Play/Pause Button
              Padding(
                padding: const EdgeInsets.all(32),
                child: FloatingActionButton.extended(
                  onPressed: _toggleTimer,
                  backgroundColor:
                      _isRunning ? Colors.red : Color(widget.session['color']),
                  icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                  label: Text(_isRunning ? 'PAUSE' : 'START'),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}

// ═══════════════════════════════════════════════════════════
// 5. 🌈 AURA-FARBEN READER SCREEN
// ═══════════════════════════════════════════════════════════
