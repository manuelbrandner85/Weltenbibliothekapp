// Tools in the chat of each world. A tool sends a normal, readable message;
// its first words say which card shows it.

import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/buecher/buch_katalog.dart';
import '../../data/everyday_tricks.dart';
import '../../services/manipulation_detector.dart';
import '../../data/materie_gespraech.dart';
import '../../data/ursprung/alte_texte.dart';
import '../../screens/materie/world_today_screen.dart';
import '../../screens/ursprung/nature_place_screen.dart';
import '../../screens/ursprung/planet/voelker_daten.dart';
import '../../services/buecher_service.dart';
import '../../services/free_api_service.dart';
import '../../services/geocoder_service.dart';
import '../../services/moon_calculator.dart';
import '../../services/spirit_day.dart';
import '../../services/spirit_store.dart';
import '../../services/storage_service.dart';
import '../../services/vorhang_symbols_service.dart';
import '../../services/world_today.dart';
import 'chat_tool_cards.dart';
import '../../utils/suche.dart';

class _Tool {
  const _Tool(this.icon, this.name, this.sub, this.use);

  final IconData icon;
  final String name;
  final String sub;

  /// The message to send, null if the member goes back.
  final Future<String?> Function(BuildContext context) use;
}

final _tools = <String, List<_Tool>>{
  'materie': [
    const _Tool(
        Icons.fact_check,
        'Stimmt das?',
        'Behauptung oder Link mit veröffentlichten Prüfungen vergleichen',
        _claim),
    const _Tool(Icons.public, 'Die Welt heute',
        'Eine aktuelle Meldung mit Quelle teilen', _news),
    const _Tool(Icons.location_on, 'Ort auf der Karte',
        'Einen Ort zeigen, der andere interessiert', _place),
    const _Tool(Icons.how_to_vote, 'Abstimmung',
        'Eine Frage mit bis zu vier Antworten', _vote),
    _Tool(Icons.forum, 'Thema des Tages',
        'Jeden Tag ein Artikel, eine Akte oder ein Ort', (_) async {
      final t = themaDesTages(DateTime.now());
      final weg = t.weg;
      return [
        'Thema des Tages: ${t.titel}',
        t.kurz,
        if (weg != null) 'app:${weg.quelle}/${weg.id}',
        if (t.geo.isNotEmpty) 'geo:${t.geo}',
      ].join('\n');
    }),
    _Tool(Icons.help_outline, 'Frage des Tages', 'Eine Frage, alle antworten',
        (_) async => 'Frage des Tages: ${materieFrage(DateTime.now())}'),
    const _Tool(Icons.description_outlined, 'Originaldokument teilen',
        'Ein freigegebenes Papier aus den Akten', _document),
    const _Tool(Icons.menu_book_rounded, 'Buchstelle teilen',
        'Einen Absatz aus einem Buch im Regal', _passage),
  ],
  'energie': [
    const _Tool(Icons.self_improvement, 'Zusammen meditieren',
        'Gleiche Uhr, gleicher Gong', _meditate),
    const _Tool(Icons.style, 'Karte ziehen', 'Deine Tageskarte zeigen', _card),
    const _Tool(Icons.bedtime, 'Traum teilen',
        'Einen Traum aus deinem Tagebuch auswählen', _dream),
    const _Tool(Icons.nightlight_round, 'Mond heute',
        'Mondphase und deine Tageszahl', _moon),
  ],
  'ursprung': [
    const _Tool(Icons.forest, 'Naturort zusammen',
        'Wald, Meer, Regen oder Bergsee mit Geräusch', _nature),
    _Tool(
        Icons.visibility,
        'Fernwahrnehmung-Runde',
        'Alle beschreiben ein verborgenes Bild',
        (_) async =>
            'Fernwahrnehmung: Was siehst du auf dem verborgenen Bild?'),
    _Tool(Icons.air, 'Zusammen atmen', 'Drei Minuten im selben Takt',
        (_) async => 'Zusammen atmen: 3 Minuten'),
    _Tool(Icons.help_outline, 'Frage des Tages', 'Eine Frage, alle antworten',
        (_) async => 'Frage des Tages: ${dayQuestion(DateTime.now())}'),
    const _Tool(Icons.people, 'Volk vorstellen',
        'Ein Volk und seine Sprache als Karte teilen', _people),
    const _Tool(Icons.history_edu, 'Alten Text teilen',
        'Einen Urtext mit Übersetzung zeigen', _oldText),
  ],
  'vorhang': [
    const _Tool(Icons.quiz, 'Durchschaut?',
        'Alltagsszene: Welcher Trick steckt drin?', _scene),
    const _Tool(Icons.search, 'Nachricht prüfen',
        'Werbung oder Nachricht auf Tricks ansehen', _message),
    const _Tool(Icons.auto_stories, 'Symbol nachschlagen',
        'Bedeutung als Karte teilen', _symbol),
    const _Tool(Icons.forum, 'Gute Antwort finden',
        'Drei ruhige Antworten für eine schwierige Lage', _answer),
  ],
};

