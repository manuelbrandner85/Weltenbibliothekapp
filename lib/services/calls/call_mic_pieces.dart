// Short pieces of the own microphone for the summary after a call.
//
// Only runs while both people agreed to a summary and the own microphone is
// on. Each piece is a small AAC file in the temporary folder; it is read,
// handed over and deleted at once. Nothing is kept on the phone.

import 'dart:async';
import 'dart:io' if (dart.library.html) '../../stubs/dart_io_stub.dart';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';

/// Receives one finished piece: its bytes and when it started (ms since
/// the recording of the call began).
typedef CallPieceSink = void Function(Uint8List bytes, int startMs);

/// Records the own microphone in pieces (fake in tests).
abstract class CallMicPieces {
  /// Starts recording. Returns false when the phone cannot record now.
  Future<bool> start(CallPieceSink sink);

  /// Stops recording; the last piece still goes to the sink.
  Future<void> stop();
  bool get running;
}

class FlutterSoundMicPieces implements CallMicPieces {
  FlutterSoundMicPieces({this.piece = const Duration(seconds: 15)});
  final Duration piece;

  final FlutterSoundRecorder _rec = FlutterSoundRecorder();
  final Stopwatch _clock = Stopwatch();
  bool _open = false;
  bool _running = false;
  String? _path;
  int _pieceStart = 0;
  Timer? _cut;
  CallPieceSink? _sink;
  int _n = 0;

  @override
  bool get running => _running;

  @override
  Future<bool> start(CallPieceSink sink) async {
    if (kIsWeb || _running) return _running;
    _sink = sink;
    try {
      if (!_open) {
        await _rec.openRecorder();
        _open = true;
      }
      if (!_clock.isRunning) _clock.start();
      await _begin();
      _running = true;
      _cut = Timer.periodic(piece, (_) => unawaited(_next()));
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('call pieces start failed: $e');
      _running = false;
      return false;
    }
  }

  Future<void> _begin() async {
    final dir = await getTemporaryDirectory();
    _path = '${dir.path}/call_piece_${DateTime.now().millisecondsSinceEpoch}'
        '_${_n++}.aac';
    _pieceStart = _clock.elapsedMilliseconds;
    await _rec.startRecorder(
      toFile: _path,
      codec: Codec.aacADTS,
      sampleRate: 16000,
      bitRate: 32000,
      numChannels: 1,
    );
  }

  Future<void> _finishPiece() async {
    final path = _path;
    final start = _pieceStart;
    _path = null;
    try {
      await _rec.stopRecorder();
    } catch (_) {/* the file is checked below */}
    if (path == null) return;
    try {
      final f = File(path);
      if (await f.exists()) {
        final bytes = await f.readAsBytes();
        await f.delete();
        // Under ~1 s of sound there is nothing to transcribe.
        if (bytes.length > 2000) _sink?.call(bytes, start);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('call piece read failed: $e');
    }
  }

  Future<void> _next() async {
    if (!_running) return;
    await _finishPiece();
    if (!_running) return;
    try {
      await _begin();
    } catch (_) {
      _running = false;
      _cut?.cancel();
    }
  }

  @override
  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    _cut?.cancel();
    await _finishPiece();
  }

  Future<void> close() async {
    await stop();
    if (_open) {
      try {
        await _rec.closeRecorder();
      } catch (_) {/* already closed */}
      _open = false;
    }
  }
}
