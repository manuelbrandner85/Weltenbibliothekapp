// VoiceMessageSender - shared send flow for chat voice messages.
//
// One instance per chat screen. It uploads the recorded file, then posts the
// chat message. Every step has a time limit, so the user never waits on an
// endless spinner: on failure the recording is kept and can be sent again.

import 'dart:async';

import 'package:flutter/foundation.dart';

/// A finished recording from the voice recorder sheet.
class VoiceRecording {
  final String path;
  final Duration duration;

  /// Loudness for the player, see voice_wave.dart. Null when unknown.
  final String? wave;
  const VoiceRecording(this.path, this.duration, {this.wave});
}

/// Upload error with the HTTP status of the worker (0 = no response).
class VoiceUploadException implements Exception {
  final int status;
  final String message;
  const VoiceUploadException(this.status, this.message);

  @override
  String toString() => 'VoiceUploadException($status): $message';
}

enum VoiceSendPhase { idle, uploading, sending, failed }

/// Uploads the file at [path] and returns its public URL.
typedef VoiceUploadFn = Future<String> Function(
    String path, void Function(double progress) onProgress);

/// Posts the chat message that points to [url].
typedef VoicePostFn = Future<void> Function(String url, Duration duration);

/// Deletes the local recording once it is no longer needed.
typedef VoiceCleanupFn = Future<void> Function(String path);

class VoiceMessageSender extends ChangeNotifier {
  final VoiceUploadFn upload;
  final VoicePostFn post;
  final VoiceCleanupFn? cleanup;
  final Duration uploadTimeout;
  final Duration postTimeout;

  VoiceMessageSender({
    required this.upload,
    required this.post,
    this.cleanup,
    this.uploadTimeout = const Duration(seconds: 45),
    this.postTimeout = const Duration(seconds: 20),
  });

  VoiceSendPhase _phase = VoiceSendPhase.idle;
  double _progress = 0;
  String? _error;
  VoiceRecording? _pending;
  // Uploaded URL is kept, so a retry after a failed post does not upload again.
  String? _uploadedUrl;
  bool _disposed = false;

  VoiceSendPhase get phase => _phase;
  double get progress => _progress;
  String? get error => _error;
  VoiceRecording? get pending => _pending;
  bool get busy =>
      _phase == VoiceSendPhase.uploading || _phase == VoiceSendPhase.sending;

  /// Sends [recording]. Returns true when the message is in the chat.
  Future<bool> send(VoiceRecording recording) {
    if (busy) return Future.value(false);
    if (_pending != null && !identical(_pending, recording)) {
      // A new recording replaces a failed one.
      _deleteFile(_pending!.path);
      _uploadedUrl = null;
    }
    _pending = recording;
    return _run();
  }

  /// Tries the failed recording again.
  Future<bool> retry() {
    final p = _pending;
    if (p == null || busy) return Future.value(false);
    return _run();
  }

  /// Drops the failed recording.
  void discard() {
    if (busy) return;
    final p = _pending;
    _pending = null;
    _uploadedUrl = null;
    _error = null;
    _progress = 0;
    _phase = VoiceSendPhase.idle;
    if (p != null) _deleteFile(p.path);
    _notify();
  }

  Future<bool> _run() async {
    final rec = _pending!;
    _error = null;
    try {
      var url = _uploadedUrl;
      if (url == null) {
        _phase = VoiceSendPhase.uploading;
        _progress = 0;
        _notify();
        url = await upload(rec.path, (p) {
          _progress = p.clamp(0.0, 1.0);
          _notify();
        }).timeout(uploadTimeout);
        _uploadedUrl = url;
      }
      _phase = VoiceSendPhase.sending;
      _progress = 1;
      _notify();
      await post(url, rec.duration).timeout(postTimeout);
      _pending = null;
      _uploadedUrl = null;
      _phase = VoiceSendPhase.idle;
      _progress = 0;
      _notify();
      _deleteFile(rec.path);
      return true;
    } catch (e) {
      _phase = VoiceSendPhase.failed;
      _error = describeError(e, uploaded: _uploadedUrl != null);
      _notify();
      return false;
    }
  }

  /// Short German message that says what to do.
  static String describeError(Object e, {bool uploaded = false}) {
    if (e is TimeoutException) {
      return 'Das Senden dauert zu lange. Prüfe deine Verbindung und sende nochmal.';
    }
    if (e is VoiceUploadException) {
      switch (e.status) {
        case 401:
          return 'Du bist nicht angemeldet. Starte die App neu und sende nochmal.';
        case 413:
          return 'Die Aufnahme ist zu groß. Nimm eine kürzere auf.';
        case 415:
          return 'Die Aufnahme ist kein gültiges Tonformat. Nimm sie neu auf.';
        case 429:
          return e.message.isNotEmpty
              ? e.message
              : 'Zu viele Uploads. Warte kurz und sende nochmal.';
        case 0:
          return 'Keine Verbindung. Prüfe dein Internet und sende nochmal.';
      }
      return 'Hochladen hat nicht geklappt. Sende nochmal.';
    }
    final text = e.toString();
    if (text.contains('SocketException') ||
        text.contains('ClientException') ||
        text.contains('HandshakeException')) {
      return 'Keine Verbindung. Prüfe dein Internet und sende nochmal.';
    }
    return uploaded
        ? 'Die Nachricht konnte nicht gesendet werden. Sende nochmal.'
        : 'Hochladen hat nicht geklappt. Sende nochmal.';
  }

  void _deleteFile(String path) {
    final c = cleanup;
    if (c == null) return;
    c(path).catchError((_) {});
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
