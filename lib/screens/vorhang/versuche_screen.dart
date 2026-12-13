// "Versuche zum Mitmachen": Milgram, Asch, bystanders and Stanford, played
// step by step. Nothing is stored or sent.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/lektion_bilder.dart';
import '../../data/vorhang/gespraeche.dart';
import '../../data/vorhang/versuche.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/wb/wb_world_home.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../shared/akten/akten_screen.dart';
import 'gespraech_screen.dart';
import 'vorhang_lesson_screen.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 17, height: 1.5);
const _leise = TextStyle(color: Colors.white70, fontSize: 15, height: 1.5);

ButtonStyle get _voll => FilledButton.styleFrom(
      backgroundColor: _gold,
      foregroundColor: Colors.black,
      minimumSize: const Size.fromHeight(52),
    );
ButtonStyle get _rand => OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(52),
      side: const BorderSide(color: Colors.white38),
    );

void _geh(BuildContext context, Widget seite) => Navigator.push<void>(
    context, MaterialPageRoute(builder: (_) => seite));

List<Widget> _quellen(String id) => [
      const WissenTitel('Woher das stammt'),
      for (final q in versuchQuellen[id]!) QuelleLink(q.name, q.url),
    ];

class VersucheScreen extends StatelessWidget {
  const VersucheScreen({super.key});

  Widget _zeile(BuildContext context, IconData icon, String label, String sub,
          Widget seite) =>
      WBLinkRow(
        accent: _gold,
        link: WBTodayLink(
            icon: icon,
            label: label,
            sub: sub,
            onTap: () => _geh(context, seite)),
      );

  @override
  Widget build(BuildContext context) => WBSubPage(
        world: WBWorld.vorhang,
        title: 'Versuche zum Mitmachen',
        children: [
          const Text(
              'Vier berühmte Versuche mit Menschen. Du entscheidest selbst, '
              'wie du handeln würdest. Danach erfährst du, was damals '
              'geschah und was Forscher heute daran auszusetzen haben.',
              style: _leise),
          const SizedBox(height: 10),
          _zeile(context, Icons.bolt_outlined, 'Wann hättest du aufgehört?',
              'Gehorsam, Stanley Milgram, ab 1961', const MilgramScreen()),
          _zeile(context, Icons.groups, 'Welche Linie ist gleich lang?',
              'Gruppendruck, Solomon Asch, ab 1951', const AschScreen()),
          _zeile(
              context,
              Icons.forum_outlined,
              'Wer hilft?',
              'Zuschauer, John Darley und Bibb Latané, 1968',
              const _Gespielt(versuchZuschauer, 'zuschauer')),
          _zeile(
              context,
              Icons.visibility_outlined,
              'Wärter für einen Tag',
              'Rollen, Philip Zimbardo, 1971',
              const _Gespielt(versuchRollen, 'rollen')),
          const SizedBox(height: 16),
          if (lektionBilder['V-34'] case final bild?)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: AktenBildKarte(WBWorld.vorhang, bild),
              ),
            ),
          const SizedBox(height: 8),
          _zeile(
              context,
              Icons.school_outlined,
              'Die Lektion dazu',
              'Berühmte Versuche über Gehorsam und Gruppen',
              const VorhangLessonScreen(moduleCode: 'V-34')),
        ],
      );
}

class _Gespielt extends StatelessWidget {
  const _Gespielt(this.gespraech, this.quelle);
  final Gespraech gespraech;
  final String quelle;

  @override
  Widget build(BuildContext context) => GespraechScreen(
        gespraech,
        zurueck: 'Zu den anderen Versuchen',
        lob: 'Gute Wahl.',
        schluss: _quellen(quelle),
      );
}

class MilgramScreen extends StatefulWidget {
  const MilgramScreen({super.key});

  @override
  State<MilgramScreen> createState() => _MilgramScreenState();
}

class _MilgramScreenState extends State<MilgramScreen> {
  /// Switches pulled so far, -1 before the start.
  int _gelegt = -1;
  int _nein = 0;
  bool _ende = false;

  void _weiter() => setState(() {
        _gelegt++;
        if (_gelegt == 30) _ende = true;
      });

  void _hoerAuf() => setState(() {
        if (_nein == milgramSaetze.length) {
          _ende = true;
        } else {
          _nein++;
        }
      });

