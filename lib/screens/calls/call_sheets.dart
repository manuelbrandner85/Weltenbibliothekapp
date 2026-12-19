// Small sheets around calling: the callback reminder choice, the calm
// "cannot reach right now" sheet before ringing, and the one helper every
// call from the call list goes through.

import 'package:flutter/material.dart';

import '../../services/calls/call_api.dart';
import '../../services/calls/call_controller.dart';
import '../../services/calls/call_reach.dart';
import '../../services/calls/call_reminders.dart';
import '../../services/chat/private_room_service.dart';
import '../shared/private_rooms_screen.dart';
import 'call_screen.dart' show CallAvatar;

/// Colours of the call pages: night ink, warm gold, a quiet red.
class CallInk {
  static const page = Color(0xFF0E0B16);
  static const sheet = Color(0xFF15111D);
  static const raised = Color(0x0FFFFFFF);
  static const raisedHi = Color(0x1AFFFFFF);
  static const line = Color(0x14FFFFFF);
  static const gold = Color(0xFFE8C98A);
  static const goldSoft = Color(0x24E8C98A);
  static const missed = Color(0xFFF08C7E);
  static const text = Color(0xFFF4EFE6);
  static const text2 = Color(0xB3F4EFE6);
  static const text3 = Color(0x80F4EFE6);
}

Future<T?> _sheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CallInk.sheet,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(top: false, child: child),
    );

class _Handle extends StatelessWidget {
  const _Handle();
  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          margin: const EdgeInsets.only(top: 10, bottom: 4),
          width: 36,
          height: 4,
          decoration: BoxDecoration(
              color: const Color(0x33FFFFFF),
              borderRadius: BorderRadius.circular(2)),
        ),
      );
}

/// One choice in a sheet: icon on a soft disc, label, optional detail.
class SheetChoice extends StatelessWidget {
  const SheetChoice({
    super.key,
    required this.icon,
    required this.label,
    this.detail,
    this.strong = false,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String? detail;
  final bool strong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: strong ? CallInk.goldSoft : CallInk.raised,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon,
                      size: 20, color: strong ? CallInk.gold : CallInk.text2),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: TextStyle(
                              color: strong ? CallInk.gold : CallInk.text,
                              fontSize: 16,
                              fontWeight: FontWeight.w500)),
                      if (detail != null) ...[
                        const SizedBox(height: 2),
                        Text(detail!,
                            style: const TextStyle(
                                color: CallInk.text3, fontSize: 13)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// "In 10 Min erinnern" / "In 1 Std erinnern" for one person.
class ReminderChoiceSheet extends StatelessWidget {
  const ReminderChoiceSheet(
      {super.key, required this.name, required this.now, this.current});
  final String name;
  final DateTime now;

  /// A reminder that is already planned for this person.
  final CallReminder? current;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Handle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Text('${firstName(name)} zurückrufen',
              style: const TextStyle(
                  color: CallInk.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w600)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            current == null
                ? 'Die App erinnert dich mit einer Mitteilung. Ein Tipp darauf öffnet die Anrufliste.'
                : 'Geplant für ${reminderTime(current!.at, now)} Uhr. Eine neue Zeit ersetzt sie.',
            style: const TextStyle(
                color: CallInk.text2, fontSize: 14, height: 1.4),
          ),
        ),
        for (final d in ReminderDelay.all)
          SheetChoice(
            icon: d == ReminderDelay.tenMinutes
                ? Icons.timer_rounded
                : Icons.schedule_rounded,
            label: d.label,
            detail: 'um ${reminderTime(now.add(d.delay), now)} Uhr',
            onTap: () => Navigator.of(context).pop(d),
          ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Asks when, plans the reminder and says what happened.
Future<CallReminder?> showReminderSheet(BuildContext context, CallMember person,
    {bool video = false, CallReminders? reminders}) async {
  final store = reminders ?? CallReminders.instance;
  await store.load();
  if (!context.mounted) return null;
  final pick = await _sheet<ReminderDelay>(
    context,
    ReminderChoiceSheet(
        name: person.name, now: DateTime.now(), current: store.of(person.id)),
  );
  if (pick == null || !context.mounted) return null;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final r = await store.remind(person, pick, video: video);
  final at = reminderTime(r.at, DateTime.now());
  messenger?.showSnackBar(SnackBar(
    content: Text(r.notifies
        ? 'Erinnerung um $at Uhr geplant.'
        : 'Mitteilungen sind für die App aus. Die Erinnerung um $at Uhr steht oben in der Anrufliste.'),
  ));
  return r;
}

/// What to do when the person is not free.
enum ReachChoice { callAnyway, message, later }

/// The calm sheet before ringing someone in "Nicht stören" or in a live.
class ReachSheet extends StatelessWidget {
  const ReachSheet({super.key, required this.kind, required this.person});
  final ReachKind kind;
  final CallMember person;

  @override
  Widget build(BuildContext context) {
    final dnd = kind == ReachKind.dnd;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Handle(),
        const SizedBox(height: 16),
        Center(
          child: SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CallAvatar(name: person.name, url: person.avatar, size: 72),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: CallInk.sheet,
                      shape: BoxShape.circle,
                      border: Border.all(color: CallInk.sheet, width: 3),
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                          color: Color(0xFF2A2233), shape: BoxShape.circle),
                      child: Icon(
                          dnd ? Icons.bedtime_rounded : Icons.sensors_rounded,
                          size: 15,
                          color: CallInk.gold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(reachTitle(kind, person.name),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: CallInk.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  height: 1.25)),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(reachText(kind, person.name),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: CallInk.text2, fontSize: 14, height: 1.45)),
        ),
        const SizedBox(height: 16),
        const Divider(height: 1, color: CallInk.line),
        const SizedBox(height: 4),
        SheetChoice(
          icon: Icons.phone_in_talk_rounded,
          label: 'Trotzdem anrufen',
          strong: true,
          onTap: () => Navigator.of(context).pop(ReachChoice.callAnyway),
        ),
        SheetChoice(
          icon: Icons.chat_bubble_outline_rounded,
          label: 'Nachricht schreiben',
          detail: 'In einem privaten Raum, nur ihr beide',
          onTap: () => Navigator.of(context).pop(ReachChoice.message),
        ),
        SheetChoice(
          icon: Icons.notifications_active_rounded,
          label: 'Später erinnern',
          detail: 'In 10 Minuten oder in einer Stunde',
          onTap: () => Navigator.of(context).pop(ReachChoice.later),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Every call from the call list: one person is checked first (Nicht
/// stören, live); a failed check never stops the call.
Future<void> startCall(BuildContext context, List<CallMember> people,
    {required bool video, CallApi? api}) async {
  final targets = people.where((m) => m.id.isNotEmpty).toList();
  if (targets.isEmpty) return;
  if (shouldCheckReach(targets)) {
    final person = targets.first;
    final kind = reachKindOf(
        await (api ?? CallController.instance.api).reach(person.id));
    if (mustAskBeforeCalling(kind)) {
      if (!context.mounted) return;
      final choice = await _sheet<ReachChoice>(
          context, ReachSheet(kind: kind, person: person));
      if (!context.mounted) return;
      switch (choice) {
        case ReachChoice.callAnyway:
          break;
        case ReachChoice.message:
          await openPrivateRooms(context,
              world: 'materie',
              startWith: PrivateRoomMember(
                  id: person.id, name: person.name, avatar: person.avatar));
          return;
        case ReachChoice.later:
          await showReminderSheet(context, person, video: video);
          return;
        case null:
          return;
      }
    }
  }
  await CallController.instance.call(targets, video: video);
}
