part of '../new_spirit_tool_screens.dart';

class AstrologyCalculatorScreen extends StatefulWidget {
  const AstrologyCalculatorScreen({super.key});

  @override
  State<AstrologyCalculatorScreen> createState() =>
      _AstrologyCalculatorScreenState();
}

class _AstrologyCalculatorScreenState extends State<AstrologyCalculatorScreen> {
  DateTime _birthDate = DateTime(1990, 1, 1);
  TimeOfDay _birthTime = const TimeOfDay(hour: 12, minute: 0);
  // UNUSED FIELD: String _birthPlace = 'Berlin';

  String? _sunSign;
  String? _moonSign;
  String? _ascendant;

  Map<String, String>? _todayHoroscope;

  @override
  void initState() {
    super.initState();
    // Spirit-Audit-Fix: Erst Profil laden, DANN berechnen. Vorher
    // wurde immer mit 1990-01-01 12:00 gerechnet -- der User sah ein
    // Horoskop das nichts mit ihm zu tun hat.
    _prefillThenCalculate();
  }

  Future<void> _prefillThenCalculate() async {
    final p = (await StorageService().loadEnergieProfile())?.forCalculation;
    if (p != null && mounted) {
      _birthDate = p.birthDate;
      if (p.birthTime != null && p.birthTime!.contains(':')) {
        final parts = p.birthTime!.split(':');
        final h = int.tryParse(parts[0]) ?? 12;
        final m = int.tryParse(parts[1]) ?? 0;
        _birthTime = TimeOfDay(hour: h, minute: m);
      }
    }
    _calculate();
  }

  void _calculate() {
    setState(() {
      _sunSign = _calculateSunSign(_birthDate);
      _moonSign = _calculateMoonSign(_birthDate);
      _ascendant = _calculateAscendant(_birthTime);
      _todayHoroscope = _getTodayHoroscope(_sunSign!);
    });
  }

  String _calculateSunSign(DateTime date) {
    final day = date.day;
    final month = date.month;

    // Zodiac sign date ranges
    if ((month == 3 && day >= 21) || (month == 4 && day <= 19)) {
      return 'Widder ♈';
    }
    if ((month == 4 && day >= 20) || (month == 5 && day <= 20)) {
      return 'Stier ♉';
    }
    if ((month == 5 && day >= 21) || (month == 6 && day <= 20)) {
      return 'Zwillinge ♊';
    }
    if ((month == 6 && day >= 21) || (month == 7 && day <= 22)) {
      return 'Krebs ♋';
    }
    if ((month == 7 && day >= 23) || (month == 8 && day <= 22)) return 'Löwe ♌';
    if ((month == 8 && day >= 23) || (month == 9 && day <= 22)) {
      return 'Jungfrau ♍';
    }
    if ((month == 9 && day >= 23) || (month == 10 && day <= 22)) {
      return 'Waage ♎';
    }
    if ((month == 10 && day >= 23) || (month == 11 && day <= 21)) {
      return 'Skorpion ♏';
    }
    if ((month == 11 && day >= 22) || (month == 12 && day <= 21)) {
      return 'Schütze ♐';
    }
    if ((month == 12 && day >= 22) || (month == 1 && day <= 19)) {
      return 'Steinbock ♑';
    }
    if ((month == 1 && day >= 20) || (month == 2 && day <= 18)) {
      return 'Wassermann ♒';
    }
    return 'Fische ♓';
  }

  String _calculateMoonSign(DateTime date) {
    // Simplified moon sign calculation based on day of year
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    final moonCycle = dayOfYear % 12;

    final signs = [
      'Widder ♈',
      'Stier ♉',
      'Zwillinge ♊',
      'Krebs ♋',
      'Löwe ♌',
      'Jungfrau ♍',
      'Waage ♎',
      'Skorpion ♏',
      'Schütze ♐',
      'Steinbock ♑',
      'Wassermann ♒',
      'Fische ♓'
    ];

    return signs[moonCycle];
  }

