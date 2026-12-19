// AI helper of a live room: ask about the talk, get a short summary, and
// read the subtitles in another language. Works on the subtitles that are
// on this phone; free routes of our own server only.
library;

import 'package:flutter/services.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../config/wb_design.dart';
import '../../services/live_assist_service.dart';
import '../../services/live_transcript.dart';

class LiveAssistPanel extends StatefulWidget {
  const LiveAssistPanel({
    super.key,
    required this.transcript,
    required this.world,
    this.assist,
  });

  final LiveTranscript transcript;
  final String world;

  /// For tests; the app uses [LiveAssistService.instance].
  final LiveAssistService? assist;

  @override
  State<LiveAssistPanel> createState() => _LiveAssistPanelState();
}

class _LiveAssistPanelState extends State<LiveAssistPanel> {
  final _question = TextEditingController();
  bool _busy = false;
  String? _answer;
  String? _answerTitle;
  String _target = 'en';
  final Map<int, String> _translated = {};
  bool _translating = false;

  LiveAssistService get _ai => widget.assist ?? LiveAssistService.instance;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  void _say(String msg) => ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
      );

  Future<void> _run(String title, Future<LiveAssistResult> Function() f) async {
    if (_busy) return;
    setState(() => _busy = true);
    final r = await f();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (r.text != null) {
        _answer = r.text;
        _answerTitle = title;
      }
    });
    if (r.error != null) _say(r.error!);
  }

  Future<void> _translateLast() async {
    final lines = widget.transcript.lines;
    if (lines.isEmpty) {
      _say('Noch keine Untertitel. Schalte zuerst die Untertitel ein.');
      return;
    }
    setState(() {
      _translating = true;
      _translated.clear();
    });
    final start = lines.length > 8 ? lines.length - 8 : 0;
    String? error;
    for (var i = start; i < lines.length; i++) {
      final r = await _ai.translate(lines[i].text, _target);
      if (!mounted) return;
      if (r.text != null) {
        setState(() => _translated[i] = r.text!);
      } else {
        error = r.error;
        break;
      }
    }
    if (!mounted) return;
    setState(() => _translating = false);
    if (error != null) _say(error);
  }

  @override
  Widget build(BuildContext context) {
    final accent = WbDesign.accent(widget.world);
    final soft = TextStyle(
        color: Colors.white.withValues(alpha: 0.78), fontSize: 14, height: 1.4);
    return ListenableBuilder(
      listenable: widget.transcript,
      builder: (context, _) {
        final lines = widget.transcript.lines;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            Text(
              lines.isEmpty
                  ? 'Die KI-Hilfe liest die Untertitel dieses Lives. Schalte '
                      'die Untertitel ein, dann kann sie zusammenfassen und '
                      'Fragen beantworten.'
                  : 'Die KI-Hilfe kennt ${lines.length} Untertitel-Zeilen '
                      'dieses Lives. Es geht nur etwas raus, wenn du tippst.',
              style: soft,
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _question,
                  maxLength: 300,
                  style: const TextStyle(color: Colors.white),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _run('Antwort',
                      () => _ai.ask(_question.text, widget.transcript.lines)),
                  decoration:
                      const InputDecoration(labelText: 'Frage zum Gespräch'),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(48, 48)),
                onPressed: _busy
                    ? null
                    : () => _run('Antwort',
                        () => _ai.ask(_question.text, widget.transcript.lines)),
                child: const Text('Fragen'),
              ),
            ]),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48)),
              onPressed: _busy
                  ? null
                  : () => _run('Zusammenfassung',
                      () => _ai.summarize(widget.transcript.lines)),
              icon: const Icon(Icons.article_rounded),
              label: const Text('Bisher zusammenfassen'),
            ),
            if (_busy)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Center(child: CircularProgressIndicator(color: accent)),
              ),
            if (_answer != null && !_busy) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_answerTitle ?? 'Antwort',
                        style: TextStyle(color: accent, fontSize: 14)),
                    const SizedBox(height: 4),
                    SelectableText(_answer!,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 15, height: 1.45)),
                    const SizedBox(height: 4),
                    Text('KI-Text, kann Fehler enthalten.',
                        style: soft.copyWith(fontSize: 12)),
                    Wrap(spacing: 4, children: [
                      TextButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _answer!));
                          _say('Kopiert.');
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Kopieren'),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          widget.transcript.add(
                              'ki',
                              'KI-Hilfe',
                              '${_answerTitle ?? 'Antwort'}: $_answer',
                              DateTime.now());
                          _say('In die Mitschrift übernommen. Dort kannst du '
                              'sie fürs Archiv teilen.');
                        },
                        icon: const Icon(Icons.notes_rounded, size: 18),
                        label: const Text('In die Mitschrift'),
                      ),
                    ]),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(children: [
              Icon(Icons.translate_rounded, size: 18, color: accent),
              const SizedBox(width: 8),
              const Text('Untertitel übersetzen',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: DropdownButton<String>(
                  value: _target,
                  isExpanded: true,
                  dropdownColor: WbDesign.surface(widget.world),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: Colors.white, fontSize: 15),
                  items: [
                    for (final e in translateTargets.entries)
                      if (e.key != 'de')
                        DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) => setState(() {
                    _target = v ?? _target;
                    _translated.clear();
                  }),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(48, 48)),
                onPressed: _translating ? null : _translateLast,
                child: Text(_translating ? 'Läuft …' : 'Letzte Zeilen'),
              ),
            ]),
            for (final e in _translated.entries)
              if (e.key < lines.length)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PlainText('${lines[e.key].name}: ${lines[e.key].text}',
                          style: soft.copyWith(fontSize: 13)),
                      PlainText(e.value,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 15)),
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }
}
