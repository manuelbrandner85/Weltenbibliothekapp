part of '../new_spirit_tool_screens.dart';

class CrystalDatabaseScreen extends StatefulWidget {
  const CrystalDatabaseScreen({super.key});

  @override
  State<CrystalDatabaseScreen> createState() => _CrystalDatabaseScreenState();
}

class _CrystalDatabaseScreenState extends State<CrystalDatabaseScreen> {
  final _storage = StorageService();
  String _searchQuery = '';
  String _filterChakra = 'Alle';

  @override
  void initState() {
    super.initState();
    // Collection loaded via storage methods
  }

  bool _isInCollection(String crystalName) {
    return _storage.isCrystalInCollection(crystalName);
  }

  void _toggleCollection(String crystalName) {
    if (_isInCollection(crystalName)) {
      _storage.removeCrystalFromCollection(crystalName);
    } else {
      // Use proper CrystalCollection constructor
      _storage.addCrystalToCollection(
        CrystalCollection(
          crystalName: crystalName,
          addedDate: DateTime.now(),
        ),
      );
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var crystals = _getCrystalDatabase();

    // Filter by search
    if (_searchQuery.isNotEmpty) {
      crystals = crystals
          .where((c) =>
              c['name'].toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    // Filter by chakra
    if (_filterChakra != 'Alle') {
      crystals = crystals.where((c) => c['chakra'] == _filterChakra).toList();
    }

    return Scaffold(
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '💎 Kristall-Datenbank',
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _filterChakra = value;
              });
            },
            itemBuilder: (context) => [
              'Alle',
              'Wurzelchakra',
              'Sakralchakra',
              'Solarplexus',
              'Herzchakra',
              'Halschakra',
              'Stirnchakra',
              'Kronenchakra'
            ]
                .map((chakra) => PopupMenuItem(
                      value: chakra,
                      child: Text(chakra),
                    ))
                .toList(),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1976D2), Color(0xFF000000)],
          ),
        ),
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: EdgeInsets.all(16),
              child: TextField(
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Kristall suchen...',
                  hintStyle: TextStyle(color: Colors.white38),
                  prefixIcon: Icon(Icons.search, color: Colors.white70),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
            // Filter Info
            if (_filterChakra != 'Alle')
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Chip(
                      label: Text(_filterChakra),
                      onDeleted: () {
                        setState(() {
                          _filterChakra = 'Alle';
                        });
                      },
                    ),
                  ],
                ),
              ),
            // Crystal List
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: crystals.length,
                itemBuilder: (context, index) {
                  final crystal = crystals[index];
                  return _buildCrystalCard(context, crystal);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCrystalCard(BuildContext context, Map<String, dynamic> crystal) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            crystal['color'].withValues(alpha: 0.3),
            crystal['color'].withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: crystal['color'].withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: crystal['color'].withValues(alpha: 0.3),
                ),
                child: Center(
                  child: WBEmojiIcon(crystal['symbol'], size: 30),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      crystal['name'],
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      crystal['chakra'],
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              // Collection Toggle
              IconButton(
                icon: Icon(
                  _isInCollection(crystal['name'])
                      ? Icons.star
                      : Icons.star_border,
                  color: _isInCollection(crystal['name'])
                      ? Colors.amber
                      : Colors.white54,
                ),
                onPressed: () => _toggleCollection(crystal['name']),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            'Wirkung',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: crystal['color'],
            ),
          ),
          SizedBox(height: 8),
          Text(
            crystal['effect'],
            style: TextStyle(
              fontSize: 14,
              color: Colors.white,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getCrystalDatabase() {
    return [
      {
        'name': 'Amethyst',
        'symbol': '💜',
        'chakra': 'Kronenchakra',
        'color': Color(0xFF9C27B0),
        'effect':
            'Spirituelles Wachstum, Intuition, Schutz vor negativen Energien. Beruhigt den Geist.',
      },
      {
        'name': 'Rosenquarz',
        'symbol': '💗',
        'chakra': 'Herzchakra',
        'color': Color(0xFFE91E63),
        'effect':
            'Selbstliebe, Mitgefühl, emotionale Heilung. Öffnet das Herz für Liebe.',
      },
      {
        'name': 'Bergkristall',
        'symbol': '⚪',
        'chakra': 'Alle Chakren',
        'color': Color(0xFFFFFFFF),
        'effect':
            'Klarheit, Reinigung, Verstärkung. Der universelle Heilstein.',
      },
      {
        'name': 'Citrin',
        'symbol': '💛',
        'chakra': 'Solarplexus',
        'color': Color(0xFFFFEB3B),
        'effect':
            'Selbstvertrauen, Fülle, Freude. Zieht Wohlstand und Erfolg an.',
      },
      {
        'name': 'Schwarzer Turmalin',
        'symbol': '⚫',
        'chakra': 'Wurzelchakra',
        'color': Color(0xFF212121),
        'effect': 'Erdung, Schutz, Abschirmung. Wandelt negative Energie um.',
      },
      {
        'name': 'Lapislazuli',
        'symbol': '💙',
        'chakra': 'Stirnchakra',
        'color': Color(0xFF1976D2),
        'effect':
            'Weisheit, Wahrheit, innere Vision. Aktiviert das dritte Auge.',
      },
      {
        'name': 'Türkis',
        'symbol': '🩵',
        'chakra': 'Halschakra',
        'color': Color(0xFF00BCD4),
        'effect': 'Kommunikation, Selbstausdruck, Heilung. Stärkt die Stimme.',
      },
      {
        'name': 'Karneol',
        'symbol': '🧡',
        'chakra': 'Sakralchakra',
        'color': Color(0xFFFF5722),
        'effect':
            'Kreativität, Lebensfreude, Sexualität. Entfacht das innere Feuer.',
      },
      {
        'name': 'Grüner Aventurin',
        'symbol': '💚',
        'chakra': 'Herzchakra',
        'color': Color(0xFF4CAF50),
        'effect': 'Glück, Optimismus, Herzensfrieden. Der Stein der Gewinner.',
      },
      {
        'name': 'Mondstein',
        'symbol': '🤍',
        'chakra': 'Sakralchakra',
        'color': Color(0xFFECEFF1),
        'effect':
            'Weiblichkeit, Intuition, Emotionen. Verbindet mit Mondenergie.',
      },
    ];
  }
}

// ═══════════════════════════════════════════════════════════
// 3.5. 🎴 THREE CARD SPREAD DIALOG
// ═══════════════════════════════════════════════════════════
