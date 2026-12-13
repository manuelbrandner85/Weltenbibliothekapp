// Cards for the messages of the chat tools, see chat_tools.dart.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/everyday_tricks.dart';
import '../../services/manipulation_detector.dart';
import '../betrug_hilfe.dart';
import '../../data/erklaert/erklaert_modell.dart';
import '../../screens/materie/claim_check_screen.dart';
import '../../screens/shared/erklaert/verweis_zeile.dart';
import '../../screens/shared/together_screen.dart';
import '../../screens/shared/unified_world_map_screen.dart';
import '../../screens/ursprung/nature_place_screen.dart';
import '../../screens/vorhang/see_through_screen.dart';
import '../../services/app_suche/app_suche.dart';
import '../../services/app_suche/app_suche_quellen.dart';
import '../../services/shared_answers.dart';
import '../../services/spirit_day.dart';
import '../../services/world_today.dart' show two;
import '../live/live_picture.dart';
import '../wb/wb_tarot_card.dart';

enum ToolKind {
  claim('Stimmt das? '),
  news('Die Welt heute: '),
  place('Ort auf der Karte: '),
  vote('Abstimmung: '),
  meditate('Zusammen meditieren: '),
  card('Karte gezogen: '),
  dream('Traum: '),
  moon('Mond heute: '),
  nature('Naturort: '),
  hidden('Fernwahrnehmung: '),
  breathe('Zusammen atmen: '),
  question('Frage des Tages: '),
  people('Volk: '),
  oldText('Alter Text: '),
  topic('Thema des Tages: '),
  document('Originaldokument: '),
  passage('Buchstelle: '),
  scene('Durchschaut? '),
  message('Nachricht geprüft: '),
  symbol('Symbol: '),
  answer('Gute Antwort: ');

  const ToolKind(this.start);

  final String start;
}

ToolKind? toolKind(String text) {
  for (final k in ToolKind.values) {
    if (text.startsWith(k.start) && text.length > k.start.length) return k;
  }
  return null;
}

/// Latitude and longitude of a line "geo:lat,lon".
(double, double)? toolPlace(String text) {
  final m =
      RegExp(r'^geo:(-?[\d.]+),(-?[\d.]+)$', multiLine: true).firstMatch(text);
  final lat = double.tryParse(m?.group(1) ?? '');
  final lon = double.tryParse(m?.group(2) ?? '');
  if (lat == null || lon == null || lat.abs() > 90 || lon.abs() > 180) {
    return null;
  }
  return (lat, lon);
}

/// Page of the app named by a line "app:source/id".
Verweis? toolPage(String text, String label) {
  final m =
      RegExp(r'^app:([a-z]+)/(\S+)$', multiLine: true).firstMatch(text);
  if (m == null) return null;
  final v = Verweis(label, m.group(1)!, m.group(2)!);
  return verweisGibtEs(v) ? v : null;
}

/// The numbered lines of a message.
List<String> toolAnswers(String text) => [
      for (final m in RegExp(r'^\d\. (.+)$', multiLine: true).allMatches(text))
        m.group(1)!.trim(),
    ];

/// How long the picture of a round stays hidden.
const hiddenFor = Duration(minutes: 3);

const _hiddenPictures = [
  'nature_wald',
  'nature_meer',
  'nature_regen',
  'nature_bergsee',
  'room_materie',
  'room_energie',
  'room_ursprung',
  'room_vorhang',
  'scene_geschenk',
  'scene_umzug',
];

/// The same picture on every phone.
String hiddenPicture(String id) {
  final n = id.codeUnits.fold<int>(7, (h, c) => (h * 31 + c) % 1000003);
  return 'assets/live/${_hiddenPictures[n % _hiddenPictures.length]}.webp';
}

const _white = TextStyle(color: Colors.white, fontSize: 16, height: 1.4);
const _grey = TextStyle(color: Colors.white70, fontSize: 14, height: 1.4);

class ChatToolCard extends StatefulWidget {
  const ChatToolCard({
    super.key,
    required this.id,
    required this.kind,
    required this.text,
    required this.world,
    required this.accent,
    required this.sent,
  });

  final String id;
  final ToolKind kind;
  final String text;
  final String world;
  final Color accent;
  final DateTime sent;

  @override
  State<ChatToolCard> createState() => _ChatToolCardState();
}

class _ChatToolCardState extends State<ChatToolCard> {
  SharedAnswers? _answers;
  Timer? _tick;
  final _input = TextEditingController();

  ToolKind get _kind => widget.kind;
  List<String> get _lines =>
      widget.text.substring(_kind.start.length).split('\n');
  String get _first => _lines.first.trim();
  String get _rest => _lines.skip(1).join('\n').trim();

  void _changed() => setState(() {});

