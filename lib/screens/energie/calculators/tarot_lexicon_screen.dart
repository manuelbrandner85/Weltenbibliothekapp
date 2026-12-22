// Tarot-Lexikon: alle 78 Karten browsebar mit Filter + Suche.
// Bereich A3 -- Lernmodus + Gamification ueber StreakTrackingService.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:ui';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tarot_minor_arcana.dart';
import '../../../data/tarot_original.dart';
import '../../../data/tarot_sentences.dart';
import '../../../services/spirit_day.dart';
import '../../../services/streak_tracking_service.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/cinematic/wb_ambient_particles.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/cinematic/wb_vignette.dart';
import '../../../widgets/energie/tarot_original.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_tarot_card.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../utils/suche.dart';
import 'tarot_lernmodus.dart';

class TarotLexiconScreen extends StatefulWidget {
  const TarotLexiconScreen({super.key, this.lernen = false});

  /// Opens in the learning mode (Abfrage) instead of the list.
  final bool lernen;

  @override
  State<TarotLexiconScreen> createState() => _TarotLexiconScreenState();
}

class _TarotLexiconScreenState extends State<TarotLexiconScreen> {
  TarotSuit? _filter; // null = alle
  String _search = '';
  final _searchCtrl = TextEditingController();
  final Set<String> _viewed = {};
  late bool _lernen = widget.lernen;

  static const _gold = Color(0xFFBB85FF);
  static const _purple = Color(0xFF8E5AE2);

