// Own experiences, the weekly "Geisterstunde" and questions to the archive.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../config/api_config.dart';
import '../../../data/unseen.dart';
import '../../../services/free_api_service.dart';
import '../../../services/live_room.dart' show openLive;
import '../../../services/live_schedule_service.dart';
import '../../../services/shared_answers.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/wb/wb_world_home.dart';
import 'unseen_screen.dart';

const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.45);
const _quiet = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);
final _button = FilledButton.styleFrom(
  backgroundColor: const Color(0xFFEBBE3A),
  foregroundColor: Colors.black,
  minimumSize: const Size(48, 48),
);

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

InputDecoration _field(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white60),
      filled: true,
      fillColor: const Color(0x14FFFFFF),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );

class _Story {
  const _Story(this.id, this.name, this.text, this.when, this.mine);

  final String id;
  final String name;
  final String text;
  final DateTime when;
  final bool mine;
}

/// What members experienced themselves.
class UnseenStoriesScreen extends StatefulWidget {
  const UnseenStoriesScreen({super.key});

  @override
  State<UnseenStoriesScreen> createState() => _UnseenStoriesScreenState();
}

class _UnseenStoriesScreenState extends State<UnseenStoriesScreen> {
  final _own = TextEditingController();
  List<_Story>? _stories;
  bool _failed = false;
  bool _withName = false;
  bool _busy = false;

  SupabaseClient get _db => Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final rows = await _db
          .from('unseen_stories')
          .select('id,name,story,created_at')
          .order('created_at', ascending: false)
          .limit(100);
      final mine = {
        for (final id in await _db.rpc('removable_unseen_stories') as List)
          '$id',
      };
      if (!mounted) return;
      setState(() {
        _failed = false;
        _stories = [
          for (final r in rows)
            _Story(
              '${r['id']}',
              '${r['name']}',
              '${r['story']}',
              DateTime.parse('${r['created_at']}').toLocal(),
              mine.contains('${r['id']}'),
            ),
        ];
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _send() async {
    final story = _own.text.trim();
    if (story.length < 20) {
      _say(context, 'Erzähl bitte etwas mehr, mindestens einen ganzen Satz.');
      return;
    }
    setState(() => _busy = true);
    try {
      await _db
          .from('unseen_stories')
          .insert({'story': story, 'with_name': _withName});
      _own.clear();
      await _load();
    } on PostgrestException catch (e) {
      if (mounted) {
        _say(
          context,
          e.code == '54000'
              ? 'Heute hast du schon fünf Erlebnisse geteilt. Morgen geht es '
                  'weiter.'
              : 'Das ging nicht. Bist du angemeldet?',
        );
      }
    } catch (_) {
      if (mounted) _say(context, 'Keine Verbindung. Dein Text bleibt stehen.');
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _delete(_Story s) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Erlebnis löschen?'),
        content: const Text('Es verschwindet für alle und für immer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Behalten'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Löschen'),
          ),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await _db.from('unseen_stories').delete().eq('id', s.id);
      await _load();
    } catch (_) {
      if (mounted) _say(context, 'Das Löschen ging nicht. Bitte noch einmal.');
    }
  }

  Future<void> _report(_Story s) async {
    var ok = false;
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.workerUrl}/api/reports'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'type': 'content',
              'title': 'Erlebnis gemeldet',
              'body': s.text,
              'target_id': s.id,
              'username': memberName(),
            }),
          )
          .timeout(const Duration(seconds: 15));
      ok = r.statusCode == 200;
    } catch (_) {
      // reported below
    }
    if (mounted) {
      _say(
        context,
        ok
            ? 'Danke, das wird geprüft.'
            : 'Das Melden ging nicht. Bitte noch einmal.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final stories = _stories;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Eigene Erlebnisse',
      onRefresh: _load,
      children: [
        const Text(
          'Hier wird niemand ausgelacht. Bitte nenne keine Namen von anderen.',
          style: _text,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _own,
          minLines: 3,
          maxLines: 10,
          maxLength: 3000,
          style: _text,
          decoration: _field('Was hast du erlebt?'),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Meinen Namen zeigen', style: _text),
          value: _withName,
          onChanged: (v) => setState(() => _withName = v),
        ),
        FilledButton(
          style: _button,
          onPressed: _busy ? null : _send,
          child: const Text('Erlebnis teilen'),
        ),
        const SizedBox(height: 20),
        if (_failed)
          const Text('Die Erlebnisse laden gerade nicht.', style: _text)
        else if (stories == null)
          const WBListLoading()
        else if (stories.isEmpty)
          const Text('Noch hat niemand etwas geteilt.', style: _text)
        else
          for (final s in stories) ...[
            PlainText(s.text, style: _text),
            const SizedBox(height: 4),
            PlainText(
              '${s.name.isEmpty ? 'Ohne Namen' : s.name}, '
              '${s.when.day}.${s.when.month}.${s.when.year}',
              style: _quiet,
            ),
            Row(
              children: [
                _KnowIt(key: ValueKey(s.id), id: s.id),
                const Spacer(),
                IconButton(
                  tooltip: s.mine ? 'Löschen' : 'Melden',
                  color: Colors.white54,
                  icon: Icon(s.mine ? Icons.delete : Icons.flag),
                  onPressed: () => s.mine ? _delete(s) : _report(s),
                ),
              ],
            ),
            const Divider(color: Colors.white12),
          ],
      ],
    );
  }
}

