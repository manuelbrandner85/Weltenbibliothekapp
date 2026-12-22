part of '../new_spirit_tool_screens.dart';

class MantraLibraryScreen extends StatefulWidget {
  const MantraLibraryScreen({super.key});

  @override
  State<MantraLibraryScreen> createState() => _MantraLibraryScreenState();
}

class _MantraLibraryScreenState extends State<MantraLibraryScreen> {
  static const _kCounters = 'mantra_zaehler_v1';
  final Map<String, int> _mantraCounters = {};
  late final Future<void> _loaded;

  @override
  void initState() {
    super.initState();
    _loaded = _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kCounters);
      if (raw == null) return;
      (jsonDecode(raw) as Map).forEach((text, n) {
        // Taps from before loading count too.
        _mantraCounters['$text'] =
            (_mantraCounters['$text'] ?? 0) + (n as num).toInt();
      });
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Mantra-Zähler: $e');
    }
  }

  Future<void> _setCounter(String text, int Function(int old) change) async {
    setState(() => _mantraCounters[text] = change(_mantraCounters[text] ?? 0));
    await _loaded;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCounters, jsonEncode(_mantraCounters));
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Mantra-Bibliothek',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE65100), Color(0xFF000000)],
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
                    'Heilige Mantras',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Wiederhole Mantras für spirituelle Transformation',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            const MantraThemePicker(),

            SizedBox(height: 28),
            Text(
              'Alle Mantras',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 12),

            ..._getMantras().map(_buildMantraCard),
          ],
        ),
      ),
    );
  }

  Widget _buildMantraCard(MantraEntry m) {
    // Counters are saved under the text in capitals, as before.
    final text = m.bibliothek;
    final counter = _mantraCounters[text] ?? 0;

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: text.length > 40 ? 17 : 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            m.simpleTranslation,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            m.effects.isEmpty ? m.beginnerExplanation : m.effects.join(', '),
            style: TextStyle(
              fontSize: 14,
              color: Colors.white54,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Zähler: $counter',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 20),
              ElevatedButton(
                onPressed: () => _setCounter(text, (n) => n + 1),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFE65100),
                  shape: CircleBorder(),
                  padding: EdgeInsets.all(20),
                ),
                child: Icon(Icons.add, size: 24),
              ),
            ],
          ),
          if (counter > 0)
            TextButton(
              onPressed: () => _setCounter(text, (_) => 0),
              child: Text('Von vorn zählen',
                  style: TextStyle(color: Colors.white70)),
            ),
          SizedBox(height: 12),
          PractiseMantraButton(m),
        ],
      ),
    );
  }

  /// The library shows the one mantra list of the app.
  List<MantraEntry> _getMantras() => mantraLibrary;
}

// ═══════════════════════════════════════════════════════════
// 10-15: WEITERE SCREENS (Kompakt)
// ═══════════════════════════════════════════════════════════
