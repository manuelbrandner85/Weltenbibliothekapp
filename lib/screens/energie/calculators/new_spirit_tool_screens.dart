/// 15 Neue Spirit-Tool Screens - Vollständig implementiert
/// Weltenbibliothek v61 - mit Meditation-Stats + Moon Journal
library;

import 'package:weltenbibliothek/services/moon_calculator.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:async';
import '../../../data/crystal_library.dart' show crystalLibrary;
import '../../../data/tarot_minor_arcana.dart' show TarotCard;
import '../../../services/spirit_day.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../services/device_location_service.dart';
import 'package:weltenbibliothek/services/storage_service.dart';
import 'package:weltenbibliothek/models/app_data.dart';
import 'package:weltenbibliothek/screens/energie/moon_journal_screen.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/wb/wb_tarot_card.dart';

part 'new_spirit_tool_screens/tarot.dart';
part 'new_spirit_tool_screens/crystals.dart';
part 'new_spirit_tool_screens/meditations.dart';
part 'new_spirit_tool_screens/aura.dart';
part 'new_spirit_tool_screens/dna_activation.dart';
part 'new_spirit_tool_screens/frequency_legacy.dart';
part 'new_spirit_tool_screens/akasha.dart';
part 'new_spirit_tool_screens/mantras.dart';
part 'new_spirit_tool_screens/sacred_geometry.dart';
part 'new_spirit_tool_screens/grounding.dart';
part 'new_spirit_tool_screens/transformation.dart';
part 'new_spirit_tool_screens/light_language.dart';
part 'new_spirit_tool_screens/yoga.dart';
part 'new_spirit_tool_screens/goddess_oracle.dart';
part 'new_spirit_tool_screens/moon_calendar.dart';
part 'new_spirit_tool_screens/astrology.dart';

// ═══════════════════════════════════════════════════════════
// 1. 🌙 MONDPHASEN-TRACKER SCREEN
// ═══════════════════════════════════════════════════════════

class MoonPhaseTrackerScreen extends StatefulWidget {
  const MoonPhaseTrackerScreen({super.key});

  @override
  State<MoonPhaseTrackerScreen> createState() => _MoonPhaseTrackerScreenState();
}

class _MoonPhaseTrackerScreenState extends State<MoonPhaseTrackerScreen> {
  String? _selectedPhase;

