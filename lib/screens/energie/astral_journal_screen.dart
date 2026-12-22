// Journal for out-of-body experiences: own entries, ways that people describe,
// and what many of them report. Entries stay in a database on the device.

import 'package:weltenbibliothek/utils/entwurf.dart';
import 'package:weltenbibliothek/widgets/wb_skeleton.dart';
import 'package:sqflite/sqflite.dart'
    if (dart.library.html) '../../stubs/sqflite_stub.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/astral_tagebuch.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/welten/wissen_bausteine.dart';

const _gold = Color(0xFFEBBE3A);
const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _klein = TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);

const _merkmale = [
  'Fliegen',
  'Tunnel',
  'Licht',
  'Geräusche',
  'Vibration',
  'Schlaflähmung',
  'Spiegelwelt',
  'Begegnung',
  'Zeitreise',
  'Heilung',
  'Botschaft',
  'Gebäude',
];

class AstralWeg {
  const AstralWeg(this.name, this.text, this.schritte);

  final String name;
  final String text;
  final List<String> schritte;
}

/// Ways to fall asleep awake, from easy to hard.
const astralWege = <AstralWeg>[
  AstralWeg(
    'Im Traum merken, dass du träumst',
    'Wer tagsüber öfter prüft, ob er wach ist, macht das irgendwann auch im '
        'Traum. Dann merkst du, dass du träumst.',
    [
      'Frag dich mehrmals am Tag: Träume ich gerade?',
      'Lies dabei ein Wort zweimal. Im Traum verändert es sich oft.',
      'Schreib jeden Morgen deinen Traum auf.',
      'Achte darauf, was in deinen Träumen immer wieder vorkommt.',
    ],
  ),
  AstralWeg(
    'Das Seil',
    'Du stellst dir ein Seil vor, das über dir hängt, und kletterst in '
        'Gedanken hinauf.',
    [
      'Leg dich hin und werde ganz ruhig.',
      'Stell dir über dir ein dickes Seil vor.',
      'Greif in Gedanken danach. Dein Körper bleibt liegen.',
      'Zieh dich langsam Hand über Hand hinauf.',
    ],
  ),
  AstralWeg(
    'Der ruhige Ort',
    'Der Amerikaner José Silva lehrte, rückwärts zu zählen und dann in '
        'Gedanken an einen vertrauten Ort zu gehen.',
    [
      'Zähl langsam von zehn bis eins.',
      'Stell dir einen Ort vor, an dem du dich sicher fühlst.',
      'Geh dort umher und schau dir Einzelheiten an.',
      'Sag dir, wohin du heute möchtest.',
    ],
  ),
  AstralWeg(
    'Nachts kurz wach sein',
    'In den Morgenstunden träumt man am meisten. Manche stehen dann kurz auf '
        'und legen sich mit einem Vorsatz wieder hin. Mach das nur, wenn du '
        'am nächsten Tag ausschlafen kannst.',
    [
      'Steh nach fünf bis sechs Stunden Schlaf leise auf.',
      'Lies etwa eine halbe Stunde bei wenig Licht.',
      'Leg dich wieder hin und nimm dir vor, wach zu bleiben.',
      'Lass deinen Körper einschlafen.',
    ],
  ),
  AstralWeg(
    'Den Übergang beobachten',
    'Kurz vor dem Einschlafen sehen viele Menschen Bilder oder Muster. Hier '
        'schaust du ihnen zu, ohne einzuschlafen.',
    [
      'Leg dich hin und stell einen Unterarm senkrecht auf.',
      'Schau den Bildern hinter deinen Augen zu.',
      'Wenn du einschläfst, sinkt der Arm, und du wirst wieder wacher.',
      'Geh in Gedanken in eines der Bilder hinein.',
    ],
  ),
  AstralWeg(
    'Der Weg von Robert Monroe',
    'Der Amerikaner Robert Monroe beschrieb in seinen Büchern, wie er sich '
        'entspannte, ein Zittern spürte und sich dann aus dem Körper rollte.',
    [
      'Entspann dich mit zehn tiefen Atemzügen.',
      'Beobachte die Bilder vor dem Einschlafen.',
      'Wenn du ein Summen oder Zittern spürst, bleib ruhig.',
      'Stell dir vor, du drehst dich zur Seite wie im Bett.',
    ],
  ),
  AstralWeg(
    'Wach in den Traum',
    'Dein Körper schläft ein, dein Geist bleibt wach. Dabei kannst du dich '
        'kurz nicht bewegen. Das ist ungefährlich und vergeht von selbst, '
        'fühlt sich aber manchmal unheimlich an.',
    [
      'Leg dich auf den Rücken und beweg dich nicht mehr.',
      'Zähl deine Atemzüge, während dein Körper schwer wird.',
      'Warte, bis aus den Bildern ein Traum wird.',
      'Wenn du Angst bekommst, beweg einen Finger. Dann wachst du auf.',
    ],
  ),
  AstralWeg(
    'Aus der Meditation',
    'Wer lange meditiert, spürt den eigenen Körper manchmal kaum noch. Das '
        'braucht viel Übung.',
    [
      'Meditiere mindestens eine halbe Stunde.',
      'Lass nacheinander Füße, Beine, Bauch und Arme los.',
      'Stell dir vor, du bist nur noch ein Punkt im Raum.',
      'Lass diesen Punkt weiter werden.',
    ],
  ),
];