/// Lets the member choose and fill in a tool. Null without a message.
Future<String?> pickChatTool(
    BuildContext context, String world, Color accent) async {
  final tool = await _sheet<_Tool>(
    context,
    'Werkzeuge',
    (context) => [
      for (final t in _tools[world] ?? const <_Tool>[])
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(t.icon, color: accent),
          title: Text(t.name, style: const TextStyle(color: Colors.white)),
          subtitle: Text(t.sub, style: const TextStyle(color: Colors.white70)),
          onTap: () => Navigator.of(context).pop(t),
        ),
    ],
  );
  if (tool == null || !context.mounted) return null;
  return tool.use(context);
}

Future<T?> _open<T>(BuildContext context, String title, Widget body) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF14100E),
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                body,
              ],
            ),
          ),
        ),
      ),
    );

Future<T?> _sheet<T>(BuildContext context, String title,
        List<Widget> Function(BuildContext) children) =>
    _open<T>(
      context,
      title,
      Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children(context),
        ),
      ),
    );

/// Choice of one entry of [items], each a title and a line below.
Future<int?> _choose(
        BuildContext context, String title, List<(String, String)> items) =>
    _sheet<int>(
      context,
      title,
      (context) => [
        for (final (i, (name, sub)) in items.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: PlainText(name, style: const TextStyle(color: Colors.white)),
            subtitle: sub.isEmpty
                ? null
                : PlainText(sub,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70)),
            onTap: () => Navigator.of(context).pop(i),
          ),
      ],
    );

/// Asks for text. The first [required] fields must be filled.
Future<List<String>?> _ask(
  BuildContext context,
  String title,
  List<String> labels, {
  String button = 'Teilen',
  String? hint,
  int required = 1,
  int maxLength = 300,
}) =>
    _open<List<String>>(
        context, title, _AskForm(labels, button, hint, required, maxLength));

class _AskForm extends StatefulWidget {
  const _AskForm(
      this.labels, this.button, this.hint, this.required, this.maxLength);

  final List<String> labels;
  final String button;
  final String? hint;
  final int required;
  final int maxLength;

  @override
  State<_AskForm> createState() => _AskFormState();
}

class _AskFormState extends State<_AskForm> {
  late final _fields = [
    for (final _ in widget.labels) TextEditingController(),
  ];
  bool _missing = false;

  @override
  void dispose() {
    for (final f in _fields) {
      f.dispose();
    }
    super.dispose();
  }

  void _done() {
    // One line each, so the card can read the message again.
    final values = [
      for (final f in _fields) f.text.trim().replaceAll(RegExp(r'\s+'), ' '),
    ];
    if (values.take(widget.required).any((v) => v.isEmpty)) {
      setState(() => _missing = true);
      return;
    }
    Navigator.of(context).pop(values);
  }

