// 🌈 AURA-QUIZ
//
// 12 Multiple-Choice-Fragen → wahrscheinlichste dominante Aura-Farbe.
// Basiert auf Farbpsychologie + Chakra-Korrespondenz. Ehrlich als
// "psychologisches Profil" deklariert, nicht als esoterischer Scan.

import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../../services/selbst_ergebnisse.dart';
import '../../../services/spirit_diary.dart';
import '../../../services/spirit_self.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/restriction_gate.dart';

class _AuraColor {
  final String name;
  final String emoji;
  final Color color;
  final String trait;
  final String description;
  const _AuraColor({
    required this.name,
    required this.emoji,
    required this.color,
    required this.trait,
    required this.description,
  });
}

class _AuraQuestion {
  final String q;
  final List<String> a;
  final List<int> p;
  const _AuraQuestion({
    required this.q,
    required this.a,
    required this.p,
  });
}

class AuraQuizScreen extends StatefulWidget {
  const AuraQuizScreen({super.key});

  @override
  State<AuraQuizScreen> createState() => _AuraQuizScreenState();
}

class _AuraQuizScreenState extends State<AuraQuizScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF100D12);

  // 7 Aura-Farben (entsprechen den 7 Hauptchakren).
  // Jede Antwort gibt Punkte auf 1-3 Farben (Indizes 0..6 für Rot..Violett/Weiß).
  static final List<_AuraColor> _colors = [
    _AuraColor(
      name: 'Rot',
      emoji: '❤️',
      color: Color(0xFFE53935),
      trait: 'Erdung & Lebenskraft',
      description:
          'Du bist geerdet, körperlich präsent, leidenschaftlich. Pragmatisch, mutig, in Bewegung. '
          'Schatten: Reizbarkeit, Ungeduld, Aggression bei Stress. Stärken: Resilienz, Mut, Handlungsfähigkeit.',
    ),
    _AuraColor(
      name: 'Orange',
      emoji: '🧡',
      color: Color(0xFFFB8C00),
      trait: 'Kreativität & Sinnlichkeit',
      description:
          'Du lebst sinnlich, kreativ, in Beziehung. Spaß, Erotik, Freude am Schöpfen. '
          'Schatten: Unverbindlichkeit, Süchte. Stärken: Lebensfreude, künstlerische Ader, Spontanität.',
    ),
    _AuraColor(
      name: 'Gelb',
      emoji: '💛',
      color: Color(0xFFFDD835),
      trait: 'Willenskraft & Klarheit',
      description:
          'Strahlende Persönlichkeit, optimistisch, intellektuell scharf. Du strebst nach Wachstum. '
          'Schatten: Ego, Selbst-Wichtigkeit. Stärken: Selbstvertrauen, Sonnigkeit, klarer Verstand.',
    ),
    _AuraColor(
      name: 'Grün',
      emoji: '💚',
      color: Color(0xFF43A047),
      trait: 'Heilung & Mitgefühl',
      description:
          'Du heilst Räume, hörst tief zu, sorgst gern. Verbindung zur Natur stark. '
          'Schatten: Aufopferung, Co-Abhängigkeit. Stärken: Empathie, Heilkraft, Harmonie-Stiften.',
    ),
    _AuraColor(
      name: 'Blau',
      emoji: '💙',
      color: Color(0xFF0086FC),
      trait: 'Kommunikation & Wahrheit',
      description:
          'Du sprichst klar, schreibst gut, suchst Wahrheit. Lehrer-Energie. '
          'Schatten: Kühle Distanz, Über-Rationalisierung. Stärken: Klare Sprache, Vermittlung, Ehrlichkeit.',
    ),
    _AuraColor(
      name: 'Indigo',
      emoji: '💜',
      color: Color(0xFF6433C6),
      trait: 'Intuition & Vision',
      description:
          'Tiefer Blick, starke Träume, intuitive Eingebungen. Visionär. '
          'Schatten: Realitätsverlust, Eskapismus. Stärken: Innere Führung, Weisheit, Vorausschau.',
    ),
    _AuraColor(
      name: 'Violett',
      emoji: '🤍',
      color: Color(0xFF9D1FBE),
      trait: 'Spiritualität & Einheit',
      description:
          'Verbunden mit dem Größeren, Hingabe-fähig, transzendent orientiert. '
          'Schatten: Welt-Abgewandheit, Märtyrertum. Stärken: Bewusstsein, Hingabe, Heiligkeit.',
    ),
  ];

  // 12 Fragen mit jeweils 4 Antwort-Optionen.
  // Jede Antwort gibt Punkte auf eine Farbe (Index 0..6). Jede Farbe kommt
  // siebenmal vor, Violett sechsmal.
  static final List<_AuraQuestion> _questions = [
    _AuraQuestion(
      q: 'Bei einer Party bist du eher...',
      a: [
        'Tanzfläche-First',
        'Im tiefen Gespräch',
        'Mit Kreativen am Buffet',
        'Außen am Rand mit dem Hund',
      ],
      p: [0, 4, 1, 5],
    ),
    _AuraQuestion(
      q: 'Dein Lieblings-Wochenende?',
      a: [
        'Sport, Abenteuer, Action',
        'Buch, Tee, Schreiben',
        'Konzert, Galerie, Performance',
        'Meditation, Retreat, Stille',
      ],
      p: [0, 4, 1, 6],
    ),
    _AuraQuestion(
      q: 'Wie reagierst du auf Stress?',
      a: [
        'Mehr Sport, ausagieren',
        'Analyse, Plan machen',
        'Schöpferisch verarbeiten',
        'Rückzug, beten/meditieren',
      ],
      p: [0, 2, 1, 6],
    ),
    _AuraQuestion(
      q: 'Was zieht dich beim Menschen an?',
      a: [
        'Humor & Zuversicht',
        'Intellekt & Witz',
        'Tiefe & Mysterium',
        'Wärme & Fürsorge'
      ],
      p: [2, 4, 5, 3],
    ),
    _AuraQuestion(
      q: 'Welche Farbe trägst du am liebsten?',
      a: ['Rot/Schwarz', 'Gelb/Beige', 'Lila/Schwarz', 'Grün/Erdtöne'],
      p: [0, 2, 5, 3],
    ),
    _AuraQuestion(
      q: 'Was tust du in einer Krise?',
      a: [
        'Sofort handeln',
        'Analyse & Strategie',
        'Bei Freunden Rat holen',
        'In mich gehen, fühlen',
      ],
      p: [0, 2, 3, 5],
    ),
    _AuraQuestion(
      q: 'Welcher Beruf reizt dich am meisten?',
      a: [
        'Seelsorger/Philosoph',
        'Wissenschaftler/Autor',
        'Künstler/Designer',
        'Heiler/Therapeut',
      ],
      p: [6, 4, 1, 3],
    ),
    _AuraQuestion(
      q: 'Was magst du am wenigsten?',
      a: ['Kein Ziel haben', 'Oberflächlichkeit', 'Routine', 'Kalte Logik'],
      p: [2, 4, 1, 3],
    ),
    _AuraQuestion(
      q: 'Wie äußerst du Liebe?',
      a: [
        'Stilles Dasein, gute Wünsche',
        'Tiefe Gespräche',
        'Geschenke/Kreatives',
        'Praktische Fürsorge'
      ],
      p: [6, 4, 1, 3],
    ),
    _AuraQuestion(
      q: 'Wo spürst du Stress am ehesten?',
      a: [
        'Muskeln und Rücken',
        'Hals und Stimme',
        'Magen und Bauch',
        'Kopf und Augen'
      ],
      p: [0, 4, 2, 5],
    ),
    _AuraQuestion(
      q: 'Dein größter Lehrer im Leben?',
      a: ['Die Natur', 'Meine Träume', 'Die Kunst', 'Die Stille'],
      p: [3, 5, 1, 6],
    ),
    _AuraQuestion(
      q: 'Was bedeutet "Erfolg" für dich?',
      a: [
        'Körperliche Vitalität',
        'Geistige Klarheit',
        'Eine Vision verwirklichen',
        'Innerer Frieden',
      ],
      p: [0, 2, 5, 6],
    ),
  ];

  final Map<int, int> _answers = {};
  bool _submitted = false;

  List<int> _scores() {
    final scores = List<int>.filled(_colors.length, 0);
    _answers.forEach((qIdx, aIdx) {
      final p = _questions[qIdx].p[aIdx];
      scores[p] += 1;
    });
    return scores;
  }

  int _dominantColorIndex() {
    final scores = _scores();
    var maxIdx = 0;
    var maxVal = scores[0];
    for (var i = 1; i < scores.length; i++) {
      if (scores[i] > maxVal) {
        maxVal = scores[i];
        maxIdx = i;
      }
    }
    return maxIdx;
  }

  void _submit() {
    if (_answers.length < _questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bitte alle 12 Fragen beantworten'),
          backgroundColor: meldungFehler,
        ),
      );
      return;
    }
    setState(() => _submitted = true);
    final scores = _scores();
    final best = scores[_dominantColorIndex()];
    // Kept for "Dein Überblick"; failing to keep it never blocks the result.
    speichereAura([
      for (var i = 0; i < _colors.length; i++)
        if (scores[i] == best) _colors[i].name,
    ]).catchError((Object _) {});
    SpiritDiary.saveNote(
      tool: 'Aura-Quiz',
      result: [
        for (var i = 0; i < _colors.length; i++)
          if (scores[i] == best) '${_colors[i].name}: ${_colors[i].trait}',
      ].join('\n'),
      note: '',
    );
  }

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
        backgroundColor: const Color(0xFFAD1457),
        title: const Text('Aura-Quiz',
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: _submitted ? _buildResult() : _buildQuiz(),
    );
  }

  Widget _buildQuiz() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: const LinearGradient(
                colors: [Color(0xFFAD1457), Color(0xFF7316AC)]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '12-Fragen-Quiz',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                'Psychologisches Profil deiner dominanten Aura-Farbe. '
                'Basiert auf Farbpsychologie und Chakra-Korrespondenz.',
                style:
                    TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < _questions.length; i++) _buildQuestion(i),
        const SizedBox(height: 12),
        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFAD1457),
              foregroundColor: Colors.white,
              shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text(
              'Aura berechnen',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestion(int i) {
    final q = _questions[i];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${i + 1}. ${q.q}',
            style: const TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (var j = 0; j < q.a.length; j++)
            GestureDetector(
              onTap: () => setState(() => _answers[i] = j),
              child: Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: _answers[i] == j
                      ? const Color(0xFFAD1457).withValues(alpha: 0.25)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _answers[i] == j
                        ? const Color(0xFFAD1457)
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
                      color: _answers[i] == j
                          ? const Color(0xFFAD1457)
                          : Colors.white38,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        q.a[j],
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
    final scores = _scores();
    final dominantIdx = _dominantColorIndex();
    final dominant = _colors[dominantIdx];
    final help = ChakraHelp(dominantIdx + 1);
    final maxScore = scores.reduce((a, b) => a > b ? a : b);
    // Gleichstand wird als Mischung gezeigt.
    final tied = [
      for (var i = 0; i < _colors.length; i++)
        if (scores[i] == maxScore) _colors[i],
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: RadialGradient(
              colors: [dominant.color, dominant.color.withValues(alpha: 0.4)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: dominant.color.withValues(alpha: 0.4),
                blurRadius: 24,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              WBEmojiIcon(dominant.emoji, size: 72),
              const SizedBox(height: 10),
              Text(
                tied.length == 1
                    ? 'DEINE DOMINANTE AURA-FARBE'
                    : 'MISCHUNG: GLEICH STARK',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tied.map((c) => c.name).join(' · '),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: tied.length == 1 ? 32 : 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dominant.trait,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SpiritForYou(
          meaning: 'In deinen Antworten ist ${dominant.name} '
              '${tied.length == 1 ? 'am stärksten' : 'mit vorn'}. Die Farbe '
              'gehört zum ${help.name}, dort geht es um ${help.theme}. Das '
              'Ergebnis steht jetzt in deinem Tagebuch.',
          today: help.today,
          question: help.question,
          source: 'Aura-Quiz',
          tool: help.tool,
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            color: _surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dominant.color.withValues(alpha: 0.4)),
          ),
          child: Text(
            tied.map((c) => c.description).join('\n\n'),
            style:
                const TextStyle(color: Colors.white, fontSize: 14, height: 1.6),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Aura-Verteilung',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
            letterSpacing: 0,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _colors.length; i++)
          _buildScoreBar(_colors[i], scores[i], maxScore),
        const SizedBox(height: 18),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => setState(() {
              _submitted = false;
              _answers.clear();
            }),
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text(
              'Quiz nochmal',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
              shape: WBSlabShape(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreBar(
    _AuraColor c,
    int score,
    int maxScore,
  ) {
    final percent = maxScore == 0 ? 0.0 : score / maxScore;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              '${c.emoji} ${c.name}',
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.05),
                valueColor: AlwaysStoppedAnimation(c.color),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 22,
            child: Text(
              '$score',
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: c.color, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