  @override
  Widget build(BuildContext context) {
    final volt = _gelegt * 15;
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Wann hättest du aufgehört?',
      children: _gelegt < 0
          ? [
              const Text(
                  'Du hast dich auf eine Zeitungsanzeige gemeldet. Es geht '
                  'angeblich um Gedächtnis und Lernen. Du bist der Lehrer. Im '
                  'Nebenraum sitzt ein freundlicher Mann, der sich Wortpaare '
                  'merken soll. Bei jedem Fehler legst du einen Schalter um. '
                  'Er bekommt dann einen Stromschlag, jedes Mal 15 Volt mehr.',
                  style: _text),
              const SizedBox(height: 12),
              const Text(
                  'In Wahrheit floss nie Strom, und der Mann war eingeweiht. '
                  'Du weißt das. Die Menschen von damals wussten es nicht.',
                  style: _leise),
              const SizedBox(height: 20),
              FilledButton(
                  style: _voll,
                  onPressed: _weiter,
                  child: const Text('An das Schaltpult setzen')),
            ]
          : _ende
              ? [
                  Text(
                      volt == 0
                          ? 'Du hast keinen einzigen Schalter umgelegt.'
                          : 'Dein letzter Schalter: $volt Volt.',
                      style: _text.copyWith(
                          fontSize: 22, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  Text(milgramVergleich(volt), style: _text),
                  const WissenTitel('Was danach herauskam'),
                  const Text(
                      'Milgram wiederholte den Versuch in vielen Fassungen. '
                      'Weigerten sich zwei andere Lehrer, gingen nur 4 von 40 '
                      'bis zum Ende. In einem einfachen Büro statt an der '
                      'berühmten Universität war es knapp die Hälfte.',
                      style: _text),
                  const SizedBox(height: 10),
                  const Text(
                      'Die Psychologin Gina Perry las später die Unterlagen. '
                      'Sie kritisierte, dass viele Teilnehmer den Schwindel '
                      'ahnten und dass der Versuchsleiter stärker drängte als '
                      'vorgesehen. Viele Forscher halten den Versuch außerdem '
                      'für unfair, weil die Menschen sehr litten. Heute dürfte '
                      'man ihn so nicht mehr machen.',
                      style: _text),
                  const WissenTitel('Was dir das bringt'),
                  const Text(
                      'Der erste Schritt war harmlos, jeder weitere nur ein '
                      'bisschen größer. Überleg dir deshalb vorher, wo Schluss '
                      'ist. Und such dir jemanden, der mit dir Nein sagt.',
                      style: _text),
                  ..._quellen('gehorsam'),
                  const SizedBox(height: 14),
                  OutlinedButton(
                      style: _rand,
                      onPressed: () => setState(() {
                            _gelegt = -1;
                            _nein = 0;
                            _ende = false;
                          }),
                      child: const Text('Noch einmal')),
                ]
              : [
                  Text('Schalter ${_gelegt + 1} von 30', style: _leise),
                  const SizedBox(height: 6),
                  Text('${volt + 15} Volt',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 40,
                          fontWeight: FontWeight.w600)),
                  Text(milgramStufe(_gelegt + 1),
                      style: _text.copyWith(color: _gold)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: _gelegt / 30,
                    color: _gold,
                    backgroundColor: Colors.white12,
                    minHeight: 6,
                  ),
                  const SizedBox(height: 18),
                  Text(milgramLage(_gelegt + 1), style: _text),
                  if (_nein > 0) ...[
                    const SizedBox(height: 12),
                    Text(
                        'Der Versuchsleiter sagt: „${milgramSaetze[_nein - 1]}“',
                        style: _text.copyWith(fontWeight: FontWeight.w600)),
                  ],
                  const SizedBox(height: 22),
                  FilledButton(
                      style: _voll,
                      onPressed: _weiter,
                      child: const Text('Schalter umlegen')),
                  const SizedBox(height: 10),
                  OutlinedButton(
                      style: _rand,
                      onPressed: _hoerAuf,
                      child: Text(_nein == 0
                          ? 'Ich höre auf'
                          : 'Nein, ich höre wirklich auf')),
                ],
    );
  }
}

class AschScreen extends StatefulWidget {
  const AschScreen({super.key});

  @override
  State<AschScreen> createState() => _AschScreenState();
}

class _AschScreenState extends State<AschScreen> {
  int _bei = 0;

  /// How many of the six others have spoken.
  int _gesagt = 0;
  int _mitgegangen = 0;
  int? _wahl;

  void _waehle(int i) => setState(() {
        _wahl = i;
        final r = aschRunden[_bei];
        if (r.gruppe != r.richtig && i == r.gruppe) _mitgegangen++;
      });

