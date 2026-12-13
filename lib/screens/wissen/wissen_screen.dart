// "Frag die Bibliothek": search by meaning across all four worlds and
// answers that only use texts of the app and open sources. Every sentence
// names its passage; without a fitting passage the answer says so honestly.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/app_suche/app_suche_quellen.dart';
import '../../services/unified_knowledge_service.dart';
import '../../services/wissen_service.dart';
import '../../widgets/beleg_staerke.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/wissen/lese_begleiter.dart';
import 'lernkarten_screen.dart';
import 'wissen_ort.dart';

/// Hits inside the app: articles, and everything in the search register
/// (teachings, places, books, Akten, messages, symbols and more).
Future<List<WissenTreffer>> lokaleTreffer(String q, {int anzahl = 5}) async {
  final entries = await UnifiedKnowledgeService().search(q);
  final register = await appSuche.zuFrage(q);
  return [
    for (final f in register)
      WissenTreffer(
        titel: f.$2.titel,
        welt: f.$2.welt,
        ort: WissenOrt(art: 'app', code: f.$1.id, id: f.$2.id),
        auszug: f.$2.untertitel,
      ),
    for (final e in entries.take(anzahl))
      WissenTreffer(
        titel: e.title,
        welt: e.world,
        ort: WissenOrt(art: 'lokal', id: e.id),
        auszug: e.description,
        quelleUrl: e.sourceUrl,
      ),
  ];
}

class WissenScreen extends StatefulWidget {
  const WissenScreen({
    super.key,
    this.welt = '',
    this.frage,
    this.service,
    this.lokal,
  });

  /// World the screen was opened from; the search still covers all worlds.
  final String welt;

  /// Asked right away when given.
  final String? frage;

  /// For tests and pictures.
  final WissenService? service;
  final Future<List<WissenTreffer>> Function(String q)? lokal;

  @override
  State<WissenScreen> createState() => _WissenScreenState();
}

class _WissenScreenState extends State<WissenScreen> {
  final _ctrl = TextEditingController();
  bool _laeuft = false;
  String? _fehler;
  WissenAntwort? _antwort;
  List<WissenTreffer> _treffer = const [];
  List<WissenTreffer> _lokal = const [];
  bool _nurStichwort = false;
  int _faellig = 0;

  WissenService get _svc => widget.service ?? WissenService.instance;

