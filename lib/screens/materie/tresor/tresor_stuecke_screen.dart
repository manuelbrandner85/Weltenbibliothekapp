// The table of exhibits inside a file: a strip of photos and the trays below
// it, and the page of one tray.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/tresor/tresor_heft.dart';
import '../../../data/tresor/tresor_interaktiv.dart' show tresorZeitText;
import '../../../data/tresor/tresor_modell.dart';
import '../../../data/tresor/tresor_stuecke.dart';
import '../../../widgets/verborgen/verborgen_bausteine.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'tresor_bausteine.dart';
import 'tresor_lupe.dart';
import 'tresor_mappe.dart';
import 'tresor_markier_text.dart';
import 'tresor_mitlesen_screen.dart';
import 'tresor_raum.dart';

const _braun = Color(0xFF6E3F12);
const _leise = TextStyle(color: tresorTinteLeise, fontSize: 14, height: 1.4);
const _tinte = TextStyle(color: tresorTinte, fontSize: 16, height: 1.5);
const _kopf =
    TextStyle(color: _braun, fontSize: 18, fontWeight: FontWeight.w700);
const _marke = TextStyle(
    color: tresorTinteLeise,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.4);

IconData _symbol(String fach) => switch (fach) {
      'versionen' => Icons.compare_arrows_rounded,
      'bilder' => Icons.photo_library_outlined,
      'dokumente' => Icons.description_rounded,
      'nachrichten' => Icons.mail_rounded,
      'aufnahmen' => Icons.graphic_eq_rounded,
      'ablauf' => Icons.timeline_rounded,
      'fragen' => Icons.help_outline_rounded,
      _ => Icons.account_balance_rounded,
    };

/// Figures, photos and trays of one file.
class TresorBeweisTisch extends StatelessWidget {
  const TresorBeweisTisch(this.akte, this.stuecke, {super.key});
  final TresorAkte akte;
  final List<TresorStueck> stuecke;

  @override
  Widget build(BuildContext context) {
    final bilderFach = tresorFaecher.firstWhere((f) => f.id == 'bilder');
    final fotos = tresorImFach(stuecke, bilderFach);
    final zahlen = [
      for (final s in stuecke)
        if (s.teil == 'zahl' && s.wert.isNotEmpty) s,
    ];
    final faecher = [
      for (final f in tresorFaecher)
        if (tresorImFach(stuecke, f).isNotEmpty) f,
    ];
    if (faecher.isEmpty) return const SizedBox.shrink();
    void oeffne(TresorFach f, [int start = 0]) =>
        verborgenGeh(context, TresorFachScreen(akte, f, stuecke, start: start));
    Widget kachel(TresorFach f) => TresorWerkzeug(_symbol(f.id), f.titel,
        tresorFachSatz(f, tresorImFach(stuecke, f).length),
        onTap: () => oeffne(f));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const TresorTitel('Beweisstücke'),
      if (zahlen.isNotEmpty) ...[
        const SizedBox(height: 6),
        Wrap(spacing: 22, runSpacing: 10, children: [
          for (final z in zahlen)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(z.wert,
                        style: verborgenName.copyWith(
                            color: verborgenGold, fontSize: 24)),
                    Text(z.titel, style: verborgenSub),
                  ]),
            ),
        ]),
      ],
      if (fotos.isNotEmpty) ...[
        const SizedBox(height: 12),
        SizedBox(
          height: 132,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: fotos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => Semantics(
              button: true,
              label: 'Foto: ${fotos[i].titel}',
              child: GestureDetector(
                onTap: () => oeffne(bilderFach, i),
                child: _Abzug(fotos[i], breite: 172),
              ),
            ),
          ),
        ),
      ],
      const SizedBox(height: 14),
      // Two trays per row, both as tall as the taller one.
      for (var i = 0; i < faecher.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IntrinsicHeight(
            child:
                Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: kachel(faecher[i])),
              const SizedBox(width: 10),
              Expanded(
                  child: i + 1 < faecher.length
                      ? kachel(faecher[i + 1])
                      : const SizedBox.shrink()),
            ]),
          ),
        ),
    ]);
  }
}

/// A photo print with a white border.
class _Abzug extends StatelessWidget {
  const _Abzug(this.stueck, {this.breite});
  final TresorStueck stueck;
  final double? breite;

