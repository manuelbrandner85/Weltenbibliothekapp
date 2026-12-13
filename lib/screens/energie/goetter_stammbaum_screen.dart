// Family tree of the Greek, Norse and Egyptian gods. One deity stands in the
// middle; a tap on a relative moves that one into the middle.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/goetter_wissen.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/energie/gott_wissen_karte.dart';
import '../../widgets/god_aura_avatar.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';

const _gold = Color(0xFFEBBE3A);

class GoetterStammbaumScreen extends StatefulWidget {
  const GoetterStammbaumScreen({super.key, this.start = 'Zeus'});

  final String start;

  @override
  State<GoetterStammbaumScreen> createState() => _GoetterStammbaumScreenState();
}

class _GoetterStammbaumScreenState extends State<GoetterStammbaumScreen> {
  static const _anfang = {
    'Griechisch': 'Zeus',
    'Nordisch': 'Odin',
    'Ägyptisch': 'Osiris',
  };

  final _scroll = ScrollController();
  late String _name =
      goetterBaum.containsKey(widget.start) ? widget.start : 'Zeus';

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _zeige(String name) {
    setState(() => _name = name);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Widget _bild(String name, double size) => Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF1E1820),
          border: Border.all(color: _gold.withValues(alpha: 0.6)),
        ),
        child: goetterWissen.containsKey(name)
            ? GodPicture(name, size: size, fallback: _buchstabe(name, size))
            : _buchstabe(name, size),
      );

  Widget _buchstabe(String name, double size) => Center(
        child: Text(name.characters.first,
            textScaler: TextScaler.noScaling,
            style: TextStyle(
                color: _gold,
                fontSize: size * 0.45,
                fontWeight: FontWeight.w700)),
      );

  Widget _person(String name) => Semantics(
        button: true,
        label: '$name in die Mitte stellen',
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _zeige(name),
          child: SizedBox(
            width: 96,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _bild(name, 56),
                  const SizedBox(height: 4),
                  Text(name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _reihe(String titel, List<String> namen) => namen.isEmpty
      ? const SizedBox.shrink()
      : Column(
          children: [
            const SizedBox(height: 10),
            Text(titel,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 4),
            Wrap(
              alignment: WrapAlignment.center,
              children: [for (final n in namen) _person(n)],
            ),
          ],
        );

  @override
  Widget build(BuildContext context) {
    final k = goetterBaum[_name]!;
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF080609),
      appBar: const WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Stammbaum der Götter',
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final f in goetterFamilien)
                ChoiceChip(
                  label: Text(f),
                  selected: k.familie == f,
                  onSelected: (_) => _zeige(_anfang[f]!),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Tippe auf einen Namen, dann rückt er in die Mitte. Die alten '
            'Quellen sind sich nicht immer einig. Hier siehst du die '
            'verbreitetste Fassung.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 12),
          WBPanel(
            world: WBWorld.energie,
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  _reihe('Eltern', k.eltern),
                  const SizedBox(height: 12),
                  _bild(_name, 112),
                  const SizedBox(height: 8),
                  Text(_name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: _gold,
                          fontSize: 22,
                          fontWeight: FontWeight.w700)),
                  if (k.wer.isNotEmpty)
                    Text(k.wer,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15, height: 1.4)),
                  _reihe('Verbunden mit', k.partner),
                  _reihe('Kinder', kinderVon(_name)),
                  _reihe('Geschwister', geschwisterVon(_name)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          GottWissenKarte(_name, key: ValueKey(_name), stammbaum: false),
        ],
      ),
    );
  }
}
