// Reality-Check: describe a situation, get the hermetic law that fits it and
// a step for today.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../../data/hermetic_laws.dart';
import '../../../services/spirit_ai_service.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/restriction_gate.dart';

class _HermeticCheck {
  final String prinzip;
  final String emoji;
  final String frage;
  final List<String> antworten;
  final String hinweis;
  const _HermeticCheck({
    required this.prinzip,
    required this.emoji,
    required this.frage,
    required this.antworten,
    required this.hinweis,
  });
}

class HermeticRealityCheckScreen extends StatefulWidget {
  const HermeticRealityCheckScreen({super.key});

  @override
  State<HermeticRealityCheckScreen> createState() =>
      _HermeticRealityCheckScreenState();
}

class _HermeticRealityCheckScreenState
    extends State<HermeticRealityCheckScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF100D12);
  static const _accent = Color(0xFF9E38FF);

  final _situation = TextEditingController();
  final Map<int, int> _answers = {};
  bool _submitted = false;

  static final List<_HermeticCheck> _checks = [
    _HermeticCheck(
      prinzip: 'Mentalismus',
      emoji: '🧠',
      frage: 'Wie oft denkst du an diese Situation pro Tag?',
      antworten: ['Selten', '2-3x', 'Ständig', 'Obsessiv'],
      hinweis:
          'Je öfter ein Gedanke kommt, desto fester wird er. Die Hermetik sagt: '
          'Das Außen beginnt im Inneren. Beobachte deine Gedanken, als wären sie nicht "du".',
    ),
    _HermeticCheck(
      prinzip: 'Entsprechung',
      emoji: '🔁',
      frage: 'Hattest du in deinem Leben schon ähnliche Situationen?',
      antworten: ['Nie', 'Einmal', '2-3x', 'Immer wieder'],
      hinweis:
          'Wiederholung = Muster. Wie oben, so unten — die äußere Situation '
          'spiegelt ein inneres Thema. Frage: was lebt in mir, das dieses Außen anzieht?',
    ),
    _HermeticCheck(
      prinzip: 'Schwingung',
      emoji: '〰️',
      frage: 'Welche Emotion dominiert wenn du an die Situation denkst?',
      antworten: ['Angst', 'Wut', 'Trauer', 'Ruhe'],
      hinweis:
          'Die Hermetik sieht Gefühle als Schwingung. Nach dieser Lehre bleibt man in '
          'Angst oder Wut leicht stecken. Atem, Bewegung oder Musik helfen, die Stimmung zu wechseln.',
    ),
    _HermeticCheck(
      prinzip: 'Polarität',
      emoji: '⚖️',
      frage: 'Wo siehst du im Aktuellen einen positiven Aspekt?',
      antworten: ['Keinen', 'Schwach', 'Deutlich', 'Beide gleichwertig'],
      hinweis:
          'Wenn du nur eine Seite siehst, fehlt der andere Pol. Heiß und kalt sind '
          'auf gleicher Skala — du kannst dich auf der Skala BEWEGEN, indem du den Gegenpol bewusst denkst.',
    ),
    _HermeticCheck(
      prinzip: 'Rhythmus',
      emoji: '🌊',
      frage: 'In welcher Phase fühlst du dich gerade?',
      antworten: ['Aufstieg', 'Höhepunkt', 'Abstieg', 'Tiefpunkt'],
      hinweis:
          'Alles fließt. Tiefe ist gefolgt von Aufschwung. Forciere nicht, was Reife '
          'braucht. Surfe die Welle, kämpfe nicht gegen sie.',
    ),
    _HermeticCheck(
      prinzip: 'Ursache & Wirkung',
      emoji: '🎯',
      frage:
          'Welche deiner Handlungen vor 3-12 Monaten könnte diese Situation verursacht haben?',
      antworten: [
        'Keine erkennbar',
        'Unklar',
        '1-2 mögliche',
        'Klar erkennbar'
      ],
      hinweis:
          'Die Hermetik sagt: Jede Wirkung hat eine Ursache. Manches hast du selbst '
          'angestoßen, manches nicht. Wo du eine eigene Ursache findest, kannst du etwas ändern.',
    ),
    _HermeticCheck(
      prinzip: 'Geschlecht',
      emoji: '☯️',
      frage:
          'Bist du in der Situation eher aktiv-projizierend oder empfangend-aufnehmend?',
      antworten: [
        'Sehr aktiv',
        'Eher aktiv',
        'Eher empfangend',
        'Sehr empfangend'
      ],
      hinweis:
          'Schöpfung braucht beide Pole. Wenn du nur aktiv bist: erschöpft. Wenn nur '
          'empfangend: gestaut. Frage: welchen Pol nutze ich aktuell weniger?',
    ),
  ];

  List<HermeticLaw> _laws = const [];
  bool _asking = false;
  String? _aiText;

  /// Saved AI answers, newest first. Each: datum, situation, gesetz, antwort.
  static const _kiKey = 'hermetic_reality_ki_v1';
  List<Map<String, dynamic>> _frueher = [];

  @override
  void initState() {
    super.initState();
    _ladeFrueher();
  }

  Future<void> _ladeFrueher() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final roh = prefs.getStringList(_kiKey) ?? const [];
      final liste = <Map<String, dynamic>>[];
      for (final r in roh) {
        final m = jsonDecode(r);
        if (m is Map<String, dynamic>) liste.add(m);
      }
      if (mounted) setState(() => _frueher = liste);
    } catch (_) {
      // Broken entries: show none instead of failing the screen.
      if (mounted) setState(() => _frueher = []);
    }
  }

  Future<void> _speichereKi(String situation, String gesetz, String antwort) async {
    final eintrag = {
      'datum': DateTime.now().toIso8601String(),
      'situation': situation,
      'gesetz': gesetz,
      'antwort': antwort,
    };
    final neu = [eintrag, ..._frueher].take(20).toList();
    setState(() => _frueher = neu);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
          _kiKey, [for (final e in neu) jsonEncode(e)]);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Die Antwort konnte nicht gespeichert werden.')));
    }
  }

  void _submit() {
    final text = _situation.text.trim();
    final laws = matchHermeticLaws(text, _answers);
    if (text.isEmpty || (laws.isEmpty && !needsRealHelp(text))) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(text.isEmpty
              ? 'Beschreibe zuerst kurz deine Situation.'
              : 'Beantworte bitte noch ein paar Fragen, dann passt das '
                  'Ergebnis besser.'),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _laws = laws;
      _submitted = true;
    });
  }

  void _reset() {
    setState(() {
      _submitted = false;
      _aiText = null;
      _answers.clear();
      _situation.clear();
    });
  }

  Future<void> _askAi() async {
    final situation = _situation.text.trim();
    setState(() => _asking = true);
    final text = await SpiritAIService.instance.synthesize([
      SpiritInput(tool: 'Situation', summary: situation),
      SpiritInput(tool: _laws.first.name, summary: _laws.first.practice),
    ]);
    if (!mounted) return;
    setState(() {
      _asking = false;
      // The user may have started over while waiting.
      if (_submitted && _situation.text.trim() == situation) {
        _aiText = text == null || text.isEmpty
            ? 'Die KI antwortet gerade nicht. Versuch es später noch einmal.'
            : text;
      }
    });
    if (text != null && text.isNotEmpty && _laws.isNotEmpty) {
      await _speichereKi(situation, _laws.first.name, text);
    }
  }

  String _datum(String iso) {
    final d = DateTime.tryParse(iso);
    return d == null ? '' : '${d.day}.${d.month}.${d.year}';
  }

  /// Earlier AI answers, folded so the form stays short.
  Widget _frueherePanel() => WBPanel(
        world: WBWorld.energie,
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          leading: const Icon(Icons.history_rounded, color: _accent),
          title: Text('Frühere KI-Antworten (${_frueher.length})',
              style: const TextStyle(color: Colors.white, fontSize: 16)),
          iconColor: Colors.white70,
          collapsedIconColor: Colors.white70,
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [
            for (final e in _frueher)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${_datum('${e['datum']}')} · ${e['gesetz'] ?? ''}',
                        style: _small),
                    const SizedBox(height: 2),
                    PlainText('${e['situation'] ?? ''}',
                        style: const TextStyle(
                            color: Colors.white60, fontSize: 14)),
                    const SizedBox(height: 4),
                    PlainText('${e['antwort'] ?? ''}', style: _text),
                  ],
                ),
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: _bg,
      appBar: AppBar(
        flexibleSpace: const WBAppBarWall(world: WBWorld.energie),
        backgroundColor: _accent.withValues(alpha: 0.9),
        foregroundColor: Colors.black,
        title: const Text('Meine Frage',
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: _submitted ? _buildResult() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(
                colors: [_accent.withValues(alpha: 0.35), _surface]),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _accent.withValues(alpha: 0.4)),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Was beschäftigt dich?',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text(
                'Beschreibe deine Situation in ein paar Sätzen. Die Fragen darunter '
                'sind freiwillig, machen das Ergebnis aber genauer. Du bekommst '
                'das hermetische Gesetz, das am besten passt, und einen Schritt '
                'für heute. Dein Text bleibt dabei auf dem Gerät. Nur wenn du '
                'die KI fragst, geht er ins Internet; ihre Antwort wird hier '
                'gespeichert.',
                style:
                    TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Aktuelle Situation',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            letterSpacing: 0,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _situation,
          maxLines: 4,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText:
                'z.B. Konflikt mit Kollege, Geld-Sorgen, Beziehungs-Krise...',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
            filled: true,
            fillColor: const Color(0x66000000),
            border: WBInsetBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _accent.withValues(alpha: 0.3)),
            ),
            focusedBorder: WBInsetBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: _accent, width: 2),
            ),
          ),
        ),
        if (_frueher.isNotEmpty) ...[
          const SizedBox(height: 12),
          _frueherePanel(),
        ],
        const SizedBox(height: 20),
        for (var i = 0; i < _checks.length; i++) _buildQuestion(i, _checks[i]),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: Colors.black,
              shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text(
              'Auswerten',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestion(
    int i,
    _HermeticCheck c,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _accent.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              WBEmojiIcon(c.emoji, size: 22),
              const SizedBox(width: 8),
              Text(
                c.prinzip,
                style: TextStyle(
                  color: _accent,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            c.frage,
            style: const TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (var j = 0; j < c.antworten.length; j++)
            GestureDetector(
              onTap: () => setState(() => _answers[i] = j),
              child: Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: _answers[i] == j
                      ? _accent.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _answers[i] == j
                        ? _accent
                        : Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _answers[i] == j
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      size: 16,
                      color: _answers[i] == j ? _accent : Colors.white38,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        c.antworten[j],
                        style: TextStyle(
                          color:
                              _answers[i] == j ? Colors.white : Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final situation = _situation.text.trim();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        if (needsRealHelp(situation))
          ..._help()
        else
          ..._answer(situation, _laws.first),
        const SizedBox(height: 18),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.refresh, color: _accent),
            label: const Text(
              'Neuer Check',
              style: TextStyle(color: _accent, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: _accent.withValues(alpha: 0.6)),
              shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  static const _text =
      TextStyle(color: Colors.white, fontSize: 16, height: 1.5);

  List<Widget> _help() => const [
        WBPanel(
          world: WBWorld.energie,
          child: Text(
            'Das klingt sehr schwer. Damit musst du nicht allein bleiben.\n\n'
            'Telefonseelsorge, Tag und Nacht, kostenlos und anonym: '
            '0800 111 0 111\n\n'
            'Hilfetelefon Gewalt gegen Frauen: 116 016\n\n'
            'Bist du oder ist jemand gerade in Gefahr: 112 oder 110\n\n'
            'Die Nummern gelten in Deutschland. In ganz Europa hilft die 112.',
            style: _text,
          ),
        ),
        SizedBox(height: 12),
        SpiritForYou(
          meaning: 'Hier hilft ein Mensch mehr als ein altes Gesetz. Es ist '
              'gut, dass du es aufgeschrieben hast.',
          today: 'Ruf jetzt eine der Nummern an oder sag einem Menschen, dem '
              'du vertraust, wie es dir geht.',
        ),
      ];

  List<Widget> _answer(String situation, HermeticLaw law) {
    final area = hermeticArea(situation);
    final words = hermeticHits(law, situation);
    return [
      WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Deine Situation', style: _small),
            const SizedBox(height: 4),
            PlainText(situation, style: _text),
            if (words.isNotEmpty) ...[
              const SizedBox(height: 8),
              PlainText('Darauf achten wir: ${words.join(', ')}',
                  style: const TextStyle(color: Colors.white60, fontSize: 14)),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      _lawPanel('Das passt am besten', law),
      const SizedBox(height: 12),
      SpiritForYou(
        meaning: law.plain,
        today: [
          law.taskFor(area),
          if (area.endsWith('Gesundheit'))
            'Bei Beschwerden geh bitte zum Arzt.',
        ].join(' '),
        question: law.question,
        source: 'Meine Frage',
        tool: 'Hermetik',
      ),
      if (_laws.length > 1) ...[
        const SizedBox(height: 12),
        _lawPanel('Das spielt auch mit', _laws[1]),
      ],
      const SizedBox(height: 12),
      if (_aiText != null)
        WBPanel(
          world: WBWorld.energie,
          child: PlainText(_aiText!, style: _text),
        )
      else
        TextButton.icon(
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: _asking ? null : _askAi,
          icon: const Icon(Icons.chat_bubble_outline),
          label: Text(_asking
              ? 'Einen Moment…'
              : 'KI dazu fragen (dein Text geht ins Internet)'),
        ),
    ];
  }

  static const _small = TextStyle(color: Color(0xFFBB85FF), fontSize: 14);

  Widget _lawPanel(String title, HermeticLaw law) {
    final i = hermeticLaws.indexOf(law);
    final check = _checks[i];
    final answer = _answers[i];
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _small),
          const SizedBox(height: 4),
          Row(
            children: [
              WBEmojiIcon(check.emoji, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(law.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          if (answer != null) ...[
            const SizedBox(height: 8),
            Text('Deine Antwort: ${check.antworten[answer]}',
                style: const TextStyle(color: Colors.white60, fontSize: 14)),
          ],
          const SizedBox(height: 8),
          Text(law.practice, style: _text),
          const SizedBox(height: 8),
          Text(check.hinweis,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _situation.dispose();
    super.dispose();
  }
}
