// The one live room of a world: who is there, coming dates, recordings.

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../screens/live/live_replay_library_screen.dart';
import '../../services/live_room.dart';
import '../../services/live_schedule_service.dart';
import '../../services/shared_answers.dart';
import '../../services/voice_session_service.dart';
import '../../services/world_today.dart' show dayAndTime;
import 'live_picture.dart';

class LiveCard extends StatefulWidget {
  const LiveCard({super.key, required this.world, required this.accent});

  final String world;
  final Color accent;

  @override
  State<LiveCard> createState() => _LiveCardState();
}

class _LiveCardState extends State<LiveCard> {
  List<String> _present = const [];
  List<LiveSchedule> _dates = const [];
  RealtimeChannel? _channel;
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    _load();
    _refresh = Timer.periodic(const Duration(seconds: 60), (_) => _load());
    try {
      _channel = Supabase.instance.client
          .channel('live_card_${widget.world}')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'voice_sessions',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'world',
              value: widget.world,
            ),
            callback: (_) => _load(),
          )
          .subscribe();
    } catch (e) {
      debugPrint('live card: $e');
    }
  }

  @override
  void dispose() {
    _refresh?.cancel();
    _channel?.unsubscribe();
    super.dispose();
  }

  Future<void> _load() async {
    final sessions =
        await VoiceSessionService.instance.getActiveSessions(widget.world);
    var dates = _dates;
    try {
      dates = await LiveScheduleService.instance.next(widget.world);
    } catch (e) {
      debugPrint('live dates: $e');
    }
    if (!mounted) return;
    setState(() {
      _present = [
        for (final p in sessions[liveRoomName(widget.world)] ?? const [])
          '${p['display_name'] ?? p['username'] ?? 'Mitglied'}',
      ];
      _dates = dates;
    });
  }

  String get _who {
    if (_present.isEmpty) return 'Gerade ist niemand live.';
    final names = _present.take(3).join(', ');
    final more = _present.length - 3;
    return more > 0 ? 'Live: $names und $more weitere' : 'Live: $names';
  }

  Future<void> _openDates() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF14100E),
      builder: (_) => LiveDatesSheet(world: widget.world, accent: widget.accent),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(color: Colors.white70, fontSize: 14);
    final link = TextButton.styleFrom(
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      minimumSize: const Size(48, 48),
      alignment: Alignment.centerLeft,
    );
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(child: LivePicture.room(widget.world, shade: 0.45)),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            liveRoomLabel(widget.world),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          PlainText(_who,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: small),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: widget.accent,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => openLive(context, widget.world),
                      child: Text(
                          _present.isEmpty ? 'Live starten' : 'Beitreten'),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 16,
                  children: [
                    TextButton(
                      style: link,
                      onPressed: _openDates,
                      child: PlainText(
                        _dates.isEmpty
                            ? 'Termin planen'
                            : 'Nächster Termin: ${dayAndTime(_dates.first.when)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      style: link,
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) =>
                              LiveReplayLibraryScreen(world: widget.world),
                        ),
                      ),
                      child: const Text('Aufzeichnungen ansehen'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Coming dates: say you are coming, add one, remove your own.
class LiveDatesSheet extends StatefulWidget {
  const LiveDatesSheet({super.key, required this.world, required this.accent});

  final String world;
  final Color accent;

  @override
  State<LiveDatesSheet> createState() => _LiveDatesSheetState();
}

class _LiveDatesSheetState extends State<LiveDatesSheet> {
  final _topic = TextEditingController();
  List<LiveSchedule>? _dates;
  String? _error;
  DateTime? _when;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final dates = await LiveScheduleService.instance.next(widget.world);
      if (mounted) setState(() => _dates = dates);
    } catch (_) {
      if (mounted) {
        setState(() {
          _dates = const [];
          _error = 'Die Termine laden gerade nicht. Bitte später noch einmal.';
        });
      }
    }
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 20, minute: 0),
    );
    if (time == null || !mounted) return;
    setState(() => _when =
        DateTime(day.year, day.month, day.day, time.hour, time.minute));
  }

  Future<void> _change(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      _topic.clear();
      _when = null;
      await _load();
    } catch (_) {
      _error = 'Das hat nicht geklappt. Bitte noch einmal versuchen.';
    }
    if (mounted) setState(() => _busy = false);
  }

  void _add() {
    final when = _when;
    final topic = _topic.text.trim();
    String? problem;
    if (topic.isEmpty) problem = 'Bitte schreib kurz, worum es geht.';
    if (when == null) problem = 'Bitte wähle Tag und Uhrzeit.';
    if (when != null && when.isBefore(DateTime.now())) {
      problem = 'Diese Uhrzeit ist schon vorbei.';
    }
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    _change(
        () => LiveScheduleService.instance.add(widget.world, topic, when!));
  }

  @override
  Widget build(BuildContext context) {
    final dates = _dates;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Termine: ${liveRoomLabel(widget.world)}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (dates == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (dates.isEmpty)
              const Text('Noch ist nichts geplant.',
                  style: TextStyle(color: Colors.white70, fontSize: 16))
            else
              for (final d in dates)
                _DateRow(
                  key: ValueKey(d.id),
                  date: d,
                  accent: widget.accent,
                  onRemove: d.mine && !_busy
                      ? () => _change(
                          () => LiveScheduleService.instance.remove(d.id))
                      : null,
                ),
            const SizedBox(height: 16),
            TextField(
              controller: _topic,
              maxLength: 80,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Neuer Termin: Worum geht es?',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48)),
              onPressed: _busy ? null : _pick,
              child: Text(_when == null
                  ? 'Tag und Uhrzeit wählen'
                  : dayAndTime(_when!)),
            ),
            const SizedBox(height: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: widget.accent,
                foregroundColor: Colors.black,
                minimumSize: const Size(48, 48),
              ),
              onPressed: _busy ? null : _add,
              child: const Text('Termin eintragen'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_error!,
                    style: const TextStyle(color: Colors.orangeAccent)),
              ),
          ],
        ),
      ),
    );
  }
}

