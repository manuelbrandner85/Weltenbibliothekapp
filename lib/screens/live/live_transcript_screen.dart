// Shared subtitles of a live talk, opened from the app search.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import '../../services/live_room.dart' show liveRoomLabel, worldNames;
import '../../services/live_transcript.dart';
import '../../services/world_today.dart' show dayAndTime;
import '../../widgets/live/compact_icon_button.dart';

class LiveTranscriptScreen extends StatefulWidget {
  const LiveTranscriptScreen({super.key, required this.transcript});

  final SharedTranscript transcript;

  @override
  State<LiveTranscriptScreen> createState() => _LiveTranscriptScreenState();
}

class _LiveTranscriptScreenState extends State<LiveTranscriptScreen> {
  bool _busy = false;

  Future<void> _remove() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Untertitel löschen?'),
        content: const Text('Danach findet sie niemand mehr in der Suche.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await LiveTranscriptService.instance.remove(widget.transcript.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Löschen hat nicht geklappt. Bitte später noch '
            'einmal versuchen.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.transcript;
    final accent = WbDesign.accent(t.world);
    final lines = t.body.split('\n').where((l) => l.trim().isNotEmpty);
    return Scaffold(
      backgroundColor: const Color(0xFF0B0908),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0908),
        foregroundColor: Colors.white,
        title: PlainText(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (t.mine)
            CompactIconButton(
              tooltip: 'Untertitel löschen',
              world: t.world,
              color: accent,
              icon: Icons.delete_outline_rounded,
              onPressed: _busy ? null : _remove,
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          // Where the text comes from, always visible.
          PlainText(
            'Untertitel aus dem ${liveRoomLabel(t.world)} '
            '(${worldNames[t.world] ?? 'Live'}), geteilt von '
            '${t.by.isEmpty ? 'einem Mitglied' : t.by} am '
            '${dayAndTime(t.when)}. Automatisch erkannt und von der '
            'Leitung durchgesehen; einzelne Wörter können falsch sein.',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 16),
          for (final l in lines) _Line(text: l, accent: accent),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.text, required this.accent});

  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final i = text.indexOf(': ');
    final who = i > 0 && i < 60 ? text.substring(0, i) : '';
    final said = who.isEmpty ? text : text.substring(i + 2);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (who.isNotEmpty)
            PlainText(
              who,
              style: TextStyle(
                color: accent,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          PlainText(
            said,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