/// What people often report, and what they make of it.
const astralBilder = <List<String>>[
  ['Tunnel oder Tor', 'Viele nennen das den Übergang in eine andere Welt.'],
  ['Weißes Licht', 'Wer gläubig ist, sieht darin oft Gott oder einen Schutz.'],
  [
    'Sich selbst sehen',
    'Man schaut von oben auf den eigenen Körper. Das berichten auch '
        'Menschen nach einer Operation.'
  ],
  ['Fliegen', 'Für die meisten steht es für Freiheit.'],
  [
    'Silberne Schnur',
    'Sie soll den Reisenden mit seinem Körper verbinden. Das Bild stammt aus '
        'der Bibel, Prediger 12, Vers 6.'
  ],
  ['Spiegel', 'Man begegnet sich selbst, manchmal anders als erwartet.'],
  [
    'Verstorbene',
    'Viele empfinden so eine Begegnung als Trost und als Abschied.'
  ],
  ['Kristalle', 'In esoterischen Büchern speichern sie Wissen und Kraft.'],
  [
    'Bibliothek',
    'Viele denken dabei an die Akasha-Chronik, das große Gedächtnis der '
        'Theosophen.'
  ],
  ['Meer', 'Es gilt als Bild für Gefühle und für alles Unbewusste.'],
  ['Tempel', 'Ein Ort, an dem man etwas lernt oder geprüft wird.'],
  ['Sternenfeld', 'Man fühlt sich klein und zugleich mit allem verbunden.'],
];

class AstralJournalScreen extends StatefulWidget {
  const AstralJournalScreen({super.key});

  @override
  State<AstralJournalScreen> createState() => _AstralJournalScreenState();
}

