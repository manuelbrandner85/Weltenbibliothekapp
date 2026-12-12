part of '../new_spirit_tool_screens.dart';

class CrystalDatabaseScreen extends StatefulWidget {
  const CrystalDatabaseScreen({super.key});

  @override
  State<CrystalDatabaseScreen> createState() => _CrystalDatabaseScreenState();
}

class _CrystalDatabaseScreenState extends State<CrystalDatabaseScreen> {
  Set<String> _mine = {};
  String _searchQuery = '';
  String _filterChakra = 'Alle';

  static const _displayNames = {
    'Lapis Lazuli': 'Lapislazuli',
    'Aventurin': 'Grüner Aventurin',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final mine = await loadMyCrystals();
    if (mounted) setState(() => _mine = {for (final c in mine) c.name});
  }

  Future<void> _toggle(CrystalEntry c) async {
    await setMyCrystal(c, !_mine.contains(c.name));
    await _load();
  }

  String _name(CrystalEntry c) => _displayNames[c.name] ?? c.name;

  String _chakra(CrystalEntry c) => switch (c.chakra) {
        null => 'Alle Chakren',
        'Solarplexus' => 'Solarplexus',
        'Krone' => 'Kronenchakra',
        final chakra => '${chakra}chakra',
      };

  @override
  Widget build(BuildContext context) {
    final query = _searchQuery.toLowerCase();
    final found = [
      for (final c in crystals)
        if (_name(c).toLowerCase().contains(query) &&
            (_filterChakra == 'Alle' || _chakra(c) == _filterChakra))
          c,
    ];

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
              child: found.isEmpty
                  ? Center(
                      child: Text(
                        'Kein passender Kristall gefunden.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: found.length,
                      itemBuilder: (context, index) {
                        return _buildCrystalCard(found[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCrystalCard(CrystalEntry c) {
    final mine = _mine.contains(c.name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: WBPanel(
        world: WBWorld.energie,
        padding: const EdgeInsets.all(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => CrystalRitualScreen(crystal: c)),
        ).then((_) => _load()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                WBEmojiIcon(c.emoji, size: 48, art: c.art),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _name(c),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _chakra(c),
                        style: const TextStyle(
                            fontSize: 14, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: mine ? 'Aus Meine Kristalle nehmen' : 'Habe ich',
                  icon: Icon(
                    mine ? Icons.star : Icons.star_border,
                    color: mine ? const Color(0xFFCB8CFF) : Colors.white54,
                  ),
                  onPressed: () => _toggle(c),
                ),
              ],
            ),
            _part('Wirkung', c.spiritualEffect),
            _part('So nutzt du ihn', c.howToUse),
            _part('Reinigen', c.cleansing),
            _part('Achtung', c.careNote),
          ],
        ),
      ),
    );
  }

  Widget _part(String title, String text) => text.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFCB8CFF),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text,
                style: const TextStyle(
                    fontSize: 14, color: Colors.white, height: 1.5),
              ),
            ],
          ),
        );
}
