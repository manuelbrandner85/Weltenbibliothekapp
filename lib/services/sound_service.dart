import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart'
    if (dart.library.html) '../stubs/audioplayers_stub.dart';

import 'tone_wav.dart';

/// v15.13 - Production-Ready Sound Service
/// Provides tap sounds, unlock sounds, and other audio feedback
///
/// ✅ ECHTE AUDIO-IMPLEMENTIERUNG
/// - Nutzt audioplayers package
/// - Cached audio players für Performance
/// - Fallback zu Debug-Logs bei Fehlern
class SoundService {
  // Singleton Pattern
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  // Audio Player Pool für parallele Sounds
  final List<AudioPlayer> _playerPool = [];
  static const int _maxPlayers = 5;

  // The sounds are computed on the phone, so they also work offline.
  static const Map<String, List<double>> _signals = {
    'tap': [880],
    'unlock': [523.25, 659.25, 783.99, 1046.5],
    'achievement': [659.25, 783.99, 1046.5],
    'game_score': [783.99],
    'game_bonus': [783.99, 1046.5],
    'game_fail': [392, 293.66],
  };
  static final Map<String, Uint8List> _wavs = {};

  static BytesSource _signal(String name, {double pitch = 1.0}) =>
      BytesSource(
        _wavs.putIfAbsent(
            '$name@$pitch',
            () => signalWav([
                  for (final hz in _signals[name]!) hz * pitch,
                ])),
        mimeType: 'audio/wav',
      );

  /// Initialisiere Sound Service (optional, wird lazy initialisiert)
  Future<void> initialize() async {
    try {
      // Pre-load player pool
      for (int i = 0; i < _maxPlayers; i++) {
        _playerPool.add(AudioPlayer());
      }

      if (kDebugMode) {
        debugPrint('🔊 SoundService initialized with $_maxPlayers players');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ SoundService initialization failed: $e');
      }
    }
  }

  /// Play tap sound with variable pitch
  static Future<void> playTapSound({double pitch = 1.0}) async {
    try {
      final player = _instance._getAvailablePlayer();
      if (player == null) {
        if (kDebugMode) debugPrint('⚠️ No available audio player');
        return;
      }

      await player.play(_signal('tap', pitch: pitch));
      player.setVolume(0.5); // Moderate volume

      if (kDebugMode) {
        debugPrint('🔊 Playing tap sound (pitch: $pitch)');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error playing tap sound: $e');
      }
    }
  }

  /// Play unlock sound when Easter Egg is triggered
  static Future<void> playUnlockSound() async {
    try {
      final player = _instance._getAvailablePlayer();
      if (player == null) return;

      await player.play(_signal('unlock'));
      player.setVolume(0.7); // Louder for important events

      if (kDebugMode) {
        debugPrint('🔊 Playing unlock sound (WHOOSH!)');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error playing unlock sound: $e');
      }
    }
  }

  /// Play achievement unlock sound
  static Future<void> playAchievementSound() async {
    try {
      final player = _instance._getAvailablePlayer();
      if (player == null) return;

      await player.play(_signal('achievement'));
      player.setVolume(0.8); // High volume for achievements

      if (kDebugMode) {
        debugPrint('🔊 Playing achievement unlock sound');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error playing achievement sound: $e');
      }
    }
  }

  /// Play mini-game sound effects
  static Future<void> playGameSound(String type) async {
    try {
      final player = _instance._getAvailablePlayer();
      if (player == null) return;

      // Map game sound types to assets
      String sound;
      switch (type.toLowerCase()) {
        case 'score':
        case 'point':
          sound = 'game_score';
          break;
        case 'bonus':
        case 'powerup':
          sound = 'game_bonus';
          break;
        case 'fail':
        case 'gameover':
          sound = 'game_fail';
          break;
        default:
          sound = 'tap';
      }

      await player.play(_signal(sound));
      player.setVolume(0.6);

      if (kDebugMode) {
        debugPrint('🔊 Playing game sound: $type');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error playing game sound: $e');
      }
    }
  }

  /// Get available audio player from pool
  AudioPlayer? _getAvailablePlayer() {
    try {
      // Initialize pool if empty
      if (_playerPool.isEmpty) {
        for (int i = 0; i < _maxPlayers; i++) {
          _playerPool.add(AudioPlayer());
        }
      }

      // Find idle player
      for (final player in _playerPool) {
        if (player.state != PlayerState.playing) {
          return player;
        }
      }

      // All players busy, return first one (will interrupt current sound)
      return _playerPool.first;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ Error getting audio player: $e');
      }
      return null;
    }
  }

  /// Dispose all audio players
  void dispose() {
    for (final player in _playerPool) {
      player.dispose();
    }
    _playerPool.clear();

    if (kDebugMode) {
      debugPrint('🔊 SoundService disposed');
    }
  }

  /// Play custom sound from URL or asset path
  static Future<void> playCustomSound(String soundUrl,
      {double volume = 0.5}) async {
    try {
      final player = _instance._getAvailablePlayer();
      if (player == null) return;

      await player.play(UrlSource(soundUrl));
      player.setVolume(volume);

      if (kDebugMode) {
        debugPrint('🔊 Playing custom sound: $soundUrl');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error playing custom sound: $e');
      }
    }
  }
}
