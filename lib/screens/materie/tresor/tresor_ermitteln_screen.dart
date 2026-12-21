// Investigating a file on one's own: clues from its exhibits are turned over
// one by one, questions in between are answered once, at the end the person
// gives a verdict and sees what the sources really say. A passed
// investigation counts for the ranks of the Tresor.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_ermitteln.dart';
import '../../../data/tresor/tresor_interaktiv.dart';
import '../../../data/tresor/tresor_look.dart';
import '../../../data/tresor/tresor_modell.dart';
import '../../../services/tresor_ermittler_service.dart';
import '../../../services/tresor_service.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'tresor_bausteine.dart';
import 'tresor_ermittler_bausteine.dart';
import 'tresor_mappe.dart';
import 'tresor_raum.dart';

class TresorErmittelnScreen extends StatefulWidget {
  const TresorErmittelnScreen(this.akte,
      {super.key,
      this.service,
      this.ermittler,
      this.beweise,
      this.faelle,
      this.alle,
      this.antworten = const [],
      this.urteil});
  final TresorAkte akte;
  final TresorService? service;
  final TresorErmittlerService? ermittler;

  /// Data given from outside, for preview pictures and tests.
  final List<TresorBeweis>? beweise;
  final List<TresorFall>? faelle;
  final List<TresorAkte>? alle;

  /// Answers given at the start, for preview pictures: one per question.
  final List<int> antworten;

  /// Verdict given at the start, for preview pictures.
  final String? urteil;

  @override
  State<TresorErmittelnScreen> createState() => _TresorErmittelnScreenState();
}

class _TresorErmittelnScreenState extends State<TresorErmittelnScreen> {
  TresorErmittlerService get _e =>
      widget.ermittler ?? TresorErmittlerService.instance;
  TresorService get _s => widget.service ?? TresorService.instance;

  TresorErmittlungsLauf? _lauf;
  List<TresorBeweis> _beweise = const [];
  String? _fehler;
  bool _gespeichert = false;
  String? _speicherText;
  final _ende = GlobalKey();

  bool get _vorschau => widget.beweise != null;

  @override
  void initState() {
    super.initState();
    unawaited(_laden());
  }

  Future<void> _laden() async {
    try {
      final beweise = widget.beweise ?? await _e.beweise(widget.akte.id);
      var faelle = widget.faelle;
      if (faelle == null) {
        try {
          faelle = await _e.faelle();
        } on TresorFehler {
          faelle = const [];
        }
      }
      var alle = widget.alle;
      if (alle == null) {
        try {
          alle = await _s.eintraege();
        } on TresorFehler {
          alle = const [];
        }
      }
      final lauf = TresorErmittlungsLauf(tresorErmittlungBauen(
          widget.akte, beweise,
          faelle: faelle, alle: alle));
      _vorspulen(lauf);
      if (!mounted) return;
      setState(() {
        _beweise = beweise;
        _lauf = lauf;
      });
    } on TresorFehler catch (e) {
      if (mounted) setState(() => _fehler = e.text);
    }
  }

  void _vorspulen(TresorErmittlungsLauf lauf) {
    final antworten = [...widget.antworten];
    if (antworten.isEmpty && widget.urteil == null) return;
    var sicher = 0;
    while (!lauf.fertig && sicher++ < 40) {
      final s = lauf.aktuell;
      if (s.istUrteil) {
        if (widget.urteil != null) lauf.urteilen(widget.urteil!);
        break;
      }
      if (s.frage != null) {
        if (antworten.isEmpty) break;
        lauf.antworten(antworten.removeAt(0));
      }
      lauf.weiter();
    }
  }

  void _weiter() => setState(() => _lauf!.weiter());

  void _antwort(int i) => setState(() => _lauf!.antworten(i));

