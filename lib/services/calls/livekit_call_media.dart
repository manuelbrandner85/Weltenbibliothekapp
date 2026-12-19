import 'package:flutter/foundation.dart';

import '../livekit_call_service.dart';
import 'call_api.dart';
import 'call_session.dart';

/// World name of private calls in the shared LiveKit service (the bar at the
/// top uses it to reopen the call screen instead of a live room).
const String callWorld = 'anruf';

/// A call's sound and picture through the app's LiveKit service.
class LiveKitCallMedia implements CallMedia {
  LiveKitCallMedia(this.svc);
  final LiveKitCallService svc;

  @override
  void addListener(VoidCallback listener) => svc.addListener(listener);
  @override
  void removeListener(VoidCallback listener) => svc.removeListener(listener);

  @override
  Future<void> join({
    required String room,
    required bool video,
    required String name,
    String? avatar,
  }) async {
    // Muting keeps the microphone open (nothing is sent), so the call
    // screen can say "Du bist stumm" when the person speaks while muted.
    svc.keepMicOpenOnMute = true;
    try {
      await svc.joinRoom(
        roomName: room,
        world: callWorld,
        displayName: name,
        avatarUrl: avatar,
        // Never "sound only": a voice call may turn into a video call at
        // any moment (camera button), and the other side's picture must
        // come through then. The camera simply stays off at the start.
        audioOnly: false,
        // A voice call starts at the ear, a video call on the loudspeaker.
        speaker: video,
      );
    } catch (_) {
      final err = svc.errorMessage;
      throw CallError(err != null && err.trim().isNotEmpty
          ? err
          : 'Die Verbindung hat nicht geklappt. Bitte versuche es noch einmal.');
    }
    if (video && !svc.cameraEnabled) {
      try {
        await svc.toggleCamera();
      } catch (_) {/* sound works without the camera */}
    }
  }

  @override
  Future<void> leave() => svc.leaveRoom();
  @override
  bool get connected => svc.isConnected;
  @override
  int get remoteCount => svc.remoteParticipantCount;
  @override
  bool get micOn => svc.micEnabled;
  @override
  bool get cameraOn => svc.cameraEnabled;
  @override
  bool get speakerOn => svc.speakerOn;
  @override
  Future<void> toggleMic() => svc.toggleMicrophone();
  @override
  Future<void> toggleCamera() async {
    // A weak network may have switched to sound only; turning the camera
    // on is a clear wish for pictures again.
    if (!svc.cameraEnabled && svc.audioOnlyMode) {
      await svc.toggleAudioOnlyMode();
    }
    await svc.toggleCamera();
  }

  @override
  Future<void> setSpeaker(bool on) => svc.setSpeaker(on);
  @override
  Future<void> flipCamera() => svc.switchCamera();
}