  @override
  void initState() {
    super.initState();
    StreakTrackingService().trackToolUsage('tarot_lexicon');
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<TarotCard> get _all => [...tarotMajorArcana, ...tarotMinorArcana];

  List<TarotCard> get _filtered {
    var list = _all;
    if (_filter != null) list = list.where((c) => c.suit == _filter).toList();
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list
          .where((c) =>
              sucheTrifft(q, [c.name, c.nameEn, c.deutung.bild, ...c.keywords]))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF070608),
      extendBodyBehindAppBar: true,
      appBar: WBGlassAppBar(
        title: _lernen ? 'Tarot lernen' : 'Tarot-Lexikon',
        world: WBWorld.energie,
        actions: [
          IconButton(
            icon: Icon(
                _lernen ? Icons.menu_book_outlined : Icons.school_outlined,
                color: Colors.white),
            tooltip:
                _lernen ? 'Zurück zum Lexikon' : 'Lernmodus: Karten abfragen',
            onPressed: () => setState(() => _lernen = !_lernen),
          ),
        ],
      ),
      body: Stack(
        children: [
          const IgnorePointer(
            child: WBAmbientParticles(world: WBWorld.energie, count: 30),
          ),
          const WBVignette(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: _lernen
                  ? Column(children: [
                      const SizedBox(height: 8),
                      Expanded(child: TarotLernmodus(karten: _all)),
                    ])
                  : Column(
                      children: [
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => setState(() => _lernen = true),
                            icon: const Icon(Icons.school_outlined, size: 18),
                            label: const Text('Lernmodus: Karten abfragen'),
                          ),
                        ),
                        _buildSearch(),
                        const SizedBox(height: 10),
                        _buildSuiteFilter(),
                        const SizedBox(height: 4),
                        const TarotStilSchalter(),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Row(children: [
                            Text(
                                '${_filtered.length} von ${_all.length} Karten',
                                style: const TextStyle(
                                    color: Colors.white60, fontSize: 14)),
                            const Spacer(),
                            if (_viewed.length >= 5)
                              Text('${_viewed.length} angesehen',
                                  style: TextStyle(
                                      color: _gold.withValues(alpha: 0.85),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                          ]),
                        ),
                        const SizedBox(height: 8),
                        Expanded(child: _buildList()),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchCtrl,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: 'Karte oder Stichwort suchen...',
        hintStyle: const TextStyle(color: Colors.white60, fontSize: 14),
        prefixIcon: const Icon(Icons.search_rounded, color: Colors.white38),
        suffixIcon: _search.isEmpty
            ? null
            : IconButton(
                tooltip: 'Leeren',
                icon: const Icon(Icons.clear_rounded, color: Colors.white60),
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() => _search = '');
                },
              ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        border: WBInsetBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
      ),
      onChanged: (v) => setState(() => _search = v),
    );
  }

  Widget _buildSuiteFilter() {
    final filters = <(TarotSuit?, String)>[
      (null, '🔮 Alle'),
      (TarotSuit.major, '✨ Große Arkana'),
      (TarotSuit.wands, '🔥 Stäbe'),
      (TarotSuit.cups, '💧 Kelche'),
      (TarotSuit.swords, '⚔️ Schwerter'),
      (TarotSuit.pentacles, '🪙 Münzen'),
    ];
    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        itemBuilder: (_, i) {
          final (suit, label) = filters[i];
          final sel = _filter == suit;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _filter = suit),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: sel
                      ? _purple.withValues(alpha: 0.25)
                      : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: sel ? _purple : Colors.transparent, width: 1.4),
                ),
                child: Text(label,
                    style: TextStyle(
                        color: sel ? Colors.white : Colors.white60,
                        fontSize: 14,
                        fontWeight: sel ? FontWeight.w800 : FontWeight.w500)),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildList() {
    final list = _filtered;
    if (list.isEmpty) {
      return const Center(
        child: Text('Keine Treffer.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
      );
    }
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final c = list[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _cardTile(c),
        );
      },
    );
  }

  Widget _cardTile(TarotCard c) {
    return GestureDetector(
      onTap: () => _openDetail(c),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: _suiteColor(c.suit).withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                WBTarotCard(c.fullId,
                    height: 84, fallback: WBEmojiIcon(c.emoji, size: 32)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text('${c.suitDE} · ${c.element}',
                          style: TextStyle(
                              color: _suiteColor(c.suit),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.4)),
                      const SizedBox(height: 6),
                      Text(c.meaning,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              height: 1.4)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    color: Colors.white.withValues(alpha: 0.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _suiteColor(TarotSuit s) => switch (s) {
        TarotSuit.major => _gold,
        TarotSuit.wands => const Color(0xFFFF6B6B),
        TarotSuit.cups => const Color(0xFF4FC3F7),
        TarotSuit.swords => const Color(0xFFB39DDB),
        TarotSuit.pentacles => const Color(0xFF81C784),
      };

  void _openDetail(TarotCard c) {
    if (_viewed.add(c.fullId)) {
      StreakTrackingService().trackToolUsage('tarot_card_viewed');
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CardDetailSheet(card: c, accent: _suiteColor(c.suit)),
    );
  }
}

class _CardDetailSheet extends StatelessWidget {
  final TarotCard card;
  final Color accent;
  const _CardDetailSheet({required this.card, required this.accent});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (_, ctrl) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0B090C).withValues(alpha: 0.96),
              border: Border(
                  top: BorderSide(
                      color: accent.withValues(alpha: 0.4), width: 1.5)),
            ),
            child: ListView(
              controller: ctrl,
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 4,
                    decoration: WBBoxDecoration(
                      world: WBWorld.energie,
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: WBTarotCard(card.fullId,
                      height: 300,
                      semanticLabel: card.name,
                      fallback: WBEmojiIcon(card.emoji, size: 70)),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(card.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                      '${card.suitDE} · ${card.element} · ${card.nameEn}',
                      style: TextStyle(
                          color: accent.withValues(alpha: 0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4)),
                ),
                const SizedBox(height: 24),
                if (card.suit == TarotSuit.major) ...[
                  Text(
                    'Der Orden der Goldenen Morgenröte ordnete dieser Karte '
                    '${_zeichen(card.element)} zu.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                ],
                _section('Aufrecht', card.meaning, accent),
                const SizedBox(height: 12),
                TarotDeutungKarte(card, mitBild: true),
                const SizedBox(height: 12),
                _section(
                    'Umgekehrt',
                    '${card.sentence(reversed: true)}\n${card.reversedMeaning}',
                    Colors.orangeAccent),
                const SizedBox(height: 12),
                _section(
                    'Umgekehrt in Liebe und Arbeit',
                    '${card.deutung.umgekehrt.liebe}\n'
                        '${card.deutung.umgekehrt.arbeit}\n'
                        '${card.deutung.umgekehrt.rat}',
                    Colors.orangeAccent),
                const SizedBox(height: 12),
                SpiritForYou(
                  meaning: card.sentence(),
                  today: card.step,
                  question: card.question,
                  source: 'Tarot-Lexikon',
                  tool: 'Tarot-Orakel',
                  toolLabel: 'Karten legen',
                ),
                if (card.keywords.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Schlüsselwörter',
                      style: TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: card.keywords
                        .map((k) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: WBBoxDecoration(
                                world: WBWorld.energie,
                                color: accent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: accent.withValues(alpha: 0.4)),
                              ),
                              child: Text(k,
                                  style: TextStyle(
                                      color: accent,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700)),
                            ))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _zeichen(String z) => switch (z) {
        'Luft' || 'Wasser' || 'Feuer' => 'das Element $z',
        'Sonne' => 'die Sonne',
        'Mond' => 'den Mond',
        'Merkur' ||
        'Venus' ||
        'Mars' ||
        'Jupiter' ||
        'Saturn' =>
          'den Planeten $z',
        _ => 'das Sternzeichen $z',
      };

  Widget _section(String title, String body, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0)),
          const SizedBox(height: 6),
          Text(body,
              style: const TextStyle(
                  color: Colors.white, fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }
}