  Future<void> _urteil(String stufe) async {
    final lauf = _lauf!;
    setState(() => lauf.urteilen(stufe));
    unawaited(Future<void>.delayed(const Duration(milliseconds: 120), () {
      final c = _ende.currentContext;
      if (c != null && c.mounted) {
        unawaited(Scrollable.ensureVisible(c,
            duration: const Duration(milliseconds: 400)));
      }
    }));
    if (_vorschau || _gespeichert) return;
    _gespeichert = true;
    if (!lauf.bestanden) {
      setState(() => _speicherText =
          'Diesmal zählt die Ermittlung noch nicht: Weniger als die Hälfte '
              'war richtig. Du kannst sie jederzeit neu beginnen.');
      return;
    }
    try {
      final ok = await _e.ermittelt(lauf);
      if (!mounted) return;
      setState(() => _speicherText = ok
          ? 'Gespeichert. Die Ermittlung zählt für deinen Rang '
              '(2 Punkte) und bringt ${lauf.punkte} App-Punkte.'
          : 'Die Ermittlung ist fertig, wurde aber nicht gezählt. '
              'Vielleicht war sie schon einmal besser.');
    } on TresorFehler catch (e) {
      if (mounted) {
        setState(() {
          _speicherText = e.text;
          _gespeichert = false;
        });
      }
    }
  }

