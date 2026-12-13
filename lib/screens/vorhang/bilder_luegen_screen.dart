// "Wenn Bilder lügen": find what was changed in real historical pictures,
// then five checks for pictures of today.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/akten/akten_modell.dart';
import '../../data/vorhang/bilder_luegen.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/pages_bild.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 17, height: 1.5);
const _leise = TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);

class BilderLuegenScreen extends StatelessWidget {
  const BilderLuegenScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Wenn Bilder lügen',
        children: [
          const Text(
              'Fotos wurden schon lange vor dem Computer verändert, mit '
              'Schere, Pinsel und Farbe. Hier siehst du vier bekannte '
              'Beispiele in zwei Fassungen. Such zuerst selbst.',
              style: _leise),
          for (final p in bildPaare) BildPaarKarte(p, key: ValueKey(p.id)),
          for (final f in bildFaelle) ...[
            WissenTitel(f.titel),
            Text(f.text, style: _text),
            for (final q in f.quellen) QuelleLink(q.name, q.url),
          ],
          const WissenTitel('Fünf Fragen an jedes Bild'),
          for (var i = 0; i < bildPruefungen.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${i + 1}. ${bildPruefungen[i].titel}',
                      style: _text.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(bildPruefungen[i].text, style: _leise),
                ],
              ),
            ),
          const WissenTitel('Wenn eine KI das Bild gemacht hat'),
          const Text(bildKiText, style: _text),
          for (final q in bildKiQuellen) QuelleLink(q.name, q.url),
        ],
      );
}

class BildPaarKarte extends StatefulWidget {
  const BildPaarKarte(this.paar, {super.key});
  final BildPaar paar;

  @override
  State<BildPaarKarte> createState() => _BildPaarKarteState();
}

class _BildPaarKarteState extends State<BildPaarKarte> {
  final Set<int> _gefunden = {};
  bool _daneben = false;
  bool _gezeigt = false;

  bool get _fertig =>
      _gezeigt || _gefunden.length == widget.paar.stellen.length;

  void _tippe(Offset o, Size groesse) {
    if (_fertig) return;
    final i = widget.paar.stellen.indexWhere(
        (s) => s.trifft(o.dx / groesse.width, o.dy / groesse.height));
    setState(() {
      _daneben = i < 0;
      if (i >= 0) _gefunden.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.paar;
    final b = p.vorher;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WissenTitel(p.titel),
        Text(p.frage, style: _text),
        const SizedBox(height: 12),
        if (_fertig)
          Stack(children: [
            AktenBildKarte(WBWorld.vorhang, b),
            // Same size as the picture on the card above.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: IgnorePointer(child: _rahmen(b)),
            ),
          ])
        else ...[
          _Suchbild(b, frage: p.frage, rahmen: _rahmen(b), onTap: _tippe),
          const SizedBox(height: 8),
          Text(b.text, style: _leise),
          const SizedBox(height: 4),
          Text(
              _daneben
                  ? 'Hier hat sich nichts verändert. Schau noch einmal.'
                  : _gefunden.isNotEmpty
                      ? 'Das ist eine Stelle. Eine fehlt noch.'
                      : 'Vergleiche mit dem Bild darunter.',
              style: _leise.copyWith(color: _gold)),
          const SizedBox(height: 14),
        ],
        AktenBildKarte(WBWorld.vorhang, p.nachher),
        if (_fertig) ...[
          Text(_gezeigt ? 'Das war es:' : 'Gefunden.',
              style: _text.copyWith(color: _gold, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(p.loesung, style: _text),
          for (final q in p.quellen) QuelleLink(q.name, q.url),
        ] else
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              side: const BorderSide(color: Colors.white38),
            ),
            onPressed: () => setState(() => _gezeigt = true),
            child: const Text('Auflösung zeigen'),
          ),
      ],
    );
  }

  /// Gold frames around the found places.
  Widget _rahmen(AktenBild b) => AspectRatio(
        aspectRatio: b.breite / b.hoehe,
        child: LayoutBuilder(
          builder: (_, c) => Stack(children: [
            for (var i = 0; i < widget.paar.stellen.length; i++)
              if (_gezeigt || _gefunden.contains(i))
                Positioned(
                  left: widget.paar.stellen[i].links * c.maxWidth,
                  top: widget.paar.stellen[i].oben * c.maxHeight,
                  width: (widget.paar.stellen[i].rechts -
                          widget.paar.stellen[i].links) *
                      c.maxWidth,
                  height: (widget.paar.stellen[i].unten -
                          widget.paar.stellen[i].oben) *
                      c.maxHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: _gold, width: 2.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
          ]),
        ),
      );
}

class _Suchbild extends StatelessWidget {
  const _Suchbild(this.bild,
      {required this.frage, required this.rahmen, required this.onTap});
  final AktenBild bild;
  final String frage;
  final Widget rahmen;
  final void Function(Offset, Size) onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: '${bild.text} $frage',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: bild.breite / bild.hoehe,
            child: LayoutBuilder(
              builder: (_, c) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => onTap(d.localPosition, c.biggest),
                child: Stack(fit: StackFit.expand, children: [
                  PagesBild(bild.datei),
                  rahmen,
                ]),
              ),
            ),
          ),
        ),
      );
}
