// Ikigai: four questions, written down and kept in the diary. The overlaps
// of the answers are the result; every saved version can be compared.

import 'package:weltenbibliothek/utils/entwurf.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../services/ikigai_auswertung.dart';
import '../../services/selbst_ergebnisse.dart';
import '../../services/spirit_diary.dart';
import '../../theme/wb_cinematic_tokens.dart';
import '../../widgets/cinematic/wb_glass_app_bar.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_panel.dart';
import '../../widgets/welten/wissen_bausteine.dart';
import '../../widgets/restriction_gate.dart';

const _text = TextStyle(color: Colors.white, fontSize: 16, height: 1.5);
const _klein = TextStyle(color: Colors.white70, fontSize: 14, height: 1.5);

/// Key, question and a hint. The last one is what it all leads to.
const ikigaiFragen = [
  [
    'liebe',
    'Was tust du gern?',
    'Denk an Dinge, bei denen du die Zeit vergisst, auch an ganz kleine.',
  ],
  [
    'koennen',
    'Was kannst du gut?',
    'Wofür fragen dich andere um Rat?',
  ],
  [
    'welt',
    'Was brauchen die Menschen um dich herum?',
    'Wo fehlt etwas in deiner Familie, deiner Straße, deiner Arbeit?',
  ],
  [
    'leben',
    'Was trägt dich durch den Alltag?',
    'Was gibt dir ein Einkommen, einen festen Platz oder Halt?',
  ],
  [
    'satz',
    'Wofür stehst du morgens auf?',
    'Lies deine vier Antworten noch einmal. Was kommt in mehreren vor? '
        'Schreib einen Satz dazu.',
  ],
];

class IkigaiScreen extends StatefulWidget {
  const IkigaiScreen({super.key, this.vorschau});

  /// For preview pictures: answers to show instead of the saved ones.
  final Map<String, String>? vorschau;

  @override
  State<IkigaiScreen> createState() => _IkigaiScreenState();
}

class _IkigaiScreenState extends State<IkigaiScreen> {
  final _felder = {
    for (final f in ikigaiFragen) f[0]: EntwurfController('ikigai_${f[0]}'),
  };
  bool _laeuft = false;
  IkigaiErgebnis? _ergebnis;
  List<IkigaiFassung> _fassungen = [];

  @override
  void initState() {
    super.initState();
    _laden();
  }

  /// What was typed last comes first, then the saved sheet.
  Future<void> _laden() async {
    for (final c in _felder.values) {
      await c.laden();
    }
    final vorschau = widget.vorschau;
    if (vorschau != null) {
      _felder.forEach((k, c) => c.text = vorschau[k] ?? '');
      if (mounted) setState(() => _ergebnis = ikigaiAuswerten(vorschau));
      return;
    }
    final alt = await ladeSelbst(ikigaiSchluessel);
    var fassungen = await IkigaiFassungen.laden();
    // Sheets saved before versions existed count as the first version.
    if (fassungen.isEmpty && alt != null && alt.at != null) {
      fassungen = [IkigaiFassung(alt.at!, alt.werte)];
    }
    if (!mounted) return;
    setState(() {
      _fassungen = fassungen;
      if (alt != null) _ergebnis = ikigaiAuswerten(alt.werte);
    });
    if (alt == null) return;
    _felder.forEach((k, c) {
      if (c.text.isEmpty) c.text = alt.werte[k] ?? '';
    });
  }

