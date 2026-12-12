// Whether a live call holds the phone's audio right now.
//
// Android keeps one audio mode and one speaker switch for the whole phone.
// A live call sets "in communication" and the loudspeaker; any sound of the
// app that resets them sends the call to the quiet earpiece. Sounds that
// have to set them (see SpiritSound.stayAwake) ask here first.

class LiveAudioState {
  LiveAudioState._();

  static final Map<Object, bool> _calls = {};

  /// True while at least one live call is connected or reconnecting.
  static bool get active => _calls.isNotEmpty;

  /// True when a connected call plays through the loudspeaker.
  static bool get speaker => _calls.values.any((s) => s);

  /// [owner] is in a call; [speaker] tells whether it uses the loudspeaker.
  static void hold(Object owner, {required bool speaker}) =>
      _calls[owner] = speaker;

  static void release(Object owner) => _calls.remove(owner);
}
