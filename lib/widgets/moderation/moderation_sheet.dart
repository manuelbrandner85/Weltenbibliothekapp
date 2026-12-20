// The shield of the team in the chat and in the live: an overview with the
// own rights and the people here, and one card per person with everything
// this role may do to them.
library;

import 'package:flutter/material.dart';

import '../../core/constants/roles.dart';
import '../../services/moderation_actions.dart';
import '../../services/role_lookup_service.dart';
import '../wb/wb_role_badge.dart';

const _gold = Color(0xFFEBBE3A);
const _ground = Color(0xFF12100E);
const _card = Color(0xFF1C1916);
const _red = Color(0xFFFF7A70);

/// What the own role may do, in plain sentences.
List<String> moderationRights(String? role, {bool live = false}) => [
      if (AppRoles.isRootAdmin(role))
        'Du darfst bei allen eingreifen, auch bei Admins und Moderatoren.'
      else if (role == AppRoles.admin)
        'Du darfst bei Mitgliedern und Moderatoren eingreifen, nicht bei '
            'Admins.'
      else if (role == AppRoles.moderator)
        'Du darfst bei Mitgliedern eingreifen, nicht bei Moderatoren und '
            'Admins.'
      else
        'Du leitest dieses Live: Du darfst das Wort geben, stummschalten und '
            'entfernen.',
      if (AppRoles.canViewModTools(role))
        live
            ? 'Möglich sind: das Wort geben, stummschalten, aus dem Live '
                'entfernen und Bereiche sperren.'
            : 'Möglich sind: Nachrichten löschen und anpinnen, Personen für '
                'Bereiche sperren.',
    ];

/// Somebody in this chat or live.
class ModerationPerson {
  const ModerationPerson({
    required this.identity,
    required this.name,
    this.note = '',
  });

  final String identity;
  final String name;
  final String note;
}

/// A button above the blocks: delete a message, mute in the live.
class ModerationAction {
  const ModerationAction({
    required this.icon,
    required this.title,
    required this.run,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final bool danger;

  /// Called after the sheet is closed.
  final VoidCallback run;
}

Future<void> _sheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _ground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: child,
      ),
    );

/// Own rights and everybody here; a tap opens the card of a person.
Future<void> showModerationOverview(
  BuildContext context, {
  required String? role,
  required List<ModerationPerson> people,
  required void Function(ModerationPerson person) onPerson,
  bool live = false,
}) =>
    _sheet(
      context,
      Builder(
        builder: (ctx) => ModerationOverview(
          role: role,
          people: people,
          live: live,
          onPerson: (p) {
            Navigator.pop(ctx);
            onPerson(p);
          },
        ),
      ),
    );

/// Everything this role may do to one person.
Future<void> showPersonModeration(
  BuildContext context, {
  required String? role,
  required ModerationPerson person,
  List<ModerationAction> actions = const [],
  bool mayBlock = true,
}) =>
    _sheet(
      context,
      PersonModeration(
        role: role,
        person: person,
        actions: actions,
        mayBlock: mayBlock,
      ),
    );

class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 40,
          height: 4,
          margin: const EdgeInsets.only(top: 10, bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                color: _gold, fontSize: 14, fontWeight: FontWeight.w600)),
      );
}

class ModerationOverview extends StatelessWidget {
  const ModerationOverview({
    super.key,
    required this.role,
    required this.people,
    required this.onPerson,
    this.live = false,
  });

  final String? role;
  final List<ModerationPerson> people;
  final void Function(ModerationPerson person) onPerson;
  final bool live;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
      children: [
        const _Grip(),
        Row(
          children: [
            const Icon(Icons.shield_rounded, color: _gold, size: 26),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Moderation',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700)),
            ),
            WbRoleBadge(role: role, size: WbRoleBadgeSize.labelled),
          ],
        ),
        const SizedBox(height: 10),
        for (final line in moderationRights(role, live: live))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(line,
                style: const TextStyle(
                    color: Colors.white70, fontSize: 14.5, height: 1.4)),
          ),
        _Heading(live ? 'Im Livestream' : 'Zuletzt im Chat'),
        if (people.isEmpty)
          const Text('Außer dir ist gerade niemand hier.',
              style: TextStyle(color: Colors.white60, fontSize: 14.5)),
        for (final p in people)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: _card,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                minTileHeight: 56,
                onTap: () => onPerson(p),
                title: Row(
                  children: [
                    Flexible(
                      child: Text(p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                    WbUserRoleBadge(
                      identity: p.identity,
                      padding: const EdgeInsets.only(left: 6),
                    ),
                  ],
                ),
                subtitle: p.note.isEmpty
                    ? null
                    : Text(p.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 13)),
                trailing: const Icon(Icons.chevron_right_rounded,
                    color: Colors.white54),
              ),
            ),
          ),
      ],
    );
  }
}

class PersonModeration extends StatefulWidget {
  const PersonModeration({
    super.key,
    required this.role,
    required this.person,
    this.actions = const [],
    this.mayBlock = true,
    this.service = const ModerationActions(),
  });

  final String? role;
  final ModerationPerson person;
  final List<ModerationAction> actions;

  /// False for somebody who only leads a live.
  final bool mayBlock;
  final ModerationActions service;

  @override
  State<PersonModeration> createState() => _PersonModerationState();
}

class _PersonModerationState extends State<PersonModeration> {
  final _reason = TextEditingController();
  final Set<String> _areas = {'chat'};
  int _hours = 24;
  bool _busy = false;
  List<ActiveBlock> _blocks = const [];
  String? _message;
  bool _ok = false;

