import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/voice_message_sender.dart';

/// Line above the chat input that shows a voice message on its way:
/// progress while sending, and on failure the reason with
/// "Nochmal senden" and "Verwerfen". Hidden when nothing is pending.
class VoiceSendStatusBar extends StatelessWidget {
  final VoiceMessageSender sender;
  final Color accent;

  const VoiceSendStatusBar({
    super.key,
    required this.sender,
    this.accent = const Color(0xFFC9A84C),
  });

  static String _format(Duration d) {
    final m = d.inMinutes.toString();
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sender,
      builder: (context, _) {
        final pending = sender.pending;
        if (sender.phase == VoiceSendPhase.idle || pending == null) {
          return const SizedBox.shrink();
        }
        final failed = sender.phase == VoiceSendPhase.failed;
        final length = _format(pending.duration);
        return Container(
          margin: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          decoration: WBBoxDecoration(
            color: const Color(0xFF1A1612),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: (failed ? Colors.red.shade300 : accent)
                  .withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(failed ? Icons.error_outline : Icons.mic,
                      size: 18,
                      color: failed ? Colors.red.shade200 : accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      failed
                          ? 'Sprachnachricht ($length) nicht gesendet'
                          : sender.phase == VoiceSendPhase.sending
                              ? 'Sprachnachricht ($length) wird gesendet'
                              : 'Sprachnachricht ($length) wird hochgeladen'
                                  ' – ${(sender.progress * 100).round()} %',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14),
                    ),
                  ),
                ],
              ),
              if (!failed) ...[
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: sender.phase == VoiceSendPhase.sending
                      ? null
                      : sender.progress,
                  color: accent,
                  backgroundColor: Colors.white12,
                ),
              ] else ...[
                const SizedBox(height: 4),
                Text(
                  sender.error ?? '',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: sender.discard,
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: Colors.white60),
                      label: const Text('Verwerfen',
                          style: TextStyle(color: Colors.white60)),
                    ),
                    TextButton.icon(
                      onPressed: sender.retry,
                      icon: Icon(Icons.refresh, size: 18, color: accent),
                      label: Text('Nochmal senden',
                          style: TextStyle(color: accent)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