  @override
  void initState() {
    super.initState();
    // Messages still on their way have no id of the server.
    final known = widget.id.length == 36;
    final day = widget.sent;
    final topic = switch (_kind) {
      ToolKind.vote ||
      ToolKind.scene ||
      ToolKind.hidden ||
      ToolKind.meditate ||
      ToolKind.breathe =>
        known ? 'msg:${widget.id}' : null,
      ToolKind.question =>
        // Materie has its own question, so its answers stay apart too.
        '${widget.world == 'materie' ? 'materie-frage' : 'frage'}:'
            '${day.year}-${two(day.month)}-${two(day.day)}',
      ToolKind.topic =>
        'thema:${day.year}-${two(day.month)}-${two(day.day)}',
      _ => null,
    };
    if (topic != null) _answers = SharedAnswers(topic)..addListener(_changed);
    if (_kind == ToolKind.hidden ||
        _kind == ToolKind.meditate ||
        _kind == ToolKind.breathe) {
      _tick = Timer.periodic(const Duration(seconds: 1), (t) {
        if (DateTime.now().difference(widget.sent).inMinutes > 30) t.cancel();
        _changed();
      });
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _answers?.dispose();
    _input.dispose();
    super.dispose();
  }

  Future<void> _give(String answer) async {
    final ok = await _answers?.give(answer) ?? false;
    if (!mounted) return;
    if (ok) {
      _input.clear();
      FocusScope.of(context).unfocus();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Das hat nicht geklappt. Bist du angemeldet?')));
  }

  void _open(Widget page) =>
      Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));