  String? get _account => moderationAccountId(widget.person.identity);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final id = _account;
    if (id == null || !widget.mayBlock) return;
    try {
      final list = await widget.service.blocksOf(id);
      if (mounted) setState(() => _blocks = list);
    } catch (_) {
      // The card works without the list; blocking answers for itself.
    }
  }

  Future<void> _run(Future<String?> Function() work, String done) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final problem = await work();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _ok = problem == null;
      _message = problem ?? done;
    });
    if (problem == null) await _load();
  }

  Future<void> _block() async {
    final id = _account;
    if (id == null || _areas.isEmpty) return;
    if (_areas.contains('all') || _hours == 0) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: _card,
          title: Text('${widget.person.name} sperren?',
              style: const TextStyle(color: Colors.white)),
          content: Text(
            'Gesperrt wird: ${_areaText(_areas)}, '
            '${_hours == 0 ? 'dauerhaft' : moderationTimes[_hours]}. '
            'Du kannst die Sperre jederzeit wieder aufheben.',
            style: const TextStyle(color: Colors.white70, height: 1.4),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Sperren')),
          ],
        ),
      );
      if (sure != true) return;
    }
    await _run(
        () => widget.service
            .block(id, _areas.toList(), hours: _hours, reason: _reason.text),
        '${widget.person.name} ist gesperrt: ${_areaText(_areas)}.');
  }

  static String _areaText(Iterable<String> scopes) =>
      scopes.map((s) => moderationAreas[s] ?? 'Anderer Bereich').join(', ');

  static String _untilText(DateTime? t) {
    if (t == null) return 'dauerhaft';
    String two(int n) => n.toString().padLeft(2, '0');
    return 'bis ${two(t.day)}.${two(t.month)}. um '
        '${two(t.hour)}:${two(t.minute)} Uhr';
  }

  void _toggle(String scope) => setState(() {
        if (_areas.contains(scope)) {
          _areas.remove(scope);
          return;
        }
        // The whole app contains the single areas.
        if (scope == 'all') {
          _areas.clear();
        } else {
          _areas.remove('all');
        }
        _areas.add(scope);
      });

  Widget _chip(String label, bool on, VoidCallback tap) => ChoiceChip(
        label: Text(label),
        selected: on,
        showCheckmark: false,
        onSelected: _busy ? null : (_) => tap(),
        backgroundColor: _card,
        selectedColor: _gold.withValues(alpha: 0.26),
        side: BorderSide(color: on ? _gold : Colors.white24),
        labelStyle: TextStyle(
            color: on ? Colors.white : Colors.white70, fontSize: 14.5),
      );

  Widget _hint(String text) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white70, fontSize: 14.5, height: 1.4)),
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: RoleLookupService.instance,
      builder: (context, _) {
        final person = widget.person;
        final theirs = RoleLookupService.instance.roleOf(person.identity);
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          children: [
            const _Grip(),
            Row(
              children: [
                const Icon(Icons.shield_rounded, color: _gold, size: 24),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(person.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700)),
                ),
                WbUserRoleBadge(
                  identity: person.identity,
                  padding: const EdgeInsets.only(left: 8),
                ),
              ],
            ),
            if (person.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(person.note,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white60, fontSize: 14.5, height: 1.4)),
              ),
            if (!AppRoles.mayActOn(widget.role, theirs))
              _hint('Diese Person hat den gleichen oder einen höheren Rang. '
                  'Hier kannst du nicht eingreifen.')
            else ...[
              if (widget.actions.isNotEmpty) const _Heading('Sofort'),
              for (final a in widget.actions) _action(a),
              if (widget.mayBlock && _account != null) ..._blockPart(),
              if (widget.mayBlock && _account == null)
                _hint('Ein Gast ohne Konto lässt sich nicht sperren, nur '
                    'stummschalten und entfernen.'),
            ],
          ],
        );
      },
    );
  }

  Widget _action(ModerationAction a) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            minTileHeight: 52,
            leading: Icon(a.icon, color: a.danger ? _red : _gold),
            title: Text(a.title,
                style: TextStyle(
                    color: a.danger ? _red : Colors.white, fontSize: 16)),
            onTap: () {
              Navigator.pop(context);
              a.run();
            },
          ),
        ),
      );

  List<Widget> _blockPart() => [
        if (_blocks.isNotEmpty) const _Heading('Gerade gesperrt'),
        for (final b in _blocks)
          Row(
            children: [
              const Icon(Icons.lock_outline, color: _red, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text('${_areaText([b.scope])}, ${_untilText(b.until)}',
                    style: const TextStyle(color: Colors.white, fontSize: 15)),
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => widget.service.unblock(_account!, b.scope),
                        'Die Sperre ist aufgehoben.'),
                child: const Text('Aufheben', style: TextStyle(color: _gold)),
              ),
            ],
          ),
        const _Heading('Bereich sperren'),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final e in moderationAreas.entries)
              _chip(e.value, _areas.contains(e.key), () => _toggle(e.key)),
          ],
        ),
        const _Heading('Wie lange'),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final e in moderationTimes.entries)
              _chip(e.value, _hours == e.key,
                  () => setState(() => _hours = e.key)),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _reason,
          maxLength: 200,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: const InputDecoration(
            labelText: 'Grund (die Person sieht ihn)',
            labelStyle: TextStyle(color: Colors.white60),
            counterText: '',
            filled: true,
            fillColor: _card,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: _busy || _areas.isEmpty ? null : _block,
          icon: const Icon(Icons.lock_outline, size: 20),
          label: const Text('Sperren'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB3392F),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
          ),
        ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(_message!,
                  style: TextStyle(
                      color: _ok ? const Color(0xFF7BD88F) : _red,
                      fontSize: 15,
                      height: 1.4)),
            ),
          ),
      ];
}