class _KnowIt extends StatefulWidget {
  const _KnowIt({super.key, required this.id});

  final String id;

  @override
  State<_KnowIt> createState() => _KnowItState();
}

class _KnowItState extends State<_KnowIt> {
  late final _people = SharedAnswers('erlebnis:${widget.id}');

  @override
  void dispose() {
    _people.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _people,
        builder: (context, _) {
          final n = _people.all.length;
          return TextButton(
            onPressed: () async {
              if (_people.mine != null) {
                await _people.takeBack();
              } else if (!await _people.give('ja') && context.mounted) {
                _say(context, 'Dafür musst du angemeldet sein.');
              }
            },
            child: Text(
              '${_people.mine == null ? 'Kenne ich auch' : 'Du kennst das auch'}'
              '${n == 0 ? '' : ' ($n)'}',
            ),
          );
        },
      );
}

/// The next Friday at 22:00, or today while the talk is on.
DateTime nextGhostHour(DateTime now) {
  final friday = DateTime(
    now.year,
    now.month,
    now.day + (DateTime.friday - now.weekday) % 7,
    22,
  );
  return now.isAfter(friday.add(const Duration(hours: 1)))
      ? DateTime(friday.year, friday.month, friday.day + 7, 22)
      : friday;
}

/// Weekly live talk of the world, entered into its dates by the first member
/// who wants to come.
class GhostHourScreen extends StatefulWidget {
  const GhostHourScreen({super.key});

  @override
  State<GhostHourScreen> createState() => _GhostHourScreenState();
}

class _GhostHourScreenState extends State<GhostHourScreen> {
  static const _topic = 'Geisterstunde';
  final _when = nextGhostHour(DateTime.now());
  SharedAnswers? _people;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _find().then((_) {}, onError: (Object _) {});
  }

  @override
  void dispose() {
    _people?.dispose();
    super.dispose();
  }

  Future<bool> _find() async {
    for (final d in await LiveScheduleService.instance.next('vorhang')) {
      if (d.topic != _topic || !d.when.isAtSameMomentAs(_when)) continue;
      if (mounted) setState(() => _people ??= SharedAnswers(d.answers));
      return true;
    }
    return false;
  }

  Future<void> _toggle() async {
    setState(() => _busy = true);
    var ok = true;
    try {
      if (_people?.mine != null) {
        await _people!.takeBack();
      } else {
        if (!await _find()) {
          try {
            await LiveScheduleService.instance.add('vorhang', _topic, _when);
          } catch (_) {
            // Someone else may have entered the date first; look again.
          }
          await _find();
        }
        ok = await _people?.give('ja') ?? false;
      }
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) _say(context, 'Das ging nicht. Bist du angemeldet?');
  }

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Geisterstunde',
        children: [
          Text('Freitag, ${_when.day}.${_when.month}., 22 Uhr',
              style: _text.copyWith(fontSize: 22)),
          const SizedBox(height: 8),
          const Text(
            'Jeden Freitagabend treffen wir uns im Livestream der Welt Vorhang '
            'und erzählen. Wer nur zuhören will, hört nur zu.',
            style: _text,
          ),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: _people ?? ChangeNotifier(),
            builder: (_, __) {
              final n = _people?.all.length ?? 0;
              final coming = _people?.mine != null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FilledButton(
                    style: _button,
                    onPressed: _busy ? null : _toggle,
                    child: Text(
                      coming ? 'Doch nicht kommen' : 'Ich komme, erinnere mich',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    switch (n) {
                      0 => 'Noch niemand eingetragen',
                      1 => '1 Person kommt',
                      _ => '$n Personen kommen',
                    },
                    style: _quiet,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => openLive(context, 'vorhang'),
            icon: const Icon(Icons.live_tv_rounded),
            label: const Text('Zum Livestream'),
          ),
        ],
      );
}

