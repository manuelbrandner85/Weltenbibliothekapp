// 💫 VOICE-AFFIRMATIONS-RECORDER
//
// User nimmt eigene Affirmationen mit eigener Stimme auf, speichert sie
// dauerhaft lokal und kann sie loopable abspielen. Selbstsuggestion-Praxis
// nach Emile Coué. Nutzt flutter_sound (bereits installiert), nicht record.

import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/loeschen.dart';
import 'package:weltenbibliothek/utils/saved_entries.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io' if (dart.library.html) '../../../stubs/dart_io_stub.dart';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:weltenbibliothek/widgets/wb/wb_kit.dart';

import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/restriction_gate.dart';

class VoiceAffirmationScreen extends StatefulWidget {
  const VoiceAffirmationScreen({super.key, this.vorlagen = const []});

  /// Sentences from the Affirmations-Studio to read out while recording.
  final List<String> vorlagen;

  @override
  State<VoiceAffirmationScreen> createState() => _VoiceAffirmationScreenState();
}

class _VoiceAffirmationScreenState extends State<VoiceAffirmationScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF110E13);
  static const _accent = Color(0xFF9E38FF);
  static const _kvKey = 'voice_affirmations_v1';

  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final AudioPlayer _player = AudioPlayer();
  bool _recorderReady = false;
  bool _recording = false;
  String? _currentRecordingPath;
  String? _playingId;
  Timer? _recordTimer;
  Duration _recordDuration = Duration.zero;

  List<_Affirmation> _affirmations = [];
  bool _loading = true;

  /// The sentence from [VoiceAffirmationScreen.vorlagen] shown now.
  int _vorlage = 0;

  String? get _vorlageText => widget.vorlagen.isEmpty
      ? null
      : widget.vorlagen[_vorlage.clamp(0, widget.vorlagen.length - 1)];

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _recorder.closeRecorder();
    _player.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    // FIX (v5.43.1): Affirmationen ZUERST laden + UI freigeben.
    // openRecorder() blockierte den Loading-Spinner permanent wenn
    // Mikrofon-Permission nicht erteilt war (flutter_sound hängt silent).
    await _loadAffirmations();
    if (mounted) setState(() => _loading = false);
    // Recorder lazy initialisieren - erst wenn User auf Aufnahme tippt.
  }

  Future<bool> _ensureRecorder() async {
    if (kIsWeb) return false;
    if (_recorderReady) return true;
    try {
      final mic = await Permission.microphone.request();
      if (!mic.isGranted) return false;
      await _recorder.openRecorder();
      _recorderReady = true;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _loadAffirmations() async {
    final prefs = await SharedPreferences.getInstance();
    _affirmations = savedEntries(prefs, _kvKey, _Affirmation.fromJson);
    _affirmations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kvKey, jsonEncode(_affirmations.map((a) => a.toJson()).toList()));
  }

  Future<void> _startRecording() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content:
            Text('Aufnahme auf Web nicht verfügbar — bitte Mobile-App nutzen.'),
        backgroundColor: meldungHinweis,
      ));
      return;
    }
    final ok = await _ensureRecorder();
    if (!ok) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Mikrofon-Berechtigung nötig.'),
        backgroundColor: meldungFehler,
      ));
      return;
    }

    final dir = await getApplicationDocumentsDirectory();
    if (!mounted) return;
    _currentRecordingPath =
        '${dir.path}/affirmation_${DateTime.now().millisecondsSinceEpoch}.aac';

    await _recorder.startRecorder(
      toFile: _currentRecordingPath,
      codec: Codec.aacADTS,
    );
    // Leaving the page closes the recorder, nothing is left to show.
    if (!mounted) return;
    setState(() {
      _recording = true;
      _recordDuration = Duration.zero;
    });
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) {
        setState(() {
          _recordDuration = Duration(seconds: t.tick);
          if (_recordDuration.inSeconds >= 60) {
            _stopRecording();
          }
        });
      }
    });
  }

  Future<void> _stopRecording() async {
    _recordTimer?.cancel();
    if (!_recording) return;
    await _recorder.stopRecorder();
    if (!mounted) return;
    setState(() => _recording = false);
    if (_currentRecordingPath == null) return;
    final title = await _askTitle();
    if (title == null || title.trim().isEmpty) {
      // verworfen → File löschen
      try {
        final f = File(_currentRecordingPath!);
        if (await f.exists()) await f.delete();
      } catch (_) {}
      _currentRecordingPath = null;
      return;
    }
    _affirmations.insert(
        0,
        _Affirmation(
          id: 'aff_${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          path: _currentRecordingPath!,
          durationSec: _recordDuration.inSeconds,
          createdAt: DateTime.now(),
        ));
    _currentRecordingPath = null;
    if (mounted) {
      setState(() {
        // The next sentence is ready to be recorded.
        if (_vorlage < widget.vorlagen.length - 1) _vorlage++;
      });
    }
    await _save();
  }

  Future<String?> _askTitle() async {
    final ctrl = TextEditingController(text: _vorlageText ?? '');
    return showDialog<String>(
      context: context,
      builder: (_) => WBAlertDialog(
        backgroundColor: _surface,
        title: const Text('Affirmation benennen',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'z.B. "Ich bin genug"',
            hintStyle: TextStyle(color: Colors.white60),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Verwerfen',
                style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, ctrl.text),
            style: ElevatedButton.styleFrom(backgroundColor: _accent),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
  }

  Future<void> _play(_Affirmation a, {bool loop = false}) async {
    try {
      if (_playingId == a.id) {
        await _player.stop();
        if (mounted) setState(() => _playingId = null);
        return;
      }
      await _player.stop();
      await _player
          .setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.release);
      await _player.play(DeviceFileSource(a.path));
      if (!mounted) return;
      setState(() => _playingId = a.id);
      if (!loop) {
        _player.onPlayerComplete.first.then((_) {
          if (mounted && _playingId == a.id) {
            setState(() => _playingId = null);
          }
        });
      }
    } catch (e) {
      debugPrint('voice affirmation playback: $e');
      if (!mounted) return;
      setState(() => _playingId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Die Aufnahme lässt sich gerade nicht abspielen. Vielleicht wurde die Datei gelöscht – nimm sie bei Bedarf neu auf.'),
        ),
      );
    }
  }

  Future<void> _delete(_Affirmation a) async {
    if (!await fragLoeschen(context,
        titel: 'Aufnahme löschen?',
        text: 'Die Aufnahme wird von deinem Handy gelöscht und lässt '
            'sich nicht zurückholen.')) {
      return;
    }
    if (!mounted) return;
    // Stop playback first so the file is not deleted while it is playing.
    if (_playingId == a.id) {
      try {
        await _player.stop();
      } catch (e) {
        debugPrint('voice affirmation stop: $e');
      }
      _playingId = null;
    }
    try {
      final f = File(a.path);
      if (await f.exists()) await f.delete();
    } catch (e) {
      debugPrint('delete file: $e');
      // Keep the entry: it is the only way to the file that still exists.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Die Aufnahme lässt sich gerade nicht löschen. '
              'Versuch es gleich noch einmal.')));
      return;
    }
    if (!mounted) return;
    setState(() => _affirmations.removeWhere((e) => e.id == a.id));
    await _save();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _accent,
        title: const Text('Voice-Affirmationen'),
      ),
      body: SafeArea(
        child: _loading
            ? const WBLoading(world: WBWorld.energie)
            : Column(
                children: [
                  Expanded(
                    child: _affirmations.isEmpty
                        ? _buildEmpty()
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                            itemCount: _affirmations.length + 1,
                            itemBuilder: (_, i) => i < _affirmations.length
                                ? _buildAffCard(_affirmations[i])
                                : _buildForYou(),
                          ),
                  ),
                  _buildRecordPanel(),
                ],
              ),
      ),
    );
  }

  Widget _buildForYou() {
    final n = _affirmations.length;
    return SpiritForYou(
      meaning: n == 1
          ? 'Du hast einen Satz in deiner eigenen Stimme. Einer genügt, wenn '
              'du ihn oft hörst.'
          : 'Du hast $n Sätze in deiner eigenen Stimme. Nimm für diese Woche '
              'nur einen davon.',
      today: 'Hör ihn heute vor dem Schlafen dreimal und sprich beim letzten '
          'Mal leise mit.',
      question: 'Wie klingt deine Stimme, wenn sie dir Gutes sagt?',
      source: 'Voice-Affirmation',
      tool: 'Affirmationen',
      toolLabel: 'Neue Sätze finden',
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('💫', style: TextStyle(fontSize: 64)),
          SizedBox(height: 16),
          Text('Noch keine Affirmationen',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text(
            'Selbstsuggestion-Technik nach Émile Coué: deine eigene Stimme hat die '
            'tiefste Wirkung. Tippe unten den roten Knopf zum Aufnehmen.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
          ),
        ]),
      ),
    );
  }

  Widget _buildAffCard(_Affirmation a) {
    final playing = _playingId == a.id;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        IconButton(
          onPressed: () => _play(a, loop: false),
          icon: Icon(
            playing ? Icons.stop_circle : Icons.play_circle_fill,
            color: const Color(0xFFEE5488),
            size: 40,
          ),
        ),
        IconButton(
          onPressed: () => _play(a, loop: true),
          icon: Icon(
            Icons.loop,
            color: playing ? _accent : _accent.withValues(alpha: 0.5),
            size: 24,
          ),
          tooltip: 'Loop',
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlainText(a.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              Text(
                  '${a.durationSec}s · ${a.createdAt.day}.${a.createdAt.month}.${a.createdAt.year}',
                  style: const TextStyle(color: Colors.white60, fontSize: 14)),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Löschen',
          icon: const Icon(Icons.delete_outline, color: Colors.white60),
          onPressed: () => _delete(a),
        ),
      ]),
    );
  }

  Widget _buildRecordPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _accent.withValues(alpha: 0.3))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_vorlageText case final satz?) ...[
            Row(
              children: [
                IconButton(
                  tooltip: 'Satz davor',
                  onPressed: _recording || _vorlage == 0
                      ? null
                      : () => setState(() => _vorlage--),
                  icon: const Icon(Icons.chevron_left, color: Colors.white70),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                          'Zum Einsprechen, Satz ${_vorlage + 1} von '
                          '${widget.vorlagen.length}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(satz,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              height: 1.4,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Nächster Satz',
                  onPressed:
                      _recording || _vorlage >= widget.vorlagen.length - 1
                          ? null
                          : () => setState(() => _vorlage++),
                  icon: const Icon(Icons.chevron_right, color: Colors.white70),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          if (_recording)
            Text('Aufnahme · ${_recordDuration.inSeconds}s / 60s',
                style: const TextStyle(
                    color: Colors.redAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          if (_recording) const SizedBox(height: 8),
          GestureDetector(
            onTap: _recording ? _stopRecording : _startRecording,
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  _recording ? Colors.redAccent : _accent,
                  (_recording ? Colors.redAccent : _accent)
                      .withValues(alpha: 0.4),
                ]),
                boxShadow: [
                  BoxShadow(
                    color: (_recording ? Colors.redAccent : _accent)
                        .withValues(alpha: 0.5),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Icon(
                _recording ? Icons.stop : Icons.mic,
                color: Colors.white,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(_recording ? 'Tippe um zu stoppen' : 'Tippe um aufzunehmen',
              style: const TextStyle(color: Colors.white60, fontSize: 14)),
        ],
      ),
    );
  }
}

class _Affirmation {
  final String id;
  final String title;
  final String path;
  final int durationSec;
  final DateTime createdAt;
  const _Affirmation({
    required this.id,
    required this.title,
    required this.path,
    required this.durationSec,
    required this.createdAt,
  });
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'path': path,
        'durationSec': durationSec,
        'createdAt': createdAt.toIso8601String(),
      };
  factory _Affirmation.fromJson(Map<String, dynamic> j) => _Affirmation(
        id: j['id'] as String,
        title: j['title'] as String,
        path: j['path'] as String,
        durationSec: (j['durationSec'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