class _AstralJournalScreenState extends State<AstralJournalScreen> {
  Database? _db;
  List<Map<String, dynamic>> _eintraege = const [];
  bool _laedt = true;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    _oeffnen();
  }

  Future<void> _oeffnen() async {
    try {
      _db = await oeffneAstralTagebuch();
      await _laden();
    } catch (e) {
      debugPrint('Astralreise-Tagebuch: $e');
      if (mounted) {
        setState(() {
          _laedt = false;
          _fehler = 'Dein Tagebuch ließ sich gerade nicht öffnen. Geh bitte '
              'zurück und versuch es noch einmal.';
        });
      }
    }
  }

  Future<void> _laden() async {
    final rows = await _db!.query('astral_entries', orderBy: 'date_iso DESC');
    if (mounted) {
      setState(() {
        _eintraege = rows;
        _laedt = false;
      });
    }
  }

  Future<void> _neu() => showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF16121C),
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => _Formular(speichern: _speichern),
      );

  /// False if the entry could not be written.
  Future<bool> _speichern(Map<String, dynamic> row) async {
    final db = _db;
    if (db == null) return false;
    try {
      await db.insert('astral_entries', row);
    } catch (e) {
      debugPrint('Astralreise-Tagebuch: $e');
      return false;
    }
    try {
      await _laden();
    } catch (e) {
      // The entry is safe, only the list is out of date.
      debugPrint('Astralreise-Tagebuch: $e');
    }
    return true;
  }

  Future<void> _loeschen(Map<String, dynamic> e) async {
    final ja = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eintrag löschen?'),
        content: const Text('Er lässt sich danach nicht zurückholen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Behalten')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Löschen')),
        ],
      ),
    );
    if (ja != true) return;
    try {
      await _db
          ?.delete('astral_entries', where: 'id = ?', whereArgs: [e['id']]);
      await _laden();
    } catch (error) {
      debugPrint('Astralreise-Tagebuch: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Das Löschen hat nicht geklappt. Versuch es bitte '
              'noch einmal.')));
    }
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
        length: 3,
        child: WBScaffold(
          world: WBWorld.energie,
          backgroundColor: const Color(0xFF080609),
          appBar: const WBGlassAppBar(
              world: WBWorld.energie, title: 'Astralreise-Tagebuch'),
          body: Column(
            children: [
              const TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: _gold,
                unselectedLabelColor: Colors.white70,
                indicatorColor: _gold,
                tabs: [
                  Tab(text: 'Deine Einträge'),
                  Tab(text: 'Wege'),
                  Tab(text: 'Was viele sehen'),
                ],
              ),
              Expanded(
                child: TabBarView(children: [_liste(), _wege(), _bilder()]),
              ),
            ],
          ),
        ),
      );

  Widget _liste() {
    if (_laedt) return const WBListLoading();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        if (_fehler != null)
          Text(_fehler!, style: _text)
        else ...[
          FilledButton(
              onPressed: _neu, child: const Text('Erfahrung aufschreiben')),
          const SizedBox(height: 14),
          if (_eintraege.isEmpty)
            const Text(
              'Hier steht noch nichts. Schreib auf, was du erlebt hast, auch '
              'wenn es nur ein kurzer Moment war. Deine Einträge bleiben auf '
              'diesem Handy.',
              style: _text,
            ),
          if (_eintraege.isNotEmpty) ...[
            _fuerDich(),
            const SizedBox(height: 14),
          ],
          for (final e in _eintraege) _karte(e),
        ],
      ],
    );
  }

  /// Built from the own entries: how many, the image that comes back most
  /// and the way tried last.
  Widget _fuerDich() {
    final zahl = <String, int>{};
    for (final e in _eintraege) {
      for (final t in '${e['tags'] ?? ''}'.split(',')) {
        if (t.trim().isNotEmpty) zahl[t.trim()] = (zahl[t.trim()] ?? 0) + 1;
      }
    }
    final oft = zahl.entries.isEmpty
        ? null
        : zahl.entries.reduce((a, b) => b.value > a.value ? b : a);
    final n = _eintraege.length;
    final weg = '${_eintraege.first['technique'] ?? ''}'.trim();
    final anzahl = n == 1 ? 'eine Erfahrung' : '$n Erfahrungen';
    return SpiritForYou(
      meaning: oft == null || oft.value < 2
          ? 'Du hast $anzahl aufgeschrieben. Ob so etwas Traum, '
              'Vorstellung oder mehr ist, ist nicht geklärt. Wichtig ist, '
              'was es dir zeigt.'
          : 'Du hast $anzahl aufgeschrieben. Am häufigsten kommt bei dir '
              '„${oft.key}“ vor (${oft.value}-mal). Das ist dein '
              'wiederkehrendes Bild, achte darauf, wann es auftaucht.',
      today: weg.isNotEmpty
          ? 'Probier heute Abend noch einmal deinen Weg „$weg“, kurz vor dem '
              'Einschlafen und höchstens zehn Minuten. Dein Schlaf geht vor.'
          : 'Frag dich heute dreimal: Träume ich gerade? Lies dabei ein Wort '
              'zweimal. Das ist der leichteste Weg unter „Wege“.',
      question: 'Was hat dich bei deiner letzten Erfahrung am meisten '
          'berührt?',
      source: 'Astralreisen',
    );
  }

  Widget _karte(Map<String, dynamic> e) {
    final tag = DateTime.tryParse('${e['date_iso']}');
    final merkmale = '${e['tags'] ?? ''}'.split(',').where((t) => t != '');
    String teile(Object? wert) =>
        '${(((wert as num?) ?? 0.5) * 10).round()} von 10';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tag == null ? '' : '${tag.day}.${tag.month}.${tag.year}',
                    style: const TextStyle(
                        color: _gold,
                        fontSize: 16,
                        fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  tooltip: 'Eintrag löschen',
                  onPressed: () => _loeschen(e),
                  icon: const Icon(Icons.delete_outline,
                      color: Colors.white54, size: 22),
                ),
              ],
            ),
            PlainText('${e['description'] ?? ''}', style: _text),
            const SizedBox(height: 8),
            Text(
              [
                '${e['duration_min'] ?? 0} Minuten',
                'Eindruck ${e['quality'] ?? 3} von 5',
                'Wie klar: ${teile(e['vividness'])}',
                'Wie gut gelenkt: ${teile(e['control'])}',
                if ('${e['technique'] ?? ''}' != '') 'Weg: ${e['technique']}',
                if (merkmale.isNotEmpty) merkmale.join(', '),
              ].join('\n'),
              style: _klein,
            ),
          ],
        ),
      ),
    );
  }

  Widget _wege() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          const Text(
            'So beschreiben Menschen ihren Weg zu einer außerkörperlichen '
            'Erfahrung, vom leichtesten zum schwersten. Es klappt nicht bei '
            'jedem, und das ist in Ordnung.',
            style: _text,
          ),
          const SizedBox(height: 10),
          const Text(
            'Dein Schlaf geht vor. Lass es sein, wenn du eine Psychose hattest, '
            'unter starken Ängsten leidest oder Epilepsie hast, und sprich '
            'mit deiner Ärztin oder deinem Arzt.',
            style: _klein,
          ),
          for (final w in astralWege) ...[
            WissenTitel(w.name),
            Text(w.text, style: _text),
            const SizedBox(height: 8),
            for (final (i, s) in w.schritte.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('${i + 1}. $s', style: _klein),
              ),
          ],
          const SizedBox(height: 18),
          const SpiritForYou(
            meaning: 'Alle diese Wege üben dasselbe: wach bleiben, während der '
                'Körper einschläft. Das braucht meist viele Versuche.',
            today: 'Such dir einen Weg aus und bleib eine Woche bei ihm, '
                'statt jeden Abend einen neuen zu probieren.',
            question: 'Welcher Weg spricht dich am meisten an, und warum?',
            source: 'Astralreisen',
          ),
        ],
      );

  Widget _bilder() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          const Text(
            'Diese Dinge tauchen in Berichten immer wieder auf. Was sie für '
            'dich bedeuten, weißt du selbst am besten.',
            style: _text,
          ),
          const SizedBox(height: 14),
          for (final b in astralBilder)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: '${b[0]}. ',
                      style: const TextStyle(
                          color: _gold, fontWeight: FontWeight.w700)),
                  TextSpan(text: b[1]),
                ]),
                style: _text,
              ),
            ),
        ],
      );
}