  @override
  void dispose() {
    for (final c in _felder.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _speichern() async {
    final werte = {
      for (final e in _felder.entries)
        if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
    };
    final melden = ScaffoldMessenger.of(context);
    if (werte.isEmpty) {
      melden.showSnackBar(
          const SnackBar(content: Text('Schreib zuerst eine Antwort auf.')));
      return;
    }
    setState(() => _laeuft = true);
    try {
      await speichereSelbst(ikigaiSchluessel, werte);
      await IkigaiFassungen.hinzufuegen(werte);
      final fassungen = await IkigaiFassungen.laden();
      if (mounted) {
        setState(() {
          _ergebnis = ikigaiAuswerten(werte);
          _fassungen = fassungen;
        });
      }
      await SpiritDiary.saveNote(
        tool: 'Ikigai',
        result: [
          for (final f in ikigaiFragen)
            if (werte[f[0]] case final antwort?) '${f[1]}\n$antwort',
        ].join('\n\n'),
        note: '',
      );
      melden.showSnackBar(const SnackBar(
          content: Text('Dein Blatt steht jetzt in deinem Tagebuch.')));
    } catch (_) {
      melden.showSnackBar(const SnackBar(
          content: Text('Das Speichern hat nicht geklappt. Versuch es bitte '
              'noch einmal.')));
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) => WBScaffold(
        world: WBWorld.energie,
        backgroundColor: const Color(0xFF080609),
        appBar: const WBGlassAppBar(world: WBWorld.energie, title: 'Ikigai'),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            const Text(
              'Ikigai ist ein japanisches Alltagswort. Es meint das, was das '
              'Leben lebenswert macht. Das kann ein Mensch sein, ein Garten '
              'oder der erste Tee am Morgen. Es muss kein Beruf sein und '
              'nichts Großes.',
              style: _text,
            ),
            for (final (i, f) in ikigaiFragen.indexed) ...[
              WissenTitel(i < 4 ? '${i + 1}. ${f[1]}' : f[1]),
              WBPanel(
                world: WBWorld.energie,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f[2], style: _klein),
                    TextField(
                      controller: _felder[f[0]],
                      minLines: 2,
                      maxLines: 6,
                      style: _text,
                      decoration: const InputDecoration(
                        hintText: 'Schreib, was dir einfällt',
                        hintStyle: TextStyle(color: Colors.white54),
                        border: InputBorder.none,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _laeuft ? null : _speichern,
              child: const Text('Ins Tagebuch speichern'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Du kannst das Blatt jederzeit ändern. Jede Fassung bleibt mit '
              'Datum gespeichert, so siehst du später, was gleich geblieben '
              'ist.',
              style: _klein,
            ),
            if (_ergebnis case final e?) ..._ergebnisTeil(e),
            if (_fassungen.length > 1) ..._fassungenTeil(),
          ],
        ),
      );

  static const _gold = Color(0xFFEBBE3A);

  String _datum(DateTime d) => '${d.day}.${d.month}.${d.year}';

  String _liste(List<String> w) => w.isEmpty
      ? ''
      : w.length == 1
          ? '„${w.first}“'
          : '${w.take(w.length - 1).map((x) => '„$x“').join(', ')} und '
              '„${w.last}“';

  List<Widget> _ergebnisTeil(IkigaiErgebnis e) {
    final gefunden = [
      for (final (name, _, _, _) in ikigaiPaare)
        if (e.paare[name]!.isNotEmpty) name
    ];
    final String meaning;
    final String today;
    if (e.ausgefuellt < 4) {
      meaning = 'Du hast ${e.ausgefuellt} von 4 Bereichen ausgefüllt. '
          'Überschneidungen werden erst klar, wenn alle vier etwas enthalten.';
      today = 'Schreib heute zu dem leeren Bereich drei Stichworte, auch '
          'wenn sie dir klein vorkommen.';
    } else if (e.mitte.isNotEmpty) {
      meaning =
          '${_liste(e.mitte)} ${e.mitte.length == 1 ? 'taucht' : 'tauchen'} bei dir in drei oder vier '
          'Bereichen auf. Dort berühren sich Freude, Können, Bedarf und '
          'Halt am stärksten, das ist der Kern deines Ikigai.';
      today =
          'Nimm dir heute 15 Minuten für ${_liste(e.mitte.take(1).toList())}, '
          'ganz bewusst, und schreib danach auf, wie es sich angefühlt hat.';
    } else if (gefunden.isNotEmpty) {
      final erster = gefunden.first;
      meaning = 'Deine Antworten treffen sich bei: ${gefunden.join(', ')}. '
          'Noch fehlt ein Wort, das in drei Bereichen vorkommt. Das ist '
          'normal, das Bild wächst mit der Zeit.';
      today = 'Schau dir die $erster an (${_liste(e.paare[erster]!)}) und '
          'überlege, welcher dritte Bereich dazu passen könnte.';
    } else {
      meaning = 'In deinen vier Antworten kommt noch kein Wort zweimal vor. '
          'Das heißt nicht, dass nichts zusammenpasst, oft benutzt man nur '
          'verschiedene Worte für dasselbe.';
      today = 'Lies deine vier Antworten laut und unterstreiche im Kopf das '
          'Wort, das dir am meisten bedeutet. Schreib es in einen zweiten '
          'Bereich, wo es auch passt.';
    }
    return [
      const WissenTitel('Dein Ergebnis'),
      WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'Die App sucht Worte, die in mehreren deiner Antworten '
                'vorkommen, auch in anderer Form (Garten, Gärten, '
                'Gartenarbeit). Kleine Füllwörter zählen nicht.',
                style: _klein),
            const SizedBox(height: 10),
            if (e.mitte.isNotEmpty) ...[
              const Text('In der Mitte (drei oder vier Bereiche)',
                  style: TextStyle(
                      color: _gold, fontSize: 16, fontWeight: FontWeight.w700)),
              Text(_liste(e.mitte), style: _text),
              const SizedBox(height: 10),
            ],
            for (final (name, a, b, erklaerung) in ikigaiPaare)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$name: $erklaerung',
                        style: const TextStyle(
                            color: _gold,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                    Text(
                      e.paare[name]!.isEmpty
                          ? 'Noch kein gemeinsames Wort zwischen '
                              '„${ikigaiBereichName[a]}“ und '
                              '„${ikigaiBereichName[b]}“.'
                          : _liste(e.paare[name]!),
                      style: e.paare[name]!.isEmpty ? _klein : _text,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      SpiritForYou(
        meaning: meaning,
        today: today,
        question: 'Wofür würdest du morgens gern aufstehen, wenn Geld keine '
            'Rolle spielte?',
        source: 'Ikigai',
      ),
    ];
  }

  List<Widget> _fassungenTeil() {
    final neu = _fassungen.last;
    final alt = _fassungen[_fassungen.length - 2];
    final v = ikigaiVergleich(alt.werte, neu.werte);
    Widget zeile(String titel, List<String> w) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                  text: '$titel: ',
                  style: const TextStyle(
                      color: _gold, fontWeight: FontWeight.w600)),
              TextSpan(text: w.isEmpty ? 'nichts' : w.take(12).join(', ')),
            ]),
            style: _text,
          ),
        );
    return [
      const WissenTitel('Deine Fassungen im Vergleich'),
      Text(
          '${_fassungen.length} Fassungen gespeichert. Verglichen werden die '
          'letzten beiden: ${_datum(alt.wann)} und ${_datum(neu.wann)}.',
          style: _klein),
      const SizedBox(height: 8),
      zeile('Geblieben', v.geblieben),
      zeile('Neu dazu', v.neu),
      zeile('Nicht mehr dabei', v.weg),
      const SizedBox(height: 6),
      for (final f in _fassungen.reversed.take(6))
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            iconColor: _gold,
            collapsedIconColor: Colors.white54,
            title: Text('Fassung vom ${_datum(f.wann)}', style: _text),
            children: [
              for (final q in ikigaiFragen)
                if ((f.werte[q[0]] ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('${q[1]}\n${f.werte[q[0]]}', style: _klein),
                    ),
                  ),
            ],
          ),
        ),
    ];
  }
}
