// Enneagram: 36 statements on four pages, then type, wing and growth.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/enneagramm.dart';
import '../../services/selbst_ergebnisse.dart';
import '../../services/spirit_diary.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../../widgets/restriction_gate.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _klein = TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);

class EnneagrammScreen extends StatefulWidget {
  const EnneagrammScreen({super.key});

  @override
  State<EnneagrammScreen> createState() => _EnneagrammScreenState();
}

class _EnneagrammScreenState extends State<EnneagrammScreen> {
  static const _kEntwurf = 'entwurf_enneagramm';

  final _antworten = <int, int>{};
  final _scroll = ScrollController();
  int _seite = 0;
  EnneagrammErgebnis? _ergebnis;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  /// Answers of an unfinished test come first, then the last result.
  Future<void> _laden() async {
    final prefs = await SharedPreferences.getInstance();
    final antworten = <int, int>{};
    var seite = 0;
    try {
      final raw = prefs.getString(_kEntwurf);
      if (raw != null) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        seite = (map['seite'] as int).clamp(0, 3);
        (map['antworten'] as Map<String, dynamic>).forEach((i, wert) {
          antworten[int.parse(i)] = wert as int;
        });
      }
    } catch (e) {
      debugPrint('Enneagramm: $e');
      antworten.clear();
    }
    if (antworten.isNotEmpty) {
      if (!mounted || _antworten.isNotEmpty) return;
      setState(() {
        _antworten.addAll(antworten);
        _seite = seite;
      });
      return;
    }
    final e = await ladeEnneagramm();
    if (mounted && e != null && _antworten.isEmpty) {
      setState(() => _ergebnis = e);
    }
  }

  /// Keeps the answers so far, so leaving the page does not lose them.
  Future<void> _merken() async {
    final stand = jsonEncode({
      'seite': _seite,
      'antworten': {for (final a in _antworten.entries) '${a.key}': a.value},
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kEntwurf, stand);
  }

  Future<void> _entwurfWeg() async =>
      (await SharedPreferences.getInstance()).remove(_kEntwurf);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool get _voll => [
        for (var i = _seite * 9; i < _seite * 9 + 9; i++)
          _antworten.containsKey(i)
      ].every((da) => da);

  void _weiter() {
    if (_seite < 3) {
      setState(() => _seite++);
      _merken();
    } else {
      final e = enneagrammAuswerten(_antworten, DateTime.now());
      setState(() => _ergebnis = e);
      _speichern(e);
    }
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _speichern(EnneagrammErgebnis e) async {
    final melden = ScaffoldMessenger.of(context);
    try {
      await speichereEnneagramm(e);
      await SpiritDiary.saveNote(
          tool: 'Enneagramm', result: e.name, note: '');
      await _entwurfWeg();
    } catch (error) {
      debugPrint('Enneagramm: $error');
      melden.showSnackBar(const SnackBar(
          content: Text('Das Speichern hat nicht geklappt. Deine Antworten '
              'sind noch da. Öffne das Enneagramm später noch einmal.')));
    }
  }

  void _neu() {
    setState(() {
      _antworten.clear();
      _seite = 0;
      _ergebnis = null;
    });
    _entwurfWeg();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final ergebnis = _ergebnis;
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF080609),
      appBar: const WBGlassAppBar(world: WBWorld.energie, title: 'Enneagramm'),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: ergebnis == null ? _fragen() : _antwort(ergebnis),
      ),
    );
  }

  List<Widget> _fragen() => [
        if (_seite == 0) ...[
          const Text(
            'Neun Typen beschreiben, worauf Menschen zuerst achten. Lies 36 '
            'Sätze und tippe an, wie gut sie zu dir passen. Es gibt kein '
            'richtig und kein falsch, denk einfach an die letzten Monate.',
            style: _text,
          ),
          const SizedBox(height: 14),
        ],
        Text('Seite ${_seite + 1} von 4', style: _klein),
        const SizedBox(height: 10),
        for (var i = _seite * 9; i < _seite * 9 + 9; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: WBPanel(
              world: WBWorld.energie,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(enneagrammAussage(i), style: _text),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final (wert, wort) in enneagrammAntworten.indexed)
                        ChoiceChip(
                          label: Text(wort),
                          selected: _antworten[i] == wert,
                          onSelected: (_) {
                            setState(() => _antworten[i] = wert);
                            _merken();
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        FilledButton(
          onPressed: _voll ? _weiter : null,
          child: Text(_seite < 3 ? 'Weiter' : 'Ergebnis ansehen'),
        ),
        if (!_voll)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Beantworte alle neun Sätze, dann geht es weiter.',
                textAlign: TextAlign.center, style: _klein),
          ),
        if (_seite > 0)
          TextButton(
            onPressed: () {
              setState(() => _seite--);
              _merken();
            },
            child: const Text('Zurück'),
          ),
      ];

  List<Widget> _antwort(EnneagrammErgebnis e) {
    final typ = e.text;
    final fluegel = e.fluegel;
    final ziel = enneagrammTypen[typ.wachstum - 1];
    return [
      Text(e.name,
          style: const TextStyle(
              color: _gold, fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      if (e.gleichauf.length > 1) ...[
        const Text(
            'Diese Typen liegen bei dir gleichauf. Lies sie beide und '
            'entscheide selbst, welcher dich besser trifft.',
            style: _klein),
        const SizedBox(height: 8),
        for (final t in e.gleichauf.skip(1))
          Text('Typ $t: ${enneagrammTypen[t - 1].kern}', style: _text),
        const SizedBox(height: 8),
      ],
      Text(typ.kern, style: _text),
      const WissenTitel('Das kannst du gut'),
      Text(typ.staerke, style: _text),
      const WissenTitel('Darauf darfst du achten'),
      Text(typ.falle, style: _text),
      const WissenTitel('Dein Flügel'),
      Text(
        fluegel == null
            ? 'Die beiden Nachbarn deines Typs sind bei dir gleich stark.'
            : 'Deine Nachbarzahl $fluegel ist bei dir stärker als die andere. '
                'Sie färbt deinen Typ: ${enneagrammTypen[fluegel - 1].kern}',
        style: _text,
      ),
      const WissenTitel('Wie du wachsen kannst'),
      Text(
        'Von deinem Typ führt eine Linie zu Typ ${typ.wachstum}. Von ihm '
        'kannst du dir etwas abschauen. ${ziel.staerke}',
        style: _text,
      ),
      const SizedBox(height: 16),
      SpiritForYou(
        meaning: 'Der Typ beschreibt eine Gewohnheit. Du bist mehr als eine '
            'Zahl.',
        today: typ.schritt,
        question: typ.frage,
        source: 'Enneagramm',
      ),
      const WissenTitel('Alle neun Typen'),
      for (final (i, t) in enneagrammTypen.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                  text: '${i + 1}. ${t.name}. ',
                  style: const TextStyle(
                      color: _gold, fontWeight: FontWeight.w700)),
              TextSpan(text: t.kern),
            ]),
            style: _text,
          ),
        ),
      const SizedBox(height: 8),
      OutlinedButton(
          onPressed: _neu, child: const Text('Noch einmal beantworten')),
    ];
  }
}
