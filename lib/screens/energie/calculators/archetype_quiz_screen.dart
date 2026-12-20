// 🧠 ARCHETYPEN-QUIZ — Carol Pearson's 12 Hauptarchetypen
//
// 12 Multiple-Choice-Szenario-Fragen. Antworten mappen auf einen der
// 12 Pearson-Archetypen. Dominanter Archetyp = höchster Score.

import 'package:weltenbibliothek/config/meldungsfarben.dart';
import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import '../../../services/spirit_self.dart';
import '../../../widgets/spirit_for_you.dart';
import '../../../widgets/wb/wb_emoji_icon.dart';
import '../../../widgets/restriction_gate.dart';

// dart2js-Bug-Workaround: Named/positional Records kompilieren nicht zuverlaessig.
class _Archetype {
  final String name;
  final String emoji;
  final String trait;
  final String shadow;
  final Color color;
  const _Archetype({
    required this.name,
    required this.emoji,
    required this.trait,
    required this.shadow,
    required this.color,
  });
}

class _Answer {
  final String text;
  final int archIdx;
  const _Answer(this.text, this.archIdx);
}

class _Question {
  final String q;
  final List<_Answer> a;
  const _Question({required this.q, required this.a});
}

class ArchetypeQuizScreen extends StatefulWidget {
  const ArchetypeQuizScreen({super.key});

  @override
  State<ArchetypeQuizScreen> createState() => _ArchetypeQuizScreenState();
}

class _ArchetypeQuizScreenState extends State<ArchetypeQuizScreen> {
  static const _bg = Color(0xFF070608);
  static const _surface = Color(0xFF100D12);
  static const _accent = Color(0xFF9E38FF);

  // 12 Archetypen-Indizes (0..11) korrespondierend zu archetypes_12.dart-Reihenfolge:
  // 0=Unschuldiger 1=Gewöhnlicher 2=Held 3=Fürsorger 4=Suchender 5=Liebender
  // 6=Rebell 7=Schöpfer 8=Herrscher 9=Magier 10=Weise 11=Narr
  static final _archetypes = [
    _Archetype(
      name: 'Unschuldiger',
      emoji: '🤍',
      trait: 'Vertrauen · Sehnsucht nach Paradies',
      shadow: 'Naivität, Realitätsverleugnung',
      color: Color(0xFFE0F2F1),
    ),
    _Archetype(
      name: 'Gewöhnlicher',
      emoji: '🧑‍🤝‍🧑',
      trait: 'Bodenständigkeit · Zugehörigkeit',
      shadow: 'Anpassung um jeden Preis',
      color: Color(0xFF8D6E63),
    ),
    _Archetype(
      name: 'Held',
      emoji: '🦸',
      trait: 'Mut · Wettbewerb · Sieg',
      shadow: 'Arroganz, Burnout',
      color: Color(0xFFE53935),
    ),
    _Archetype(
      name: 'Fürsorger',
      emoji: '💕',
      trait: 'Mitgefühl · Schutz',
      shadow: 'Märtyrertum, Burnout durch Geben',
      color: Color(0xFFE91E63),
    ),
    _Archetype(
      name: 'Suchender',
      emoji: '🔍',
      trait: 'Freiheit · Reise · Authentizität',
      shadow: 'Entwurzelung, Bindungsunfähigkeit',
      color: Color(0xFFFB8C00),
    ),
    _Archetype(
      name: 'Liebender',
      emoji: '❤️',
      trait: 'Hingabe · Schönheit · Sinnlichkeit',
      shadow: 'Eifersucht, Selbst-Verlust',
      color: Color(0xFFC2185B),
    ),
    _Archetype(
      name: 'Rebell',
      emoji: '⚔️',
      trait: 'Befreiung · Disruption',
      shadow: 'Wut als Identität',
      color: Color(0xFF332A39),
    ),
    _Archetype(
      name: 'Schöpfer',
      emoji: '🎨',
      trait: 'Vision · Kreation',
      shadow: 'Perfektionismus, blockierte Vision',
      color: Color(0xFFAD22C5),
    ),
    _Archetype(
      name: 'Herrscher',
      emoji: '👑',
      trait: 'Verantwortung · Souveränität',
      shadow: 'Kontrolle, Tyrannei',
      color: Color(0xFFFFB300),
    ),
    _Archetype(
      name: 'Magier',
      emoji: '✨',
      trait: 'Transformation · Vision-zu-Realität',
      shadow: 'Manipulation, Macht-Missbrauch',
      color: Color(0xFF7C4DFF),
    ),
    _Archetype(
      name: 'Weise',
      emoji: '🧙',
      trait: 'Wahrheit · Klarheit',
      shadow: 'Lebens-Vermeidung durch Denken',
      color: Color(0xFF0086FC),
    ),
    _Archetype(
      name: 'Narr',
      emoji: '🃏',
      trait: 'Freude · Heiligkeit des Augenblicks',
      shadow: 'Eskapismus, Verantwortungslosigkeit',
      color: Color(0xFFFDD835),
    ),
  ];

