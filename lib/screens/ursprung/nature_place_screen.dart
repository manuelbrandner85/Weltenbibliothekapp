// "Naturorte": a landscape with its real sound, off after a chosen time.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/spirit_sound.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/live/live_picture.dart';
import '../../widgets/wb/wb_ambient.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/pages_bild.dart';
import '../../widgets/welten/wissen_bausteine.dart';

class NaturePlace {
  const NaturePlace(this.name, this.sound)
      : ton = '',
        bild = '',
        quellen = const [];

  /// Recording and photo below pages_extra/, with their sources.
  const NaturePlace.aufnahme(
    this.name, {
    required this.ton,
    required this.bild,
    required this.quellen,
  }) : sound = WBSound.stille;

  final String name;
  final WBSound sound;
  final String ton;
  final String bild;

  /// Text and address of the recording and the photo.
  final List<(String, String)> quellen;

  String get asset => 'assets/live/nature_${sound.name}.webp';
}

const naturePlaces = [
  NaturePlace('Wald am Morgen', WBSound.wald),
  NaturePlace('Meer in der Nacht', WBSound.meer),
  NaturePlace('Regen auf der Hütte', WBSound.regen),
  NaturePlace('Bergsee', WBSound.bergsee),
  NaturePlace.aufnahme(
    'Wasserfall in den Bergen',
    ton: 'ursprung/naturorte/wasserfall.m4a',
    bild: 'ursprung/draussen/wasserfall.webp',
    quellen: [
      (
        'Geräusch, Wasserfall Siklawica in der Tatra, alas23/sala, '
            'gemeinfrei, radio aporee',
        'https://archive.org/details/aporee_70170_81768'
      ),
      (
        'Foto, Der Wasserfall von Triberg im Schwarzwald. MargaritaGagina, '
            'CC BY-SA 4.0, Wikimedia Commons',
        'https://commons.wikimedia.org/wiki/File:Triberg_waterfall.jpg'
      ),
    ],
  ),
  NaturePlace.aufnahme(
    'Nachtwald mit Kauz',
    ton: 'ursprung/naturorte/nachtwald.m4a',
    bild: 'ursprung/draussen/nachtwald.webp',
    quellen: [
      (
        'Geräusch, Waldkauz in Suffolk, Peter Cusack, gemeinfrei, radio '
            'aporee',
        'https://archive.org/details/aporee_40802_46577'
      ),
      (
        'Foto, Die Milchstraße über einem Wald. Andy Schneider '
            'andyschneider, CC0, Wikimedia Commons',
        'https://commons.wikimedia.org/wiki/File:Milky_Way_above_trees_1_(Uns'
            'plash).jpg'
      ),
    ],
  ),
  NaturePlace.aufnahme(
    'Wüste in der Nacht',
    ton: 'ursprung/naturorte/wueste.m4a',
    bild: 'ursprung/draussen/wueste.webp',
    quellen: [
      (
        'Geräusch, Grillen in der Wüste von Arizona, John Hopkins, CC BY-SA '
            '3.0, radio aporee, gekürzt',
        'https://archive.org/details/aporee_4491_5870'
      ),
      (
        'Foto, Dünen im Sossusvlei in Namibia. Ikiwaner, GFDL 1.2, Wikimedia '
            'Commons',
        'https://commons.wikimedia.org/wiki/File:Sossusvlei.jpg'
      ),
    ],
  ),
  NaturePlace.aufnahme(
    'Höhle mit Tropfen',
    ton: 'ursprung/naturorte/hoehle.m4a',
    bild: 'ursprung/draussen/hoehle.webp',
    quellen: [
      (
        'Geräusch, Tropfen in einer Lavahöhle in Neuseeland, '
            'eleanor.l.cooper, gemeinfrei, radio aporee',
        'https://archive.org/details/aporee_51675_58977'
      ),
      (
        'Foto, Tropfsteine in der Kolbinger Höhle auf der Schwäbischen Alb. '
            'Olga Ernst, CC BY-SA 4.0, Wikimedia Commons',
        'https://commons.wikimedia.org/wiki/File:Kolbinger_H%C3%B6hle,_Tropfs'
            'teinh%C3%B6hle_(Schw%C3%A4bische_Alb).jpg'
      ),
    ],
  ),
  NaturePlace.aufnahme(
    'Moor am Morgen',
    ton: 'ursprung/naturorte/moor.m4a',
    bild: 'ursprung/draussen/moor.webp',
    quellen: [
      (
        'Geräusch, Rohrdommel und Vögel in einem Moor in Estland, John '
            'Grzinich, CC BY-SA 3.0, radio aporee, gekürzt',
        'https://archive.org/details/aporee_10176_12127'
      ),
      (
        'Foto, Das Oppenweher Moor in Nordrhein-Westfalen. Fährtenleser, CC '
            'BY-SA 4.0, Wikimedia Commons',
        'https://commons.wikimedia.org/wiki/File:Oppenweher_Moor_NRW,_01.jpg'
      ),
    ],
  ),
];