  @override
  Widget build(BuildContext context) => Container(
        width: breite,
        padding: const EdgeInsets.all(5),
        decoration: const BoxDecoration(
          color: Color(0xFFF7F3E8),
          boxShadow: [
            BoxShadow(
                color: Color(0x88000000), blurRadius: 6, offset: Offset(1, 3)),
          ],
        ),
        child: SizedBox.expand(
            child: tresorNetzBild(stueck.hatBild ? stueck.bildUrl : '')),
      );
}

/// One tray opened.
class TresorFachScreen extends StatefulWidget {
  const TresorFachScreen(this.akte, this.fach, this.stuecke,
      {super.key, this.start = 0});
  final TresorAkte akte;
  final TresorFach fach;
  final List<TresorStueck> stuecke;

  /// Exhibit to scroll to.
  final int start;

  @override
  State<TresorFachScreen> createState() => _TresorFachScreenState();
}

class _TresorFachScreenState extends State<TresorFachScreen> {
  final _ziel = GlobalKey();

  /// Exhibits whose original words are shown.
  final _original = <String>{};

  @override
  void initState() {
    super.initState();
    if (widget.start > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _ziel.currentContext;
        if (c != null) unawaited(Scrollable.ensureVisible(c, alignment: 0.05));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final liste = tresorImFach(widget.stuecke, widget.fach);
    return WBSubPage(
      world: WBWorld.materie,
      title: widget.fach.titel,
      grund: tresorGrund,
      children: [
        Text(widget.akte.titel,
            style: verborgenName.copyWith(fontSize: 20, height: 1.3)),
        const SizedBox(height: 14),
        for (var i = 0; i < liste.length; i++)
          Padding(
            key: i == widget.start ? _ziel : null,
            padding: EdgeInsets.only(bottom: liste[i].teil == 'zeit' ? 0 : 18),
            child: switch (liste[i].teil) {
              'zeit' => _station(liste[i], i == 0, i == liste.length - 1),
              'bild' => _foto(liste[i]),
              'dokument' => _dokument(liste[i]),
              'nachricht' => _nachricht(liste[i]),
              'ton' || 'video' => _aufnahme(liste[i]),
              _ => _blatt(liste[i]),
            },
          ),
      ],
    );
  }

  /// The German text of an exhibit, markable for the notebook.
  Widget _markiert(TresorStueck s) => TresorMarkierText(s.text,
      stil: _tinte,
      ort: tresorOrtStueck(s.id),
      quelle: s.hatVolltext ? s.markierQuelle : null,
      ortTitel: '${widget.fach.titel} · ${s.titel}',
      akte: widget.akte);

  Widget _papier(List<Widget> kinder) => TresorPapier(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, children: kinder),
      );

