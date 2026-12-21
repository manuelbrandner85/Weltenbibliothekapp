// Weltenbibliothek 7.0, item 29 "Lebendiges Wissensuniversum": a navigable
// map of how the content of the app hangs together across the worlds.
//
// Every article, lesson, symbol, book, place and file of the app is a star;
// stars that share telling words are linked (see WeltenIndex.nachbarn). The
// page shows one star in the middle with its strongest neighbours around it.
// Tapping a neighbour moves the middle there, the path walked so far stays
// visible and leads back. Nothing is stored and nothing is sent.

import 'dart:async';
import 'dart:math' as math;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_craft.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/wissensraum/welten_index.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'vier_welten_screen.dart';
import 'wr_index.dart';
import 'wr_stil.dart';

class UniversumScreen extends StatefulWidget {
  const UniversumScreen({super.key, this.thema, this.index});

  final String? thema;

  /// Index to use instead of the app's own one (tests).
  final WeltenIndex? index;

  @override
  State<UniversumScreen> createState() => _UniversumScreenState();
}

class _UniversumScreenState extends State<UniversumScreen> {
  final _eingabe = TextEditingController();
  WeltenIndex? _index;
  final _weg = <IndexEintrag>[];
  List<Nachbar> _nachbarn = const [];
  String? _nichts;
  final _zufall = math.Random();

  IndexEintrag? get _mitte => _weg.isEmpty ? null : _weg.last;

  @override
  void initState() {
    super.initState();
    _eingabe.text = widget.thema ?? '';
    final fertig = widget.index;
    if (fertig != null) {
      _index = fertig;
      _start(widget.thema ?? '');
    } else {
      unawaited(weltenIndexSpaeter().then((i) {
        if (!mounted) return;
        setState(() => _index = i);
        _start(widget.thema ?? '');
      }));
    }
  }

  @override
  void dispose() {
    _eingabe.dispose();
    super.dispose();
  }

  void _start(String thema) {
    final index = _index;
    if (index == null || thema.trim().length < 2) return;
    final funde = index.zuThema(thema);
    if (funde.isEmpty) {
      setState(() => _nichts = 'Zu „${thema.trim()}“ gibt es noch keinen '
          'Stern. Probiere ein anderes Wort oder einen Zufallsstern.');
      return;
    }
    _weg.clear();
    _gehe(funde.first);
  }

  void _gehe(IndexEintrag e) {
    final index = _index!;
    setState(() {
      _nichts = null;
      final schon = _weg.indexOf(e);
      if (schon >= 0) {
        _weg.removeRange(schon + 1, _weg.length);
      } else {
        _weg.add(e);
      }
      _nachbarn = index.nachbarn(e, hoechstens: 10);
    });
  }

  void _zufallsStern() {
    final index = _index;
    if (index == null || index.eintraege.isEmpty) return;
    // A star with neighbours in other worlds, so the walk can cross over.
    for (var i = 0; i < 30; i++) {
      final e = index.eintraege[_zufall.nextInt(index.eintraege.length)];
      final n = index.nachbarn(e, hoechstens: 6);
      if (n.any((x) => x.eintrag.welt != e.welt)) {
        _weg.clear();
        return _gehe(e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mitte = _mitte;
    return WBSubPage(
      world: WBWorld.neutral,
      title: 'Wissensuniversum',
      children: [
        if (mitte == null)
          WrKopf(
            foto: 'assets/images/tools/materie_netz.webp',
            text: 'Jeder Eintrag der App ist ein Stern. Sterne mit gemeinsamen '
                'Begriffen sind verbunden, auch über die Welten hinweg. Wähle '
                'einen Anfang und wandere von Stern zu Stern.'
                '${_index == null ? '' : ' ${_index!.eintraege.length} Sterne.'}',
          ),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _eingabe,
              textInputAction: TextInputAction.search,
              onSubmitted: _start,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Wo willst du anfangen?',
                hintStyle: const TextStyle(color: Colors.white60),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF15161A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Zufallsstern',
            onPressed: _index == null ? null : _zufallsStern,
            icon: const Icon(Icons.auto_awesome_rounded, color: Colors.white70),
          ),
        ]),
        const SizedBox(height: 12),
        if (_index == null)
          const Text('Die Sterne werden geordnet ...', style: wrLeise),
        if (_nichts != null) WrHinweis(_nichts!),
        if (mitte != null) ...[
          if (_weg.length > 1) _pfad(),
          _Sternbild(
            mitte: mitte,
            nachbarn: _nachbarn,
            onTap: _gehe,
          ),
          const SizedBox(height: 12),
          _mitteKarte(mitte),
          const SizedBox(height: 4),
          if (_nachbarn.isEmpty)
            const WrHinweis('Dieser Stern steht noch allein. Wähle einen '
                'anderen Anfang.'),
          if (_nachbarn.isNotEmpty) ...[
            const Text('Verbunden mit', style: wrTitel),
            const SizedBox(height: 8),
            for (final n in _nachbarn) _nachbarZeile(n),
          ],
        ],
      ],
    );
  }