  @override
  Widget build(BuildContext context) {
    final single = widget.labels.length == 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.hint != null)
          Text(widget.hint!, style: const TextStyle(color: Colors.white70)),
        for (final (i, label) in widget.labels.indexed)
          TextField(
            controller: _fields[i],
            autofocus: i == 0,
            minLines: 1,
            maxLines: single ? 5 : 1,
            maxLength: single ? widget.maxLength : 80,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: label,
              labelStyle: const TextStyle(color: Colors.white70),
            ),
          ),
        if (_missing)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Bitte noch ausfüllen.',
                style: TextStyle(color: Colors.orangeAccent)),
          ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
          onPressed: _done,
          child: Text(widget.button),
        ),
      ],
    );
  }
}

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

// ── Materie ──

Future<String?> _claim(BuildContext context) async {
  final v = await _ask(context, 'Stimmt das?', ['Behauptung oder Link']);
  return v == null ? null : 'Stimmt das? ${v[0]}';
}

Future<String?> _news(BuildContext context) async {
  final e = await Navigator.of(context).push<WorldEvent>(
    MaterialPageRoute(builder: (_) => const WorldTodayScreen(pick: true)),
  );
  if (e == null) return null;
  return 'Die Welt heute: ${e.title}\n'
      'Quelle: ${e.source}, ${dayAndTime(e.when)}\n'
      '${e.url}\n'
      'geo:${e.lat},${e.lon}';
}

Future<String?> _place(BuildContext context) async {
  final v = await _ask(context, 'Ort auf der Karte', ['Welcher Ort?'],
      button: 'Suchen', maxLength: 80);
  if (v == null) return null;
  final found = (await GeocoderService().search(v[0])).take(6).toList();
  if (!context.mounted) return null;
  if (found.isEmpty) {
    _say(context, 'Diesen Ort finde ich nicht. Versuch einen anderen Namen.');
    return null;
  }
  final i = await _choose(context, 'Welcher ist es?', [
    for (final r in found) (r.displayName.split(',').first, r.displayName),
  ]);
  if (i == null) return null;
  final r = found[i];
  final parts = r.displayName.split(',');
  final name = parts.length > 1 ? '${parts.first},${parts.last}' : parts.first;
  return 'Ort auf der Karte: $name\ngeo:${r.lat},${r.lon}';
}

Future<String?> _vote(BuildContext context) async {
  final v = await _ask(context, 'Abstimmung',
      ['Frage', 'Antwort 1', 'Antwort 2', 'Antwort 3', 'Antwort 4'],
      required: 3, hint: 'Zwei Antworten reichen.');
  if (v == null) return null;
  final answers = v.skip(1).where((a) => a.isNotEmpty).toSet().toList();
  return [
    'Abstimmung: ${v[0]}',
    for (final (i, a) in answers.indexed) '${i + 1}. $a',
  ].join('\n');
}

Future<String?> _document(BuildContext context) async {
  final i = await _find(context, 'Welches Dokument?',
      [for (final d in originaldokumente) (d.thema, d.name)]);
  if (i == null) return null;
  final d = originaldokumente[i];
  return 'Originaldokument: ${d.name}\nAus: ${d.thema}\n${d.url}\n'
      'app:${d.weg.quelle}/${d.weg.id}';
}

/// Paragraphs of a chapter that are long enough to say something and short
/// enough for a message.
List<String> sharedPassages(BuchKapitel k) => [
      for (final b in k.bloecke)
        if (b.art != 'h' && b.text.length >= 60 && b.text.length <= 900)
          b.text.replaceAll(RegExp(r'\s+'), ' ').trim(),
    ];

