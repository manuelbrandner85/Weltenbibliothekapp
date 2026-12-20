// Three ancient mysteries to walk through. Every station keeps apart what a
// source tells and what nobody ever told.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/verborgene_lehren/mysterien.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../../widgets/wb/wb_box_decoration.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../shared/akten/akten_screen.dart' show AktenBildKarte;
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import 'lehr_bausteine.dart';

class MysterienScreen extends StatelessWidget {
  const MysterienScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.energie,
        title: 'Mysterienschulen',
        children: [
          const Text(
            'Drei geheime Feiern der Antike. Du gehst Station für Station '
            'mit. An jeder Station steht, was eine alte Quelle erzählt und '
            'was verschwiegen wurde.',
            style: lehrText,
          ),
          const SizedBox(height: 8),
          for (final w in mysterienWege)
            BildZeile(
              oben: w.ort,
              titel: w.name,
              unter: w.kurz,
              bild: w.stationen.first.bild.datei,
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute(builder: (_) => MysterienWegScreen(weg: w)),
              ),
            ),
        ],
      );
}

/// One walk: an opening page, the stations and what came after.
class MysterienWegScreen extends StatefulWidget {
  const MysterienWegScreen({super.key, required this.weg, this.start = 0});

  final MysterienWeg weg;

  /// 0 is the opening page, then one page per station, then the end.
  final int start;

  @override
  State<MysterienWegScreen> createState() => _MysterienWegScreenState();
}

class _MysterienWegScreenState extends State<MysterienWegScreen> {
  late int _seite = widget.start;

  MysterienWeg get _w => widget.weg;
  int get _letzte => _w.stationen.length + 1;

  void _geh(int seite) => setState(() => _seite = seite);

  @override
  Widget build(BuildContext context) => WBSubPage(
        key: ValueKey(_seite),
        world: WBWorld.energie,
        title: _w.name,
        children: [
          if (_seite == 0)
            ..._anfang()
          else if (_seite == _letzte)
            ..._ende()
          else
            ..._station(_w.stationen[_seite - 1]),
          const SizedBox(height: 10),
          if (_seite < _letzte)
            LehrKnopf(
              _seite == 0
                  ? 'Losgehen'
                  : _seite == _letzte - 1
                      ? 'Was danach kam'
                      : 'Weiter: ${_w.stationen[_seite].titel}',
              onTap: () => _geh(_seite + 1),
            ),
          if (_seite > 0) ...[
            const SizedBox(height: 4),
            TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: Colors.white70,
                  minimumSize: const Size(48, 48)),
              onPressed: () => _geh(_seite == _letzte ? 0 : _seite - 1),
              child: Text(_seite == _letzte ? 'Noch einmal gehen' : 'Zurück'),
            ),
          ],
        ],
      );

  List<Widget> _anfang() => [
        Text(_w.kurz, style: lehrOriginal),
        const SizedBox(height: 14),
        AktenBildKarte(WBWorld.energie, _w.stationen.first.bild),
        LehrKasten(titel: 'Was wir wissen können', text: _w.vorab),
      ];

  List<Widget> _station(MysterienStation s) => [
        Text('Station $_seite von ${_w.stationen.length}',
            style: const TextStyle(color: lehrGold, fontSize: 14)),
        const SizedBox(height: 4),
        Semantics(
          header: true,
          child: Text(s.titel,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  height: 1.25,
                  fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 10),
        Text(s.gang, style: lehrOriginal),
        const SizedBox(height: 16),
        AktenBildKarte(WBWorld.energie, s.bild),
        LehrKasten(
          titel: 'Das sagen die Quellen',
          text: s.belegt,
          unten: OriginalKnopf.fund(s.fund),
        ),
        LehrKasten(titel: 'Das wissen wir nicht', text: s.offen),
      ];

  List<Widget> _ende() => [
        Text(_w.danach, style: lehrOriginal),
        if (_w.weiter.isNotEmpty) ...[
          const WissenTitel('In der App weiterlesen'),
          for (final e in _w.weiter.entries) LehrWeg(e.key, e.value),
        ],
        const WissenTitel('Quellen'),
        for (final q in _w.quellen) QuelleLink(q.name, q.url),
      ];
}