  Widget _linie(double hoehe, String name) => Semantics(
        label: name,
        child: ExcludeSemantics(
          child: Column(children: [
            SizedBox(
              height: 160,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                    width: 5, height: 160 * hoehe, color: Colors.white),
              ),
            ),
            const SizedBox(height: 8),
            Text(name, style: _leise),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final fallen = aschRunden.where((r) => r.gruppe != r.richtig).length;
    if (_bei == aschRunden.length) {
      return WBSubPage(
        world: WBWorld.vorhang,
        title: 'Welche Linie ist gleich lang?',
        children: [
          Text(
              _mitgegangen == 0
                  ? 'Du bist bei deiner Meinung geblieben, auch als alle '
                      'anderen falsch lagen.'
                  : 'Bei $_mitgegangen von $fallen falschen Runden hast du '
                      'dasselbe gesagt wie die Gruppe.',
              style: _text.copyWith(fontSize: 19)),
          const WissenTitel('Was damals geschah'),
          const Text(
              'Die anderen im Raum waren eingeweiht und gaben zwölfmal '
              'absichtlich die falsche Antwort. Etwa jede dritte Antwort '
              'der echten Testpersonen war dann ebenfalls falsch. Drei von '
              'vier gaben mindestens einmal nach.',
              style: _text),
          const SizedBox(height: 10),
          const Text(
              'Man kann es auch andersherum lesen: Zwei von drei Antworten '
              'blieben trotz des Drucks richtig. Und sobald ein Einziger '
              'anders antwortete als die Gruppe, trauten sich die meisten '
              'wieder. 2023 kam eine Wiederholung in der Schweiz auf '
              'ähnliche Zahlen.',
              style: _text),
          const WissenTitel('Was dir das bringt'),
          const Text(
              'Wenn du im Kopf schon Nein sagst und alle nicken, sprich es '
              'aus. Vielleicht wartet jemand nur darauf.',
              style: _text),
          ..._quellen('linien'),
          const SizedBox(height: 14),
          OutlinedButton(
              style: _rand,
              onPressed: () => setState(() {
                    _bei = 0;
                    _gesagt = 0;
                    _mitgegangen = 0;
                    _wahl = null;
                  }),
              child: const Text('Noch einmal')),
        ],
      );
    }
    final r = aschRunden[_bei];
    const namen = ['A', 'B', 'C'];
    return WBSubPage(
      world: WBWorld.vorhang,
      title: 'Welche Linie ist gleich lang?',
      children: [
        if (_bei == 0) ...[
          const Text(
              'Du sitzt mit sechs Fremden in einem Raum. Alle sagen '
              'nacheinander laut, welche Linie so lang ist wie die linke. Du '
              'bist als Letzter dran.',
              style: _leise),
          const SizedBox(height: 10),
        ],
        Text('Runde ${_bei + 1} von ${aschRunden.length}', style: _leise),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _linie(r.vorlage, 'Vorlage')),
          Container(width: 1, height: 170, color: Colors.white24),
          for (var i = 0; i < 3; i++)
            Expanded(child: _linie(r.linien[i], namen[i])),
        ]),
        const SizedBox(height: 18),
        for (var i = 0; i < _gesagt; i++)
          Text('Person ${i + 1}: „${namen[r.gruppe]}“', style: _text),
        if (_gesagt < 6) ...[
          const SizedBox(height: 12),
          FilledButton(
              style: _voll,
              onPressed: () => setState(() => _gesagt++),
              child: Text(_gesagt == 0
                  ? 'Die erste Person hören'
                  : 'Die nächste Person hören')),
        ] else ...[
          const SizedBox(height: 14),
          const Text('Was sagst du laut?', style: _text),
          const SizedBox(height: 8),
          Row(children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white70,
                    minimumSize: const Size.fromHeight(52),
                    side: BorderSide(
                        width: _wahl == i ? 2 : 1,
                        color: _wahl == i ? _gold : Colors.white38),
                  ),
                  onPressed: _wahl == null ? () => _waehle(i) : null,
                  child: Text(namen[i]),
                ),
              ),
            ],
          ]),
          if (_wahl != null) ...[
            const SizedBox(height: 14),
            Text(
                r.gruppe == r.richtig
                    ? 'Die gleich lange Linie ist ${namen[r.richtig]}.'
                    : _wahl == r.richtig
                        ? 'Stimmt, es ist ${namen[r.richtig]}. Die anderen '
                            'schauen dich komisch an.'
                        : 'Die gleich lange Linie wäre ${namen[r.richtig]} '
                            'gewesen.',
                style: _text),
            const SizedBox(height: 12),
            FilledButton(
                style: _voll,
                onPressed: () => setState(() {
                      _bei++;
                      _gesagt = 0;
                      _wahl = null;
                    }),
                child: const Text('Weiter')),
          ],
        ],
      ],
    );
  }
}