Future<String?> _passage(BuildContext context) async {
  final books = [
    for (final w in ['materie', 'vorhang', 'ursprung', 'energie'])
      for (final b in buchKatalog)
        if (b.welt == w) b,
  ];
  final i = await _find(
      context, 'Welches Buch?', [for (final b in books) (b.titel, b.autor)]);
  if (i == null || !context.mounted) return null;
  final book = books[i];
  final BuchInhalt text;
  _say(context, 'Das Buch wird geöffnet …');
  try {
    text = await BuecherService.instance.laden(book.id);
  } catch (e) {
    debugPrint('passage: $e');
    if (context.mounted) {
      _say(context, 'Das Buch ist gerade nicht erreichbar.');
    }
    return null;
  }
  if (!context.mounted) return null;
  final chapters = [
    for (final k in text.kapitel)
      if (sharedPassages(k).isNotEmpty) k,
  ];
  final c = await _find(context, 'Welches Kapitel?', [
    for (final (n, k) in chapters.indexed)
      (k.titel.isEmpty ? 'Abschnitt ${n + 1}' : k.titel, ''),
  ]);
  if (c == null || !context.mounted) return null;
  final passages = sharedPassages(chapters[c]);
  final p = await _find(
      context, 'Welche Stelle?', [for (final t in passages) (t, '')]);
  if (p == null) return null;
  final chapter = chapters[c].titel;
  return [
    'Buchstelle: ${book.titel}',
    '„${passages[p]}“',
    [book.autor, if (chapter.isNotEmpty) chapter].join(', '),
    'app:buch/${book.id}',
  ].join('\n');
}

/// Like [_choose] for long lists: with a field to search in them.
Future<int?> _find(
        BuildContext context, String title, List<(String, String)> items) =>
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF14100E),
      builder: (_) => SafeArea(child: _FindList(title, items)),
    );

class _FindList extends StatefulWidget {
  const _FindList(this.title, this.items);

  final String title;
  final List<(String, String)> items;

  @override
  State<_FindList> createState() => _FindListState();
}

