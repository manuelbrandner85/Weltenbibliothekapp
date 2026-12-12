import 'package:audioplayers/audioplayers.dart' as ap;
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/services/live_audio_state.dart';
import 'package:weltenbibliothek/services/spirit_sound.dart';

void main() {
  test('a practice sound keeps the call on the loudspeaker', () {
    final a =
        SpiritSound.stayAwakeContext(liveCall: true, speaker: true).android;
    expect(a.audioMode, ap.AndroidAudioMode.inCommunication);
    expect(a.isSpeakerphoneOn, isTrue);
    expect(a.audioFocus, ap.AndroidAudioFocus.none);
    expect(a.stayAwake, isTrue);
  });

  test('without a call nothing changes', () {
    final a =
        SpiritSound.stayAwakeContext(liveCall: false, speaker: true).android;
    expect(a.audioMode, ap.AndroidAudioMode.normal);
    expect(a.isSpeakerphoneOn, isFalse);
  });

  test('calls are counted per owner', () {
    final call = Object(), mentor = Object();
    expect(LiveAudioState.active, isFalse);
    LiveAudioState.hold(call, speaker: true);
    LiveAudioState.hold(mentor, speaker: false);
    expect(LiveAudioState.speaker, isTrue);
    LiveAudioState.release(call);
    expect(LiveAudioState.active, isTrue);
    expect(LiveAudioState.speaker, isFalse);
    LiveAudioState.release(mentor);
    expect(LiveAudioState.active, isFalse);
  });
}