const _small = {
  'aber',
  'auch',
  'bei',
  'das',
  'dass',
  'dem',
  'den',
  'denn',
  'der',
  'dich',
  'die',
  'ein',
  'für',
  'ich',
  'ihr',
  'ist',
  'mir',
  'mit',
  'sie',
  'war',
  'wir',
  'wo',
  'eine',
  'einen',
  'einer',
  'gibt', //
  'haben', 'kann', 'man', 'mich', 'nach', 'nicht', 'oder', 'sich', 'sind',
  'und', 'über', 'von', 'warum', 'was', 'welche', 'wenn', 'wer', 'wie', 'wird',
};

/// Entries that fit a question best, at most five.
List<UnseenEntry> askUnseen(String question) {
  final words = question
      .toLowerCase()
      .split(RegExp(r'[^a-zäöüßūōé0-9]+'))
      .where((w) => w.length > 2 && !_small.contains(w))
      .toList();
  final hits = <(int, UnseenEntry)>[];
  for (final e in findUnseen('')) {
    final title = e.title.toLowerCase();
    final all = '${e.sub} ${e.told} ${e.known} ${e.pro ?? ''}'.toLowerCase();
    var points = 0;
    for (final w in words) {
      // "Geistern" also finds "Geister".
      final stem = w.length > 5 ? w.substring(0, w.length - 1) : w;
      if (title.contains(stem)) points += 3;
      if (all.contains(stem)) points++;
    }
    if (points > 0) hits.add((points, e));
  }
  hits.sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final h in hits.take(5)) h.$2];
}

/// Answers only from the own collection and names the entries.
class AskArchiveScreen extends StatefulWidget {
  const AskArchiveScreen({super.key});

  @override
  State<AskArchiveScreen> createState() => _AskArchiveScreenState();
}

class _AskArchiveScreenState extends State<AskArchiveScreen> {
  final _question = TextEditingController();
  List<UnseenEntry>? _found;
  String? _answer;
  bool _busy = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final question = _question.text.trim();
    if (question.isEmpty || _busy) return;
    final found = askUnseen(question);
    setState(() {
      _found = found;
      _answer = null;
      _busy = found.isNotEmpty;
    });
    if (found.isEmpty) return;
    final answer = await FreeApiService.instance.fetchWorkersAI(
      mode: 'archiv',
      question: 'Frage: $question\n\nEinträge:\n${[
        for (final e in found)
          '${e.title} (${e.sub}): ${e.told} '
              '${e.pro ?? ''} ${e.known}',
      ].join('\n')}',
      systemPrompt: 'Beantworte die Frage klar und direkt in höchstens fünf '
          'einfachen deutschen Sätzen und nur mit den Einträgen. Weiche nicht '
          'aus, auch wenn die Frage unbequem ist: Sag zuerst die Antwort, '
          'dann die verborgene Seite und wer sie vertritt, dann die '
          'offizielle Version. Belehre nicht. Stelle Unbewiesenes nie als '
          'Tatsache hin. Erfinde nichts. '
          'Passen die Einträge nicht zur Frage, antworte: Dazu steht nichts '
          'im Archiv.',
      maxTokens: 380,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _answer = answer?.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    final found = _found;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Frag das Archiv',
      children: [
        const Text(
          'Die Antwort kommt nur aus dieser Sammlung. Die Einträge dazu '
          'stehen darunter.',
          style: _text,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _question,
          maxLength: 200,
          style: _text,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _ask(),
          decoration: _field('Zum Beispiel: Warum drückt nachts der Alb?'),
        ),
        FilledButton(
          style: _button,
          onPressed: _busy ? null : _ask,
          child: const Text('Fragen'),
        ),
        const SizedBox(height: 16),
        if (_busy) const Center(child: CircularProgressIndicator()),
        if (found != null && found.isEmpty)
          const Text('Dazu steht nichts im Archiv.', style: _text),
        if (found != null && found.isNotEmpty && !_busy) ...[
          if (_answer?.isNotEmpty ?? false) ...[
            PlainText(_answer!, style: _text),
            const Text('Von einer KI zusammengefasst', style: _quiet),
          ] else
            const Text(
              'Die Zusammenfassung lädt gerade nicht. Das passt dazu:',
              style: _text,
            ),
          const SizedBox(height: 8),
          ...unseenRows(context, found),
        ],
      ],
    );
  }
}
