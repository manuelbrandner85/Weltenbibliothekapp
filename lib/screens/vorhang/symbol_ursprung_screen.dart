// Vorhang: where a symbol comes from. Its line through times and cultures,
// oldest evidence first, from Wikidata, Wikipedia and Wikimedia Commons.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/welten_wissen_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _gold = Color(0xFFEBBE3A);

/// Symbols to start with; the search takes any other.
const symbolVorschlaege = [
  'Pentagramm',
  'Triskele',
  'Auge der Vorsehung',
  'Ankh',
  'Ouroboros',
  'Hexagramm',
  'Fleur-de-lis',
  'Doppeladler',
  'Hamsa',
];

class SymbolUrsprungScreen extends StatefulWidget {
  const SymbolUrsprungScreen({
    super.key,
    this.symbol,
    this.initial,
    this.service,
  });

  /// Symbol to look up right away.
  final String? symbol;

  /// Result to show without loading (survey pictures, tests).
  final SymbolUrsprung? initial;
  final WeltenWissenService? service;

  @override
  State<SymbolUrsprungScreen> createState() => _SymbolUrsprungScreenState();
}

class _SymbolUrsprungScreenState extends State<SymbolUrsprungScreen> {
  late final WeltenWissenService _svc = widget.service ?? WeltenWissenService();
  final _query = TextEditingController();
  SymbolUrsprung? _result;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _result = widget.initial;
    if (_result != null) _query.text = _result!.name;
    final s = widget.symbol;
    if (_result == null && s != null && s.isNotEmpty) {
      _query.text = s;
      _load(s);
    }
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _load(String q) async {
    final text = q.trim();
    if (text.length < 2) return;
    // Also called while the page is built, so not through the context.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final r = await _svc.symbol(text);
      if (!mounted) return;
      setState(() => _result = r);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Ursprung eines Zeichens',
      children: [
        const Text(
          'Woher kommt ein Zeichen? Hier siehst du, wann und wo es zuerst '
          'auftaucht und wie es durch die Zeiten wandert. Alles aus freien '
          'Quellen, mit Herkunft.',
          style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.45),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _query,
          textInputAction: TextInputAction.search,
          onSubmitted: _load,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Zeichen, zum Beispiel Ankh',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              tooltip: 'Suchen',
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => _load(_query.text),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in symbolVorschlaege)
            ActionChip(
              label: Text(s),
              onPressed: () {
                _query.text = s;
                _load(s);
              },
            ),
        ]),
        if (_busy) const WissenLaden('Ich suche in Wikidata und Wikipedia …'),
        if (_error != null)
          WissenFehler(_error!, onRetry: () => _load(_query.text)),
        if (!_busy && _error == null && r != null) ..._resultParts(r),
      ],
    );
  }

  List<Widget> _resultParts(SymbolUrsprung r) {
    if (!r.gefunden) {
      return [
        const WissenFehler(
            'Dazu habe ich in den freien Quellen nichts gefunden. Versuch '
            'einen anderen Namen, zum Beispiel den deutschen oder den '
            'englischen.'),
      ];
    }
    return [
      WissenTitel(r.name),
      if (r.beschreibung.isNotEmpty)
        Text(r.beschreibung,
            style: const TextStyle(color: _gold, fontSize: 16)),
      if (r.kurz.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(r.kurz,
            style: const TextStyle(
                color: Colors.white70, fontSize: 15, height: 1.5)),
      ],
      if (r.wikipedia != null) QuelleLink('Wikipedia', r.wikipedia!),
      if (r.wikidata != null) QuelleLink('Wikidata', r.wikidata!),
      const WissenTitel('Linie durch die Zeit'),
      if (r.linie.isEmpty)
        const Text('Zu diesem Zeichen nennen die Quellen keine Jahreszahlen.',
            style: TextStyle(color: Colors.white60, fontSize: 15))
      else ...[
        Text(
          'Älteste Spur: ${r.linie.first.label}',
          style: const TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < r.linie.length; i++)
          ZeitPunktZeile(
            label: r.linie[i].label,
            text: r.linie[i].text,
            quelle: r.linie[i].quelle,
            url: r.linie[i].url,
            last: i == r.linie.length - 1,
          ),
      ],
      if (r.bilder.isNotEmpty) ...[
        const WissenTitel('Alte Darstellungen'),
        const Text('Bilder aus Wikimedia Commons, die ältesten zuerst.',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 10),
        SizedBox(
          height: 250,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: r.bilder.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => WissenBildKarte(r.bilder[i]),
          ),
        ),
      ],
    ];
  }
}

/// Picture with year, author and license; opens its Commons page.
class WissenBildKarte extends StatelessWidget {
  const WissenBildKarte(this.bild, {super.key, this.width = 190});
  final WissenBild bild;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: () => oeffneQuelle(context, bild.url),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 150,
                width: width,
                color: const Color(0xFF15161A),
                child: Image.network(
                  bild.bild,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.image_outlined,
                          color: Colors.white38, size: 36)),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              bild.jahr == null
                  ? bild.titel
                  : '${jahrText(bild.jahr!)} · ${bild.titel}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            Text(
              [bild.lizenz, if (bild.urheber.isNotEmpty) bild.urheber]
                  .join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
