// Ursprung: the line of origin of a word, step by step back through the
// languages (Wiktionary), plus what it names and its oldest dated mention
// (Wikidata, Wikipedia).

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/welten_wissen_service.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _text = TextStyle(color: Colors.white70, fontSize: 15, height: 1.45);
const _soft = TextStyle(color: Colors.white54, fontSize: 13, height: 1.4);

const wortVorschlaege = [
  'Ritual',
  'Seele',
  'Magie',
  'Mantra',
  'Karma',
  'Schamane',
  'Opfer',
  'Hexe',
  'Amulett',
  'Yoga',
  'Rune',
  'Atem',
];

class WortlinieScreen extends StatefulWidget {
  const WortlinieScreen({super.key, this.wort, this.initial, this.service});

  final String? wort;

  /// Line to show without loading (pictures, tests).
  final WortLinie? initial;
  final WeltenWissenService? service;

  @override
  State<WortlinieScreen> createState() => _WortlinieScreenState();
}

class _WortlinieScreenState extends State<WortlinieScreen> {
  late final WeltenWissenService _svc = widget.service ?? WeltenWissenService();
  final _q = TextEditingController();
  WortLinie? _linie;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _linie = widget.initial;
    _q.text = widget.wort ?? widget.initial?.wort ?? '';
    if (_linie == null && (widget.wort ?? '').isNotEmpty) _open(widget.wort!);
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _open(String w) async {
    final word = w.trim();
    if (word.length < 2) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _q.text = word;
    });
    try {
      final l = await _svc.wortLinie(word);
      if (mounted) setState(() => _linie = l);
    } on WissenNetError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.wb.palette(WBWorld.ursprung).primary;
    final l = _linie;
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Ursprungs-Linie',
      children: [
        const Text(
          'Woher kommt ein Wort? Schritt für Schritt zurück durch die '
          'Sprachen, mit dem ältesten Beleg, den freie Quellen kennen.',
          style: _text,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _q,
          textInputAction: TextInputAction.search,
          onSubmitted: _open,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Wort eingeben',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              tooltip: 'Suchen',
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => _open(_q.text),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final w in wortVorschlaege)
            ActionChip(label: Text(w), onPressed: () => _open(w)),
        ]),
        if (_busy) const WissenLaden('Ich folge dem Wort zurück …'),
        if (_error != null)
          WissenFehler(_error!, onRetry: () => _open(_q.text)),
        if (!_busy && l != null && !l.gefunden)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
                'Zu „${l.wort}“ fand sich keine Herkunft in den freien '
                'Wörterbüchern. Versuch die Grundform, etwa ohne Endung.',
                style: _text),
          ),
        if (!_busy && l != null && l.gefunden) ...[
          if ((l.wasIstDas ?? '').isNotEmpty) ...[
            const SizedBox(height: 14),
            WBPanel(
              world: WBWorld.ursprung,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.wasIstDas!, style: _text),
                  if ((l.wasIstDasUrl ?? '').isNotEmpty)
                    QuelleLink('Wikipedia', l.wasIstDasUrl!),
                ],
              ),
            ),
          ],
          WissenTitel('Der Weg von „${l.wort}“'),
          for (var i = 0; i < l.linie.length; i++)
            _Schritt(
                schritt: l.linie[i],
                accent: accent,
                last: i == l.linie.length - 1),
          if (l.aeltester != null) ...[
            const WissenTitel('Ältester Beleg'),
            ZeitPunktZeile(
              label: l.aeltester!.label,
              text: l.aeltester!.text,
              quelle: l.aeltester!.quelle,
              url: l.aeltester!.url,
              accent: accent,
              last: true,
            ),
          ],
          const SizedBox(height: 8),
          const Text(
              'Die Jahreszahl nennt den ältesten gefundenen Text. Ältere '
              'Schritte haben Wörterbücher aus verwandten Sprachen '
              'erschlossen. Die Quelle steht jeweils dabei.',
              style: _soft),
        ],
        const WissenTitel('Wörter in Stein'),
        const Text(
            'Die ältesten Wörter aus dem Norden sind in Runen geritzt. Zwei '
            'Einführungen zu den Runen liegen im Kanal der '
            'Weltenbibliothek.',
            style: _text),
        const QuelleLink('Robert Nedoma: Runenschrift und Runeninschriften',
            'https://t.me/weltenbibliothekpdf/5'),
        const QuelleLink('Ulrike Engelhardt: Runen, eine kurze Vorstellung',
            'https://t.me/weltenbibliothekpdf/6'),
      ],
    );
  }
}

class _Schritt extends StatelessWidget {
  const _Schritt(
      {required this.schritt, required this.accent, required this.last});
  final WortSchritt schritt;
  final Color accent;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final s = schritt;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 6, right: 12),
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${s.sprache}: ${s.wort}',
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
                if (s.bedeutung.isNotEmpty) Text(s.bedeutung, style: _text),
                if (s.erklaerung.isNotEmpty) Text(s.erklaerung, style: _soft),
                if (s.url.isNotEmpty) QuelleLink(s.quelle, s.url),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
