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

    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Kristall-Datenbank',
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
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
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
                  border: WBInsetBorder(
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
              child: crystals.isEmpty
                  ? Center(
                      child: Text(
                        'Kein passender Kristall gefunden.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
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
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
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
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      crystal['chakra'],
                      style: TextStyle(
                        fontSize: 14,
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
                      ? Color(0xFFC79AFF)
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

  /// Namen, unter denen Steine hier angezeigt und in der Sammlung gespeichert
  /// werden, wenn sie in der Bibliothek anders heißen.
  static const _displayNames = {
    'Türkis': 'Türkis',
    'Hämatit': 'Hämatit',
    'Lapis Lazuli': 'Lapislazuli',
    'Aventurin': 'Grüner Aventurin',
    'Achroit (Weißer Turmalin)': 'Achroit (Weißer Turmalin)',
  };

  List<Map<String, dynamic>> _getCrystalDatabase() {
    return [
      for (final c in crystalLibrary)
        // Carneol ist nur eine andere Schreibweise von Karneol.
        if (c.name != 'Carneol')
          {
            'name': _displayNames[c.name] ?? c.name,
            'symbol': c.emoji,
            'chakra': switch (c.chakra) {
              null => 'Alle Chakren',
              'Solarplexus' => 'Solarplexus',
              'Krone' => 'Kronenchakra',
              final chakra => '${chakra}chakra',
            },
            'color': c.displayColor,
            'effect': c.spiritualEffect,
          },
    ];
  }
}

// ═══════════════════════════════════════════════════════════
// 3.5. 🎴 THREE CARD SPREAD DIALOG
// ═══════════════════════════════════════════════════════════
