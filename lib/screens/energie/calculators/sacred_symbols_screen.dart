// Signs from eight traditions: one that fits a theme, with a short exercise,
// and all of them to look up.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../data/symbol_themes.dart';
import '../../../data/symbole/symbol_lexikon.dart' show sucheSymbole;
import '../../vorhang/symbole/symbol_detail_screen.dart';
import '../../vorhang/symbole/symbol_start_screen.dart';
import '../../../services/free_research_tools_service.dart';
import '../../../widgets/spirit_choice.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_tabs.dart';
import '../practice_screen.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../utils/suche.dart';
import 'package:weltenbibliothek/utils/link_helfer.dart';

class SacredSymbolsScreen extends StatefulWidget {
  const SacredSymbolsScreen({super.key});

  @override
  State<SacredSymbolsScreen> createState() => _SacredSymbolsScreenState();
}

class _SacredSymbolsScreenState extends State<SacredSymbolsScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF1B171F);
  static const _accent = Color(0xFF9E38FF);

  String _filterTradition = 'Alle';
  String _searchQuery = '';
  Set<String> _bookmarks = {};

  static const _bookmarkKey = 'sacred_symbols_bookmarks';

  static const List<String> _traditions = [
    'Alle',
    'Favoriten',
    'Ägyptisch',
    'Hindu',
    'Buddhistisch',
    'Christlich',
    'Hebräisch',
    'Nordisch',
    'Keltisch',
    'Maya/Azteken',
  ];

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _bookmarks = (prefs.getStringList(_bookmarkKey) ?? const []).toSet();
    });
  }

  Future<void> _toggleBookmark(String name) async {
    setState(() {
      if (_bookmarks.contains(name)) {
        _bookmarks.remove(name);
      } else {
        _bookmarks.add(name);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_bookmarkKey, _bookmarks.toList());
  }

  static final List<_Symbol> _symbols = [
    // Ägyptisch
    _Symbol('Ankh', '☥', 'Ägyptisch', 'Schlüssel des Lebens, Unsterblichkeit',
        'Ankh'),
    _Symbol('Auge des Horus', '𓂀', 'Ägyptisch',
        'Schutz, königliche Macht, Heilung', 'Horusauge'),
    _Symbol('Skarabäus', '🪲', 'Ägyptisch',
        'Wiedergeburt, Sonnengott Chepre, Schöpfung', 'Skarabäus_(Ägypten)'),
    _Symbol('Djed-Pfeiler', '𓊽', 'Ägyptisch',
        'Stabilität, Rückgrat des Osiris, ewige Beständigkeit', 'Djed-Pfeiler'),

    // Hindu
    _Symbol('Om', 'ॐ', 'Hindu', 'Urklang des Universums, Brahman',
        'Om_(Hinduismus)'),
    _Symbol('Sri Yantra', '🔯', 'Hindu',
        'Yantra der Tripura Sundari, Vereinigung Shiva/Shakti', 'Shri_Yantra'),
    _Symbol('Lotus', '🪷', 'Hindu',
        'Reinheit, spirituelles Erwachen, Chakren-Symbol', 'Lotosblume'),
    _Symbol('Trishula', '🔱', 'Hindu',
        'Shivas Dreizack, Vergangenheit/Gegenwart/Zukunft', 'Trishula'),

    // Buddhistisch
    _Symbol('Dharma-Rad', '☸️', 'Buddhistisch',
        'Dharmachakra, edle achtfache Pfad', 'Dharmachakra'),
    _Symbol('Endloser Knoten', '∞', 'Buddhistisch',
        'Verflechtung von Weisheit und Mitgefühl, Karma', 'Endloser_Knoten'),
    _Symbol('Bodhi-Blatt', '🍃', 'Buddhistisch',
        'Erleuchtung Buddhas unter dem Bodhi-Baum', 'Bodhi-Baum'),

    // Christlich
    _Symbol('Kreuz', '✝️', 'Christlich', 'Opfertod und Auferstehung Jesu',
        'Kreuz_(Christentum)'),
    _Symbol('Ichthys', '🐟', 'Christlich',
        'Frühchristliches Erkennungszeichen, Akrostichon', 'Ichthys'),
    _Symbol('Chi-Rho', '☧', 'Christlich', 'Konstantinisches Christusmonogramm',
        'Christusmonogramm'),
    _Symbol('Alpha & Omega', 'ΑΩ', 'Christlich',
        'Anfang und Ende, göttliche Allumfassendheit', 'Alpha_und_Omega'),

    // Hebräisch
    _Symbol('Davidstern', '✡️', 'Hebräisch',
        'Magen David, Schild Davids, Vereinigung der Gegensätze', 'Davidstern'),
    _Symbol('Menora', '🕎', 'Hebräisch',
        'Siebenarmiger Leuchter, Tempel, göttliches Licht', 'Menora'),
    _Symbol('Baum des Lebens', '🌳', 'Hebräisch',
        'Etz Chaim, Kabbala-Sephiroth-Schema', 'Lebensbaum_(Kabbala)'),
    _Symbol('Hamsa', '🪬', 'Hebräisch',
        'Hand der Miriam, Schutz vor bösem Blick', 'Hamsa'),

    // Nordisch
    _Symbol('Mjölnir', '🔨', 'Nordisch', 'Thors Hammer, Schutz, Heiligung',
        'Mjölnir'),
    _Symbol('Yggdrasil', '🌲', 'Nordisch', 'Weltenbaum, neun Welten der Edda',
        'Yggdrasil'),
    _Symbol('Valknut', '⛤', 'Nordisch', 'Knoten der Erschlagenen, Odin-Symbol',
        'Valknut'),
    _Symbol('Vegvísir', '🧭', 'Nordisch',
        'Isländischer Wegweiser, Orientierung in Stürmen', 'Vegvísir'),

    // Keltisch
    _Symbol(
        'Triskele',
        '☘️',
        'Keltisch',
        'Dreierspirale, Land/Meer/Himmel oder Vergangenheit/Gegenwart/Zukunft',
        'Triskele'),
    _Symbol('Keltisches Kreuz', '🕀', 'Keltisch',
        'Verbindung von Sonnenscheibe und Kreuz', 'Keltisches_Kreuz'),
    _Symbol('Awen', '|/|', 'Keltisch',
        'Drei Strahlen göttlicher Inspiration, Druiden-Symbol', 'Awen'),

    // Maya/Azteken
    _Symbol(
        'Hunab Ku',
        '◯',
        'Maya/Azteken',
        'Einziger Gott, Zentrum der Galaxis (Wiederentdeckung 20. Jh.)',
        'Hunab_Ku'),
    _Symbol('Quetzalcóatl', '🪶', 'Maya/Azteken',
        'Gefiederte Schlange, Wind/Weisheit', 'Quetzalcóatl'),
    _Symbol('Tonatiuh-Scheibe', '🌞', 'Maya/Azteken',
        'Aztekischer Sonnenkalender / Stein der Sonne', 'Stein_der_Sonne'),
  ];

  List<_Symbol> get _filtered {
    Iterable<_Symbol> list = _symbols;
    if (_filterTradition == 'Favoriten') {
      list = list.where((s) => _bookmarks.contains(s.name));
    } else if (_filterTradition != 'Alle') {
      list = list.where((s) => s.tradition == _filterTradition);
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list =
          list.where((s) => sucheTrifft(q, [s.name, s.shortDesc, s.tradition]));
    }
    return list.toList();
  }

  void _openDetails(_Symbol s) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const WBSlabShape(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SymbolDetailSheet(symbol: s, accent: _accent),
    );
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
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _accent.withValues(alpha: 0.9),
        foregroundColor: Colors.black,
        title: const Text('Heilige Symbole',
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: WBTabbedView(
        world: WBWorld.energie,
        labels: const ['Passend für mich', 'Alle Zeichen'],
        pages: [_forMe(), _all()],
      ),
    );
  }

  SymbolTheme? _theme;
  int _turn = 0;

  Widget _forMe() {
    final theme = _theme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        const Text('Was brauchst du gerade?',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        SpiritChoice(
          labels: [for (final t in symbolThemes) t.name],
          selected: theme?.name,
          onSelected: (name) => setState(() {
            _theme = symbolThemes.firstWhere((t) => t.name == name);
            _turn = DateTime.now().day;
          }),
        ),
        if (theme != null) ..._sign(theme),
      ],
    );
  }

  List<Widget> _sign(SymbolTheme theme) {
    final name = theme.signs[_turn % theme.signs.length];
    final s = _symbols.firstWhere((s) => s.name == name);
    final draw = symbolDrawing[name]!;
    const text = TextStyle(color: Colors.white70, fontSize: 16, height: 1.5);
    final forYou = SpiritForYou(
      meaning: '$name steht für ${s.shortDesc}. Für dich heißt das heute: '
          '${theme.sentence}',
      today: theme.step,
      question: theme.question,
      source: 'Heilige Symbole',
    );
    return [
      const SizedBox(height: 16),
      WBPanel(
        world: WBWorld.energie,
        onTap: () => _openDetails(s),
        child: Column(
          children: [
            WBEmojiIcon(s.glyph, size: 96),
            const SizedBox(height: 12),
            Text(name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('So zeichnest du es: $draw', style: text),
          ],
        ),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SpiritPracticeScreen(
              title: name,
              picture: Center(child: WBEmojiIcon(s.glyph, size: 200)),
              steps: [
                const PracticeStep(
                    'Ansehen',
                    'Schau das Zeichen ruhig an. Folge den Linien mit den Augen.',
                    40),
                PracticeStep(
                    'Nachzeichnen',
                    'Zeichne es mit dem Finger in die Luft oder auf Papier. $draw',
                    40),
                PracticeStep(
                    'Atmen',
                    'Schließ die Augen und atme langsam. Denk beim Ausatmen: ${theme.sentence}',
                    40),
              ],
              closing: forYou,
            ),
          ),
        ),
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('2 Minuten mit dem Zeichen'),
      ),
      const SizedBox(height: 12),
      forYou,
      TextButton.icon(
        style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
        onPressed: () => setState(() => _turn++),
        icon: const Icon(Icons.refresh),
        label: const Text('Anderes Zeichen'),
      ),
    ];
  }

  Widget _all() => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Symbol/Tradition suchen…',
                hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6), fontSize: 14),
                prefixIcon: Icon(Icons.search,
                    color: _accent.withValues(alpha: 0.8), size: 20),
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                filled: true,
                fillColor: const Color(0x66000000),
                border: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _accent.withValues(alpha: 0.2)),
                ),
                focusedBorder: WBInsetBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: _accent.withValues(alpha: 0.5)),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (final t in _traditions) ...[
                  _buildFilterChip(t),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.85,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _filtered.length,
              itemBuilder: (_, i) => _buildSymbolCard(_filtered[i]),
            ),
          ),
        ],
      );

  Widget _buildFilterChip(String t) {
    final selected = t == _filterTradition;
    return GestureDetector(
      onTap: () => setState(() => _filterTradition = t),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          color: selected ? _accent : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? _accent : Colors.white.withValues(alpha: 0.15),
          ),
        ),
        child: Text(
          t,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white,
            fontSize: 14,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSymbolCard(_Symbol s) {
    final bookmarked = _bookmarks.contains(s.name);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openDetails(s),
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: _surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _accent.withValues(alpha: 0.25)),
              ),
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  WBEmojiIcon(s.glyph, size: 36),
                  const SizedBox(height: 6),
                  Text(
                    s.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.tradition,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _accent.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _toggleBookmark(s.name),
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 2, 2, 24),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.45),
                      ),
                      child: Icon(
                        bookmarked ? Icons.favorite : Icons.favorite_border,
                        size: 14,
                        color: bookmarked ? _accent : Colors.white60,
                      ),
                    )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Symbol {
  final String name;
  final String glyph;
  final String tradition;
  final String shortDesc;
  final String wikiQuery;
  const _Symbol(
      this.name, this.glyph, this.tradition, this.shortDesc, this.wikiQuery);
}

