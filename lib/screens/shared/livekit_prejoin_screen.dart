// The page before a live talk: room, who you are, microphone or only listening.

import 'package:permission_handler/permission_handler.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import '../../services/live_room.dart';
import '../../services/live_tools.dart' show isPrivateLive;
import '../../widgets/live/live_picture.dart';
import 'livekit_group_call_screen.dart';

class LiveKitPreJoinScreen extends StatefulWidget {
  const LiveKitPreJoinScreen({
    super.key,
    required this.roomName,
    required this.world,
    required this.displayName,
    this.avatarUrl,
  });

  final String roomName;
  final String world;
  final String displayName;
  final String? avatarUrl;

  @override
  State<LiveKitPreJoinScreen> createState() => _LiveKitPreJoinScreenState();
}

class _LiveKitPreJoinScreenState extends State<LiveKitPreJoinScreen> {
  bool _mic = true;
  bool _audioOnly = false;
  bool _busy = false;
  bool _refused = false;

  /// The browser asks by itself when the microphone is used.
  Future<bool> _micAllowed() async {
    try {
      return (await Permission.microphone.request()).isGranted;
    } catch (_) {
      return true;
    }
  }

  Future<void> _join() async {
    setState(() => _busy = true);
    if (_mic && !await _micAllowed()) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _mic = false;
        _refused = true;
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LiveKitGroupCallScreen(
          roomName: widget.roomName,
          world: widget.world,
          displayName: widget.displayName,
          avatarUrl: widget.avatarUrl,
          audioOnly: _audioOnly,
          initialMicEnabled: _mic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(widget.world);
    const sub = TextStyle(color: Colors.white70, fontSize: 14);
    const title = TextStyle(color: Colors.white, fontSize: 16);
    return Scaffold(
      backgroundColor: Colors.black,
      body: LivePicture.room(
        widget.world,
        shade: 0.3,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        tooltip: 'Zurück',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              liveTitle(widget.roomName, widget.world),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w600),
                            ),
                            PlainText(
                              isPrivateLive(widget.roomName)
                                  ? 'Privater Livestream, nur für Mitglieder '
                                      'dieses Raums und den Haupt-Admin. '
                                      'Du heißt dort ${widget.displayName}.'
                                  : 'Live in ${worldNames[widget.world] ?? 'der Weltenbibliothek'}. '
                                      'Du heißt dort ${widget.displayName}.',
                              style: sub,
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              activeThumbColor: accent,
                              title: const Text('Mikrofon beim Beitreten',
                                  style: title),
                              subtitle: Text(
                                _refused
                                    ? 'Das Mikrofon ist nicht erlaubt. Du kannst zuhören.'
                                    : _mic
                                        ? 'Die anderen hören dich sofort.'
                                        : 'Du hörst erst einmal nur zu.',
                                style: sub,
                              ),
                              value: _mic,
                              onChanged: (v) => setState(() {
                                _mic = v;
                                _refused = false;
                              }),
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              activeThumbColor: accent,
                              title: const Text('Nur Ton', style: title),
                              subtitle: const Text(
                                  'Ohne Kamerabilder. Spart Akku und Daten.',
                                  style: sub),
                              value: _audioOnly,
                              onChanged: (v) => setState(() => _audioOnly = v),
                            ),
                            const SizedBox(height: 12),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: Colors.black,
                                minimumSize: const Size.fromHeight(52),
                              ),
                              onPressed: _busy ? null : _join,
                              child: Text(_mic ? 'Beitreten' : 'Zuhören'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
