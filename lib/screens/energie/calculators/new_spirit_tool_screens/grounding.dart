part of '../new_spirit_tool_screens.dart';

// 11. Erdung-Übungen
// dart2js-Bug-Workaround: Named Records kompilieren nicht zuverlaessig.
class _GroundingRating {
  final int score;
  final String recommendation;
  const _GroundingRating({required this.score, required this.recommendation});
}

class GroundingExercisesScreen extends StatefulWidget {
  const GroundingExercisesScreen({super.key});

  @override
  State<GroundingExercisesScreen> createState() =>
      _GroundingExercisesScreenState();
}

class _GroundingExercisesScreenState extends State<GroundingExercisesScreen> {
  String? _selectedExercise;
  _WeatherSnapshot? _weather;
  bool _weatherLoading = true;

  /// Without a location the weather of Berlin is shown.
  bool _located = false;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    // open-meteo.com — gratis, kein Key. Position via geolocator (mit Fallback).
    try {
      const lat = 52.52; // Berlin Fallback wenn GPS nicht verfügbar
      const lon = 13.41;
      // Versuch GPS — wenn permission fehlt, Fallback nutzen
      double useLat = lat;
      double useLon = lon;
      var located = false;
      try {
        final loc = await DeviceLocationService.instance
            .getCurrent()
            .timeout(const Duration(seconds: 5));
        if (loc != null) {
          useLat = loc.lat;
          useLon = loc.lng;
          located = true;
        }
      } catch (_) {}

      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$useLat&longitude=$useLon'
        '&current=temperature_2m,weather_code,wind_speed_10m,precipitation'
        '&timezone=auto',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final cur = data['current'] as Map<String, dynamic>?;
        if (cur != null && mounted) {
          setState(() {
            _located = located;
            _weather = _WeatherSnapshot(
              tempC: (cur['temperature_2m'] as num?)?.toDouble() ?? 0,
              code: (cur['weather_code'] as num?)?.toInt() ?? 0,
              windKmh: (cur['wind_speed_10m'] as num?)?.toDouble() ?? 0,
              precipMm: (cur['precipitation'] as num?)?.toDouble() ?? 0,
            );
            _weatherLoading = false;
          });
          return;
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _weatherLoading = false);
  }

