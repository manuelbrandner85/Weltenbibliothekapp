// Keilschrift-Tafeln selbst lesen: tap a sign on the photo or a word of the
// transliteration, and the translation grows line by line.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/ursprung/vergessen/tafeln.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/pages_bild.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import 'fund_teile.dart';

class TafelListeScreen extends StatelessWidget {
  const TafelListeScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Keilschrift selbst lesen',
        children: [
          const Text(
              'Echte Tafeln, bis zu 5000 Jahre alt. Tipp ein Wort an, und du '
              'siehst, wie es klang und was es heißt.',
              style: fundText),
          const SizedBox(height: 10),
          for (final t in keilschriftTafeln)
            BildZeile(
              bild: t.bild.pfad,
              titel: t.titel,
              zeit: t.zeit,
              kurz: t.kurz,
              onTap: () => Navigator.push<void>(
                  context, MaterialPageRoute(builder: (_) => TafelScreen(t))),
            ),
          const WissenTitel('Woher die Lesungen kommen'),
          const Text(
              'Die Umschriften stehen so in der Cuneiform Digital Library. '
              'Das sch ist dort als š geschrieben, ein scharfes s als ṣ. Die '
              'kleinen Zahlen unterscheiden Zeichen, die gleich klingen. Was '
              'in geschweiften Klammern steht, half beim Lesen und wurde nicht '
              'gesprochen. Die deutschen Sätze sind danach einfach übertragen.',
              style: fundText),
          const QuelleLink(
              'Cuneiform Digital Library Initiative', 'https://cdli.earth'),
        ],
      );
}

class TafelScreen extends StatefulWidget {
  const TafelScreen(this.tafel, {super.key});
  final Tafel tafel;

  @override
  State<TafelScreen> createState() => _TafelScreenState();
}

class _TafelScreenState extends State<TafelScreen> {
  int _zeile = 0;

  /// Index of the chosen word in its line.
  int? _wort;

  /// Read words as (line, word). Equal words are one const object, so the
  /// word itself cannot be the key.
  final _gelesen = <(int, int)>{};

  Tafel get _t => widget.tafel;

  bool _fertig(int zeile) =>
      Iterable<int>.generate(_t.zeilen[zeile].worte.length)
          .every((i) => _gelesen.contains((zeile, i)));

  bool _begonnen(int zeile) => _gelesen.any((g) => g.$1 == zeile);

  void _lies(int wort) => setState(() {
        _wort = wort;
        _gelesen.add((_zeile, wort));
      });

  void _alles() => setState(() {
        for (var i = 0; i < _t.zeilen.length; i++) {
          for (var j = 0; j < _t.zeilen[i].worte.length; j++) {
            _gelesen.add((i, j));
          }
        }
      });

  void _geheZu(int zeile) => setState(() {
        _zeile = zeile;
        _wort = null;
      });

