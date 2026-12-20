// Changing a block that is already running: another end, for good, or another
// reason. Used by the shield in chat and live and by the admin area.
library;

import 'package:flutter/material.dart';

import '../../services/moderation_actions.dart';

const _gold = Color(0xFFEBBE3A);
const _ground = Color(0xFF12100E);
const _card = Color(0xFF1C1916);
const _red = Color(0xFFFF7A70);

/// "bis 27.12. um 18:30 Uhr" (with the year when it is not this one), or
/// "dauerhaft".
String blockUntilText(DateTime? t, {DateTime? now}) {
  if (t == null) return 'dauerhaft';
  String two(int n) => n.toString().padLeft(2, '0');
  final year = t.year == (now ?? DateTime.now()).year ? '' : '${t.year}';
  return 'bis ${two(t.day)}.${two(t.month)}.$year um '
      '${two(t.hour)}:${two(t.minute)} Uhr';
}

/// True when the block was changed.
Future<bool> showBlockChange(
  BuildContext context, {
  required String name,
  required String accountId,
  required ActiveBlock block,
  ModerationActions service = const ModerationActions(),
  bool isProfileId = false,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _ground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: BlockChangeSheet(
          name: name,
          accountId: accountId,
          block: block,
          service: service,
          isProfileId: isProfileId,
        ),
      ),
    ) ??
    false;

class BlockChangeSheet extends StatefulWidget {
  const BlockChangeSheet({
    super.key,
    required this.name,
    required this.accountId,
    required this.block,
    this.service = const ModerationActions(),
    this.isProfileId = false,
  });

  final String name;
  final String accountId;
  final ActiveBlock block;
  final ModerationActions service;

  /// The admin area knows the profile, the chat only the sign-in.
  final bool isProfileId;

  @override
  State<BlockChangeSheet> createState() => _BlockChangeSheetState();
}

class _BlockChangeSheetState extends State<BlockChangeSheet> {
  late final _reason = TextEditingController(text: widget.block.reason);
  late bool _forGood = widget.block.until == null;
  late DateTime _until = widget.block.until ?? _tomorrow();
  bool _busy = false;
  String? _problem;

  static DateTime _tomorrow() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + 1, n.hour, n.minute);
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Widget _dark(BuildContext ctx, Widget? child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
              primary: _gold, onPrimary: Colors.black, surface: _card),
        ),
        child: child!,
      );

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last = DateTime(now.year + 5, now.month, now.day);
    final day = await showDatePicker(
      context: context,
      helpText: 'Gesperrt bis zum',
      initialDate: _until.isBefore(today)
          ? today
          : _until.isAfter(last)
              ? last
              : _until,
      firstDate: today,
      lastDate: last,
      builder: _dark,
    );
    if (day == null || !mounted) return;
    setState(() {
      _until =
          DateTime(day.year, day.month, day.day, _until.hour, _until.minute);
      _forGood = false;
      _problem = null;
    });
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      helpText: 'Uhrzeit, zu der die Sperre endet',
      initialTime: TimeOfDay.fromDateTime(_until),
      builder: _dark,
    );
    if (time == null || !mounted) return;
    setState(() {
      _until = DateTime(
          _until.year, _until.month, _until.day, time.hour, time.minute);
      _forGood = false;
      _problem = null;
    });
  }

  Future<void> _save() async {
    final block = widget.block;
    final until = _forGood ? null : _until;
    final reason = _reason.text.trim();
    // The end keeps its seconds when nobody touched it.
    final sameEnd = until == block.until;
    if (!sameEnd && until != null && !until.isAfter(DateTime.now())) {
      setState(() => _problem = 'Das neue Ende muss in der Zukunft liegen.');
      return;
    }
    if (sameEnd && (reason.isEmpty || reason == block.reason)) {
      setState(() => _problem = 'Es hat sich nichts geändert.');
      return;
    }
    setState(() {
      _busy = true;
      _problem = null;
    });
    final problem = await widget.service.changeBlock(
      widget.accountId,
      block.scope,
      until: until,
      keepEnd: sameEnd,
      reason: reason,
      isProfileId: widget.isProfileId,
    );
    if (!mounted) return;
    if (problem == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _problem = problem;
    });
  }

  Widget _choice(String label, bool on, VoidCallback tap) => ChoiceChip(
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

  Widget _pick(IconData icon, String label, String value, VoidCallback tap) =>
      Semantics(
        button: true,
        label: '$label: $value, ändern',
        excludeSemantics: true,
        child: Material(
          color: _card,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _busy ? null : tap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(children: [
                Icon(icon, color: _gold, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(value,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ]),
            ),
          ),
        ),
      );

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(text,
            style: const TextStyle(
                color: _gold, fontSize: 14, fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final area = blockAreaNames[widget.block.scope] ?? 'Anderer Bereich';
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        Semantics(
          header: true,
          child: Text('Sperre von ${widget.name} ändern',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 6),
        Text('$area, bisher ${blockUntilText(widget.block.until)}',
            style: const TextStyle(
                color: Colors.white70, fontSize: 14.5, height: 1.4)),
        _heading('Neues Ende'),
        Wrap(spacing: 8, runSpacing: 4, children: [
          _choice('Bis zu einem Tag', !_forGood,
              () => setState(() => _forGood = false)),
          _choice('Dauerhaft', _forGood, () => setState(() => _forGood = true)),
        ]),
        if (!_forGood) ...[
          const SizedBox(height: 10),
          _pick(
              Icons.event_rounded,
              'Tag',
              '${two(_until.day)}.${two(_until.month)}.${_until.year}',
              _pickDay),
          const SizedBox(height: 8),
          _pick(Icons.schedule_rounded, 'Uhrzeit',
              '${two(_until.hour)}:${two(_until.minute)} Uhr', _pickTime),
        ],
        _heading(widget.block.scope == 'shadow_mute'
            ? 'Grund (nur das Team sieht ihn)'
            : 'Grund (die Person sieht ihn)'),
        // The key keeps cursor and keyboard when the rows above come and go.
        TextField(
          key: const ValueKey('reason'),
          controller: _reason,
          maxLength: 200,
          minLines: 1,
          maxLines: 3,
          enabled: !_busy,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: const InputDecoration(
            hintText: 'Regelverstoß',
            hintStyle: TextStyle(color: Colors.white60),
            counterText: '',
            filled: true,
            fillColor: _card,
            border: OutlineInputBorder(),
          ),
        ),
        if (_problem != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(_problem!,
                  style: const TextStyle(
                      color: _red, fontSize: 15, height: 1.4)),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _save,
          style: FilledButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(50),
          ),
          child: Text(_busy ? 'Wird gespeichert' : 'Änderung speichern'),
        ),
        const SizedBox(height: 10),
        Text(
          widget.block.scope == 'shadow_mute'
              ? 'Die Person merkt davon nichts. Es steht im Protokoll.'
              : 'Die Person bekommt eine Mitteilung, und es steht im '
                  'Protokoll.',
          style: const TextStyle(
              color: Colors.white60, fontSize: 13.5, height: 1.4),
        ),
      ],
    );
  }
}

