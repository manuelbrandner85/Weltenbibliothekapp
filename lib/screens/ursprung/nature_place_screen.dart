// "Naturorte": a landscape with its real sound, off after a chosen time.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/spirit_sound.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/live/live_picture.dart';
import '../../widgets/wb/wb_ambient.dart';
import '../../widgets/wb/wb_world_home.dart';

class NaturePlace {
  const NaturePlace(this.name, this.sound);

  final String name;
  final WBSound sound;

  String get asset => 'assets/live/nature_${sound.name}.webp';
}

const naturePlaces = [
  NaturePlace('Wald am Morgen', WBSound.wald),
  NaturePlace('Meer in der Nacht', WBSound.meer),
  NaturePlace('Regen auf der Hütte', WBSound.regen),
  NaturePlace('Bergsee', WBSound.bergsee),
];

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
                  child: LivePicture(
                    p.asset,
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
    final ok = await _ambient.play(widget.place.sound, volume: 0.8);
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
        body: LivePicture(
          widget.place.asset,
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
                      style: IconButton.styleFrom(
                          backgroundColor: Colors.black54),
                      tooltip: 'Zurück',
                      onPressed: () => Navigator.of(context).pop(),
                      icon:
                          const Icon(Icons.arrow_back, color: Colors.white),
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
                      style: const TextStyle(
                          color: Colors.white, fontSize: 18),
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
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
