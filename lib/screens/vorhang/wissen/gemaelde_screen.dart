// Hidden signs in famous paintings: enlarge, search, tap, then read what is
// known about the find.

import 'dart:math';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/vorhang_wissen/gemaelde.dart';
import '../../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'original_regal.dart';

class GemaeldeScreen extends StatelessWidget {
  const GemaeldeScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Verborgenes in Gemälden',
        children: [
          const Text(
              'In diesen Bildern haben Maler etwas versteckt. Vergrößere, '
              'suche selbst und tippe darauf. Erst danach erfährst du, was '
              'dahintersteckt.',
              style: wissenText),
          const SizedBox(height: 8),
          for (final g in gemaelde)
            WissenZeile(
              bild: g.bild,
              titel: g.titel,
              kurz: g.maler,
              marke: '${g.funde.length} Dinge zu finden',
              onTap: () => wissenSeite(context, GemaeldeSuche(g)),
            ),
        ],
      );
}

class GemaeldeSuche extends StatefulWidget {
  const GemaeldeSuche(this.bild, {super.key});
  final Gemaelde bild;

  @override
  State<GemaeldeSuche> createState() => _GemaeldeSucheState();
}

class _GemaeldeSucheState extends State<GemaeldeSuche> {
  final _blick = TransformationController();
  final _gefunden = <int>{};
  int? _letzter;
  int? _tippNr;
  int _daneben = 0;
  String _meldung = '';

  Gemaelde get _g => widget.bild;

  @override
  void dispose() {
    _blick.dispose();
    super.dispose();
  }

  void _tipp(Offset stelle, Size feld) {
    final x = stelle.dx / feld.width;
    final y = stelle.dy / feld.height;
    final treffer = [
      for (var i = 0; i < _g.funde.length; i++)
        if (_g.funde[i].trifft(x, y)) i,
    ];
    // Areas may overlap: something new goes first, then the smallest one.
    treffer.sort((a, b) {
      final neu = (_gefunden.contains(a) ? 1 : 0)
          .compareTo(_gefunden.contains(b) ? 1 : 0);
      return neu != 0 ? neu : _flaeche(a).compareTo(_flaeche(b));
    });
    setState(() {
      if (treffer.isEmpty) {
        _daneben++;
        _meldung = _daneben >= 4
            ? 'Hier ist nichts. Vielleicht hilft ein Tipp.'
            : 'Hier ist nichts versteckt. Such weiter.';
      } else {
        _zeige(treffer.first);
      }
    });
  }

  double _flaeche(int i) {
    final f = _g.funde[i];
    return (f.rechts - f.links) * (f.unten - f.oben);
  }

  void _zeige(int i) {
    _gefunden.add(i);
    _letzter = i;
    _tippNr = null;
    _daneben = 0;
    _meldung = _gefunden.length == _g.funde.length
        ? 'Alles gefunden!'
        : 'Gefunden: ${_g.funde[i].titel}';
  }

  void _naechsterTipp() => setState(() {
        _tippNr = [
          for (var i = 0; i < _g.funde.length; i++)
            if (!_gefunden.contains(i)) i,
        ].firstOrNull;
        _meldung = '';
      });

