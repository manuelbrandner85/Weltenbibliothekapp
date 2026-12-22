// Lo Shu square of a birth date, and several names side by side.

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../data/geburt_extra_texte.dart';
import '../../services/lo_shu.dart';
import '../../services/spirit_calculations/numerology_engine.dart';
import '../../services/storage_service.dart';
import '../../widgets/energie/geburt_seite.dart';
import '../../widgets/energie/rechenweg_box.dart';
import '../../widgets/restriction_gate.dart';
import '../../widgets/spirit_for_you.dart';
import '../../widgets/wb/wb_box_decoration.dart';
import '../../widgets/wb/wb_world_home.dart';
import 'calculators/numerology_calculator_screen.dart';
import 'spirit_people_screen.dart';

// ── Lo Shu ───────────────────────────────────────────────────────────────

class LoShuScreen extends StatelessWidget {
  const LoShuScreen({super.key, this.daten});

  /// For pictures and tests.
  final GeburtDaten? daten;

  Widget _feld(int n, int anzahl) {
    final da = anzahl > 0;
    return Expanded(
      child: Semantics(
        label: da
            ? '$n, ${loShuThemen[n - 1]}, $anzahl-mal'
            : '$n, ${loShuThemen[n - 1]}, nicht dabei',
        excludeSemantics: true,
        child: Container(
          height: 92,
          margin: const EdgeInsets.all(3),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: da ? const Color(0xFF2B2038) : const Color(0xFF141019),
            borderRadius: BorderRadius.circular(10),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(da ? '$n' * anzahl : '$n',
                    style: TextStyle(
                        color: da ? Colors.white : Colors.white30,
                        fontSize: 28,
                        fontWeight: da ? FontWeight.w700 : FontWeight.w400)),
                Text(loShuThemen[n - 1],
                    style: TextStyle(
                        color: da ? geburtAkzent : Colors.white54,
                        fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _ergebnis(BuildContext context, GeburtDaten d) {
    final zahlen = loShuZahlen(d.person.birthDate);
    final voll = volleLinien(zahlen);
    final leer = leereLinien(zahlen);
    final meiste = zahlen.values.reduce((a, b) => a > b ? a : b);
    final haeufig = [
      for (final e in zahlen.entries)
        if (e.value == meiste) e.key,
    ];
    final themen = haeufig.map((n) => loShuThemen[n - 1]).join(' und ');
    final b = d.person.birthDate;
    return [
      ZeichenKarte(
        titel: 'Dein Quadrat',
        wert: 'Am häufigsten: ${haeufig.join(' und ')}',
        children: [
          Column(children: [
            for (var row = 0; row < 3; row++)
              Row(children: [
                for (var col = 0; col < 3; col++)
                  _feld(loShu[row * 3 + col], zahlen[loShu[row * 3 + col]]!),
              ]),
          ]),
          const Text(
              'Helle Felder stecken in deinem Geburtsdatum, dunkle nicht. '
              'Dunkel heißt nicht schlecht: Das darfst du üben.',
              style: geburtKlein),
        ],
      ),
      ZeichenKarte(
        titel: 'Deine Linien',
        wert: voll.isEmpty
            ? 'Keine Linie ist ganz voll'
            : voll.length == 1
                ? 'Eine volle Linie'
                : '${voll.length} volle Linien',
        children: [
          for (final i in voll)
            ZeichenZeile(loShuLinien[i].join(', '), loShuStaerken[i],
                stark: true),
          if (voll.isEmpty)
            const Text(
                'Das ist ganz normal. Deine Kraft liegt dann in den Zahlen, '
                'die oft vorkommen.',
                style: geburtText),
          if (leer.isNotEmpty) ...[
            const Text('Zum Üben, weil hier alle drei Felder leer sind:',
                style: geburtText),
            for (final i in leer)
              ZeichenZeile(loShuLinien[i].join(', '), loShuUebungen[i]),
          ],
        ],
      ),
      SpiritForYou(
        meaning: [
          'Am stärksten klingt bei dir: $themen.',
          if (voll.isNotEmpty) loShuStaerken[voll.first],
        ].join(' '),
        today: leer.isNotEmpty
            ? loShuUebungen[leer.first]
            : 'Schreib heute auf, was dir leichter fällt als anderen.',
        question: 'Welches Feld in deinem Quadrat möchtest du stärken?',
        source: 'Lo-Shu-Quadrat',
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: geburtAkzent,
            minimumSize: const Size(0, 44),
          ),
          icon: const Icon(Icons.calculate_outlined, size: 19),
          label: const Text('Deine Zahlen in der Numerologie'),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
                builder: (_) => const NumerologyCalculatorScreen()),
          ),
        ),
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Lo-Shu-Quadrat',
        ueberlieferung: 'lo_shu',
        accent: geburtAkzent,
        schritte: [
          RechenSchritt('Häufigste Zahl', haeufig.join(' und '),
              merken: d.istIch,
              rechnung: 'Wir tragen jede Ziffer aus ${b.day}.${b.month}.'
                  '${b.year} in ihr Feld ein. Nullen zählen nicht mit.'),
          const RechenSchritt('Das Quadrat', '4 9 2, 3 5 7, 8 1 6',
              merken: false,
              rechnung: 'Jede Reihe, jede Spalte und jede Schräge ergibt 15.'),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => GeburtSeite(
        titel: 'Lo-Shu-Quadrat',
        einleitung: 'In diesem alten chinesischen Quadrat hat jede Zahl ihren '
            'festen Platz. Wir legen die Ziffern deines Geburtstags hinein. '
            'So siehst du, was bei dir oft vorkommt.',
        daten: daten,
        ergebnis: _ergebnis,
      );
}

// ── Names ────────────────────────────────────────────────────────────────

/// One name compared with the first one.
class NamenZeile {
  const NamenZeile(this.name, this.zahl, this.naehe, this.titel, this.grund);
  final String name;
  final int zahl;

  /// Null for the first name, which the others are compared with.
  final ZahlenNaehe? naehe;
  final String titel;
  final String grund;
}

/// Every name gets its number; each further name is compared with the first,
/// not only the last one.
List<NamenZeile> namenVergleichen(List<String> namen) {
  if (namen.isEmpty) return const [];
  final zahlen = [
    for (final n in namen) NumerologyEngine.calculateNameNumber(n, ''),
  ];
  final zeilen = [NamenZeile(namen[0], zahlen[0], null, 'Ausgangsname', '')];
  for (var i = 1; i < namen.length; i++) {
    final (titel, grund) =
        NumerologyEngine.compatibilityReason(zahlen[0], zahlen[i]);
    zeilen.add(NamenZeile(
        namen[i],
        zahlen[i],
        NumerologyEngine.compatibilityKind(zahlen[0], zahlen[i]),
        titel,
        grund));
  }
  return zeilen;
}

class NamenVergleichScreen extends StatefulWidget {
  const NamenVergleichScreen({super.key, this.namen});

  /// Fixed names for pictures and tests; otherwise the first comes from the
  /// profile.
  final List<String>? namen;

  @override
  State<NamenVergleichScreen> createState() => _NamenVergleichScreenState();
}

class _NamenVergleichScreenState extends State<NamenVergleichScreen> {
  static const _hoechstens = 4;
  late final List<TextEditingController> _felder = [
    for (final n in widget.namen ?? const ['', ''])
      TextEditingController(text: n),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.namen == null) _laden();
  }

  Future<void> _laden() async {
    try {
      final p = await StorageService().loadEnergieProfile();
      final name = '${p?.firstName ?? ''} ${p?.lastName ?? ''}'.trim();
      if (!mounted || name.isEmpty || _felder.first.text.isNotEmpty) return;
      setState(() => _felder.first.text = name);
    } catch (e) {
      // The field then simply stays empty.
      debugPrint('NamenVergleich: $e');
    }
  }

  @override
  void dispose() {
    for (final c in _felder) {
      c.dispose();
    }
    super.dispose();
  }

  /// Fills the first empty field, or adds one.
  void _eintragen(String name) => setState(() {
        final frei = _felder.indexWhere((c) => c.text.trim().isEmpty);
        if (frei >= 0) {
          _felder[frei].text = name;
        } else {
          _felder.add(TextEditingController(text: name));
        }
      });

  void _entfernen(int i) {
    final weg = _felder[i];
    setState(() => _felder.removeAt(i));
    // The field is still mounted until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => weg.dispose());
  }

  Widget _feld(int i) => Padding(
        key: ObjectKey(_felder[i]),
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: _felder[i],
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                labelText: '${i + 1}. Name',
                counterText: '',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (_felder.length > 2)
            IconButton(
              tooltip: 'Namen entfernen',
              icon: const Icon(Icons.close, color: Colors.white54),
              onPressed: () => _entfernen(i),
            ),
        ]),
      );

  /// 11, 22 and 33 share the text of 2, 4 and 6.
  int _grund(int n) => NumerologyEngine.reduceMaster(n);

  String _klang(String name) =>
      namensKlang[_grund(NumerologyEngine.calculateNameNumber(name, '')) - 1];

  String _zahl(int n) => n == 0 ? 'keine' : '$n';

  String _naeheWort(ZahlenNaehe? n) => switch (n) {
        ZahlenNaehe.gleich => 'hat dieselbe Zahl',
        ZahlenNaehe.verwandt => 'ist ähnlich',
        ZahlenNaehe.verschieden => 'ergänzt ihn',
        null => '',
      };

  List<Widget> _ergebnis(List<String> namen) {
    final zeilen = namenVergleichen(namen);
    final zahlen = [for (final z in zeilen) z.zahl];
    final gleich = zahlen.toSet().length == 1;
    final klaenge =
        namen.map((n) => '„$n“ klingt ${_klang(n)}.').toList().join(' ');
    final erster = namen.first;
    return [
      for (var i = 0; i < namen.length; i++)
        ZeichenKarte(
          titel: namen[i],
          wert: 'Namenszahl ${zahlen[i]}',
          children: [
            Text('Der Name klingt ${_klang(namen[i])}.', style: geburtText),
            Column(children: [
              ZeichenZeile('Innen, aus den Vokalen',
                  _zahl(NumerologyEngine.calculateSoulNumber(namen[i], ''))),
              ZeichenZeile(
                  'Außen, aus den übrigen Buchstaben',
                  _zahl(NumerologyEngine.calculatePersonalityNumber(
                      namen[i], ''))),
              if (i > 0) ZeichenZeile('Neben „$erster“', zeilen[i].titel),
            ]),
            if (i > 0) Text(zeilen[i].grund, style: geburtKlein),
          ],
        ),
      SpiritForYou(
        meaning: gleich
            ? 'Alle Namen tragen die ${zahlen.first}. Nach der Zahlenlehre '
                'klingen sie gleich. Entscheide nach deinem Gefühl.'
            : '$klaenge Neben „$erster“: '
                '${[
                for (final z in zeilen.skip(1))
                  '„${z.name}“ ${_naeheWort(z.naehe)}'
              ].join(', ')}. '
                'Keiner ist besser. Nimm den, der sich richtig anfühlt.',
        today: [
          for (final z in zeilen.skip(1))
            '„${z.name}“: ${namensSchritt[_grund(z.zahl) - 1]}',
        ].join(' '),
        question: 'Bei welchem Namen fühlst du dich gemeint?',
        source: 'Namen vergleichen',
      ),
      const SizedBox(height: 6),
      RechenwegBox(
        tool: 'Namen vergleichen',
        ueberlieferung: 'numerologie',
        accent: geburtAkzent,
        schritte: [
          for (var i = 0; i < namen.length; i++)
            RechenSchritt(namen[i], '${zahlen[i]}',
                merken: false,
                rechnung: NumerologyEngine.explainNameNumber(namen[i], '',
                    label: 'Namenszahl')),
          if (!gleich)
            const RechenSchritt('Vergleich', 'Dreier-Einteilung',
                merken: false,
                rechnung: 'Jeder Name wird mit dem ersten verglichen. Die '
                    'Numerologie teilt die Zahlen in drei Gruppen: 1, 5, 7 '
                    '(Denken und Freiheit), 2, 4, 8 (Aufbauen und '
                    'Sicherheit), 3, 6, 9 (Gefühl und Ausdruck). Gleiche '
                    'Gruppe heißt ähnlich, andere Gruppe heißt ergänzend. '
                    'Eine Prozentzahl gibt es dafür nicht.'),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: _openPage(context),
      );

  Widget _openPage(BuildContext context) {
    final texte = [
      for (final c in _felder)
        if (c.text.trim().isNotEmpty)
          c.text.trim().replaceAll(RegExp(r'\s+'), ' '),
    ];
    // A name without letters from A to Z has no number.
    final namen = [
      for (final t in texte)
        if (NumerologyEngine.calculateNameNumber(t, '') > 0) t,
    ];
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Namen vergleichen',
      children: [
        const WerkzeugFoto('Namen vergleichen'),
        const SizedBox(height: 14),
        const Text(
            'Geburtsname oder neuer Name, Künstlername oder ein Name fürs '
            'Baby: Schreib bis zu vier Namen auf und sieh, wie sie klingen.',
            style: geburtText),
        const SizedBox(height: 14),
        for (var i = 0; i < _felder.length; i++) _feld(i),
        if (_felder.length < _hoechstens ||
            _felder.any((c) => c.text.trim().isEmpty))
          SpiritPersonButton(onPicked: (p) => _eintragen(p.fullName)),
        if (_felder.length < _hoechstens)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: geburtAkzent),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Noch ein Name'),
              onPressed: () =>
                  setState(() => _felder.add(TextEditingController())),
            ),
          ),
        const SizedBox(height: 8),
        if (texte.length > namen.length)
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: OffenHinweis(
                'Ein Name hat keine Buchstaben von A bis Z. Schreib ihn bitte '
                'so, wie man ihn mit unseren Buchstaben schreibt.'),
          ),
        if (namen.length >= 2)
          ..._ergebnis(namen)
        else
          const Text('Trag mindestens zwei Namen ein, dann geht es los.',
              style: geburtKlein),
      ],
    );
  }
}