  Widget _pfad() => SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _weg.length,
          separatorBuilder: (_, __) => const Icon(Icons.chevron_right_rounded,
              color: Colors.white38, size: 18),
          itemBuilder: (_, i) {
            final e = _weg[i];
            final letzter = i == _weg.length - 1;
            return Center(
              child: InkWell(
                onTap: letzter ? null : () => _gehe(e),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    e.treffer.titel,
                    style: TextStyle(
                      color: letzter ? wrHell(e.welt) : Colors.white60,
                      fontSize: 14,
                      fontWeight: letzter ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _mitteKarte(IndexEintrag e) => WrKarte(
        welt: e.welt,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          WrWeltMarke(e.welt),
          const SizedBox(height: 6),
          Text(e.treffer.titel, style: wrTitel),
          const SizedBox(height: 2),
          Text(e.treffer.untertitel, style: wrLeise),
          const SizedBox(height: 8),
          Wrap(spacing: 4, children: [
            TextButton.icon(
              onPressed: () => e.treffer.oeffnen(context),
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: const Text('Öffnen'),
            ),
            TextButton.icon(
              onPressed: () => wrOeffne<void>(
                  context, VierWeltenScreen(thema: e.treffer.titel)),
              icon: const Icon(Icons.hub_rounded, size: 18),
              label: const Text('In allen vier Welten'),
            ),
          ]),
        ]),
      );

  Widget _nachbarZeile(Nachbar n) {
    final e = n.eintrag;
    return WrKarte(
      welt: e.welt,
      onTap: () => _gehe(e),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Row(children: [
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.treffer.titel,
                style: const TextStyle(color: Colors.white, fontSize: 15.5)),
            const SizedBox(height: 2),
            Text(
              '${wrWeltNamen[e.welt]} · verbunden über '
              '${n.gemeinsam.map(_index!.anzeige).join(', ')}',
              style: wrLeise,
            ),
          ]),
        ),
        IconButton(
          tooltip: 'Öffnen',
          onPressed: () => e.treffer.oeffnen(context),
          icon: const Icon(Icons.open_in_new_rounded,
              color: Colors.white54, size: 20),
        ),
      ]),
    );
  }
}

/// The middle star and its neighbours on a circle, lines by strength.
class _Sternbild extends StatelessWidget {
  const _Sternbild(
      {required this.mitte, required this.nachbarn, required this.onTap});

  final IndexEintrag mitte;
  final List<Nachbar> nachbarn;
  final ValueChanged<IndexEintrag> onTap;

  @override
  Widget build(BuildContext context) {
    const hoehe = 340.0;
    return Semantics(
      label: '${mitte.treffer.titel} mit ${nachbarn.length} Verbindungen',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: hoehe,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [Color(0xFF1A1D26), Color(0xFF0B0C10)],
              radius: 0.9,
            ),
          ),
          child: LayoutBuilder(builder: (context, c) {
            final mittelpunkt = Offset(c.maxWidth / 2, hoehe / 2);
            final r = math.min(c.maxWidth / 2 - 56, hoehe / 2 - 40);
            final staerkste = nachbarn.isEmpty
                ? 1.0
                : nachbarn.map((n) => n.staerke).reduce(math.max);
            final orte = <Offset>[
              for (var i = 0; i < nachbarn.length; i++)
                mittelpunkt +
                    Offset.fromDirection(
                        -math.pi / 2 + 2 * math.pi * i / nachbarn.length, r),
            ];
            return Stack(children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _Linien(
                    mittelpunkt,
                    orte,
                    [for (final n in nachbarn) n.staerke / staerkste],
                    [for (final n in nachbarn) wrWeltFarben[n.eintrag.welt]!],
                  ),
                ),
              ),
              for (var i = 0; i < nachbarn.length; i++)
                _knoten(orte[i], nachbarn[i].eintrag, klein: true),
              _knoten(mittelpunkt, mitte, klein: false),
            ]);
          }),
        ),
      ),
    );
  }

  Widget _knoten(Offset o, IndexEintrag e, {required bool klein}) {
    final breite = klein ? 100.0 : 132.0;
    final farbe = wrWeltFarben[e.welt]!;
    return Positioned(
      left: o.dx - breite / 2,
      top: o.dy - (klein ? 9 : 14),
      width: breite,
      child: GestureDetector(
        onTap: klein ? () => onTap(e) : null,
        child: Column(children: [
          Container(
            width: klein ? 18 : 28,
            height: klein ? 18 : 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: farbe,
              boxShadow: [
                BoxShadow(
                    color: farbe.withValues(alpha: 0.55),
                    blurRadius: klein ? 10 : 18),
              ],
            ),
          ),
          const SizedBox(height: 4),
          // A dark plate keeps the name readable where a line runs below.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xE6101318),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              e.treffer.titel,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: klein ? Colors.white70 : Colors.white,
                fontSize: klein ? 12 : 13.5,
                fontWeight: klein ? FontWeight.w400 : FontWeight.w600,
                height: 1.2,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Metal rods from the middle to each neighbour, anodised in the colour of
/// its world; a stronger link is a thicker rod.
class _Linien extends CustomPainter {
  _Linien(this.mitte, this.orte, this.staerken, this.farben)
      : super(repaint: WBCraftParts.ready);
  final Offset mitte;
  final List<Offset> orte;
  final List<double> staerken;
  final List<Color> farben;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < orte.length; i++) {
      craftRod(
          canvas,
          Path()
            ..moveTo(mitte.dx, mitte.dy)
            ..lineTo(orte[i].dx, orte[i].dy),
          2 + 3 * staerken[i],
          tint: farben[i],
          step: 16);
    }
  }

  @override
  bool shouldRepaint(_Linien old) => true;
}
