// Sheets around other people's posts, comments and profiles: report, block,
// and removing by the team with a reason.
import 'package:flutter/material.dart';

import '../services/chat/user_block_service.dart';
import '../utils/wb_toast.dart';

const _sheetColor = Color(0xFF15161A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.4);
const _soft = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);
const _title = TextStyle(
    color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600);

/// Reasons a member can give, as the server knows them.
const Map<String, String> reportReasons = {
  'spam': 'Werbung oder Spam',
  'hate': 'Hass oder Beleidigung',
  'misinfo': 'Falsche Information',
  'other': 'Etwas anderes',
};

Future<T?> _sheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _sheetColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
        child: SafeArea(child: SingleChildScrollView(child: builder(c))),
      ),
    );

/// Asks why something is reported. [what]: 'den Beitrag', 'den Kommentar'.
Future<String?> askReportReason(BuildContext context, String what) =>
    _sheet<String>(
      context,
      (c) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text('Warum meldest du $what?', style: _title),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
                'Das Team sieht sich die Meldung an. Du bekommst Bescheid, '
                'was daraus geworden ist.',
                style: _soft),
          ),
          for (final r in reportReasons.entries)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              title: Text(r.value, style: _text),
              onTap: () => Navigator.pop(c, r.key),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );

/// Asks the team for the reason before something of another person is
/// removed. [what]: 'Beitrag' or 'Kommentar'. Null = cancelled.
Future<String?> askRemoveReason(BuildContext context, String what) =>
    _sheet<String>(context, (_) => _RemoveReason(what: what));

class _RemoveReason extends StatefulWidget {
  const _RemoveReason({required this.what});
  final String what;

  @override
  State<_RemoveReason> createState() => _RemoveReasonState();
}

class _RemoveReasonState extends State<_RemoveReason> {
  static const _quick = [
    'Werbung oder Spam',
    'Beleidigung oder Hass',
    'Falsche Behauptung',
    'Gehört nicht hierher',
  ];
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.what} entfernen?', style: _title),
            const SizedBox(height: 6),
            Text(
                'Der ${widget.what} verschwindet für alle. Die Person bekommt '
                'deinen Grund als Nachricht. Es steht auch im Protokoll.',
                style: _soft),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final q in _quick)
                  ChoiceChip(
                    label: Text(q),
                    selected: _ctrl.text == q,
                    onSelected: (_) => setState(() => _ctrl.text = q),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ctrl,
              maxLength: 300,
              minLines: 1,
              maxLines: 3,
              style: _text,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Grund',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(foregroundColor: Colors.white70),
                  child: const Text('Abbrechen'),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _ctrl.text.trim().length < 3
                      ? null
                      : () => Navigator.pop(context, _ctrl.text.trim()),
                  style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB3261E),
                      foregroundColor: Colors.white),
                  child: const Text('Entfernen'),
                ),
              ],
            ),
          ],
        ),
      );
}

/// Explains, asks and blocks. True when the person is blocked now.
Future<bool> confirmAndBlock(BuildContext context,
    {String? id, required String name, UserBlockService? service}) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      backgroundColor: _sheetColor,
      title: Text('$name blockieren?', style: _title),
      content: const Text(
          'Du siehst keine Nachrichten, Beiträge und Kommentare dieser Person '
          'mehr. Sie kann dich nicht anrufen und nicht in private Räume '
          'einladen. Sie erfährt nichts davon. Es gilt auf allen deinen '
          'Geräten.',
          style: _soft),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Abbrechen')),
        TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Blockieren')),
      ],
    ),
  );
  if (yes != true) return false;
  final problem = await (service ?? UserBlockService.instance)
      .block(id: id, name: name);
  if (context.mounted) {
    if (problem == null) {
      WBToast.success(context, '$name ist blockiert.');
    } else {
      WBToast.error(context, problem);
    }
  }
  return problem == null;
}