/// The photo of [place] over the full size, with [child] on top.
class _OrtBild extends StatelessWidget {
  const _OrtBild(this.place, {required this.shade, required this.child});

  final NaturePlace place;
  final double shade;
  final Widget child;

  @override
  Widget build(BuildContext context) => place.bild.isEmpty
      ? LivePicture(place.asset, shade: shade, child: child)
      : Stack(
          fit: StackFit.expand,
          children: [
            PagesBild(place.bild),
            ColoredBox(color: Colors.black.withValues(alpha: shade)),
            child,
          ],
        );
}

class NaturePlacesScreen extends StatelessWidget {
  const NaturePlacesScreen({super.key});

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.ursprung,
        title: 'Naturorte',
        children: [
          const Text(
            'Such dir einen Ort aus. Bild und Geräusch laufen, bis du gehst '
            'oder die Zeit um ist.',
            style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.4),
          ),
          for (final p in naturePlaces)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 170,
                  child: _OrtBild(
                    p,
                    shade: 0.2,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                              builder: (_) => NaturePlaceScreen(p)),
                        ),
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: Container(
                            width: double.infinity,
                            color: Colors.black54,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            child: Text(p.name,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 18)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
}

class NaturePlaceScreen extends StatefulWidget {
  const NaturePlaceScreen(this.place, {super.key});

  final NaturePlace place;

  @override
  State<NaturePlaceScreen> createState() => _NaturePlaceScreenState();
}

class _NaturePlaceScreenState extends State<NaturePlaceScreen> {
  final _ambient = WBAmbient();
  final _awake = SpiritSound();
  Timer? _off;
  int _minutes = 30;
  bool _playing = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _play();
  }

  @override
  void dispose() {
    _off?.cancel();
    _ambient.dispose();
    _awake.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    setState(() {
      _playing = true;
      _failed = false;
    });
    _setTimer(_minutes);
    _awake.stayAwake();
    final p = widget.place;
    final ok = p.ton.isEmpty
        ? await _ambient.play(p.sound, volume: 0.8)
        : await _ambient.playPages(p.ton, volume: 0.8);
    if (!ok && mounted) {
      _pause();
      setState(() => _failed = true);
    }
  }

  void _pause() {
    _off?.cancel();
    _ambient.stop();
    _awake.sleep();
    if (mounted) setState(() => _playing = false);
  }

  void _setTimer(int minutes) {
    _off?.cancel();
    _off = Timer(Duration(minutes: minutes), _pause);
    setState(() => _minutes = minutes);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: _OrtBild(
          widget.place,
          shade: 0.05,
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton.filled(
                      style:
                          IconButton.styleFrom(backgroundColor: Colors.black54),
                      tooltip: 'Zurück',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                color: Colors.black.withValues(alpha: 0.6),
                padding: EdgeInsets.fromLTRB(
                    16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _failed
                          ? 'Das Geräusch lädt nicht. Bitte prüf dein Internet.'
                          : widget.place.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              minimumSize: const Size(72, 48)),
                          onPressed: _playing ? _pause : _play,
                          child: Text(_playing ? 'Anhalten' : 'Abspielen'),
                        ),
                        for (final m in const [15, 30, 60])
                          ChoiceChip(
                            label: Text('$m Min.'),
                            selected: _minutes == m,
                            onSelected: (_) => _playing
                                ? _setTimer(m)
                                : setState(() => _minutes = m),
                          ),
                      ],
                    ),
                    for (final q in widget.place.quellen)
                      QuelleLink(q.$1, q.$2),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