  final List<Map<String, String>> _exercises = [
    {
      'emoji': '👣',
      'name': 'Barfuß laufen',
      'duration': '10-15 Min',
      'description':
          'Gehe barfuß über Gras, Erde oder Sand. Spüre die Verbindung zur Erde.',
      'benefits':
          'Stärkt Erdverbindung, reduziert Stress, aktiviert Fußreflexzonen',
    },
    {
      'emoji': '🫁',
      'name': '4-7-8 Atemübung',
      'duration': '5 Min',
      'description':
          '4 Sekunden einatmen, 7 Sekunden halten, 8 Sekunden ausatmen.',
      'benefits': 'Beruhigt Nervensystem, reduziert Angst, verbessert Schlaf',
    },
    {
      'emoji': '🌳',
      'name': 'Baum-Meditation',
      'duration': '15 Min',
      'description':
          'Umarme einen Baum oder lehne dich an. Spüre seine Energie.',
      'benefits': 'Tiefe Erdung, Energieausgleich, emotionale Stabilität',
    },
    {
      'emoji': '🧘',
      'name': 'Körper-Scan',
      'duration': '20 Min',
      'description':
          'Scanne deinen Körper von Kopf bis Fuß. Nimm jede Empfindung wahr.',
      'benefits': 'Achtsamkeit, Körperbewusstsein, Stressabbau',
    },
    {
      'emoji': '🍃',
      'name': 'Natur-Atemzug',
      'duration': '10 Min',
      'description':
          'Atme bewusst in der Natur. Rieche Erde, Pflanzen, frische Luft.',
      'benefits': 'Sauerstoffaufnahme, mentale Klarheit, Naturverbindung',
    },
    {
      'emoji': '🪨',
      'name': 'Stein-Meditation',
      'duration': '10 Min',
      'description':
          'Halte einen Stein in der Hand. Spüre sein Gewicht und seine Energie.',
      'benefits': 'Stabilität, Fokus, Erdung durch Mineralien',
    },
    {
      'emoji': '🌊',
      'name': 'Wasser-Erdung',
      'duration': '10-15 Min',
      'description':
          'Stehe mit den Füßen in einem flachen Bach, See oder am Meeresrand. Spüre Temperatur und Bewegung des Wassers.',
      'benefits': 'Wach werden, Körpergefühl, Abstand vom Alltag',
    },
    {
      'emoji': '🖐️',
      'name': '5-4-3-2-1-Übung',
      'duration': '5 Min',
      'description':
          'Nenne 5 Dinge, die du siehst, 4, die du spürst, 3, die du hörst, 2, die du riechst, und 1, das du schmeckst.',
      'benefits': 'Holt dich bei Unruhe und Grübeln zurück in den Moment',
    },
    {
      'emoji': '🌲',
      'name': 'Waldbaden',
      'duration': '60 Min',
      'description':
          'Gehe langsam und ohne Ziel durch einen Wald. Bleibe oft stehen, schaue, lausche und atme. Das Handy bleibt aus.',
      'benefits': 'Ruhe, Stressabbau, Naturverbindung',
    },
    {
      'emoji': '🪴',
      'name': 'Hände in die Erde',
      'duration': '15 Min',
      'description':
          'Topfe eine Pflanze um oder arbeite im Garten, gern ohne Handschuhe. Achte auf Geruch und Gefühl der Erde.',
      'benefits': 'Ruhe durch einfache Arbeit, sichtbares Ergebnis',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Erdung-Übungen',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [Color(0xFF6D4C41), Color(0xFF000000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // Wetter-Smart-Reminder
            _buildWeatherCard(),
            const SizedBox(height: 14),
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
                  Icon(Icons.nature_people, size: 48, color: Colors.white),
                  SizedBox(height: 12),
                  Text(
                    'Übungen zum Erden',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tippe auf eine Übung. Du wählst die Länge, dann führt '
                    'dich die App Schritt für Schritt mit Uhr, Pause und Gong.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            ..._exercises.map((exercise) => _buildExerciseCard(exercise)),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseCard(Map<String, String> exercise) {
    final isSelected = _selectedExercise == exercise['name'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedExercise = exercise['name'];
        });
        _showExerciseDetails(exercise);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: isSelected
              ? Colors.brown.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.brown : Colors.white24,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            WBEmojiIcon(exercise['emoji']!, size: 32),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise['name']!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    exercise['name'] == 'Körper-Scan'
                        ? 'Geführte Körperreise, 10 bis 30 Min'
                        : _dauer(exercise),
                    style: TextStyle(color: Colors.white60),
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

  void _showExerciseDetails(Map<String, String> exercise) {
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: Color(0xFF1E1922),
        title: Row(
          children: [
            WBEmojiIcon(exercise['emoji']!, size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                exercise['name']!,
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
                exercise['name'] == 'Körper-Scan'
                    ? 'Öffnet die geführte Körperreise mit Stimme.'
                    : 'Dauer: ${_dauer(exercise)}, du wählst sie vor dem '
                        'Start. Jeder Schritt hat seine eigene Zeit.',
                style: TextStyle(
                  color: Colors.brown.shade300,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Anleitung:',
                style: TextStyle(
                  color: Colors.brown.shade300,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                exercise['description']!,
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 16),
              Text(
                'Vorteile:',
                style: TextStyle(
                  color: Colors.brown.shade300,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                exercise['benefits']!,
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Schließen',
                style: TextStyle(color: Colors.brown.shade300)),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _startExercise(exercise);
            },
            child: Text('Übung starten'),
          ),
        ],
      ),
    );
  }

  void _startExercise(Map<String, String> exercise) {
    final name = exercise['name']!;
    // The one "Körperreise" of the app, with a voice and a length to choose.
    if (name == 'Körper-Scan') {
      final open = openSpiritTool;
      if (open != null) {
        open(context, 'Audio-Körperscan');
        return;
      }
    }
    final uebung = erdungUebung(name);
    if (uebung == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ErdungUebungScreen(
          uebung: uebung,
          beschreibung: exercise['description']!,
          worte: groundingWords[name],
        ),
      ),
    );
  }

  /// Length on the card: the lengths you can choose.
  String _dauer(Map<String, String> exercise) {
    final u = erdungUebung(exercise['name']!);
    return u == null ? exercise['duration']! : erdungDauerText(u);
  }

  Widget _buildWeatherCard() {
    if (_weatherLoading) {
      return Container(
        height: 70,
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: Colors.white70),
          ),
        ),
      );
    }
    if (_weather == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Row(children: [
          Icon(Icons.location_off, color: Colors.white54, size: 22),
          SizedBox(width: 10),
          Expanded(
              child: Text(
                  'Das Wetter ist gerade nicht abrufbar. Such dir einfach '
                  'eine Übung aus.',
                  style: TextStyle(color: Colors.white70, fontSize: 14))),
        ]),
      );
    }
    final w = _weather!;
    final emoji = _weatherEmoji(w.code);
    final rating = _groundingRating(w);
    final color = rating.score >= 70
        ? const Color(0xFF66BB6A)
        : rating.score >= 40
            ? const Color(0xFFFFB300)
            : const Color(0xFFE53935);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(colors: [
          color.withValues(alpha: 0.4),
          color.withValues(alpha: 0.1)
        ]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(children: [
        WBEmojiIcon(emoji, size: 32),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  '${_located ? '' : 'Wetter in Berlin: '}'
                  '${w.tempC.round()}°C · Wind ${w.windKmh.round()} km/h',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              Text(rating.recommendation,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 14, height: 1.4)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: Colors.black.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
              rating.score >= 70
                  ? 'gut'
                  : rating.score >= 40
                      ? 'geht'
                      : 'drinnen',
              style: TextStyle(
                  color: color, fontSize: 14, fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }

  String _weatherEmoji(int code) {
    // WMO Weather Codes (open-meteo).
    if (code == 0) return '☀️';
    if (code <= 3) return '⛅';
    if (code <= 48) return '🌫️';
    if (code <= 67) return '🌧️';
    if (code <= 77) return '❄️';
    if (code <= 82) return '🌦️';
    if (code <= 86) return '❄️';
    if (code <= 99) return '⛈️';
    return '🌍';
  }

  _GroundingRating _groundingRating(_WeatherSnapshot w) {
    // WMO codes: 51 to 67 and 80 to 82 rain, 71 to 77, 85 and 86 snow.
    final snow = (w.code >= 71 && w.code <= 77) || w.code == 85 || w.code == 86;
    final rain = w.precipMm > 0.5 ||
        (w.code >= 51 && w.code <= 67) ||
        (w.code >= 80 && w.code <= 82);
    // What speaks most against going out comes first.
    if (w.code >= 95) {
      return const _GroundingRating(
          score: 0,
          recommendation:
              'Es gewittert. Bleib drinnen und nimm eine Atemübung.');
    }
    if (w.windKmh > 40) {
      return const _GroundingRating(
          score: 20,
          recommendation:
              'Es ist stürmisch. Bleib drinnen und mach den Körper-Scan.');
    }
    if (snow || w.tempC < 5) {
      return const _GroundingRating(
          score: 30,
          recommendation: 'Es ist zu kalt für nackte Füße. Mach drinnen eine '
              'Übung oder geh warm angezogen spazieren.');
    }
    if (rain) {
      return const _GroundingRating(
          score: 50,
          recommendation: 'Es regnet. Geh mit Regenjacke raus oder nimm '
              'drinnen den Stein in die Hand.');
    }
    if (w.tempC < 12) {
      return const _GroundingRating(
          score: 60,
          recommendation: 'Es ist kühl. Geh höchstens fünf Minuten barfuß und '
              'wärm deine Füße danach auf.');
    }
    if (w.tempC > 30) {
      return const _GroundingRating(
          score: 60,
          recommendation: 'Es ist heiß. Such dir einen Platz im Schatten und '
              'trink genug.');
    }
    return const _GroundingRating(
        score: 100, recommendation: 'Gutes Wetter, um barfuß zu gehen.');
  }
}

class _WeatherSnapshot {
  final double tempC;
  final int code;
  final double windKmh;
  final double precipMm;
  const _WeatherSnapshot({
    required this.tempC,
    required this.code,
    required this.windKmh,
    required this.precipMm,
  });
}

// ═══════════════════════════════════════════════════════════
// 12. 🦋 TRANSFORMATION-TRACKER SCREEN (VOLLSTÄNDIG)
// ═══════════════════════════════════════════════════════════