  void _neu() {
    final alt = _lauf;
    if (alt == null) return;
    setState(() {
      _lauf = TresorErmittlungsLauf(alt.ermittlung);
      _gespeichert = false;
      _speicherText = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lauf = _lauf;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Selbst ermitteln',
      grund: tresorGrund,
      children: [
        Text(widget.akte.titel,
            style: verborgenName.copyWith(color: verborgenGold, fontSize: 20)),
        const SizedBox(height: 4),
        const Text(
            'Deck die Spuren aus der Akte nacheinander auf. Zwischendurch '
            'legst du dich fest, jede Antwort zählt nur einmal. Am Ende '
            'urteilst du und siehst, was die Quellen wirklich sagen.',
            style: verborgenSub),
        const SizedBox(height: 14),
        if (_fehler != null)
          TresorHinweis(_fehler!)
        else if (lauf == null)
          tresorLaden
        else
          ..._inhalt(lauf),
      ],
    );
  }

  List<Widget> _inhalt(TresorErmittlungsLauf lauf) {
    final schritte = lauf.ermittlung.schritte;
    final offen = lauf.offen;
    var spurNr = 0;
    var frageNr = 0;
    final teile = <Widget>[];
    for (var i = 0; i < offen.length; i++) {
      final s = offen[i];
      final letzter = i == offen.length - 1;
      if (s.spur != null) {
        spurNr++;
        teile.add(TresorSpurKarte(s.spur!, spurNr, neu: letzter));
      } else if (s.frage != null) {
        frageNr++;
        teile.add(_frage(lauf, i, s.frage!, frageNr));
      } else {
        teile.add(_urteilTeil(lauf));
      }
    }
    return [
      Semantics(
        label: 'Fortschritt der Ermittlung',
        value: '${lauf.schritt + 1} von ${schritte.length}',
        child: LinearProgressIndicator(
          value: (lauf.schritt + 1) / schritte.length,
          minHeight: 6,
          color: verborgenGold,
          backgroundColor: const Color(0x22FFFFFF),
        ),
      ),
      const SizedBox(height: 6),
      Text(
          '${lauf.ermittlung.spuren.length} Spuren · '
          '${lauf.ermittlung.fragen.length} Fragen · ein Urteil',
          style: verborgenSub),
      const SizedBox(height: 14),
      ...teile,
      if (!lauf.aktuell.istUrteil && lauf.aktuell.spur != null)
        Align(
          alignment: Alignment.centerLeft,
          child: TresorGoldKnopf(Icons.search, 'Nächste Spur aufdecken',
              onTap: lauf.kannWeiter ? _weiter : null),
        ),
    ];
  }

  Widget _frage(
      TresorErmittlungsLauf lauf, int index, TresorVerhoer f, int nummer) {
    final gewaehlt = lauf.antwortBei(index);
    final beantwortet = gewaehlt != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: WBPanel(
        world: WBWorld.materie,
        child: SizedBox(
          width: double.infinity,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.help_outline, color: verborgenGold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                    f.vonHand
                        ? 'Frage $nummer · aus einem Fall'
                        : 'Frage $nummer · aus den Beweisstücken',
                    style: verborgenSub),
              ),
            ]),
            const SizedBox(height: 6),
            Text(f.frage,
                style: verborgenName.copyWith(fontSize: 18, height: 1.3)),
            const SizedBox(height: 12),
            for (var a = 0; a < f.antworten.length; a++)
              TresorWahlKnopf(f.antworten[a],
                  gewaehlt: gewaehlt == a,
                  richtig: a == f.richtig,
                  aufgeloest: beantwortet,
                  onTap: () => _antwort(a)),
            if (beantwortet) ...[
              Text(gewaehlt == f.richtig ? 'Richtig.' : 'Daneben.',
                  style: verborgenName.copyWith(
                      color: gewaehlt == f.richtig ? tresorGruen : tresorRot)),
              const SizedBox(height: 4),
              Text(f.erklaerung, style: verborgenText),
              TresorQuellenZeile(f.quelleTitel, f.quelleUrl, aufPapier: false),
              if (index == lauf.schritt)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TresorGoldKnopf(
                      Icons.arrow_forward,
                      lauf.ermittlung.schritte[index + 1].istUrteil
                          ? 'Zum Urteil'
                          : 'Weiter ermitteln',
                      onTap: _weiter),
                ),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _urteilTeil(TresorErmittlungsLauf lauf) {
    final akte = lauf.ermittlung.akte;
    final urteil = lauf.urteil;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const TresorTitel('Dein Urteil', oben: 4),
      const Text('Was zeigen die Spuren? Leg dich fest.', style: verborgenSub),
      const SizedBox(height: 10),
      for (final u in tresorUrteile.entries)
        TresorWahlKnopf(u.value,
            gewaehlt: urteil == u.key,
            richtig: u.key == akte.beleg,
            aufgeloest: urteil != null,
            onTap: () => unawaited(_urteil(u.key))),
      if (urteil != null) KeyedSubtree(key: _ende, child: _vergleich(lauf)),
    ]);
  }

  Widget _vergleich(TresorErmittlungsLauf lauf) {
    final akte = lauf.ermittlung.akte;
    final ampel = tresorAmpel(akte);
    final andere = [
      for (final b in _beweise)
        if (b.stueck.teil == 'andere') b.stueck,
    ];
    final offiziell = [
      for (final b in _beweise)
        if (b.stueck.teil == 'offiziell') b.stueck,
    ];
    final richtig = lauf.richtige;
    final alle = lauf.ermittlung.wertungen;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 8),
      WBPanel(
        world: WBWorld.materie,
        child: SizedBox(
          width: double.infinity,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(lauf.bestanden ? Icons.military_tech : Icons.history,
                  color: verborgenGold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                    lauf.bestanden
                        ? 'Ermittlung abgeschlossen'
                        : 'Noch nicht ganz',
                    style: verborgenName.copyWith(color: verborgenGold)),
              ),
            ]),
            const SizedBox(height: 6),
            Text('$richtig von $alle richtig.', style: verborgenText),
            if (lauf.geloesteFaelle.isNotEmpty)
              Text(
                  lauf.geloesteFaelle.length == 1
                      ? 'Damit ist auch ein Fall gelöst.'
                      : 'Damit sind auch ${lauf.geloesteFaelle.length} Fälle gelöst.',
                  style: verborgenSub),
            if (_speicherText != null) ...[
              const SizedBox(height: 6),
              Text(_speicherText!, style: verborgenSub),
            ],
          ]),
        ),
      ),
      const SizedBox(height: 14),
      TresorPapier(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Expanded(
                child: Text('Was die Quellen sagen', style: tresorTinteTitel)),
            TresorStempel(akte.beleg),
          ]),
          const SizedBox(height: 10),
          Text(
              lauf.urteilRichtig
                  ? 'Dein Urteil deckt sich mit der Quellenlage.'
                  : 'Die Quellenlage ist: ${tresorBelege[akte.beleg] ?? akte.beleg}. '
                      'Dein Urteil war: ${tresorBelege[lauf.urteil] ?? lauf.urteil}.',
              style: tresorTinteText.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(ampel.satz, style: tresorTinteText),
          if (akte.einordnung.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(akte.einordnung, style: tresorTinteText),
          ],
          for (final s in andere.take(2)) ...[
            const SizedBox(height: 12),
            Text('Was erzählt wird: ${s.titel}', style: tresorTinteTitel),
            Text(s.text, style: tresorTinteText),
            TresorQuellenZeile(s.quelleTitel, s.quelleUrl),
          ],
          for (final s in offiziell.take(2)) ...[
            const SizedBox(height: 12),
            Text('Was offiziell gilt: ${s.titel}', style: tresorTinteTitel),
            Text(s.text, style: tresorTinteText),
            TresorQuellenZeile(s.quelleTitel, s.quelleUrl),
          ],
          if (akte.gegen.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Was dagegen spricht', style: tresorTinteTitel),
            Text(akte.gegen, style: tresorTinteText),
          ],
          const SizedBox(height: 12),
          const Text('Belege', style: tresorTinteTitel),
          for (final q in ampel.quellen.take(6))
            TresorQuellenZeile(q.titel, q.url),
        ]),
      ),
      const SizedBox(height: 14),
      Wrap(spacing: 10, runSpacing: 8, children: [
        OutlinedButton.icon(
          onPressed: _neu,
          style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.history, size: 18),
          label: const Text('Neu ermitteln'),
        ),
      ]),
      const SizedBox(height: 24),
    ]);
  }
}