class _DateRow extends StatefulWidget {
  const _DateRow(
      {super.key, required this.date, required this.accent, this.onRemove});

  final LiveSchedule date;
  final Color accent;
  final VoidCallback? onRemove;

  @override
  State<_DateRow> createState() => _DateRowState();
}

class _DateRowState extends State<_DateRow> {
  late final _people = SharedAnswers(widget.date.answers);

  @override
  void dispose() {
    _people.dispose();
    super.dispose();
  }

  Future<void> _toggle(bool coming) async {
    if (coming) {
      await _people.takeBack();
      return;
    }
    if (await _people.give('ja') || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dafür musst du angemeldet sein.')),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _people,
        builder: (context, _) {
          final coming = _people.mine != null;
          final n = _people.all.length;
          final people = switch (n) {
            0 => 'Noch niemand eingetragen',
            1 => '1 Person kommt',
            _ => '$n Personen kommen',
          };
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PlainText(widget.date.topic,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16)),
                      PlainText(
                        '${dayAndTime(widget.date.when)}, '
                        'von ${widget.date.by.isEmpty ? 'einem Mitglied' : widget.date.by}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14),
                      ),
                      Text(people,
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 14)),
                      if (widget.onRemove != null)
                        TextButton(
                          style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              foregroundColor: Colors.white70),
                          onPressed: widget.onRemove,
                          child: const Text('Termin löschen'),
                        ),
                    ],
                  ),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      foregroundColor:
                          coming ? widget.accent : Colors.white,
                      minimumSize: const Size(48, 48)),
                  onPressed: () => _toggle(coming),
                  child: Text(coming ? 'Wird erinnert' : 'Erinnern'),
                ),
              ],
            ),
          );
        },
      );
}
