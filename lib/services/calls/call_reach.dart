// Reachability before a call: does the person have "Nicht stören" on, or
// are they in a live room right now? The worker answers with a state only
// (GET /api/call/reach), never with times or rooms.

import 'call_api.dart';

enum ReachKind { free, dnd, live }

ReachKind reachKindOf(String state) => switch (state) {
      'dnd' => ReachKind.dnd,
      'live' => ReachKind.live,
      _ => ReachKind.free,
    };

/// Only a call to one person is checked; a group call rings everyone and
/// each phone decides for itself.
bool shouldCheckReach(List<CallMember> people) =>
    people.length == 1 && people.first.id.isNotEmpty;

/// What happens after the check: ring right away or ask first.
bool mustAskBeforeCalling(ReachKind kind) => kind != ReachKind.free;

String firstName(String name) {
  final n = name.trim();
  if (n.isEmpty) return 'Die Person';
  return n.split(RegExp(r'\s+')).first;
}

String reachTitle(ReachKind kind, String name) => switch (kind) {
      ReachKind.dnd => '${firstName(name)} hat gerade Nicht stören an',
      ReachKind.live => '${firstName(name)} ist gerade im Live',
      ReachKind.free => '${firstName(name)} anrufen',
    };

String reachText(ReachKind kind, String name) => switch (kind) {
      ReachKind.dnd =>
        'Der Anruf kommt durch, stört aber vielleicht gerade. Eine Nachricht '
            'liest ${firstName(name)}, wenn es passt.',
      ReachKind.live =>
        'Ein Anruf holt ${firstName(name)} aus dem Live. Du kannst auch '
            'eine Nachricht schreiben oder dich später erinnern lassen.',
      ReachKind.free => '',
    };