/// The running blocks of a person with "change" and "lift". Shows nothing
/// while there is none.
class RunningBlocks extends StatefulWidget {
  const RunningBlocks({
    super.key,
    required this.name,
    required this.profileId,
    this.service = const ModerationActions(),
    this.onChanged,
  });

  final String name;
  final String profileId;
  final ModerationActions service;
  final VoidCallback? onChanged;

  @override
  State<RunningBlocks> createState() => _RunningBlocksState();
}

class _RunningBlocksState extends State<RunningBlocks> {
  List<ActiveBlock> _blocks = const [];
  bool _failed = false;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list =
          await widget.service.blocksOf(widget.profileId, isProfileId: true);
      if (!mounted) return;
      setState(() {
        _blocks = list;
        _failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _change(ActiveBlock b) async {
    final changed = await showBlockChange(context,
        name: widget.name,
        accountId: widget.profileId,
        block: b,
        service: widget.service,
        isProfileId: true);
    if (!changed || !mounted) return;
    setState(() => _message = 'Die Sperre ist geändert.');
    widget.onChanged?.call();
    await _load();
  }

  Future<void> _lift(ActiveBlock b) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final problem = await widget.service
        .unblock(widget.profileId, b.scope, isProfileId: true);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = problem ?? 'Die Sperre ist aufgehoben.';
    });
    if (problem == null) {
      widget.onChanged?.call();
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_blocks.isEmpty && !_failed && _message == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Gerade gesperrt',
              style: TextStyle(
                  color: _gold, fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (_failed)
            Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
              const Text('Die Sperren ließen sich nicht laden.',
                  style: TextStyle(color: Colors.white70, fontSize: 14.5)),
              TextButton(onPressed: _load, child: const Text('Nochmal')),
            ]),
          for (final b in _blocks)
            BlockRow(
              block: b,
              onChange: _busy ? null : () => _change(b),
              onLift: _busy ? null : () => _lift(b),
            ),
          if (_message != null)
            Semantics(
              liveRegion: true,
              child: Text(_message!,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 14.5, height: 1.4)),
            ),
        ],
      ),
    );
  }
}

/// One running block: area, end, reason and the two ways to act on it.
class BlockRow extends StatelessWidget {
  const BlockRow({
    super.key,
    required this.block,
    required this.onChange,
    required this.onLift,
  });

  final ActiveBlock block;
  final VoidCallback? onChange;
  final VoidCallback? onLift;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 2),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.lock_outline, color: _red, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                  '${blockAreaNames[block.scope] ?? 'Anderer Bereich'}, '
                  '${blockUntilText(block.until)}',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15, height: 1.35)),
            ),
          ]),
          if (block.reason.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 30, top: 3, right: 8),
              child: Text('Grund: ${block.reason}',
                  style: const TextStyle(
                      color: Colors.white60, fontSize: 14, height: 1.35)),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(children: [
              TextButton(
                onPressed: onChange,
                child: const Text('Ändern', style: TextStyle(color: _gold)),
              ),
              TextButton(
                onPressed: onLift,
                child: const Text('Aufheben', style: TextStyle(color: _gold)),
              ),
            ]),
          ),
        ]),
      );
}
