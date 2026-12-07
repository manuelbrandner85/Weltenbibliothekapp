part of '../new_spirit_tool_screens.dart';

class ThreeCardSpreadDialog extends StatefulWidget {
  const ThreeCardSpreadDialog({super.key});

  @override
  State<ThreeCardSpreadDialog> createState() => _ThreeCardSpreadDialogState();
}

class _ThreeCardSpreadDialogState extends State<ThreeCardSpreadDialog> {
  List<Map<String, dynamic>> _drawnCards = [];
  bool _isRevealed = false;

  @override
  void initState() {
    super.initState();
    _drawCards();
  }

  void _drawCards() {
    final allCards = _getTarotDeck();
    allCards.shuffle();
    setState(() {
      _drawnCards = allCards.take(3).toList();
    });
    final now = DateTime.now();
    StorageService().saveTarotReading(TarotReading(
      id: 'spread_${now.millisecondsSinceEpoch}',
      timestamp: now,
      cardName: _drawnCards.map((c) => c['name']).join(' · '),
      cardSymbol: _drawnCards.map((c) => c['symbol']).join(),
      cardMeaning: _drawnCards.map((c) => c['meaning']).join(' / '),
      spreadType: '3-card',
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: const LinearGradient(
            colors: [Color(0xFF4A148C), Color(0xFF000000)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎴 3-Karten-Legung',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),

            // Three Cards Layout
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCard(0, 'Vergangenheit'),
                _buildCard(1, 'Gegenwart'),
                _buildCard(2, 'Zukunft'),
              ],
            ),

            const SizedBox(height: 20),

            // Reveal/Close Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (!_isRevealed)
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isRevealed = true;
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6A1B9A),
                    ),
                    child: const Text('AUFDECKEN'),
                  ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('SCHLIESSEN'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(int index, String position) {
    if (index >= _drawnCards.length) return const SizedBox();

    final card = _drawnCards[index];

    return Column(
      children: [
        Text(
          position,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            if (_isRevealed) {
              _showCardDetails(card);
            }
          },
          child: WBTarotCard(
              (_isRevealed
                      ? WBTarotCard.idForMajor(card['name'] as String)
                      : null) ??
                  'back',
              height: 140,
              semanticLabel:
                  _isRevealed ? card['name'] as String : 'Verdeckte Karte',
              fallback: Container(
                width: 90,
                height: 140,
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  gradient: _isRevealed
                      ? LinearGradient(
                          colors: [
                            card['color'].withValues(alpha: 0.8),
                            card['color'].withValues(alpha: 0.4),
                          ],
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)],
                        ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white54),
                ),
                child: Center(
                  child: _isRevealed
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            WBEmojiIcon(card['symbol'], size: 30),
                            const SizedBox(height: 8),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Text(
                                card['name'],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          '?',
                          style: TextStyle(
                            fontSize: 60,
                            color: Colors.white38,
                          ),
                        ),
                ),
              )),
        ),
      ],
    );
  }

  void _showCardDetails(Map<String, dynamic> card) {
    showDialog(
      context: context,
      builder: (context) => WBAlertDialog(
        title: Text('${card['symbol']} ${card['name']}'),
        content: Text(card['meaning']),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

/// Die 22 Karten der Großen Arkana in Kartenreihenfolge.
List<Map<String, dynamic>> _getTarotDeck() {
  return [
    {
      'name': 'Der Narr',
      'symbol': '🃏',
      'meaning': 'Neue Anfänge, Unschuld, Spontanität',
      'color': const Color(0xFFFFEB3B)
    },
    {
      'name': 'Der Magier',
      'symbol': '🪄',
      'meaning': 'Manifestation, Willenskraft, Geschicklichkeit',
      'color': const Color(0xFFE91E63)
    },
    {
      'name': 'Die Hohepriesterin',
      'symbol': '🌙',
      'meaning': 'Intuition, Mysterien, innere Stimme',
      'color': const Color(0xFF9C27B0)
    },
    {
      'name': 'Die Herrscherin',
      'symbol': '👑',
      'meaning': 'Fruchtbarkeit, Fülle, Natur',
      'color': const Color(0xFF4CAF50)
    },
    {
      'name': 'Der Herrscher',
      'symbol': '⚔️',
      'meaning': 'Autorität, Struktur, Kontrolle',
      'color': const Color(0xFFFF5722)
    },
    {
      'name': 'Der Hierophant',
      'symbol': '📿',
      'meaning': 'Tradition, Spiritualität, Lehre',
      'color': const Color(0xFF3F51B5)
    },
    {
      'name': 'Die Liebenden',
      'symbol': '💕',
      'meaning': 'Liebe, Harmonie, Entscheidungen',
      'color': const Color(0xFFE91E63)
    },
    {
      'name': 'Der Wagen',
      'symbol': '🏇',
      'meaning': 'Willenskraft, Sieg, Entschlossenheit',
      'color': const Color(0xFF2196F3)
    },
    {
      'name': 'Die Kraft',
      'symbol': '🦁',
      'meaning': 'Mut, innere Stärke, Geduld',
      'color': const Color(0xFFFF9800)
    },
    {
      'name': 'Der Eremit',
      'symbol': '🕯️',
      'meaning': 'Innenschau, Weisheit, Einsamkeit',
      'color': const Color(0xFF9E9E9E)
    },
    {
      'name': 'Das Rad',
      'symbol': '☸️',
      'meaning': 'Schicksal, Zyklen, Wendepunkt',
      'color': const Color(0xFF00BCD4)
    },
    {
      'name': 'Die Gerechtigkeit',
      'symbol': '⚖️',
      'meaning': 'Fairness, Wahrheit, Gesetz',
      'color': const Color(0xFF673AB7)
    },
    {
      'name': 'Der Gehängte',
      'symbol': '🙃',
      'meaning': 'Loslassen, neue Perspektive, Opfer',
      'color': const Color(0xFF607D8B)
    },
    {
      'name': 'Der Tod',
      'symbol': '💀',
      'meaning': 'Transformation, Ende, Neuanfang',
      'color': const Color(0xFF212121)
    },
    {
      'name': 'Die Mäßigkeit',
      'symbol': '🍷',
      'meaning': 'Balance, Geduld, Harmonie',
      'color': const Color(0xFF03A9F4)
    },
    {
      'name': 'Der Teufel',
      'symbol': '😈',
      'meaning': 'Versuchung, Bindung, Materialismus',
      'color': const Color(0xFFD32F2F)
    },
    {
      'name': 'Der Turm',
      'symbol': '🗼',
      'meaning': 'Plötzliche Veränderung, Chaos, Befreiung',
      'color': const Color(0xFFFF5722)
    },
    {
      'name': 'Der Stern',
      'symbol': '⭐',
      'meaning': 'Hoffnung, Inspiration, Gelassenheit',
      'color': const Color(0xFF00BCD4)
    },
    {
      'name': 'Der Mond',
      'symbol': '🌙',
      'meaning': 'Illusion, Intuition, Unterbewusstsein',
      'color': const Color(0xFF9C27B0)
    },
    {
      'name': 'Die Sonne',
      'symbol': '☀️',
      'meaning': 'Freude, Erfolg, Vitalität',
      'color': const Color(0xFFFFEB3B)
    },
    {
      'name': 'Das Gericht',
      'symbol': '📯',
      'meaning': 'Wiedergeburt, innerer Ruf, Vergebung',
      'color': const Color(0xFFFF9800)
    },
    {
      'name': 'Die Welt',
      'symbol': '🌍',
      'meaning': 'Vollendung, Erfüllung, Einheit',
      'color': const Color(0xFF4CAF50)
    },
  ];
}

// ═══════════════════════════════════════════════════════════
// 4. 📿 MEDITATION-TIMER SCREEN
// ═══════════════════════════════════════════════════════════

// ═══════════════════════════════════════════════════════════════
// 🧘 GEFÜHRTE MEDITATIONEN - KOMPLETT-SCREEN
// ═══════════════════════════════════════════════════════════════