  @override
  Widget build(BuildContext context) {
    final fertig = _gefunden.length == _g.funde.length;
    final tipp = _tippNr;
    final letzter = _letzter;
    // The picture stays outside the list: inside, the list would swallow the
    // finger that moves the enlarged picture.
    return WBScaffold(
      world: WBWorld.vorhang,
      appBar: WBGlassAppBar(world: WBWorld.vorhang, title: _g.titel),
      body: LayoutBuilder(
        builder: (context, platz) => Column(children: [
          _bildfeld(platz.maxHeight * .52),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(kWBMargin, 10, kWBMargin,
                  32 + MediaQuery.paddingOf(context).bottom),
              children: _liste(fertig, tipp, letzter),
            ),
          ),
        ]),
      ),
    );
  }

  List<Widget> _liste(bool fertig, int? tipp, int? letzter) => [
        Row(children: [
          Expanded(
            child: Text('${_gefunden.length} von ${_g.funde.length} gefunden',
                style: const TextStyle(
                    color: wissenGold,
                    fontSize: 16,
                    fontWeight: FontWeight.w600)),
          ),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size(48, 48)),
            onPressed: () => setState(() => _blick.value = Matrix4.identity()),
            child: const Text('Ganzes Bild'),
          ),
        ]),
        if (_meldung.isEmpty && letzter == null)
          Text(_g.kurz, style: wissenText),
        if (_meldung.isNotEmpty)
          Semantics(liveRegion: true, child: Text(_meldung, style: wissenText)),
        if (letzter != null) ...[
          const SizedBox(height: 10),
          _FundKarte(_g.funde[letzter]),
        ],
        const SizedBox(height: 12),
        if (tipp != null) ...[
          Text('Tipp: ${_g.funde[tipp].tipp}', style: wissenText),
          const SizedBox(height: 10),
          OutlinedButton(
            style: _rand,
            onPressed: () => setState(() => _zeige(tipp)),
            child: const Text('Stelle zeigen'),
          ),
        ] else if (!fertig)
          OutlinedButton(
            style: _rand,
            onPressed: _naechsterTipp,
            child: const Text('Einen Tipp bitte'),
          ),
        if (_gefunden.length > 1) ...[
          const WissenTitel('Deine Funde'),
          for (final i in _gefunden)
            if (i != letzter)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _FundKarte(_g.funde[i]),
              ),
        ],
        const WissenTitel('Das Bild'),
        Text('${_g.maler}. ${_g.ort}.', style: wissenText),
        const SizedBox(height: 8),
        for (final (name, url) in _g.quellen) QuelleLink(name, url),
        QuelleLink(
            'Bild in allen Größen, gemeinfrei, Wikimedia Commons', _g.seite),
      ];

  static final _rand = OutlinedButton.styleFrom(
    foregroundColor: Colors.white,
    minimumSize: const Size.fromHeight(50),
    side: const BorderSide(color: Colors.white24),
  );

  Widget _bildfeld(double platz) => Semantics(
        image: true,
        label: 'Gemälde ${_g.titel}. Zum Vergrößern mit zwei Fingern ziehen. '
            'Mit „Einen Tipp bitte“ geht es auch ohne Suchen.',
        child: ClipRect(
          child: ColoredBox(
            color: const Color(0xFF0D0E11),
            child: LayoutBuilder(builder: (context, box) {
              final breite = box.maxWidth;
              // Tall paintings stay narrower so that all of it is seen.
              final hoehe = min(breite / _g.verhaeltnis, platz);
              final feld = Size(hoehe * _g.verhaeltnis, hoehe);
              return SizedBox(
                width: breite,
                height: hoehe,
                child: InteractiveViewer(
                  transformationController: _blick,
                  maxScale: 10,
                  child: Center(
                    child: GestureDetector(
                      onTapUp: (d) => _tipp(d.localPosition, feld),
                      child: SizedBox.fromSize(
                        size: feld,
                        child: Stack(fit: StackFit.expand, children: [
                          WissenBild(_g.bild, fit: BoxFit.fill),
                          Image.network(
                            _g.gross,
                            fit: BoxFit.fill,
                            excludeFromSemantics: true,
                            frameBuilder: (_, bild, frame, sofort) =>
                                AnimatedOpacity(
                              opacity: frame == null && !sofort ? 0 : 1,
                              duration: const Duration(milliseconds: 250),
                              child: bild,
                            ),
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                          for (final i in _gefunden)
                            _rahmen(_g.funde[i], feld, i == _letzter),
                        ]),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      );

  Widget _rahmen(GemaeldeFund f, Size feld, bool neu) => Positioned(
        left: f.links * feld.width,
        top: f.oben * feld.height,
        width: (f.rechts - f.links) * feld.width,
        height: (f.unten - f.oben) * feld.height,
        child: IgnorePointer(
          // Keeps the frame thin while the picture is enlarged.
          child: AnimatedBuilder(
            animation: _blick,
            builder: (context, _) {
              final zoom = _blick.value.getMaxScaleOnAxis();
              return DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6 / zoom),
                  border: Border.all(
                      color: neu ? wissenGold : Colors.white70,
                      width: (neu ? 2.5 : 1.5) / zoom),
                ),
              );
            },
          ),
        ),
      );
}

class _FundKarte extends StatelessWidget {
  const _FundKarte(this.fund);
  final GemaeldeFund fund;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.vorhang,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fund.titel,
                  style: const TextStyle(
                      color: wissenGold,
                      fontSize: 17,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(fund.text, style: wissenText),
            ],
          ),
        ),
      );
}