  Widget _knopf(IconData icon, String text, VoidCallback onTap) => Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: onTap,
          style: TextButton.styleFrom(
              foregroundColor: _braun,
              alignment: Alignment.centerLeft,
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.zero),
          icon: Icon(icon, size: 18),
          label: Text(text),
        ),
      );

  Widget _quelle(TresorStueck s, {String text = 'Quelle'}) =>
      s.quelleUrl.startsWith('https://')
          ? _knopf(Icons.open_in_new_rounded, '$text: ${s.quelleTitel}',
              () => oeffneQuelle(context, s.quelleUrl))
          : const SizedBox.shrink();

  Widget _bild(TresorStueck s, double hoehe) => Semantics(
        button: true,
        label: 'Bild vergrößern: ${s.titel}',
        child: GestureDetector(
          onTap: () => verborgenGeh(context,
              TresorBildGross(s.titel, s.bildUrl, nachweis: s.bildQuelle)),
          child:
              SizedBox(height: hoehe, width: double.infinity, child: _Abzug(s)),
        ),
      );

  Widget _bildnachweis(TresorStueck s) =>
      Text('Bild: ${s.bildQuelle}', style: _leise.copyWith(fontSize: 13));

  Widget _zeit(TresorStueck s) =>
      s.zeit.isEmpty ? const SizedBox.shrink() : Text(s.zeit, style: _leise);

  Widget _foto(TresorStueck s) => _papier([
        if (s.hatBild) ...[_bild(s, 230), const SizedBox(height: 12)],
        Text(s.titel, style: _kopf),
        _zeit(s),
        const SizedBox(height: 6),
        _markiert(s),
        const SizedBox(height: 8),
        _bildnachweis(s),
      ]);

  /// Versions, questions, money.
  Widget _blatt(TresorStueck s) => _papier([
        if (s.teil == 'andere') const Text('DIE ANDERE VERSION', style: _marke),
        if (s.teil == 'offiziell')
          const Text('DIE OFFIZIELLE VERSION', style: _marke),
        Text(s.titel, style: _kopf),
        _zeit(s),
        const SizedBox(height: 8),
        _markiert(s),
        const SizedBox(height: 4),
        _quelle(s),
      ]);

  /// Shows or hides the original words of an exhibit.
  Widget _sprachKnopf(TresorStueck s,
      {String zurueck = 'Original ausblenden', String? sprache}) {
    final offen = _original.contains(s.id);
    final code = sprache ?? s.sprache;
    return _knopf(
        Icons.translate_rounded,
        offen
            ? zurueck
            : 'Im Original zeigen '
                '(${tresorSprachen[code] ?? code})',
        () => setState(
            () => offen ? _original.remove(s.id) : _original.add(s.id)));
  }

  Widget _dokument(TresorStueck s) => _papier([
        if (s.hatBild) ...[
          _bild(s, 320),
          const SizedBox(height: 6),
          _bildnachweis(s),
          const SizedBox(height: 12),
        ],
        Text(s.titel, style: _kopf),
        _zeit(s),
        const SizedBox(height: 8),
        _markiert(s),
        if (s.hatKurzOriginal && s.hatOriginal) _sprachKnopf(s),
        if (s.hatKurzOriginal &&
            (!s.hatOriginal || _original.contains(s.id))) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
            decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: _braun, width: 3))),
            child: Text(s.original,
                style: _tinte.copyWith(fontStyle: FontStyle.italic)),
          ),
        ],
        if (s.hatVolltext) _volltext(s),
        const SizedBox(height: 4),
        _quelle(s, text: 'Original öffnen'),
      ]);

  /// Heading of a part inside an exhibit, with a rule above it.
  Widget _abschnitt(String marke, String unter) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Divider(height: 1, color: Color(0x665C4B38)),
          const SizedBox(height: 12),
          Semantics(header: true, child: Text(marke, style: _marke)),
          if (unter.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(unter, style: _leise),
          ],
        ]),
      );

  /// The whole released document, German or in its own words. Nothing is
  /// cut off; the page scrolls.
  Widget _volltext(TresorStueck s) {
    final original = s.hatVolltextOriginal && _original.contains(s.id);
    final code = s.originalSprache;
    final name = tresorSprachen[code] ?? code;
    final unter = original
        ? 'Der Wortlaut im Original ($name).'
        : code.isEmpty || code == 'de'
            ? 'Der ganze Wortlaut.'
            : 'Der ganze Wortlaut, aus dem $name übertragen.';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _abschnitt('VOLLTEXT', unter),
      if (s.hatVolltextOriginal)
        _sprachKnopf(s, zurueck: 'Auf Deutsch zeigen', sprache: code),
      const SizedBox(height: 6),
      if (original)
        SelectableText(s.volltextOriginal, style: _tinte)
      else
        TresorMarkierText(s.volltext,
            stil: _tinte,
            ort: tresorOrtStueck(s.id),
            quelle: s.markierQuelle,
            versatz: s.volltextVersatz,
            ortTitel: '${widget.fach.titel} · ${s.titel} · Volltext',
            akte: widget.akte),
    ]);
  }

  /// Transcript of a recording with its time marks.
  Widget _abschrift(TresorStueck s) {
    final original = _original.contains(s.id);
    final hatDeutsch = s.abschrift.any((t) => t.deutsch.isNotEmpty);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _abschnitt('ABSCHRIFT', s.abschriftHinweis),
      if (hatDeutsch) _sprachKnopf(s, zurueck: 'Auf Deutsch zeigen'),
      const SizedBox(height: 4),
      for (final t in s.abschrift)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: MergeSemantics(
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 56,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(tresorZeitText(t.sekunde),
                          style: _leise.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures()
                              ])),
                    ),
                  ),
                  Expanded(
                      child: Text(t.anzeige(original: original),
                          style: _tinte)),
                ]),
          ),
        ),
    ]);
  }

  Widget _nachricht(TresorStueck s) {
    final original = _original.contains(s.id);
    Widget zeile(String was, String wer) => wer.isEmpty
        ? const SizedBox.shrink()
        : Text.rich(
            TextSpan(children: [
              TextSpan(
                  text: '$was ',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(text: wer),
            ]),
            style: _leise);
    return _papier([
      Text((tresorFormen[s.form] ?? 'Nachricht').toUpperCase(), style: _marke),
      const SizedBox(height: 2),
      Text(s.titel, style: _kopf),
      const SizedBox(height: 6),
      zeile('Von:', s.von),
      zeile('An:', s.an),
      zeile('Zeit:', s.zeit),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Divider(height: 1, color: Color(0x665C4B38)),
      ),
      original ? Text(s.original, style: _tinte) : _markiert(s),
      if (s.hatOriginal) _sprachKnopf(s, zurueck: 'Auf Deutsch zeigen'),
      if (s.einordnung.isNotEmpty) ...[
        const SizedBox(height: 10),
        Text(s.einordnung, style: _leise),
      ],
      _quelle(s),
    ]);
  }

  Widget _aufnahme(TresorStueck s) {
    final seite = s.aufnahmeSeite;
    final video = s.teil == 'video';
    final mitlesen = s.abschrift.isNotEmpty;
    return _papier([
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(
              s.teil == 'video'
                  ? Icons.videocam_rounded
                  : Icons.graphic_eq_rounded,
              color: _braun),
          const SizedBox(width: 10),
          Expanded(child: Text(s.titel, style: _kopf)),
        ]),
        _zeit(s),
        const SizedBox(height: 8),
        _markiert(s),
        if (s.zusammenfassung.isNotEmpty) ...[
          _abschnitt('ZUSAMMENFASSUNG', ''),
          Text(s.zusammenfassung, style: _tinte),
        ],
        const SizedBox(height: 12),
        if (s.spielbar)
          FilledButton.icon(
            onPressed: () => verborgenGeh(
                context, TresorMitlesenScreen(tresorAufnahme(widget.akte, s))),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(video
                ? (mitlesen ? 'Ansehen und mitlesen' : 'Ansehen')
                : (mitlesen ? 'Anhören und mitlesen' : 'Anhören')),
          )
        else if (seite.isNotEmpty) ...[
          FilledButton.icon(
            onPressed: () => oeffneQuelle(context, seite),
            style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const Icon(Icons.open_in_new_rounded),
            label: const Text('Quelle öffnen'),
          ),
          const SizedBox(height: 4),
          Text(
              video
                  ? 'Das Video läuft auf der Seite des Anbieters.'
                  : 'Die Aufnahme läuft auf der Seite des Anbieters.',
              style: _leise.copyWith(fontSize: 13)),
        ] else
          Text('Die Aufnahme selbst liegt nicht vor.', style: _leise),
        if (mitlesen) _abschrift(s),
        // The source shows once; the button may already open it.
        if (seite != s.quelleUrl) ...[
          const SizedBox(height: 4),
          _quelle(s),
        ],
      ]);
  }

  /// A stop on the line of events.
  Widget _station(TresorStueck s, bool erste, bool letzte) => IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 26,
            child: Stack(alignment: Alignment.topCenter, children: [
              Positioned(
                top: erste ? 10 : 0,
                bottom: letzte ? null : 0,
                height: letzte ? 10 : null,
                child: Container(width: 2, color: const Color(0x66EBBE3A)),
              ),
              Container(
                margin: const EdgeInsets.only(top: 5),
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                    color: verborgenGold, shape: BoxShape.circle),
              ),
            ]),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.zeit,
                        style: verborgenSub.copyWith(
                            color: verborgenGold, fontWeight: FontWeight.w600)),
                    Text(s.titel, style: verborgenName),
                    const SizedBox(height: 3),
                    Text(s.text, style: verborgenText),
                    if (s.quelleUrl.startsWith('https://'))
                      Semantics(
                        button: true,
                        child: InkWell(
                          onTap: () => oeffneQuelle(context, s.quelleUrl),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            alignment: Alignment.centerLeft,
                            child: Text('Quelle: ${s.quelleTitel}',
                                style: verborgenSub.copyWith(
                                    decoration: TextDecoration.underline)),
                          ),
                        ),
                      ),
                  ]),
            ),
          ),
        ]),
      );
}

/// A picture on its own, to zoom into with two fingers or a double tap.
class TresorBildGross extends StatelessWidget {
  const TresorBildGross(this.titel, this.url, {super.key, this.nachweis = ''});
  final String titel;
  final String url;
  final String nachweis;

  @override
  Widget build(BuildContext context) =>
      TresorLupeScreen(titel, url, nachweis: nachweis);
}