  // Jeder Archetyp kommt in genau vier Antworten vor, damit alle die gleiche
  // Chance haben.
  static final _questions = [
    _Question(q: 'Sonntagabend mit unverplanter Zeit — was tust du?', a: [
      _Answer('Spazierengehen, einfach sein', 0),
      _Answer('Mit Freunden treffen', 1),
      _Answer('Sport oder Wettkampf', 2),
      _Answer('Für jemanden kochen', 3),
    ]),
    _Question(q: 'Im Job suchst du vor allem...', a: [
      _Answer('Ein Team, in dem ich dazugehöre', 1),
      _Answer('Sinn und Wirkung', 9),
      _Answer('Aufstieg und Anerkennung', 8),
      _Answer('Kreative Freiheit', 7),
    ]),
    _Question(q: 'In Konflikten...', a: [
      _Answer('Suche ich Harmonie', 0),
      _Answer('Setze ich klare Grenzen', 2),
      _Answer('Versuche zu vermitteln', 3),
      _Answer('Sage ich was Sache ist, koste es was es wolle', 6),
    ]),
    _Question(q: 'Mein Lieblings-Genre in Büchern/Filmen?', a: [
      _Answer('Romance, Drama', 5),
      _Answer('Satire, Dystopie', 6),
      _Answer('Mystery, Sci-Fi', 9),
      _Answer('Sachbücher, Philosophie', 10),
    ]),
    _Question(q: 'Was ist dir wichtiger?', a: [
      _Answer('Aufrichtigkeit', 0),
      _Answer('Verantwortung übernehmen', 8),
      _Answer('Tiefe Verbindungen', 5),
      _Answer('Freiheit', 4),
    ]),
    _Question(q: 'Wenn du eine Schwäche zugeben müsstest...', a: [
      _Answer('Zu vertrauensselig', 0),
      _Answer('Zu kritisch mit mir', 7),
      _Answer('Zu viel zugleich wollen', 9),
      _Answer('Zu wenig auf mich achten', 3),
    ]),
    _Question(q: 'In sozialer Runde bist du eher...', a: [
      _Answer('Der Comedian', 11),
      _Answer('Der Tiefgründige', 10),
      _Answer('Der Organisator', 8),
      _Answer('Der Außenseiter', 6),
    ]),
    _Question(q: 'Welcher Satz beschreibt dich?', a: [
      _Answer('Ich liebe das ganz normale Leben.', 1),
      _Answer('Ich liebe Schönheit.', 5),
      _Answer('Ich liebe Wahrheit.', 10),
      _Answer('Ich liebe das Spiel.', 11),
    ]),
    _Question(q: 'Bei einer Reise willst du am liebsten...', a: [
      _Answer('Etwas Authentisches erleben', 4),
      _Answer('Mit den Menschen vor Ort zusammensitzen', 1),
      _Answer('Adrenalin und Abenteuer', 2),
      _Answer('Spontan schauen, was passiert', 11),
    ]),
    _Question(q: 'Was treibt dich an, morgens aufzustehen?', a: [
      _Answer('Verantwortung für andere', 3),
      _Answer('Mein nächstes Werk', 7),
      _Answer('Veränderung in der Welt', 6),
      _Answer('Pure Lebensfreude', 11),
    ]),
    _Question(q: 'Welche Krise wäre für dich am schlimmsten?', a: [
      _Answer('Verlust der Liebe', 5),
      _Answer('Verlust der Macht', 8),
      _Answer('Verlust der Freiheit', 4),
      _Answer('Verlust der Bedeutung', 10),
    ]),
    _Question(q: 'Wie willst du in Erinnerung bleiben?', a: [
      _Answer('Als jemand, der Großes vollbracht hat', 2),
      _Answer('Als jemand, der die Welt verändert hat', 9),
      _Answer('Als jemand, der wahrhaftig gelebt hat', 4),
      _Answer('Als jemand, der die Welt schöner gemacht hat', 7),
    ]),
  ];

  final Map<int, int> _answers = {};
  bool _submitted = false;

  List<int> _scores() {
    final scores = List<int>.filled(_archetypes.length, 0);
    _answers.forEach((qIdx, aIdx) {
      final archIdx = _questions[qIdx].a[aIdx].archIdx;
      scores[archIdx] += 1;
    });
    return scores;
  }

