// What every running practice needs: a countdown that follows the clock and
// its sounds.

import 'dart:async';

import '../widgets/wb/wb_ambient.dart';
import 'spirit_sound.dart';

/// Countdown by end time. A phone that sleeps for a moment never stretches it.
class PracticeClock {
  PracticeClock(this.total) : _left = total;

  final Duration total;
  Duration _left;
  DateTime? _end;

  bool get running => _end != null;

  void start([DateTime? now]) =>
      _end ??= (now ?? DateTime.now()).add(_left);

  void pause([DateTime? now]) {
    _left = left(now);
    _end = null;
  }

  Duration left([DateTime? now]) {
    final end = _end;
    if (end == null) return _left;
    final d = end.difference(now ?? DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  /// Rounded up, so 0 really means over.
  int secondsLeft([DateTime? now]) => (left(now).inMilliseconds / 1000).ceil();

  int elapsed([DateTime? now]) => total.inSeconds - secondsLeft(now);

  /// 0 to 1.
  double progress([DateTime? now]) => total == Duration.zero
      ? 1
      : 1 - left(now).inMilliseconds / total.inMilliseconds;
}

String clockText(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// Volume that fades to silence over the last [over] seconds.
double fadedVolume(double volume, int secondsLeft, {int over = 15}) =>
    secondsLeft >= over ? volume : volume * secondsLeft / over;

/// Gong, background sound, voice and "stay awake" of one practice page.
/// The players are only created at the first sound.
class PracticeAudio {
  SpiritSound? _sound;
  WBAmbient? _ambient;
  Timer? _ring;
  bool _disposed = false;
  int _silenced = 0;

  SpiritSound get _s => _sound ??= SpiritSound();

  /// Timer and sounds go on when the screen turns dark.
  void begin() {
    if (_disposed) return;
    _ring?.cancel();
    _s.stayAwake().ignore();
  }

  /// False if the sound could not be loaded.
  Future<bool> loop(WBSound sound, {double volume = 0.4, double speed = 1}) {
    if (_disposed || (sound == WBSound.stille && _ambient == null)) {
      return Future.value(true);
    }
    return (_ambient ??= WBAmbient()).play(sound, volume: volume, speed: speed);
  }

  Future<bool> strike([WBSound sound = WBSound.gong]) =>
      _disposed ? Future.value(true) : _s.strike(sound);

  /// False without a voice on this device.
  Future<bool> speak(String text, {double rate = 0.42}) async {
    if (_disposed) return true;
    final silenced = _silenced;
    final ok = await _s.speak(text, rate: rate);
    // The page was closed while the voice was getting ready.
    if (_disposed) await _sound?.stop();
    return ok || silenced != _silenced;
  }

  void silenceVoice() {
    _silenced++;
    _sound?.stop().ignore();
  }

  /// Pause or stop: everything is quiet and the phone may sleep.
  void hush() {
    _ring?.cancel();
    silenceVoice();
    _ambient?.stop().ignore();
    _sound?.sleep().ignore();
  }

  /// End of a practice: the background stops, the gong rings out.
  Future<bool> finish() async {
    _silenced++;
    _ambient?.stop().ignore();
    _ring?.cancel();
    _ring = Timer(const Duration(seconds: 20), () => _sound?.sleep().ignore());
    await _sound?.stop();
    return strike();
  }

  void dispose() {
    _disposed = true;
    _silenced++;
    _ring?.cancel();
    _sound?.dispose();
    _ambient?.dispose();
  }
}