  String _calculateAscendant(TimeOfDay time) {
    // Simplified ascendant calculation based on hour
    final hour = time.hour;
    final signs = [
      'Widder ♈',
      'Stier ♉',
      'Zwillinge ♊',
      'Krebs ♋',
      'Löwe ♌',
      'Jungfrau ♍',
      'Waage ♎',
      'Skorpion ♏',
      'Schütze ♐',
      'Steinbock ♑',
      'Wassermann ♒',
      'Fische ♓'
    ];

    return signs[hour % 12];
  }

  Map<String, String> _getTodayHoroscope(String sunSign) {
    // Get current horoscope based on sign
    final horoscopes = {
      'Widder ♈': {
        'today':
            'Heute ist ein großartiger Tag für neue Beginne. Deine Energie ist hoch und du fühlst dich bereit für Herausforderungen.',
        'love':
            'In der Liebe zeigst du Initiative. Single? Geh raus und lerne neue Menschen kennen.',
        'career':
            'Beruflich stehen Türen offen. Nutze deine Führungsqualitäten.',
        'health':
            'Deine Energie ist hoch, aber vergiss nicht, Pausen einzulegen.',
      },
      'Stier ♉': {
        'today':
            'Stabilität und Sicherheit stehen heute im Fokus. Genieße die kleinen Freuden des Lebens.',
        'love': 'Beziehungen vertiefen sich. Zeige deine zuverlässige Seite.',
        'career':
            'Geduld wird belohnt. Bleibe konsequent an deinen Zielen dran.',
        'health': 'Verwöhne deinen Körper mit gesundem Essen und Bewegung.',
      },
      'Zwillinge ♊': {
        'today':
            'Kommunikation steht im Mittelpunkt. Du bist gesprächig und neugierig.',
        'love': 'Interessante Gespräche können zu tiefen Verbindungen führen.',
        'career': 'Deine Vielseitigkeit ist gefragt. Networking bringt Erfolg.',
        'health': 'Geistige Aktivität energetisiert dich. Lerne etwas Neues.',
      },
      'Krebs ♋': {
        'today':
            'Emotionen sind intensiv. Höre auf dein Herz und deine Intuition.',
        'love': 'Tiefe emotionale Verbindungen entstehen. Familie ist wichtig.',
        'career': 'Deine Empathie macht dich zum idealen Teamplayer.',
        'health': 'Selbstfürsorge ist wichtig. Nimm dir Zeit für dich.',
      },
      'Löwe ♌': {
        'today':
            'Du strahlst und ziehst Aufmerksamkeit an. Zeige, was du drauf hast.',
        'love': 'Deine Großzügigkeit macht dich attraktiv. Romance blüht.',
        'career':
            'Führungsqualitäten werden anerkannt. Zeit für große Projekte.',
        'health': 'Deine Vitalität ist hoch. Genieße körperliche Aktivitäten.',
      },
      'Jungfrau ♍': {
        'today':
            'Details und Organisation sind deine Stärke. Perfektioniere deine Arbeit.',
        'love': 'Praktische Liebe zeigt sich in kleinen Gesten der Fürsorge.',
        'career': 'Deine Analysen sind gefragt. Präzision führt zum Erfolg.',
        'health': 'Achte auf deine Gesundheit. Routinen sind hilfreich.',
      },
      'Waage ♎': {
        'today': 'Balance und Harmonie sind wichtig. Finde das Gleichgewicht.',
        'love': 'Beziehungen gedeihen durch Fairness und Kompromisse.',
        'career': 'Diplomatie bringt beruflichen Erfolg. Vermeide Konflikte.',
        'health': 'Ästhetik und Schönheit nähren deine Seele.',
      },
      'Skorpion ♏': {
        'today': 'Intensität und Transformation prägen den Tag. Gehe tief.',
        'love': 'Leidenschaft entflammt. Intimität wird wichtiger.',
        'career': 'Deine Forscherfähigkeiten führen zu Durchbrüchen.',
        'health': 'Emotionale Heilung ist möglich. Sei ehrlich zu dir.',
      },
      'Schütze ♐': {
        'today': 'Abenteuer ruft! Erweitere deinen Horizont und lerne Neues.',
        'love': 'Optimismus zieht positive Menschen an. Hab Spaß!',
        'career': 'Große Ideen und Vision bringen Erfolg. Denke groß.',
        'health': 'Bewegung und Natur geben dir Energie.',
      },
      'Steinbock ♑': {
        'today':
            'Disziplin und Verantwortung zahlen sich aus. Bleibe fokussiert.',
        'love': 'Langfristige Bindungen werden gestärkt. Treue zählt.',
        'career': 'Harte Arbeit wird anerkannt. Karriereziele rücken näher.',
        'health': 'Struktur hilft dir, gesund zu bleiben.',
      },
      'Wassermann ♒': {
        'today':
            'Innovation und Originalität zeichnen dich aus. Sei einzigartig.',
        'love': 'Freundschaft ist die Basis für Liebe. Sei authentisch.',
        'career': 'Deine Ideen sind revolutionär. Teile sie mit anderen.',
        'health': 'Gemeinschaft und soziale Kontakte tun gut.',
      },
      'Fische ♓': {
        'today': 'Intuition und Kreativität fließen. Vertraue deinen Träumen.',
        'love': 'Romantik und Fantasie beflügeln die Liebe.',
        'career': 'Deine Empathie macht dich zum idealen Helfer.',
        'health': 'Spirituelle Praktiken nähren deine Seele.',
      },
    };

    return horoscopes[sunSign] ?? horoscopes['Widder ♈']!;
  }

