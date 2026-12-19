import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/calls/call_api.dart' show CallError;
import '../../services/mein_wissen/tresor.dart';

const Color _ink = Color(0xFF17121F);
const Color _gold = Color(0xFFE8C98A);
const Color _parchment = Color(0xFFF4ECDD);
const Color _muted = Color(0xFFC9BEA9);

/// Saves a summary as a private note in the own Wissenstresor (only on
/// this phone). Returns the note text that was stored.
Future<String> saveCallSummary({
  required String peerName,
  required String summary,
  DateTime? when,
  Future<void> Function(String titel, String text)? store,
}) async {
  final w = when ?? DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  final title = 'Anruf mit $peerName, ${w.day}.${w.month}.${w.year} '
      '${two(w.hour)}:${two(w.minute)}';
  final text = summary.trim();
  if (store != null) {
    await store(title, text);
  } else {
    await Tresor.lege(art: 'notiz', text: text, titel: title, quelle: 'Anruf');
  }
  return text;
}

/// After the call: waits for the summary and shows it, with saving as a
/// private note.
Future<void> showCallSummarySheet(
  BuildContext context, {
  required String peerName,
  required Future<String?> work,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _ink,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => CallSummarySheet(peerName: peerName, work: work),
    );

class CallSummarySheet extends StatefulWidget {
  const CallSummarySheet({
    super.key,
    required this.peerName,
    required this.work,
    this.store,
  });
  final String peerName;
  final Future<String?> work;

  /// Where to save (the Wissenstresor by default; a fake in previews).
  final Future<void> Function(String titel, String text)? store;

  @override
  State<CallSummarySheet> createState() => _CallSummarySheetState();
}

class _CallSummarySheetState extends State<CallSummarySheet> {
  String? _text;
  String? _error;
  bool _empty = false;
  bool _saved = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    widget.work.then((t) {
      if (!mounted) return;
      setState(() {
        _text = t;
        _empty = t == null || t.trim().isEmpty;
      });
    }, onError: (Object e) {
      if (!mounted) return;
      setState(() => _error = e is CallError
          ? e.message
          : 'Die Zusammenfassung hat gerade nicht geklappt.');
    });
  }

  Future<void> _save() async {
    final t = _text;
    if (t == null || _saving || _saved) return;
    setState(() => _saving = true);
    try {
      await saveCallSummary(
          peerName: widget.peerName, summary: t, store: widget.store);
      if (mounted) setState(() => _saved = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
            content: Text('Speichern hat nicht geklappt. Bitte noch einmal.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = _text;
    final loading = text == null && _error == null && !_empty;
    Widget body;
    if (_error != null) {
      body = _Message(icon: Icons.info_outline_rounded, text: _error!);
    } else if (loading) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: _gold),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Text('Die Zusammenfassung wird geschrieben …',
                  style: TextStyle(color: _muted, fontSize: 15)),
            ),
          ],
        ),
      );
    } else if (_empty) {
      body = const _Message(
          icon: Icons.info_outline_rounded,
          text: 'Im Gespräch wurde nichts erkannt, darum gibt es keine '
              'Zusammenfassung.');
    } else {
      body = Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: SelectableText(
            text!,
            style: const TextStyle(
                color: _parchment, fontSize: 16, height: 1.5),
          ),
        ),
      );
    }
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0x40F4ECDD),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                children: [
                  Icon(Icons.notes_rounded, color: _gold, size: 22),
                  SizedBox(width: 12),
                  Text('Zusammenfassung',
                      style: TextStyle(
                          color: _parchment,
                          fontSize: 22,
                          fontWeight: FontWeight.w500)),
                ],
              ),
              const SizedBox(height: 4),
              Text('Anruf mit ${widget.peerName}',
                  style: const TextStyle(color: _muted, fontSize: 14)),
              body,
              if (text != null && !_empty) ...[
                const Text(
                    'Die Notiz bleibt nur auf diesem Handy, in deinem '
                    'Wissenstresor.',
                    style: TextStyle(color: _muted, fontSize: 13)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: text));
                        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                            const SnackBar(content: Text('Kopiert')));
                      },
                      style: TextButton.styleFrom(foregroundColor: _muted),
                      icon: const Icon(Icons.content_copy, size: 18),
                      label: const Text('Kopieren'),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: _saved || _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: _parchment,
                        foregroundColor: const Color(0xFF0E0B16),
                        disabledBackgroundColor: const Color(0x33F4ECDD),
                        disabledForegroundColor: _parchment,
                        minimumSize: const Size(0, 44),
                      ),
                      icon: Icon(
                          _saved
                              ? Icons.check_rounded
                              : Icons.bookmark_add,
                          size: 18),
                      label: Text(_saved ? 'Gespeichert' : 'Als Notiz speichern'),
                    ),
                  ],
                ),
              ] else
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: TextButton.styleFrom(foregroundColor: _gold),
                    child: const Text('Schließen'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _muted, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                      color: _parchment, fontSize: 15, height: 1.4)),
            ),
          ],
        ),
      );
}
