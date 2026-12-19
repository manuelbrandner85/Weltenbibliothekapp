// "Zeitreise" (point 46): choose an epoch or a year and see what all four
// worlds of the app hold for that time: the timeline of mankind, the files
// with their time span and the complete books written then. "An diesem Tag"
// from Wikipedia is added when there is internet.

import 'package:url_launcher/url_launcher.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/mein_wissen/mein_wissen.dart';
import '../../services/mein_wissen/weltblick.dart';
import '../../services/mein_wissen/wissens_profil.dart' show kWelten;
import '../../services/mein_wissen/zeitreise.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'mw_teile.dart';

const _monate = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August',
  'September', 'Oktober', 'November', 'Dezember', //
];

/// "19. Dezember" for today.
String heuteText([DateTime? d]) {
  final t = d ?? DateTime.now();
  return '${t.day}. ${_monate[t.month - 1]}';
}

class ZeitreiseScreen extends StatefulWidget {
  const ZeitreiseScreen({super.key, this.tag, this.ohneNetz = false});

  /// "An diesem Tag" given from outside (tests and pictures).
  final List<WikiTag>? tag;

  /// Do not ask Wikipedia (tests).
  final bool ohneNetz;

  @override
  State<ZeitreiseScreen> createState() => _ZeitreiseScreenState();
}

class _ZeitreiseScreenState extends State<ZeitreiseScreen> {
  late final List<Epoche> _epochen = epochen();
  late Epoche _epoche = _epochen[2];
  int? _jahr;
  final _eingabe = TextEditingController();
  bool _vChr = false;
  List<WikiTag>? _tag;
  String? _tagFehler;

  @override
  void initState() {
    super.initState();
    _tag = widget.tag;
    if (_tag == null && !widget.ohneNetz) _ladeTag();
  }

  @override
  void dispose() {
    _eingabe.dispose();
    super.dispose();
  }

  Future<void> _ladeTag() async {
    try {
      final w = await WeltblickService.instance.wikipedia();
      if (mounted) setState(() => _tag = w.tag);
    } on WeltblickFehler catch (e) {
      if (mounted) setState(() => _tagFehler = e.text);
    }
  }

  (int, int) get _spanne {
    final j = _jahr;
    if (j == null) return (_epoche.von, _epoche.bis);
    return (j - 25, j + 25);
  }

  void _springe() {
    final n = int.tryParse(_eingabe.text.trim());
    if (n == null || n < 0 || n > 10000) {
      mwMeldung(
          context, 'Bitte ein Jahr als Zahl eingeben, zum Beispiel 1517.');
      return;
    }
    setState(() => _jahr = _vChr ? -n : n);
  }

  @override
  Widget build(BuildContext context) {
    final (von, bis) = _spanne;
    final funde = zeitFunde(von, bis);
    final tag = [
      for (final t in _tag ?? const <WikiTag>[])
        if (t.jahr >= von && t.jahr <= bis) t,
    ];
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Zeitreise',
      children: [
        const Text(
          'Wähle eine Zeit und sieh, was alle vier Welten dazu haben: '
          'Ereignisse, Akten und Bücher, die damals geschrieben wurden.',
          style: mwGrau,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final e in _epochen)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(e.name),
                    selected: _jahr == null && e == _epoche,
                    onSelected: (_) => setState(() {
                      _epoche = e;
                      _jahr = null;
                    }),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _eingabe,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.go,
                onSubmitted: (_) => _springe(),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Oder ein Jahr',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilterChip(
              label: const Text('v. Chr.'),
              selected: _vChr,
              onSelected: (v) => setState(() => _vChr = v),
            ),
            IconButton(
              tooltip: 'Hinreisen',
              onPressed: _springe,
              icon: const Icon(Icons.travel_explore_rounded, color: mwGold),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          _jahr == null
              ? '${_epoche.name}: ${_epoche.kurz}'
              : 'Rund um ${jahrText(_jahr!)} (25 Jahre davor und danach)',
          style: const TextStyle(
              color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
            funde.isEmpty
                ? 'In dieser Zeit hat die App noch nichts.'
                : '${funde.length} Funde in der App',
            style: mwGrau),
        for (final w in kWelten)
          if (funde.any((f) => f.welt == w)) ...[
            MwTitel(weltTitel(w)),
            for (final f in funde.where((f) => f.welt == w).take(30)) _fund(f),
          ],
        if (tag.isNotEmpty) ...[
          MwTitel('An einem ${heuteText()}',
              unter: 'Aus Wikipedia „An diesem Tag“, für heute.'),
          for (final t in tag.take(12))
            MwKarte(
              onTap: t.url.isEmpty ? null : () => launchUrl(Uri.parse(t.url)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 72,
                    child: Text(jahrText(t.jahr),
                        style: const TextStyle(
                            color: mwGold,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                  ),
                  Expanded(child: PlainText(t.text, style: mwText)),
                ],
              ),
            ),
        ] else if (_tagFehler != null)
          MwHinweis('An diesem Tag: $_tagFehler',
              icon: Icons.cloud_off_rounded),
      ],
    );
  }

  Widget _fund(ZeitFund f) => MwKarte(
        onTap: f.quelle.isEmpty
            ? null
            : () => MeinWissen.oeffne(context, f.quelle, f.id),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              switch (f.art) {
                'Buch' => Icons.menu_book_rounded,
                'Akte' => Icons.folder_open_rounded,
                _ => Icons.hourglass_top,
              },
              color: weltFarbe(f.welt),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlainText(f.titel,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(
                      [f.art, f.wann, if (f.reichtBisHeute) 'wirkt bis heute']
                          .join(' · '),
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 13)),
                  if (f.text.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    PlainText(f.text,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: mwGrau),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}