  @override
  void initState() {
    super.initState();
    _zaehleKarten();
    final f = widget.frage?.trim() ?? '';
    if (f.isNotEmpty) {
      _ctrl.text = f;
      WidgetsBinding.instance.addPostFrameCallback((_) => _los(fragen: true));
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _zaehleKarten() async {
    final n = (await Lernkarten.faellige()).length;
    if (mounted) setState(() => _faellig = n);
  }

  Future<void> _los({required bool fragen}) async {
    final q = _ctrl.text.trim();
    if (q.length < 2) {
      setState(() => _fehler = 'Bitte mindestens zwei Buchstaben eingeben.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _laeuft = true;
      _fehler = null;
      _antwort = null;
    });
    final lokal = (widget.lokal ?? (String x) => lokaleTreffer(x))(q)
        .catchError((Object _) => const <WissenTreffer>[]);
    try {
      final suche = await _svc.suche(q);
      WissenAntwort? antwort;
      if (fragen)
        antwort =
            await _svc.frage(q, welt: widget.welt.isEmpty ? null : widget.welt);
      final l = await lokal;
      if (!mounted) return;
      setState(() {
        _treffer = suche.treffer;
        _nurStichwort = !suche.nachBedeutung;
        _antwort = antwort;
        _lokal = l;
        _laeuft = false;
      });
    } catch (e) {
      final l = await lokal;
      if (!mounted) return;
      setState(() {
        _lokal = l;
        _laeuft = false;
        _fehler = e is WissenFehler
            ? e.text
            : 'Das hat gerade nicht geklappt. Bitte versuche es noch einmal.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const quiet = TextStyle(color: Colors.white60, fontSize: 14, height: 1.4);
    const head = TextStyle(
        color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600);
    final a = _antwort;
    return WBSubPage(
      world: weltAus(widget.welt),
      title: 'Frag die Bibliothek',
      children: [
        const Text(
          'Die Antwort stammt nur aus Texten der App und offenen Quellen. '
          'Jeder Satz zeigt, wo er steht.',
          style: quiet,
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _ctrl,
          minLines: 1,
          maxLines: 3,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _los(fragen: true),
          style: const TextStyle(color: Colors.white, fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Zum Beispiel: Was verbindet Hermetik und Alchemie?',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: const Color(0xFF15161A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _laeuft ? null : () => _los(fragen: true),
                icon: const Icon(Icons.forum_outlined),
                label: const Text('Fragen'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _laeuft ? null : () => _los(fragen: false),
                icon: const Icon(Icons.search_rounded),
                label: const Text('Nur suchen'),
              ),
            ),
          ],
        ),
        if (_faellig > 0) ...[
          const SizedBox(height: 8),
          WBLinkRow(
            accent: kWissenGold,
            link: WBTodayLink(
              icon: Icons.quiz_outlined,
              label: 'Wiederholen',
              sub: _faellig == 1
                  ? 'Eine Frage wartet auf dich.'
                  : '$_faellig Fragen warten auf dich.',
              onTap: () async {
                await Navigator.of(context).push<void>(MaterialPageRoute(
                    builder: (_) => const LernkartenScreen()));
                _zaehleKarten();
              },
            ),
          ),
        ],
        if (_laeuft)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_fehler != null)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Text(_fehler!,
                style: const TextStyle(color: Colors.white, fontSize: 16)),
          ),
        if (a != null) ...[
          const SizedBox(height: 22),
          const Text('Antwort', style: head),
          const SizedBox(height: 8),
          if (a.nichts)
            const Text(
              'Dazu steht in der Bibliothek nichts. Deine Frage ist vermerkt, '
              'damit die Lücke gefüllt werden kann.',
              style: TextStyle(color: Colors.white, fontSize: 16, height: 1.45),
            )
          else ...[
            for (final s in a.saetze)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('${s.text} ',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16, height: 1.45)),
                    for (final n in s.quellen)
                      if (n >= 1 && n <= a.fundstellen.length)
                        InkWell(
                          onTap: () {
                            final t = a.fundstellen[n - 1];
                            oeffneWissenOrt(context, t.ort,
                                titel: t.titel, welt: t.welt);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 6),
                            child: Text('[$n]',
                                style: const TextStyle(
                                    color: kWissenGold,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                  ],
                ),
              ),
            if (a.beleg != null) ...[
              const SizedBox(height: 6),
              BelegStaerke(info: a.beleg!),
            ],
            const SizedBox(height: 4),
            const Text('Zusammengefasst von der KI.', style: quiet),
            const SizedBox(height: 16),
            const Text('Fundstellen', style: head),
            for (var i = 0; i < a.fundstellen.length; i++) ...[
              const Divider(height: 1, color: Color(0x14FFFFFF)),
              WissenTrefferZeile(treffer: a.fundstellen[i], nummer: i + 1),
            ],
          ],
        ],
        if (!_laeuft && (_treffer.isNotEmpty || _lokal.isNotEmpty)) ...[
          const SizedBox(height: 24),
          Text(_nurStichwort ? 'Treffer nach Stichwort' : 'Passende Stellen',
              style: head),
          const SizedBox(height: 2),
          const Text('Aus allen vier Welten.', style: quiet),
          for (final t in _treffer) ...[
            const Divider(height: 1, color: Color(0x14FFFFFF)),
            WissenTrefferZeile(treffer: t),
          ],
          for (final t in _lokal) ...[
            const Divider(height: 1, color: Color(0x14FFFFFF)),
            WissenTrefferZeile(treffer: t),
          ],
        ],
        if (!_laeuft &&
            _antwort == null &&
            _fehler == null &&
            _treffer.isEmpty &&
            _lokal.isEmpty &&
            _ctrl.text.trim().isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 18),
            child: Text('Dazu steht in der Bibliothek nichts.', style: quiet),
          ),
      ],
    );
  }
}