  @override
  Widget build(BuildContext context) {
    final akzent = fundAkzent(context);
    final z = _t.zeilen[_zeile];
    final alles = Iterable<int>.generate(_t.zeilen.length).every(_fertig);
    final w = _wort == null ? null : z.worte[_wort!];
    return WBSubPage(
      world: WBWorld.ursprung,
      title: _t.titel,
      children: [
        _foto(akzent),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          child: w == null
              ? Text(
                  z.worte.every((x) => x.felder.isEmpty)
                      ? 'Tipp unten ein Wort an.'
                      : 'Tipp ein umrahmtes Zeichen oder unten ein Wort an.',
                  style: fundLeise)
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(w.laut,
                      style: TextStyle(
                          color: akzent,
                          fontSize: 22,
                          fontWeight: FontWeight.w600)),
                  Text(w.bedeutung, style: fundText),
                ]),
        ),
        const SizedBox(height: 12),
        Row(children: [
          IconButton(
            tooltip: 'Zeile davor',
            onPressed: _zeile == 0 ? null : () => _geheZu(_zeile - 1),
            icon: const Icon(Icons.chevron_left, size: 19),
          ),
          Expanded(
            child: Text('Satzteil ${_zeile + 1} von ${_t.zeilen.length}',
                textAlign: TextAlign.center, style: fundLeise),
          ),
          IconButton(
            tooltip: 'Nächste Zeile',
            onPressed: _zeile == _t.zeilen.length - 1
                ? null
                : () => _geheZu(_zeile + 1),
            icon: const Icon(Icons.chevron_right_rounded, size: 19),
          ),
        ]),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final (i, x) in z.worte.indexed)
            ChoiceChip(
              label: Text(x.umschrift),
              selected: i == _wort,
              showCheckmark: false,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              side: BorderSide(
                  color:
                      _gelesen.contains((_zeile, i)) ? akzent : Colors.white24),
              onSelected: (_) => _lies(i),
            ),
        ]),
        if (_fertig(_zeile) && _zeile < _t.zeilen.length - 1)
          TextButton.icon(
            onPressed: () => _geheZu(_zeile + 1),
            icon: const Icon(Icons.chevron_right_rounded, size: 19),
            label: const Text('Weiter zum nächsten Satzteil'),
          ),
        const WissenTitel('Deine Übersetzung'),
        if (_gelesen.isEmpty)
          const Text('Hier wächst der Text, sobald du Wörter liest.',
              style: fundLeise),
        for (var i = 0; i < _t.zeilen.length; i++)
          if (_begonnen(i))
            InkWell(
              onTap: () => _geheZu(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text(
                  _fertig(i)
                      ? _t.zeilen[i].deutsch
                      : [
                          for (final (j, x) in _t.zeilen[i].worte.indexed)
                            _gelesen.contains((i, j)) ? x.laut : '…'
                        ].join(' '),
                  style: _fertig(i)
                      ? const TextStyle(
                          color: Colors.white, fontSize: 18, height: 1.4)
                      : const TextStyle(
                          color: Colors.white60,
                          fontSize: 16,
                          height: 1.4,
                          fontStyle: FontStyle.italic),
                ),
              ),
            ),
        if (!alles)
          TextButton(
            onPressed: _alles,
            child: const Text('Ganze Übersetzung zeigen'),
          ),
        if (alles) ...[
          const WissenTitel('Im Ganzen'),
          Text(_t.gesamt, style: fundText),
        ],
        const WissenTitel('Über diese Tafel'),
        Text(_t.zeit, style: TextStyle(color: akzent, fontSize: 15)),
        const SizedBox(height: 4),
        Text(_t.mehr, style: fundText),
        const SizedBox(height: 6),
        QuelleLink(_t.quelle.name, _t.quelle.url),
        QuelleLink('Foto: ${_t.bild.urheber}', _t.bild.url,
            lizenz: _t.bild.lizenz),
      ],
    );
  }

  Widget _foto(Color akzent) {
    final z = _t.zeilen[_zeile];
    // Words that share one field: the next tap reads the next word.
    void tippe(TafelFeld f) {
      final hier = [
        for (final (i, x) in z.worte.indexed)
          if (x.felder.contains(f)) i
      ];
      _lies(hier.firstWhere((i) => !_gelesen.contains((_zeile, i)),
          orElse: () =>
              hier[(hier.indexOf(_wort ?? hier.last) + 1) % hier.length]));
    }

    final offen = _wort == null ? const <TafelFeld>[] : z.worte[_wort!].felder;
    final felder = {for (final x in z.worte) ...x.felder};
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 460 * _t.breite / _t.hoehe),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: _t.breite / _t.hoehe,
            child: LayoutBuilder(builder: (context, c) {
              return Stack(children: [
                Positioned.fill(
                  child: Semantics(
                    image: true,
                    button: true,
                    label: '${_t.bild.text}. Antippen zeigt das Foto groß.',
                    child: GestureDetector(
                      onTap: () =>
                          zeigeBildGross(context, _t.bild.pfad, _t.bild.text),
                      child: PagesBild(_t.bild.pfad),
                    ),
                  ),
                ),
                for (final f in felder)
                  Positioned(
                    left: f.links * c.maxWidth,
                    top: f.oben * c.maxHeight,
                    width: (f.rechts - f.links) * c.maxWidth,
                    height: (f.unten - f.oben) * c.maxHeight,
                    child: Semantics(
                      button: true,
                      label: 'Zeichen auf der Tafel',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => tippe(f),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: offen.contains(f)
                                ? akzent.withValues(alpha: 0.28)
                                : null,
                            border: Border.all(color: akzent, width: 2),
                          ),
                        ),
                      ),
                    ),
                  ),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}