  void _submit() {
    if (_answers.length < _questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Bitte alle 12 Fragen beantworten'),
        backgroundColor: meldungFehler,
      ));
      return;
    }
    setState(() => _submitted = true);
    saveArchetypeResult(_result());
  }

  /// Gleichstand wird als Mischtyp gezeigt.
  ArchetypeResult _result() {
    final scores = _scores();
    final best = scores.reduce((a, b) => a > b ? a : b);
    return ArchetypeResult(
      [
        for (var i = 0; i < scores.length; i++)
          if (scores[i] == best) i,
      ],
      DateTime.now(),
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
        backgroundColor: _accent,
        title: const Text('Archetypen-Quiz'),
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
            gradient: LinearGradient(
                colors: [_accent, _accent.withValues(alpha: 0.5)]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcher Archetyp bist du?',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text(
                '12 kurze Fragen nach den Typen von Carol Pearson. Antworte '
                'spontan, so wie du bist und nicht, wie du sein solltest.',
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
              backgroundColor: _accent,
              foregroundColor: Colors.white,
              shape: WBSlabShape(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Auswerten',
                style:
                    TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0)),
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
          Text('${i + 1}. ${q.q}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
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
                      ? _accent.withValues(alpha: 0.25)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _answers[i] == j
                        ? _accent
                        : Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(children: [
                  Icon(
                    _answers[i] == j
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    size: 16,
                    color: _answers[i] == j ? _accent : Colors.white38,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(q.a[j].text,
                        style: TextStyle(
                          color:
                              _answers[i] == j ? Colors.white : Colors.white70,
                          fontSize: 14,
                        )),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final scores = _scores();
    // Top-3 Archetypen
    final result = _result();
    final indexed = List.generate(scores.length, (i) => MapEntry(i, scores[i]));
    // Bei Gleichstand bleibt die Reihenfolge, damit der erste Typ zum
    // gespeicherten Ergebnis passt.
    indexed.sort((a, b) =>
        b.value != a.value ? b.value.compareTo(a.value) : a.key - b.key);
    final top3 = indexed.take(3).toList();
    final dominant = _archetypes[result.index];
    final tied = [for (final i in result.tied) _archetypes[i].name];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: WBBoxDecoration(
            world: WBWorld.energie,
            gradient: LinearGradient(colors: [
              dominant.color,
              dominant.color.withValues(alpha: 0.3)
            ]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: dominant.color.withValues(alpha: 0.5), blurRadius: 24)
            ],
          ),
          child: Column(
            children: [
              WBEmojiIcon(dominant.emoji, size: 72),
              const SizedBox(height: 8),
              Text(
                  tied.length == 1
                      ? 'DEIN DOMINANTER ARCHETYP'
                      : 'MISCHTYP: GLEICH STARK',
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      letterSpacing: 0,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(tied.join(' · '),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: tied.length == 1 ? 28 : 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0)),
              const SizedBox(height: 4),
              Text(dominant.trait,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontStyle: FontStyle.italic)),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: WBBoxDecoration(
                  world: WBWorld.energie,
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('Schatten: ${dominant.shadow}',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SpiritForYou(
          meaning: tied.length == 1
              ? 'In deinen Antworten steckt am meisten von diesem Typ: '
                  '${result.name}. ${result.about}'
              : 'Bei dir sind mehrere Typen gleich stark: ${result.name}. '
                  'Der erste davon: ${result.about}',
          today: result.today,
          question: result.question,
          source: 'Archetypen-Quiz',
          tool: 'Archetypen',
          toolLabel: 'Alle 12 Archetypen',
        ),
        const SizedBox(height: 18),
        const Text('Sekundäre Einflüsse',
            style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (final entry in top3.skip(1))
          _buildSecondary(_archetypes[entry.key], entry.value),
        const SizedBox(height: 18),
        const Text('Gesamt-Verteilung',
            style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                letterSpacing: 0,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (var i = 0; i < _archetypes.length; i++)
          _buildScoreBar(_archetypes[i], scores[i], top3[0].value),
        const SizedBox(height: 18),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => setState(() {
              _submitted = false;
              _answers.clear();
            }),
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text('Quiz nochmal',
                style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecondary(_Archetype a, int score) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: _surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: a.color.withValues(alpha: 0.4)),
      ),
      child: Row(children: [
        WBEmojiIcon(a.emoji, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              Text(a.trait,
                  style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
        ),
        Text('$score',
            style: TextStyle(
                color: a.color, fontSize: 20, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildScoreBar(_Archetype a, int score, int maxScore) {
    final percent = maxScore == 0 ? 0.0 : score / maxScore;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        SizedBox(
          width: 110,
          child: Text('${a.emoji} ${a.name}',
              style: const TextStyle(color: Colors.white, fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.05),
              valueColor: AlwaysStoppedAnimation(a.color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 18,
          child: Text('$score',
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: a.color, fontSize: 14, fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }
}
