part of '../new_spirit_tool_screens.dart';

/// The card of the day, the same one as in "Dein Tag" and on the Spirit page.
class TarotDailyDrawScreen extends StatefulWidget {
  const TarotDailyDrawScreen({super.key});

  @override
  State<TarotDailyDrawScreen> createState() => _TarotDailyDrawScreenState();
}

class _TarotDailyDrawScreenState extends State<TarotDailyDrawScreen>
    with SingleTickerProviderStateMixin {
  late TarotCard? _card = spiritDayCard();
  late final _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    value: _card == null ? 0 : 1,
  );

  /// Counts up when the day is kept, so the history loads again.
  int _kept = 0;

  @override
  void initState() {
    super.initState();
    final card = _card;
    if (card != null) unawaited(_keep(card));
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  /// One rule for all cards of the day: the day goes into the history with
  /// question and note.
  Future<void> _keep(TarotCard card) async {
    try {
      await Tageskarte.ziehe(TageskartenArt.tarot, karte: card.name);
    } catch (_) {
      // The card itself is kept by spiritDayCard.
    }
    if (mounted) setState(() => _kept++);
  }

  Future<void> _draw() async {
    if (_card != null) return;
    final card = await drawSpiritDayCard();
    if (!mounted) return;
    setState(() => _card = card);
    _flip.forward();
    unawaited(_keep(card));
  }

  void _showHistory() {
    final readings = StorageService().getAllTarotReadings();
    showDialog<void>(
      context: context,
      builder: (context) => WBAlertDialog(
        title: const Text('Meine Legungen'),
        content: SizedBox(
          width: double.maxFinite,
          child: readings.isEmpty
              ? const Text('Noch keine Legungen gespeichert')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: readings.length,
                  itemBuilder: (context, i) {
                    final t = readings[i].timestamp;
                    return ListTile(
                      title: Text(readings[i].cardName),
                      subtitle: Text('${t.day}.${t.month}.${t.year}'),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Schließen'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final card = _card;
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Tageskarte',
        actions: [
          IconButton(
            icon: const Icon(Icons.view_list),
            tooltip: 'Meine Legungen',
            onPressed: _showHistory,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GestureDetector(
            onTap: _draw,
            child: AnimatedBuilder(
              animation: _flip,
              builder: (_, __) {
                final open = _flip.value > 0.5 && card != null;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY((open ? _flip.value - 1 : _flip.value) * math.pi),
                  child: Center(
                    child: WBTarotCard(
                      open ? card.fullId : 'back',
                      height: 320,
                      semanticLabel: open ? card.name : 'Verdeckte Karte',
                      fallback: const Center(
                        child: Icon(Icons.auto_awesome,
                            size: 60, color: Color(0xFFBB85FF)),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          const TarotStilSchalter(),
          const SizedBox(height: 12),
          if (card == null) ...[
            const Text(
              'Denk kurz an deinen Tag. Dann zieh deine Karte, sie gilt bis '
              'Mitternacht.',
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _draw,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7316AC),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Karte ziehen', style: TextStyle(fontSize: 16)),
            ),
          ] else ...[
            Text(
              card.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            TarotDeutungKarte(card, mitBild: true),
            const SizedBox(height: 18),
            SpiritForYou(
              source: 'Tageskarte ${card.name}',
              meaning: card.sentence(),
              today: card.step,
              question: card.question,
            ),
          ],
          const SizedBox(height: 20),
          TageskartenVerlauf(art: TageskartenArt.tarot, neu: _kept),
        ],
      ),
    );
  }
}