  Widget _button(String label, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: widget.accent),
            minimumSize: const Size(48, 48),
          ),
          onPressed: onTap,
          child: Text(label),
        ),
      );

  Widget _photo(String asset, double ratio) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: ratio,
            child: LivePicture(asset, shade: 0),
          ),
        ),
      );

  void _submit() {
    final text = _input.text.trim();
    if (text.isNotEmpty) _give(text);
  }

  /// Free answers of everybody, and the field for the own one.
  List<Widget> _written(String label, {bool show = true, bool open = true}) {
    final a = _answers;
    if (a == null) return const [Text('Wird gesendet …', style: _grey)];
    return [
      if (show)
        for (final x in a.all)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: PlainText(
                '${x.name.isEmpty ? 'Mitglied' : x.name}: ${x.answer}',
                style: _white),
          )
      else if (a.all.isNotEmpty)
        Text('Antworten bisher: ${a.all.length}', style: _grey),
      if (open)
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                maxLength: 300,
                style: _white,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  counterText: '',
                  labelText: a.mine == null ? label : 'Antwort ändern',
                  labelStyle: _grey,
                ),
              ),
            ),
            TextButton(onPressed: _submit, child: const Text('Senden')),
          ],
        ),
    ];
  }

  List<Widget> _vote() {
    final a = _answers;
    return [
      for (final c in toolAnswers(widget.text))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: Colors.white,
              side: BorderSide(
                color: a?.mine == c ? widget.accent : Colors.white24,
                width: a?.mine == c ? 2 : 1,
              ),
            ),
            onPressed: a == null ? null : () => _give(c),
            child: Row(
              children: [
                Expanded(child: PlainText(c)),
                PlainText('${a?.count(c) ?? 0}'),
              ],
            ),
          ),
        ),
      const SizedBox(height: 6),
      Text('Stimmen: ${a?.all.length ?? 0}', style: _grey),
    ];
  }

  List<Widget> _together() {
    final minutes =
        int.tryParse(RegExp(r'\d+').firstMatch(_first)?.group(0) ?? '') ?? 3;
    final start = widget.sent.add(togetherWait);
    final now = DateTime.now();
    final over = now.isAfter(start.add(Duration(minutes: minutes)));
    final wait = start.difference(now).inSeconds;
    final state = over
        ? 'Vorbei.'
        : wait > 0
            ? 'Beginnt in $wait Sekunden.'
            : 'Läuft gerade.';
    return [
      Text('$state Dabei: ${_answers?.all.length ?? 0}', style: _grey),
      if (!over && _answers != null)
        _button(
          'Mitmachen',
          () => _open(TogetherScreen(
            world: widget.world,
            start: start,
            minutes: minutes,
            topic: 'msg:${widget.id}',
            breathing: _kind == ToolKind.breathe,
          )),
        ),
    ];
  }

  List<Widget> _hidden() {
    final left = widget.sent.add(hiddenFor).difference(DateTime.now());
    final open = left <= Duration.zero;
    return [
      if (open)
        _photo(hiddenPicture(widget.id), 4 / 3)
      else
        Text(
          'Schließ kurz die Augen und schreib, was du siehst. Das Bild '
          'erscheint in ${left.inMinutes}:${two(left.inSeconds % 60)}.',
          style: _grey,
        ),
      ..._written('Was siehst du?', show: open, open: !open),
    ];
  }

  List<Widget> _scene() {
    for (final s in trickScenes) {
      if (s.title != _first) continue;
      return [
        const SizedBox(height: 8),
        TrickSceneView(
          scene: s,
          chosen: _answers?.mine,
          onChoose: _give,
          count: _answers?.count,
        ),
      ];
    }
    return const [];
  }

  List<Widget> _message() {
    final r = detectManipulation(_first);
    if (r.findings.isEmpty) {
      return const [
        Text(
          'Keine bekannten Trickwörter gefunden. Das ist keine Garantie. '
          'Gib nie Passwörter oder Codes weiter.',
          style: _grey,
        ),
      ];
    }
    return [
      const SizedBox(height: 8),
      const Text('Mögliche Tricks:', style: _white),
      for (final f in r.findings)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('${f.technique.name}. ${f.technique.explain}',
              style: _grey),
        ),
      if (r.betrug) ...[
        const SizedBox(height: 12),
        const BetrugHilfe(),
      ],
    ];
  }

  List<Widget> _tarot() => [
        for (final c in tarotDeck)
          if (c.name == _first)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: WBTarotCard(c.fullId,
                  height: 180, fallback: const SizedBox.shrink()),
            ),
        PlainText(_rest, style: _white),
      ];

  List<Widget> _places() {
    final p = toolPlace(widget.text);
    final url = RegExp(r'https?://\S+').firstMatch(_rest)?.group(0);
    final source = _lines.where((l) => l.startsWith('Quelle: ')).join();
    return [
      if (source.isNotEmpty) PlainText(source, style: _grey),
      Wrap(
        spacing: 8,
        children: [
          if (p != null)
            _button(
              'Auf der Karte zeigen',
              () => _open(UnifiedWorldMapScreen(
                  world: widget.world, lat: p.$1, lon: p.$2)),
            ),
          if (url != null) _button('Quelle öffnen', () => openSource(url)),
        ],
      ),
    ];
  }

  /// Opens the thing the card is about, found by its title.
  Widget _entry(String label, String quelle) => _button(label, () async {
        SuchTreffer? t;
        try {
          t = await appSuche.eintrag(quelle, titel: _first);
        } catch (_) {
          // Said below.
        }
        if (!mounted) return;
        if (t != null) {
          await t.oeffnen(context);
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Das lässt sich gerade nicht öffnen. Bitte versuch '
                'es später noch einmal.')));
      });

  /// Readable lines, then the ways into the app and to the source.
  List<Widget> _linked(String label) {
    final lines = [
      for (final l in _lines.skip(1))
        if (l.trim().isNotEmpty &&
            !l.startsWith('app:') &&
            !l.startsWith('geo:') &&
            !l.startsWith('http'))
          l.trim(),
    ];
    final page = toolPage(widget.text, label);
    final place = toolPlace(widget.text);
    final url =
        RegExp(r'^https?://\S+$', multiLine: true).firstMatch(_rest)?.group(0);
    return [
      for (final l in lines)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: PlainText(l, style: _white),
        ),
      Wrap(
        spacing: 8,
        children: [
          if (url != null)
            _button('Dokument öffnen', () => openSource(url)),
          if (page != null)
            _button(label, () => oeffneVerweis(context, page)),
          if (place != null)
            _button(
              'Auf der Karte zeigen',
              () => _open(UnifiedWorldMapScreen(
                  world: widget.world, lat: place.$1, lon: place.$2)),
            ),
        ],
      ),
    ];
  }

  List<Widget> _nature() => [
        for (final p in naturePlaces)
          if (p.name == _first) ...[
            _photo(p.asset, 2),
            _button('Hingehen', () => _open(NaturePlaceScreen(p))),
          ],
      ];

  @override
  Widget build(BuildContext context) {
    final body = switch (_kind) {
      ToolKind.claim => [ClaimCheckView(_first)],
      ToolKind.news || ToolKind.place => _places(),
      ToolKind.vote => _vote(),
      ToolKind.meditate || ToolKind.breathe => _together(),
      ToolKind.card => _tarot(),
      ToolKind.nature => _nature(),
      ToolKind.hidden => _hidden(),
      ToolKind.question => _written('Deine Antwort'),
      ToolKind.topic => [
          ..._linked('Darüber lesen'),
          ..._written('Was denkst du darüber?'),
        ],
      ToolKind.document => _linked('Zur Akte'),
      ToolKind.passage => _linked('Im Buch lesen'),
      ToolKind.scene => _scene(),
      ToolKind.message => _message(),
      ToolKind.people => [
          if (_rest.isNotEmpty) PlainText(_rest, style: _white),
          _entry('Volk ansehen', 'volk'),
        ],
      ToolKind.oldText => [
          if (_rest.isNotEmpty) PlainText(_rest, style: _white),
          _entry('Text lesen', 'alter_text'),
        ],
      ToolKind.symbol => [
          if (_rest.isNotEmpty) PlainText(_rest, style: _white),
          _entry('Symbol ansehen', 'symbol'),
        ],
      ToolKind.dream || ToolKind.moon || ToolKind.answer => [
          if (_rest.isNotEmpty) PlainText(_rest, style: _white)
        ],
    };
    return SizedBox(
      width: double.infinity,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _kind.start.trim().replaceFirst(RegExp(r':$'), ''),
              style: TextStyle(
                color: widget.accent,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (_kind != ToolKind.hidden) PlainText(_first, style: _white),
            ...body,
          ],
        ),
      ),
    );
  }
}