/// Every file to investigate, by room; the ones not yet done first.
class TresorErmittlungenScreen extends StatefulWidget {
  const TresorErmittlungenScreen(
      {super.key,
      required this.akten,
      this.service,
      this.ermittler,
      this.stand});
  final List<TresorAkte> akten;
  final TresorService? service;
  final TresorErmittlerService? ermittler;
  final TresorFortschritt? stand;

  @override
  State<TresorErmittlungenScreen> createState() =>
      _TresorErmittlungenScreenState();
}

class _TresorErmittlungenScreenState extends State<TresorErmittlungenScreen> {
  bool _nurOffen = true;

  Widget _liste(TresorFortschritt stand) {
    final gruppen = tresorGruppen(widget.akten);
    final fertig =
        widget.akten.where((a) => stand.ermittelt.contains(a.id)).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$fertig von ${widget.akten.length} Akten selbst ermittelt.',
          style: verborgenSub),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        ChoiceChip(
            label: const Text('Noch offen'),
            selected: _nurOffen,
            onSelected: (_) => setState(() => _nurOffen = true)),
        ChoiceChip(
            label: const Text('Alle'),
            selected: !_nurOffen,
            onSelected: (_) => setState(() => _nurOffen = false)),
      ]),
      for (final g in gruppen)
        if (g.eintraege
            .any((a) => !_nurOffen || !stand.ermittelt.contains(a.id))) ...[
          TresorTitel(g.rubrik),
          for (final a in g.eintraege)
            if (!_nurOffen || !stand.ermittelt.contains(a.id))
              VerborgenZeile(
                titel:
                    stand.ermittelt.contains(a.id) ? '✓ ${a.titel}' : a.titel,
                satz: stand.ermittelt.contains(a.id)
                    ? 'Ermittelt · noch einmal möglich'
                    : (a.kurz.isEmpty ? 'Jetzt ermitteln' : a.kurz),
                onTap: () => verborgenGeh(
                    context,
                    TresorErmittelnScreen(a,
                        service: widget.service,
                        ermittler: widget.ermittler,
                        alle: widget.akten)),
              ),
        ],
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final fest = widget.stand;
    return WBSubPage(
      world: WBWorld.materie,
      title: 'Selbst ermitteln',
      grund: tresorGrund,
      children: [
        const Text(
            'Wähle eine Akte. Du deckst ihre Spuren auf, beantwortest Fragen '
            'und urteilst selbst. Eine bestandene Ermittlung zählt 2 Punkte '
            'für deinen Rang.',
            style: verborgenSub),
        const SizedBox(height: 12),
        if (fest != null)
          _liste(fest)
        else
          ValueListenableBuilder<TresorFortschritt>(
            valueListenable:
                (widget.service ?? TresorService.instance).fortschritt,
            builder: (_, stand, __) => _liste(stand),
          ),
      ],
    );
  }
}