class _FindListState extends State<_FindList> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final found = [
      for (final (i, (name, sub)) in widget.items.indexed)
        if (sucheTrifft(_q, [name, sub])) i,
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600)),
            TextField(
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Suchen',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            Expanded(
              child: found.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Text('Dazu steht hier nichts.',
                          style: TextStyle(color: Colors.white70)),
                    )
                  : ListView.builder(
                      itemCount: found.length,
                      itemBuilder: (context, n) {
                        final (name, sub) = widget.items[found[n]];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: PlainText(name,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white)),
                          subtitle: sub.isEmpty
                              ? null
                              : PlainText(sub,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      const TextStyle(color: Colors.white70)),
                          onTap: () => Navigator.of(context).pop(found[n]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Energie ──

Future<String?> _meditate(BuildContext context) async {
  const minutes = [5, 10, 20];
  final i = await _choose(context, 'Wie lange?', [
    for (final m in minutes) ('$m Minuten', 'Beginnt eine Minute später'),
  ]);
  return i == null ? null : 'Zusammen meditieren: ${minutes[i]} Minuten';
}

Future<String?> _card(BuildContext context) async {
  final card = await drawSpiritDayCard();
  return 'Karte gezogen: ${card.name}\n${card.meaning}';
}

Future<String?> _dream(BuildContext context) async {
  var rows = const <Map<String, dynamic>>[];
  try {
    rows = (await SpiritStore.of('dream_journal_v2').rows()).take(20).toList();
  } catch (e) {
    debugPrint('dreams: $e');
  }
  if (!context.mounted) return null;
  if (rows.isEmpty) {
    _say(context, 'In deinem Traumtagebuch steht noch nichts.');
    return null;
  }
  String title(Map<String, dynamic> r) {
    final t = '${r['title'] ?? ''}'.trim();
    return t.isEmpty ? 'Ohne Titel' : t;
  }

  final i = await _choose(
      context, 'Welchen Traum teilst du? Alle im Chat können ihn lesen.', [
    for (final r in rows) (title(r), '${r['description'] ?? ''}'),
  ]);
  if (i == null) return null;
  var text = '${rows[i]['description'] ?? ''}'.trim();
  if (text.length > 1200) text = '${text.substring(0, 1200)} …';
  return 'Traum: ${title(rows[i])}\n$text';
}

Future<String?> _moon(BuildContext context) async {
  final m = calculateMoonSnapshot(DateTime.now().toUtc());
  final day =
      spiritDayNumber(StorageService().getEnergieProfile(), DateTime.now());
  return [
    'Mond heute: ${m.phaseLabel}',
    'Beleuchtet: ${(m.illumination * 100).round()} Prozent',
    if (day != null) 'Meine Tageszahl: $day',
  ].join('\n');
}

// ── Ursprung ──

Future<String?> _nature(BuildContext context) async {
  final i = await _choose(
      context, 'Welcher Ort?', [for (final p in naturePlaces) (p.name, '')]);
  return i == null ? null : 'Naturort: ${naturePlaces[i].name}';
}

Future<String?> _people(BuildContext context) async {
  final i = await _choose(context, 'Welches Volk?',
      [for (final v in kVoelker) (v.name, '${v.region} · ${v.sprache}')]);
  if (i == null) return null;
  final v = kVoelker[i];
  return 'Volk: ${v.name}\n${v.region}. Sprache: ${v.sprache}.';
}

Future<String?> _oldText(BuildContext context) async {
  final texte = [for (final w in alteWerke) w.text.info];
  final i = await _choose(context, 'Welcher Text?',
      [for (final t in texte) (t.titel, '${t.sprachName} · ${t.stelle}')]);
  if (i == null) return null;
  final t = texte[i];
  return 'Alter Text: ${t.titel}\n${t.stelle}, ${t.sprachName}.';
}

// ── Vorhang ──

Future<String?> _scene(BuildContext context) async {
  final i = await _choose(context, 'Welche Szene?',
      [for (final s in trickScenes) (s.title, s.text)]);
  return i == null ? null : 'Durchschaut? ${trickScenes[i].title}';
}

Future<String?> _message(BuildContext context) async {
  final v = await _ask(context, 'Nachricht prüfen', ['Text der Nachricht'],
      maxLength: 1000,
      hint: 'Bitte keine Namen, Nummern oder Adressen mitkopieren. '
          'Alle im Chat können den Text lesen.');
  return v == null ? null : 'Nachricht geprüft: ${v[0]}';
}

Future<String?> _symbol(BuildContext context) async {
  final v = await _ask(context, 'Symbol nachschlagen', ['Welches Symbol?'],
      button: 'Suchen', maxLength: 60);
  if (v == null) return null;
  final found = (await VorhangSymbolsService.instance.fetch(searchQuery: v[0]))
      .take(20)
      .toList();
  if (!context.mounted) return null;
  if (found.isEmpty) {
    _say(context, 'Zu „${v[0]}“ steht hier noch nichts.');
    return null;
  }
  final i = await _choose(context, 'Welches meinst du?',
      [for (final s in found) (s.name, s.shortMeaning ?? '')]);
  if (i == null) return null;
  final s = found[i];
  return [
    'Symbol: ${s.name}',
    if ((s.shortMeaning ?? '').isNotEmpty) s.shortMeaning!,
    if ((s.origin ?? '').isNotEmpty) 'Herkunft: ${s.origin}',
  ].join('\n');
}

/// Words that need people, not a clever answer.
final _danger = RegExp(
    'suizid|selbstmord|umbringen|bring.* um|nicht mehr leben|sterben will|'
    'will sterben|schlägt mich|geschlagen|verprügel|vergewaltig|bedroht|'
    'messer|waffe|missbrauch|würgt|gewalt',
    caseSensitive: false);

Future<String?> _answer(BuildContext context) async {
  final v = await _ask(context, 'Gute Antwort finden', ['Was ist passiert?'],
      button: 'Antworten suchen',
      maxLength: 500,
      hint: 'Schreib kurz, was jemand zu dir gesagt hat. Keine Namen. '
          'Du siehst die Antworten zuerst allein.');
  if (v == null || !context.mounted) return null;
  if (_danger.hasMatch(v[0])) {
    await _open<void>(
      context,
      'Hol dir bitte Hilfe',
      const Text(
        'Bei Gefahr ruf sofort die 110 an, in Österreich die 133, in der '
        'Schweiz die 117.\n\n'
        'Zum Reden ist die Telefonseelsorge immer da, kostenlos: '
        '0800 111 0 111. In Österreich 142, in der Schweiz 143.',
        style: TextStyle(color: Colors.white, fontSize: 18, height: 1.5),
      ),
    );
    return null;
  }
  final share = await _open<String>(
      context, 'Drei ruhige Antworten', _AnswersView(situation: v[0]));
  return share;
}

class _AnswersView extends StatefulWidget {
  const _AnswersView({required this.situation});

  final String situation;

  @override
  State<_AnswersView> createState() => _AnswersViewState();
}

class _AnswersViewState extends State<_AnswersView> {
  late final _result = _calmAnswers(widget.situation);

  @override
  Widget build(BuildContext context) => FutureBuilder<(List<String>, bool)>(
        future: _result,
        builder: (context, snap) {
          final data = snap.data;
          if (data == null) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: WBListLoading(rows: 3),
            );
          }
          final (answers, ai) = data;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ai
                    ? 'Vorschläge einer KI. Nimm nur, was zu dir passt.'
                    : 'Bewährte Sätze, die in vielen Lagen helfen.',
                style: const TextStyle(color: Colors.white70),
              ),
              for (final a in answers)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: PlainText('„$a“',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 18, height: 1.4)),
                ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
                onPressed: () => Navigator.of(context).pop([
                  'Gute Antwort: ${widget.situation}',
                  for (final (i, a) in answers.indexed) '${i + 1}. $a',
                  if (ai) 'Vorschläge einer KI',
                ].join('\n')),
                child: const Text('Im Chat teilen'),
              ),
            ],
          );
        },
      );
}

