import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/phone_sound.dart';
import 'package:weltenbibliothek/widgets/android_voice_recorder.dart';

void main() {
  test('a voice message plays loud, and in a livestream keeps its settings',
      () {
    final alone = PhoneSound.voiceMessage(live: false, speaker: false).android;
    expect(alone.audioMode, ap.AndroidAudioMode.normal);
    // Equal to the defaults would mean that Android is never told.
    expect(alone, isNot(const ap.AudioContextAndroid()));
    final live = PhoneSound.voiceMessage(live: true, speaker: true).android;
    expect(live.audioMode, ap.AndroidAudioMode.inCommunication);
    expect(live.isSpeakerphoneOn, isTrue);
    expect(live.audioFocus, ap.AndroidAudioFocus.none);
  });

  test('a dead microphone is restarted at most twice', () {
    final w = DeadMicWatch();
    var restarts = 0;
    for (var i = 0; i < 60; i++) {
      if (w.tick(on: true, level: 0)) restarts++;
    }
    expect(restarts, DeadMicWatch.tries);
    w.tick(on: true, level: 0.01);
    restarts = 0;
    for (var i = 0; i < DeadMicWatch.ticks; i++) {
      if (w.tick(on: true, level: 0)) restarts++;
    }
    expect(restarts, 1);
  });

  test('a muted or unknown microphone is left alone', () {
    final w = DeadMicWatch();
    for (var i = 0; i < 40; i++) {
      expect(w.tick(on: false, level: 0), isFalse);
      expect(w.tick(on: true, level: null), isFalse);
    }
  });

  test('only a recording without any sound counts as silent', () {
    expect(AndroidVoiceRecorder.isSilent(List.filled(10, 0)), isTrue);
    expect(AndroidVoiceRecorder.isSilent([...List.filled(10, 0), 30]), isFalse);
    expect(AndroidVoiceRecorder.isSilent(const []), isFalse);
  });
}