  @override
  Widget build(BuildContext context) {
    final moonPhase = _getCurrentMoonPhase();

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Mondphasen',
        actions: [
          // 🆕 "30-Tage Kalender" Button
          IconButton(
            icon: Icon(Icons.calendar_month),
            tooltip: '30-Tage Kalender',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MoonCalendarScreen(),
                ),
              );
            },
          ),
          // 🆕 "Mein Mondtagebuch" Button
          IconButton(
            icon: Icon(Icons.book),
            tooltip: 'Mein Mondtagebuch',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MoonJournalScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A237E), Color(0xFF000000)],
          ),
        ),
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            // Aktuelle Mondphase
            _buildCurrentMoonCard(moonPhase),
            SizedBox(height: 24),

            // Info Card
            Container(
              padding: EdgeInsets.all(16),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Tippe auf eine Mondphase für detaillierte Rituale und Bedeutungen',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ),

            SizedBox(height: 16),

            // 8 Mondphasen
            Text(
              'Die 8 Mondphasen',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),

            ..._getAllMoonPhases().map((phase) => _buildPhaseCard(phase)),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentMoonCard(Map<String, dynamic> phase) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [Color(0xFF283593), Color(0xFF1A237E)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF283593).withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Aktuelle Mondphase',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
          SizedBox(height: 16),

          // Mond-Symbol
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
            ),
            child: Center(
              child: WBEmojiIcon(_getMoonEmoji(phase['phase']), size: 60),
            ),
          ),

          SizedBox(height: 16),

          Text(
            phase['name'],
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          SizedBox(height: 12),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              phase['ritual'],
              style: TextStyle(
                fontSize: 14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseCard(Map<String, dynamic> phase) {
    final isSelected = _selectedPhase == phase['name'];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPhase = phase['name'];
        });
        _showPhaseDetails(phase);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: isSelected
              ? Colors.indigo.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Colors.indigoAccent
                : Colors.white.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.indigo.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: WBEmojiIcon(_getMoonEmoji(phase['phase']), size: 32),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    phase['name'],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    phase['ritual'],
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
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

  void _showPhaseDetails(Map<String, dynamic> phase) {
    // Extended rituals and meanings for each phase
    final Map<int, Map<String, String>> phaseDetails = {
      0: {
        'energy': 'Neue Anfänge, Wünsche festlegen',
        'ritual':
            'Schreibe deine Wünsche auf ein Papier. Visualisiere sie bei Kerzenlicht. Verbrenne das Papier als Symbol der Freigabe an das Universum.',
        'meditation':
            'Fokussiere auf Stille und innere Leere. Was möchtest du in dein Leben ziehen?',
        'element': 'Luft',
      },
      1: {
        'energy': 'Wachstum, Aufbau, Energie sammeln',
        'ritual':
            'Pflanze Samen (real oder metaphorisch). Bewässere deine Träume mit Taten.',
        'meditation': 'Visualisiere wie deine Ziele wachsen und Form annehmen.',
        'element': 'Feuer',
      },
      2: {
        'energy': 'Entscheidungen, Aktion, Herausforderungen meistern',
        'ritual':
            'Treffe eine wichtige Entscheidung. Schreibe Pro/Contra-Liste.',
        'meditation': 'Frage dich: Was braucht jetzt meine Aufmerksamkeit?',
        'element': 'Feuer',
      },
      3: {
        'energy': 'Verfeinern, Anpassen, letzte Schritte vor dem Höhepunkt',
        'ritual':
            'Überprüfe deine Fortschritte. Korrigiere den Kurs wenn nötig.',
        'meditation': 'Sei geduldig. Der Höhepunkt naht.',
        'element': 'Wasser',
      },
      4: {
        'energy': 'Höhepunkt der Kraft, Manifestation, Dankbarkeit',
        'ritual':
            'Lade den Mond in dein Wasser. Trinke es am nächsten Morgen. Feiere deine Erfolge.',
        'meditation':
            'Bade im Mondlicht (real oder visualisiert). Sei dankbar.',
        'element': 'Wasser',
      },
      5: {
        'energy': 'Loslassen beginnt, Dankbarkeit, Reflexion',
        'ritual':
            'Schreibe auf, wof\u00fcr du dankbar bist. Erkenne was vollendet ist.',
        'meditation': 'Was ist bereit losgelassen zu werden?',
        'element': 'Erde',
      },
      6: {
        'energy': 'Loslassen, Heilung, Transformation',
        'ritual':
            'Räuchere deinen Raum. Reinige deine Energie. Lasse Altes ziehen.',
        'meditation': 'Vergebung - dir selbst und anderen.',
        'element': 'Erde',
      },
      7: {
        'energy': 'Ruhe, Vorbereitung, Abschluss des Zyklus',
        'ritual':
            'Nimm ein Reinigungsbad mit Salz. Bereite dich auf Neues vor.',
        'meditation':
            'Was hast du gelernt? Was nimmst du mit in den neuen Zyklus?',
        'element': 'Luft',
      },
    };

    final details = phaseDetails[phase['phase']]!;

    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        backgroundColor: Color(0xFF1E1922),
        title: Row(
          children: [
            WBEmojiIcon(_getMoonEmoji(phase['phase']), size: 32),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                phase['name'],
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
              Row(
                children: [
                  Icon(Icons.wb_twilight, size: 16, color: Colors.indigoAccent),
                  SizedBox(width: 8),
                  Text(
                    'Element: ${details['element']}',
                    style: TextStyle(
                      color: Colors.indigoAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Text(
                'Energie:',
                style: TextStyle(
                  color: Colors.indigoAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                details['energy']!,
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
              SizedBox(height: 16),
              Text(
                'Ritual:',
                style: TextStyle(
                  color: Colors.indigoAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                details['ritual']!,
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
              SizedBox(height: 16),
              Text(
                'Meditation:',
                style: TextStyle(
                  color: Colors.indigoAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                details['meditation']!,
                style: TextStyle(color: Colors.white70, height: 1.5),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                Text('Schließen', style: TextStyle(color: Colors.indigoAccent)),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getCurrentMoonPhase() {
    return _getAllMoonPhases()[moonPhaseIndex(DateTime.now())];
  }

  List<Map<String, dynamic>> _getAllMoonPhases() {
    return [
      {
        'name': 'Neumond',
        'ritual': 'Zeit für Neuanfänge & Manifestation',
        'phase': 0
      },
      {'name': 'Zunehmender Mond', 'ritual': 'Wachstum & Aufbau', 'phase': 1},
      {
        'name': 'Erstes Viertel',
        'ritual': 'Entscheidungen treffen',
        'phase': 2
      },
      {
        'name': 'Zunehmender Dreiviertelmond',
        'ritual': 'Verfeinern & Optimieren',
        'phase': 3
      },
      {'name': 'Vollmond', 'ritual': 'Höhepunkt der Kraft', 'phase': 4},
      {
        'name': 'Abnehmender Dreiviertelmond',
        'ritual': 'Dankbarkeit & Loslassen',
        'phase': 5
      },
      {'name': 'Letztes Viertel', 'ritual': 'Reflexion & Heilung', 'phase': 6},
      {
        'name': 'Abnehmender Mond',
        'ritual': 'Vorbereitung auf Neues',
        'phase': 7
      },
    ];
  }

  String _getMoonEmoji(int phase) {
    const emojis = ['🌑', '🌒', '🌓', '🌔', '🌕', '🌖', '🌗', '🌘'];
    return emojis[phase];
  }
}

// ═══════════════════════════════════════════════════════════
// 2. 🔮 TAROT-TAGESZIEHUNG SCREEN
// ═══════════════════════════════════════════════════════════