class _Formular extends StatefulWidget {
  const _Formular({required this.speichern});

  final Future<bool> Function(Map<String, dynamic> row) speichern;

  @override
  State<_Formular> createState() => _FormularState();
}

class _FormularState extends State<_Formular> {
  final _was = EntwurfController('astral_erlebnis');
  final _tags = <String>{};
  double _minuten = 20;
  double _eindruck = 3;
  double _klar = 0.5;
  double _gelenkt = 0.5;
  String _weg = '';
  bool _laeuft = false;
  bool _fehler = false;

  @override
  void initState() {
    super.initState();
    _was.laden().then((da) {
      if (da && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _was.dispose();
    super.dispose();
  }

  Future<void> _speichern() async {
    setState(() {
      _laeuft = true;
      _fehler = false;
    });
    final ok = await widget.speichern({
      'date_iso': DateTime.now().toIso8601String(),
      'duration_min': _minuten.round(),
      'quality': _eindruck.round(),
      'description': _was.text.trim(),
      'technique': _weg,
      'vividness': _klar,
      'control': _gelenkt,
      'tags': _tags.join(','),
    });
    // Only now the kept text may go, otherwise it would come back next time.
    if (ok) await _was.fertig();
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() {
        _laeuft = false;
        _fehler = true;
      });
    }
  }

  Widget _regler(String frage, String wert, double jetzt, double von,
          double bis, int stufen, ValueChanged<double> setzen) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Text('$frage $wert', style: _text),
          Slider(
            value: jetzt,
            min: von,
            max: bis,
            divisions: stufen,
            label: wert,
            onChanged: (v) => setState(() => setzen(v)),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _was,
                minLines: 4,
                maxLines: 10,
                style: _text,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Was hast du erlebt?',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              _regler('Wie lange?', '${_minuten.round()} Minuten', _minuten, 5,
                  120, 23, (v) => _minuten = v),
              _regler('Wie war es?', '${_eindruck.round()} von 5', _eindruck, 1,
                  5, 4, (v) => _eindruck = v),
              _regler(
                  'Wie klar hast du gesehen?',
                  '${(_klar * 10).round()} von 10',
                  _klar,
                  0,
                  1,
                  10,
                  (v) => _klar = v),
              _regler(
                  'Wie gut konntest du lenken?',
                  '${(_gelenkt * 10).round()} von 10',
                  _gelenkt,
                  0,
                  1,
                  10,
                  (v) => _gelenkt = v),
              const SizedBox(height: 10),
              const Text('Welchen Weg hast du genommen?', style: _text),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final w in astralWege)
                    ChoiceChip(
                      label: Text(w.name),
                      selected: _weg == w.name,
                      onSelected: (an) =>
                          setState(() => _weg = an ? w.name : ''),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('Was kam vor?', style: _text),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final m in _merkmale)
                    FilterChip(
                      label: Text(m),
                      selected: _tags.contains(m),
                      onSelected: (an) =>
                          setState(() => an ? _tags.add(m) : _tags.remove(m)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (_fehler)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Das Speichern hat nicht geklappt. Dein Text ist noch da. '
                    'Versuch es bitte noch einmal.',
                    style: _text,
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed:
                      _laeuft || _was.text.trim().isEmpty ? null : _speichern,
                  child: const Text('Speichern'),
                ),
              ),
            ],
          ),
        ),
      );
}
