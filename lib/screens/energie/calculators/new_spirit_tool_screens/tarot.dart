part of '../new_spirit_tool_screens.dart';

class TarotDailyDrawScreen extends StatefulWidget {
  const TarotDailyDrawScreen({super.key});

  @override
  State<TarotDailyDrawScreen> createState() => _TarotDailyDrawScreenState();
}

class _TarotDailyDrawScreenState extends State<TarotDailyDrawScreen>
    with SingleTickerProviderStateMixin {
  final _storage = StorageService();
  Map<String, dynamic>? _drawnCard;
  late AnimationController _animationController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Tarot-Ziehung',
        actions: [
          IconButton(
            icon: Icon(Icons.view_list),
            tooltip: 'Meine Legungen',
            onPressed: () => _showReadingHistory(),
          ),
        ],
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4A148C), Color(0xFF000000)],
          ),
        ),
        child: _drawnCard == null ? _buildDrawOptions() : _buildCardResult(),
      ),
    );
  }

  Widget _buildDrawOptions() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Wähle deine Legung',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 40),

          // Single Card
          _buildLegungCard(
            'Tageskarte',
            'Eine Karte für heute',
            () => _drawCard(),
          ),
          SizedBox(height: 16),

          // 3-Card Reading
          _buildLegungCard(
            '3-Karten-Legung',
            'Vergangenheit • Gegenwart • Zukunft',
            () => _draw3Cards(),
          ),
        ],
      ),
    );
  }

  Widget _buildLegungCard(String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 300,
        padding: EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF6A1B9A).withValues(alpha: 0.5),
              blurRadius: 20,
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _draw3Cards() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ThreeCardSpreadDialog(),
    );
  }

  void _showReadingHistory() {
    final readings = _storage.getAllTarotReadings();
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        title: Text('Meine Legungen'),
        content: SizedBox(
          width: double.maxFinite,
          child: readings.isEmpty
              ? Text('Noch keine Legungen gespeichert')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: readings.length,
                  itemBuilder: (context, index) {
                    final reading = readings[index];
                    return ListTile(
                      title: Text(reading.cardName),
                      subtitle:
                          Text(reading.timestamp.toString().split('.')[0]),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Schließen'),
          ),
        ],
      ),
    );
  }

  Widget _buildCardResult() {
    return AnimatedBuilder(
      animation: _flipAnimation,
      builder: (context, child) {
        final angle = _flipAnimation.value * math.pi;
        // Only show card when flip animation is complete
        final isFlipped = _flipAnimation.value > 0.5;

        if (!isFlipped) {
          // Show back of card during flip
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle);

          return Transform(
            transform: transform,
            alignment: Alignment.center,
            child: Center(
                child: WBTarotCard('back',
                    height: 320,
                    fallback: Container(
                      height: 280,
                      margin: EdgeInsets.all(20),
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        gradient: LinearGradient(
                          colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Icon(Icons.auto_awesome,
                            size: 80, color: Color(0xFFC79AFF)),
                      ),
                    ))),
          );
        }

        // Show front of card (no transform, normal orientation)
        return ListView(
          padding: EdgeInsets.all(20),
          children: [
            // Karte
            Center(
                child: WBTarotCard(
                    WBTarotCard.idForMajor(_drawnCard!['name'] as String) ??
                        'back',
                    height: 320,
                    semanticLabel: _drawnCard!['name'] as String,
                    fallback: Container(
                      height: 280,
                      decoration: WBBoxDecoration(
                        world: WBWorld.energie,
                        gradient: LinearGradient(
                          colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xFF6A1B9A).withValues(alpha: 0.5),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            WBEmojiIcon(_drawnCard!['symbol'], size: 60),
                            SizedBox(height: 16),
                            Text(
                              _drawnCard!['name'],
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ))),

            SizedBox(height: 24),

            // Bedeutung
            Container(
              padding: EdgeInsets.all(20),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bedeutung',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC79AFF),
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    _drawnCard!['meaning'],
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Zurück zur Auswahl
            ElevatedButton(
              onPressed: () {
                setState(() => _drawnCard = null);
                _animationController.reset();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF6A1B9A),
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: WBSlabShape(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Zurück zur Auswahl',
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Zieht die Tageskarte. Sie gilt bis Mitternacht: Wer am selben Tag noch
  /// einmal zieht, sieht dieselbe Karte.
  void _drawCard() {
    final now = DateTime.now();
    final cards = _getTarotCards();
    Map<String, dynamic>? card;
    for (final r in _storage.getAllTarotReadings()) {
      final t = r.timestamp;
      if (r.spreadType != 'single' ||
          t.year != now.year ||
          t.month != now.month ||
          t.day != now.day) {
        continue;
      }
      for (final c in cards) {
        if (c['name'] == r.cardName) card = c;
      }
    }
    if (card == null) {
      card = cards[math.Random().nextInt(cards.length)];
      _storage.saveTarotReading(TarotReading(
        id: 'day_${now.year}-${now.month}-${now.day}',
        timestamp: now,
        cardName: card['name'] as String,
        cardSymbol: card['symbol'] as String,
        cardMeaning: card['meaning'] as String,
      ));
    }

    setState(() => _drawnCard = card);
    _animationController.forward();
  }

  List<Map<String, dynamic>> _getTarotCards() {
    final deck = _getTarotDeck();
    return [
      for (var i = 0; i < deck.length; i++)
        {
          ...deck[i],
          'meaning': '${deck[i]['meaning']}\n\n'
              '${tarotMajorArcana22[i].meaning}\n\n'
              '${tarotMajorArcana22[i].reflection}',
        },
    ];
  }
}

// ═══════════════════════════════════════════════════════════
// 3. 💎 KRISTALL-DATENBANK SCREEN
// ═══════════════════════════════════════════════════════════
