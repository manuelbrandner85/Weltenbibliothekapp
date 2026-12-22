// Enneagram: 36 statements on four pages, then type, wing and growth.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/enneagramm.dart';
import '../../services/enneagramm_verlauf.dart';
import '../../services/selbst_ergebnisse.dart';
import '../../services/spirit_diary.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../../widgets/restriction_gate.dart';
import 'enneagramm_grafik.dart';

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

  /// Points of the run shown, and of the run before it.
  EnneagrammDurchgang? _jetzt;
  EnneagrammDurchgang? _vorher;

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
    final verlauf = await EnneagrammVerlauf.laden();
    if (mounted && e != null && _antworten.isEmpty) {
      setState(() {
        _ergebnis = e;
        if (verlauf.isNotEmpty) {
          _jetzt = verlauf.last;
          _vorher = verlauf.length > 1 ? verlauf[verlauf.length - 2] : null;
        }
      });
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
      final jetzt = DateTime.now();
      final e = enneagrammAuswerten(_antworten, jetzt);
      final durchgang =
          EnneagrammDurchgang(jetzt, enneagrammPunkte(_antworten));
      setState(() {
        _ergebnis = e;
        _jetzt = durchgang;
      });
      _speichern(e, durchgang);
    }
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _speichern(EnneagrammErgebnis e, EnneagrammDurchgang d) async {
    final melden = ScaffoldMessenger.of(context);
    try {
      final alt = await EnneagrammVerlauf.laden();
      if (mounted && alt.isNotEmpty) setState(() => _vorher = alt.last);
      await EnneagrammVerlauf.hinzufuegen(d);
      await speichereEnneagramm(e);
      await SpiritDiary.saveNote(tool: 'Enneagramm', result: e.name, note: '');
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
      _jetzt = null;
      _vorher = null;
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

  String _datum(DateTime d) =>
      '${d.day}.${d.month}.${d.year}';

  /// Bars, comparison, own steps and how the points came about.
  List<Widget> _punkteTeil() {
    final jetzt = _jetzt;
    if (jetzt == null) {
      return const [
        SizedBox(height: 12),
        Text(
            'Deine Punkte je Typ wurden bei diesem älteren Ergebnis noch nicht '
            'gespeichert. Beantworte die Sätze noch einmal, dann siehst du '
            'sie hier als Grafik und beim nächsten Mal den Vergleich.',
            style: _klein),
      ];
    }
    final vorher = _vorher;
    return [
      const WissenTitel('Deine Punkte'),
      EnneagrammGrafik(jetzt: jetzt.punkte, vorher: vorher?.punkte),
      const SizedBox(height: 8),
      if (vorher == null)
        const Text(
            'Das ist dein erster gespeicherter Durchgang. Beim nächsten Mal '
            'siehst du hier, was sich verändert hat.',
            style: _klein)
      else ...[
        Text('Vergleich mit dem ${_datum(vorher.wann)}', style: _klein),
        const SizedBox(height: 4),
        for (final z in enneagrammVergleich(jetzt, vorher))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(z, style: _text),
          ),
      ],
      const WissenTitel('Deine Schritte aus deinen Punkten'),
      for (final z in enneagrammSchritte(jetzt.punkte))
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 3, right: 8),
                child: Icon(Icons.check_circle_outline, size: 18, color: _gold),
              ),
              Expanded(child: Text(z, style: _text)),
            ],
          ),
        ),
      RechenwegBox(
        tool: 'Enneagramm',
        ueberlieferung: 'enneagramm',
        schritte: [
          RechenSchritt('Punkte je Typ', '36 Sätze, je 4 pro Typ',
              rechnung: 'Jede Antwort gibt Punkte: „Passt nicht“ 0, „Ein '
                  'wenig“ 1, „Oft“ 2, „Genau so“ 3. Die vier Sätze eines Typs '
                  'werden zusammengezählt, also höchstens 12.\n'
                  '${enneagrammRechenweg(jetzt.punkte).join('\n')}',
              merken: false),
          RechenSchritt('Stärkster Typ', 'Typ ${jetzt.staerkster}',
              rechnung: 'Der Typ mit den meisten Punkten. Bei Gleichstand '
                  'zeigt die App alle gleich starken Typen.'),
          RechenSchritt(
              'Flügel',
              _ergebnis?.fluegel == null
                  ? 'gleich stark'
                  : 'Typ ${_ergebnis!.fluegel}',
              rechnung: 'Von den beiden Nachbarzahlen im Kreis (bei 1 sind '
                  'es 9 und 2) zählt die mit mehr Punkten.'),
          RechenSchritt(
              'Stress und Wachstum',
              'Typ ${enneagrammStress[jetzt.staerkster - 1]} und Typ '
                  '${enneagrammTypen[jetzt.staerkster - 1].wachstum}',
              rechnung: 'Feste Linien im Enneagramm-Bild: 1→4 und 1→7, '
                  '2→8 und 2→4, 3→9 und 3→6, 4→2 und 4→1, 5→7 und 5→8, '
                  '6→3 und 6→9, 7→1 und 7→5, 8→5 und 8→2, 9→6 und 9→3 '
                  '(erst Stress, dann Wachstum).',
              merken: false),
        ],
      ),
    ];
  }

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
      ..._punkteTeil(),
      const SizedBox(height: 16),
      SpiritForYou(
        meaning: 'Der Typ beschreibt eine Gewohnheit, worauf du zuerst '
            'achtest. Du bist mehr als eine Zahl.',
        today: _jetzt == null
            ? typ.schritt
            : enneagrammSchritte(_jetzt!.punkte).first,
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