/// Three answers, and whether an AI wrote them.
Future<(List<String>, bool)> _calmAnswers(String situation) async {
  try {
    final text = await FreeApiService.instance
        .fetchWorkersAI(
          mode: 'ruhig',
          question: situation,
          systemPrompt:
              'Jemand beschreibt eine schwierige Situation im Alltag. Gib genau '
              'drei kurze, ruhige, freundliche Antworten auf Deutsch, die die '
              'Person laut sagen kann. Klar, ohne Vorwurf, ohne Drohung. Jede '
              'Antwort in eine eigene Zeile, ohne Nummer und ohne Erklärung.',
          maxTokens: 250,
        )
        .timeout(const Duration(seconds: 25));
    final lines = [
      for (final l in (text ?? '').split('\n'))
        l
            .replaceFirst(RegExp(r'^\s*(\d+[.)]|[-*•])\s*'), '')
            .replaceAll(RegExp('["„“”]'), '')
            .trim(),
    ].where((l) => l.length > 8 && l.length < 220 && !l.endsWith(':'));
    if (lines.length >= 3) return (lines.take(3).toList(), true);
  } catch (e) {
    debugPrint('calm answers: $e');
  }
  final known = [
    for (final f in detectManipulation(situation).findings)
      if (trickFuer(f.technique.id) case final t?) t,
  ];
  return (
    known.isNotEmpty
        ? known.first.answers
        : const [
            'Ich möchte kurz darüber nachdenken und melde mich.',
            'So möchte ich nicht, dass wir miteinander reden.',
            'Was genau wünschst du dir von mir?',
          ],
    false,
  );
}

/// The card of a tool message, null for a normal message.
Widget? chatToolCard(Map<String, dynamic> msg, String world, Color accent) {
  final text = '${msg['message'] ?? msg['content'] ?? ''}'.trim();
  final kind = toolKind(text);
  if (kind == null) return null;
  final id = '${msg['id'] ?? ''}';
  return ChatToolCard(
    key: ValueKey('tool_$id'),
    id: id,
    kind: kind,
    text: text,
    world: world,
    accent: accent,
    sent: DateTime.tryParse('${msg['created_at'] ?? ''}')?.toLocal() ??
        DateTime.now(),
  );
}