class _SymbolDetailSheet extends StatefulWidget {
  final _Symbol symbol;
  final Color accent;
  const _SymbolDetailSheet({required this.symbol, required this.accent});

  @override
  State<_SymbolDetailSheet> createState() => _SymbolDetailSheetState();
}

class _SymbolDetailSheetState extends State<_SymbolDetailSheet> {
  /// The same sign in the big Symbol-Lexikon, so nothing stands twice:
  /// there it has origin, meaning and pictures.
  Widget _lexikonLink(BuildContext context, _Symbol s) {
    final treffer = sucheSymbole(s.name);
    final eintrag = treffer.isEmpty ? null : treffer.first;
    return TextButton.icon(
      style: TextButton.styleFrom(
          foregroundColor: widget.accent, minimumSize: const Size(0, 44)),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => eintrag != null
              ? SymbolDetailScreen(symbol: eintrag)
              : SymbolStartScreen(frage: s.name),
        ),
      ),
      icon: const Icon(Icons.menu_book_outlined),
      label: Text(eintrag != null
          ? 'Im Symbol-Lexikon: ${eintrag.name}'
          : 'Im Symbol-Lexikon suchen'),
    );
  }

  WikipediaSummary? _wiki;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final w = await FreeResearchToolsService()
          .getWikipediaSummary(widget.symbol.wikiQuery);
      if (!mounted) return;
      setState(() {
        _wiki = w;
        _loading = false;
        if (w == null) _error = 'Kein Wikipedia-Artikel gefunden.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Wikipedia nicht erreichbar.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.symbol;
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollCtrl) => SingleChildScrollView(
        controller: scrollCtrl,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: WBEmojiIcon(s.glyph, size: 72),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(s.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  )),
            ),
            const SizedBox(height: 6),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: widget.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(s.tradition,
                    style: TextStyle(
                        color: widget.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 20),
            Text(s.shortDesc,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.5,
                    fontStyle: FontStyle.italic)),
            const SizedBox(height: 8),
            _lexikonLink(context, s),
            const SizedBox(height: 12),
            const Text('Wikipedia',
                style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0)),
            const SizedBox(height: 8),
            if (_loading)
              const Center(
                  child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: CircularProgressIndicator(strokeWidth: 2),
              ))
            else if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.white60))
            else if (_wiki != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Text(
                  _wiki!.extract,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(
                      'https://de.wikipedia.org/wiki/${Uri.encodeComponent(s.wikiQuery)}',
                    );
                    if (await kannOeffnen(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    }
                  },
                  icon: Icon(Icons.open_in_new, color: widget.accent),
                  label: Text('Vollständiger Artikel',
                      style: TextStyle(color: widget.accent)),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
