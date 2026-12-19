// Reading companion inside a complete book (point 43). Opened from the
// "Begleiter" button of the reader: the page in simple words, one word
// explained, key points and learning questions of the chapter, and the page
// into the personal vault. AI parts say that they come from the AI.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../services/mein_wissen/lese_hilfe.dart';
import '../../services/mein_wissen/tresor.dart';
import '../../services/wissen_service.dart';
import '../../widgets/wissen/lese_begleiter.dart'
    show zeigeErklaerung, zeigeKernaussagen;
import 'mw_teile.dart';

/// Text of a chapter for the AI routes (they take at most 20,000 signs; the
/// body limit is 32 KB).
String kapitelFuerKi(List<String> absaetze, {int max = 10000}) {
  final b = StringBuffer();
  for (final a in absaetze) {
    final t = a.trim();
    if (t.isEmpty) continue;
    if (b.length + t.length + 2 > max) break;
    if (b.isNotEmpty) b.write('\n\n');
    b.write(t);
  }
  return b.toString();
}

Future<void> zeigeBuchBegleiter(
  BuildContext context, {
  required Buch buch,
  required String kapitelTitel,
  required List<String> kapitelAbsaetze,
  required String seitenText,
  required int kapitel,
  required int zeichen,
}) =>
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF15161A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, scroll) => BuchBegleiter(
          buch: buch,
          kapitelTitel: kapitelTitel,
          kapitelText: kapitelFuerKi(kapitelAbsaetze),
          seitenText: seitenText,
          kapitel: kapitel,
          zeichen: zeichen,
          scroll: scroll,
        ),
      ),
    );

class BuchBegleiter extends StatefulWidget {
  const BuchBegleiter({
    super.key,
    required this.buch,
    required this.kapitelTitel,
    required this.kapitelText,
    required this.seitenText,
    required this.kapitel,
    required this.zeichen,
    this.scroll,
    this.hilfe,
    this.sofortErklaeren = false,
  });

  final Buch buch;
  final String kapitelTitel;
  final String kapitelText;
  final String seitenText;
  final int kapitel;
  final int zeichen;
  final ScrollController? scroll;
  final LeseHilfe? hilfe;

  /// Asks for the simple explanation right away (preview pictures).
  final bool sofortErklaeren;

  @override
  State<BuchBegleiter> createState() => _BuchBegleiterState();
}

class _BuchBegleiterState extends State<BuchBegleiter> {
  final _wort = TextEditingController();
  StelleErklaert? _erklaert;
  String? _fehler;
  bool _laedt = false;
  bool _fragenLaden = false;
  bool _imTresor = false;

  String get _titel => '${widget.buch.titel}, ${widget.kapitelTitel}';

  @override
  void initState() {
    super.initState();
    if (widget.sofortErklaeren) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _einfach();
      });
    }
  }

  @override
  void dispose() {
    _wort.dispose();
    super.dispose();
  }

  Future<void> _einfach() async {
    setState(() {
      _laedt = true;
      _fehler = null;
    });
    try {
      final e = await (widget.hilfe ?? LeseHilfe.instance)
          .erklaere(widget.seitenText, titel: _titel);
      if (mounted) setState(() => _erklaert = e);
    } on LeseHilfeFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    } finally {
      if (mounted) setState(() => _laedt = false);
    }
  }

  void _wortErklaeren() {
    final w = _wort.text.trim();
    if (w.length < 2) {
      setState(() => _fehler = 'Bitte ein Wort eingeben.');
      return;
    }
    zeigeErklaerung(context,
        begriff: w,
        kontext: stelleFuerKi(widget.seitenText, max: 1200),
        welt: widget.buch.welt);
  }

  Future<void> _lernfragen() async {
    setState(() {
      _fragenLaden = true;
      _fehler = null;
    });
    try {
      final fragen =
          await WissenService.instance.lernfragen(_titel, widget.kapitelText);
      final n = await Lernkarten.hinzufuegen(fragen,
          titel: _titel,
          welt: widget.buch.welt,
          ort: WissenOrt(art: 'buch', id: widget.buch.id));
      if (mounted) {
        mwMeldung(
            context,
            n == 0
                ? 'Diese Fragen hast du schon in deinen Lernkarten.'
                : '$n Lernkarten dazugelegt. Du findest sie unter Lernkarten.');
      }
    } on WissenFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    } finally {
      if (mounted) setState(() => _fragenLaden = false);
    }
  }

  Future<void> _inDenTresor() async {
    await Tresor.lege(
      art: 'stelle',
      text: widget.seitenText,
      titel: _titel,
      welt: widget.buch.welt,
      quelle: 'buch',
      ref: {
        'buch': widget.buch.id,
        'kapitel': widget.kapitel,
        'zeichen': widget.zeichen,
      },
    );
    if (mounted) {
      setState(() => _imTresor = true);
      mwMeldung(context, 'Die Seite liegt jetzt in deinem Wissenstresor.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _erklaert;
    return ListView(
      controller: widget.scroll,
      padding: EdgeInsets.fromLTRB(
          20, 14, 20, 24 + MediaQuery.viewInsetsOf(context).bottom),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        const SizedBox(height: 14),
        const Text('Lesebegleiter',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        PlainText(_titel, style: mwGrau),
        const MwTitel('Diese Seite einfach erklärt'),
        if (e == null)
          Align(
            alignment: Alignment.centerLeft,
            child: MwKnopf('Einfach erklären',
                icon: Icons.lightbulb_outline_rounded,
                busy: _laedt,
                onPressed: _einfach),
          )
        else ...[
          Text(e.einfach, style: mwText),
          const SizedBox(height: 4),
          const Text(
              'Von der KI aus dieser Seite erklärt. Im Zweifel gilt der Text.',
              style: TextStyle(color: Colors.white54, fontSize: 13)),
          if (e.worte.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Schwere Wörter',
                style: TextStyle(color: mwGold, fontSize: 15)),
            for (final w in e.worte)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text.rich(TextSpan(children: [
                  TextSpan(
                      text: '${w.wort}: ',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                  TextSpan(text: w.bedeutung, style: mwGrau),
                ])),
              ),
          ],
        ],
        const MwTitel('Ein Wort erklären',
            unter: 'Mit Herkunft und wo es sonst in der App vorkommt.'),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _wort,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _wortErklaeren(),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: const InputDecoration(
                  labelText: 'Wort aus dem Text',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Erklären',
              onPressed: _wortErklaeren,
              icon: const Icon(Icons.search_rounded, color: mwGold),
            ),
          ],
        ),
        const MwTitel('Dieses Kapitel'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            MwKnopf('Kernaussagen',
                icon: Icons.notes_rounded,
                onPressed: () => zeigeKernaussagen(context,
                    titel: _titel, text: widget.kapitelText)),
            MwKnopf('Lernfragen als Karten',
                icon: Icons.quiz_outlined,
                busy: _fragenLaden,
                onPressed: _lernfragen),
          ],
        ),
        const MwTitel('Behalten'),
        MwKnopf(_imTresor ? 'Liegt im Tresor' : 'Seite in den Wissenstresor',
            icon: _imTresor ? Icons.check_rounded : Icons.lock_outline_rounded,
            onPressed: _imTresor ? null : _inDenTresor),
        if (_fehler != null) ...[
          const SizedBox(height: 12),
          MwHinweis(_fehler!, icon: Icons.error_outline_rounded),
        ],
      ],
    );
  }
}