  Map<String, dynamic> _getSignDetails(String sign) {
    final details = {
      'Widder ♈': {
        'element': 'Feuer 🔥',
        'planet': 'Mars ♂',
        'strengths': 'Mutig, Entschlossen, Selbstbewusst, Enthusiastisch',
        'weaknesses': 'Ungeduldig, Impulsiv, Aggressiv',
        'color': 0xFFE53935,
      },
      'Stier ♉': {
        'element': 'Erde 🌍',
        'planet': 'Venus ♀',
        'strengths': 'Zuverlässig, Geduldig, Praktisch, Loyal',
        'weaknesses': 'Stur, Besitzergreifend, Unflexibel',
        'color': 0xFF43A047,
      },
      'Zwillinge ♊': {
        'element': 'Luft 💨',
        'planet': 'Merkur ☿',
        'strengths': 'Vielseitig, Kommunikativ, Witzig, Intellektuell',
        'weaknesses': 'Nervös, Unbeständig, Unentschlossen',
        'color': 0xFFFFB300,
      },
      'Krebs ♋': {
        'element': 'Wasser 💧',
        'planet': 'Mond ☽',
        'strengths': 'Fürsorglich, Intuitiv, Emotional, Beschützend',
        'weaknesses': 'launisch, Überempfindlich, Klammernd',
        'color': 0xFF8E24AA,
      },
      'Löwe ♌': {
        'element': 'Feuer 🔥',
        'planet': 'Sonne ☉',
        'strengths': 'Großzügig, Loyal, Energetisch, Humorvoll',
        'weaknesses': 'Arrogant, Stur, Eigenwillig, Eitel',
        'color': 0xFFFFB300,
      },
      'Jungfrau ♍': {
        'element': 'Erde 🌍',
        'planet': 'Merkur ☿',
        'strengths': 'Loyal, Analytisch, Freundlich, Arbeitsam',
        'weaknesses': 'Schüchtern, Sorge, Kritisch, Perfektionistisch',
        'color': 0xFF43A047,
      },
      'Waage ♎': {
        'element': 'Luft 💨',
        'planet': 'Venus ♀',
        'strengths': 'Kooperativ, Diplomatisch, Gerecht, Sozial',
        'weaknesses': 'Unentschlossen, Vermeidet Konflikte, Selbstmitleid',
        'color': 0xFFE91E63,
      },
      'Skorpion ♏': {
        'element': 'Wasser 💧',
        'planet': 'Pluto/Mars ♇♂',
        'strengths': 'Leidenschaftlich, Hartnäckig, Mutig, Loyal',
        'weaknesses': 'Eifersüchtig, Misstrauisch, Manipulativ',
        'color': 0xFF6A1B9A,
      },
      'Schütze ♐': {
        'element': 'Feuer 🔥',
        'planet': 'Jupiter ♃',
        'strengths': 'Großzügig, Idealistisch, Humorvoll',
        'weaknesses': 'Verspricht zu viel, Sehr ungeduldig, Taktlos',
        'color': 0xFFEF6C00,
      },
      'Steinbock ♑': {
        'element': 'Erde 🌍',
        'planet': 'Saturn ♄',
        'strengths': 'Verantwortlich, Diszipliniert, Selbstkontrolliert',
        'weaknesses': 'Unversöhnlich, Herablassend, Pessimistisch',
        'color': 0xFF5D4037,
      },
      'Wassermann ♒': {
        'element': 'Luft 💨',
        'planet': 'Uranus/Saturn ♅♄',
        'strengths': 'Progressiv, Original, Unabhängig, Humanitär',
        'weaknesses': 'Distanziert, Temperamentvoll, Unflexibel',
        'color': 0xFF1976D2,
      },
      'Fische ♓': {
        'element': 'Wasser 💧',
        'planet': 'Neptun/Jupiter ♆♃',
        'strengths': 'Mitfühlend, Künstlerisch, Intuitiv, Sanft',
        'weaknesses': 'Ängstlich, Überempfindlich, Traurig, Opferrolle',
        'color': 0xFF00897B,
      },
    };

    return details[sign] ?? details['Widder ♈']!;
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '♈ Astrologie-Rechner',
      ),
      body: Container(
        decoration: const WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1976D2), Color(0xFF000000)],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Input Card
            _buildInputCard(),

            const SizedBox(height: 20),

            // Results
            if (_sunSign != null) ...[
              _buildSignCard('Sternzeichen (Sonne)', _sunSign!),
              const SizedBox(height: 16),
              _buildSignCard('Mondzeichen', _moonSign!),
              const SizedBox(height: 16),
              _buildSignCard('Aszendent', _ascendant!),
              const SizedBox(height: 20),
              _buildHoroscopeCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1976D2).withValues(alpha: 0.3),
              const Color(0xFF1E1E1E),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF1976D2).withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Geburtsdaten',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Date Picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today, color: Colors.white70),
              title: const Text(
                'Geburtsdatum',
                style: TextStyle(color: Colors.white70),
              ),
              subtitle: Text(
                '${_birthDate.day}.${_birthDate.month}.${_birthDate.year}',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _birthDate,
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _birthDate = date;
                  });
                  _calculate();
                }
              },
            ),

            const Divider(color: Colors.white24),

            // Time Picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.access_time, color: Colors.white70),
              title: const Text(
                'Geburtszeit',
                style: TextStyle(color: Colors.white70),
              ),
              subtitle: Text(
                '${_birthTime.hour.toString().padLeft(2, '0')}:${_birthTime.minute.toString().padLeft(2, '0')} Uhr',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _birthTime,
                );
                if (time != null) {
                  setState(() {
                    _birthTime = time;
                  });
                  _calculate();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignCard(String title, String sign) {
    final details = _getSignDetails(sign);

    return Card(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [
              Color(details['color']).withValues(alpha: 0.3),
              const Color(0xFF1E1E1E),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Color(details['color']).withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              sign,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow('Element', details['element']),
            const SizedBox(height: 8),
            _buildDetailRow('Planet', details['planet']),
            const SizedBox(height: 8),
            _buildDetailRow('Stärken', details['strengths']),
            const SizedBox(height: 8),
            _buildDetailRow('Schwächen', details['weaknesses']),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label:',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHoroscopeCard() {
    if (_todayHoroscope == null) return const SizedBox();

    return Card(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: const LinearGradient(
            colors: [
              Color(0xFF6A1B9A),
              Color(0xFF1E1E1E),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF6A1B9A).withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🔮 Tages-Horoskop',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            _buildHoroscopeSection('💫 Heute', _todayHoroscope!['today']!),
            const SizedBox(height: 16),
            _buildHoroscopeSection('❤️ Liebe', _todayHoroscope!['love']!),
            const SizedBox(height: 16),
            _buildHoroscopeSection('💼 Karriere', _todayHoroscope!['career']!),
            const SizedBox(height: 16),
            _buildHoroscopeSection(
                '🏥 Gesundheit', _todayHoroscope!['health']!),
          ],
        ),
      ),
    );
  }

  Widget _buildHoroscopeSection(String title, String text) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 🎵 FREQUENZ-GENERATOR - HEALING FREQUENCIES
// ═══════════════════════════════════════════════════════════════
