import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:just_audio/just_audio.dart';

import '../cinematic/wb_remote_asset.dart';
import 'wb_box_decoration.dart';
import 'wb_tabs.dart';

/// Real recordings that loop in the background.
enum WBSound {
  stille('Stille'),
  regen('Regen'),
  feuer('Feuer'),
  klangschale('Klangschale'),
  gong('Gong'),
  trommel('Trommel'),
  wald('Wald'),
  meer('Meer'),
  bergsee('Bergsee');

  const WBSound(this.label);
  final String label;

  String get asset => 'assets/audio/ambient/$name.m4a';
}

/// Points [player] at [asset]: bundled file or the cached download.
Future<void> wbSetAudio(AudioPlayer player, String asset) async {
  final path = await WBRemoteAsset.fileIfNotBundled(asset);
  if (path == null) {
    await player.setAsset(asset);
  } else {
    await player.setFilePath(path);
  }
}

/// Loops one background sound.
class WBAmbient {
  final AudioPlayer _player = AudioPlayer();
  int _request = 0;
  bool _disposed = false;

  /// Beats per minute of the drum recording.
  static const double drumBpm = 240.0;

  /// False if the sound cannot be loaded (no internet at the first use).
  Future<bool> play(
    WBSound sound, {
    double volume = 0.5,
    double speed = 1,
  }) =>
      _loop(
        sound == WBSound.stille
            ? null
            : () => wbSetAudio(_player, sound.asset),
        volume,
        speed,
      );

  /// Loops a recording below pages_extra/, loaded once and then cached.
  Future<bool> playPages(String datei, {double volume = 0.5}) => _loop(
        () async {
          final file = await DefaultCacheManager()
              .getSingleFile('${WBRemoteAsset.pagesBase}/$datei');
          await _player.setFilePath(file.path);
        },
        volume,
        1,
      );

  Future<bool> _loop(
    Future<void> Function()? load,
    double volume,
    double speed,
  ) async {
    final request = ++_request;
    try {
      await _player.stop();
      if (load == null) return true;
      await load();
      if (_disposed || request != _request) return true;
      await _player.setLoopMode(LoopMode.one);
      await _player.setVolume(volume);
      await _player.setSpeed(speed);
      if (_disposed || request != _request) return true;
      // Completes only when the sound stops.
      _player.play().ignore();
      return true;
    } catch (_) {
      return _disposed || request != _request;
    }
  }

  Future<void> stop() => play(WBSound.stille);

  void dispose() {
    _disposed = true;
    _request++;
    _player.dispose().ignore();
  }
}

/// Choice of the background sound with the source note the fire needs.
class WBSoundPicker extends StatelessWidget {
  const WBSoundPicker({
    super.key,
    required this.world,
    required this.selected,
    required this.onSelected,
  });

  final WBWorld world;
  final WBSound selected;
  final ValueChanged<WBSound> onSelected;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Klang im Hintergrund',
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          WBTabs(
            world: world,
            labels: [for (final s in WBSound.values) s.label],
            selected: selected.index,
            onSelected: (i) => onSelected(WBSound.values[i]),
          ),
          if (selected == WBSound.feuer)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Aufnahme: „Campfire sound ambience“ von Glaneur de sons, '
                'Wikimedia Commons, CC BY 3.0, gekürzt.',
                style: TextStyle(color: Colors.white60, fontSize: 14),
              ),
            ),
        ],
      );
}
