// "Mystiker und Eingeweihte": the word of the day, the quiz, all voices and
// their common line through time.

import 'dart:async';

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/energie/mystiker.dart';
import '../../../data/energie/mystiker_modell.dart';
import '../../../data/spirit_practice.dart';
import '../../../services/energie/mystiker_speicher.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/restriction_gate.dart';
import '../../../widgets/wb/wb_panel.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../shared/erklaert/erklaert_screen.dart' show BildZeile;
import '../verborgene_lehren/lehr_bausteine.dart';
import '../verborgene_lehren/meister_screen.dart';
import 'mystiker_mensch_screen.dart';
import 'mystiker_quiz_screen.dart';
import 'reiki_sitzung_screen.dart' show UebungsBild;

class MystikerScreen extends StatefulWidget {
  const MystikerScreen({super.key, this.jetzt});

  /// For pictures and tests.
  final DateTime? jetzt;

  @override
  State<MystikerScreen> createState() => _MystikerScreenState();
}

class _MystikerScreenState extends State<MystikerScreen> {
  List<int>? _quiz;
  List<MystikUebungsTag> _geuebt = const [];

  DateTime get _jetzt => widget.jetzt ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final quiz = await MystikerSpeicher.quiz();
    final geuebt = await MystikerSpeicher.uebungen();
    if (!mounted) return;
    setState(() {
      _quiz = quiz;
      _geuebt = geuebt;
    });
  }

  Future<void> _geh(Widget seite) async {
    await Navigator.push<void>(
        context, MaterialPageRoute<void>(builder: (_) => seite));
    if (mounted) await _lade();
  }

  @override
  Widget build(BuildContext context) => RestrictionGate(
        scope: 'spirit_tools',
        page: true,
        child: WBSubPage(
          world: WBWorld.energie,
          title: 'Mystiker und Eingeweihte',
          children: [
            const UebungsBild('energie/mystiker/kopf.webp',
                label: 'Eine Kerze brennt in einer stillen Zelle aus Stein'),
            const SizedBox(height: 14),
            const Text(
              'Vierzehn Menschen, die mehr gesehen haben wollen als andere. '
              'Lies ihr Leben, hör ihre Worte im Original und übe das, was '
              'sie übten.',
              style: lehrText,
            ),
            const WissenTitel('Das Wort für heute'),
            MystikWortKarte(
              mystikWortAm(_jetzt).wort,
              name: mystikWortAm(_jetzt).mensch.name,
              onMensch: () => _geh(
                  MystikerMenschScreen(mensch: mystikWortAm(_jetzt).mensch)),
            ),
            const WissenTitel('Wer spricht zu dir?'),
            _quizKarte(),
            const WissenTitel('Deine Übungen'),
            _uebungsKarte(),
            const WissenTitel('Die vierzehn Stimmen'),
            for (final m in mystiker)
              BildZeile(
                oben: m.wann,
                titel: m.name,
                unter: m.kurz,
                bild: m.bild.datei,
                onTap: () => _geh(MystikerMenschScreen(mensch: m)),
              ),
            const WissenTitel('Mehr davon'),
            _weg('Alle auf einer Zeitlinie',
                () => _geh(const MystikerZeitScreen())),
            _weg('Vergessene Meister: dreizehn weniger bekannte Stimmen',
                () => _geh(const MeisterListeScreen())),
          ],
        ),
      );

  Widget _weg(String text, VoidCallback onTap) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(children: [
              Expanded(
                child: Text(text,
                    style: const TextStyle(color: Colors.white, fontSize: 16)),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white38),
            ]),
          ),
        ),
      );

  Widget _quizKarte() {
    final wahl = _quiz;
    final sieger =
        wahl == null ? null : mystikerMitId(mystikAuswertung(wahl).erste);
    return WBPanel(
      world: WBWorld.energie,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            sieger == null
                ? 'Sieben Fragen, dann weißt du, wessen Stimme gerade am '
                    'besten zu dir passt.'
                : 'Zuletzt sprach ${sieger.name} zu dir.',
            style: lehrText,
          ),
          const SizedBox(height: 14),
          LehrKnopf(
            sieger == null ? 'Fragen beantworten' : 'Ergebnis ansehen',
            onTap: () => _geh(MystikerQuizScreen(wahl: wahl)),
          ),
        ],
      ),
    );
  }

  Widget _uebungsKarte() {
    if (_geuebt.isEmpty) {
      return const WBPanel(
        world: WBWorld.energie,
        child: Text(
          'Zu jedem Menschen gehört eine geführte Übung von wenigen Minuten. '
          'Öffne eine Seite und probier sie aus. Danach siehst du hier, was '
          'du schon geübt hast.',
          style: lehrText,
        ),
      );
    }
    final letzte = _geuebt.first;
    final tage = MystikerSpeicher.tageInFolge(_geuebt, _jetzt);
    final wege = _geuebt.map((u) => u.id).toSet().length;
    return LehrKasten(
      titel: tage > 0 ? '${daysText(tage)} hintereinander' : 'Schon geübt',
      text:
          'Du hast ${_geuebt.length == 1 ? 'einmal' : '${_geuebt.length} Mal'} '
          'geübt und dabei $wege von ${mystiker.length} Wegen kennengelernt. '
          'Zuletzt: ${mystikerMitId(letzte.id)?.uebung.titel ?? 'eine Übung'}.',
    );
  }
}

/// A sentence with its edition and the way to the old page.
class MystikWortKarte extends StatelessWidget {
  const MystikWortKarte(this.wort, {super.key, this.name, this.onMensch});

  final MystikWort wort;
  final String? name;
  final VoidCallback? onMensch;

  @override
  Widget build(BuildContext context) => WBPanel(
        world: WBWorld.energie,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('„${wort.text}“', style: lehrOriginal),
            if (wort.deutsch.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('„${wort.original}“',
                  style: lehrText.copyWith(fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: 8),
            Text(
              '${wort.wo}. Aus: ${wort.fund.titel}.'
              '${wort.deutsch.isEmpty ? '' : ' Für die App ins Deutsche übertragen.'}',
              style: lehrSoft,
            ),
            if (wort.fund.nurLink)
              AusleiheKnopf(wort.fund.id)
            else
              OriginalKnopf.fund(wort.fund, satz: wort.original),
            if (name != null && onMensch != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(48, 48),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: onMensch,
                  child: Text('Mehr über $name',
                      style: const TextStyle(fontSize: 15)),
                ),
              ),
          ],
        ),
      );
}

enum _Zeit {
  alle('Alle', 0, 3000),
  frueh('Bis 1300', 0, 1300),
  mitte('1300 bis 1600', 1300, 1600),
  neu('1600 bis 1800', 1600, 1800),
  heute('Seit 1800', 1800, 3000);

  const _Zeit(this.label, this.von, this.bis);
  final String label;
  final int von;
  final int bis;
}

/// All stations of all voices on one line.
class MystikerZeitScreen extends StatefulWidget {
  const MystikerZeitScreen({super.key});

  @override
  State<MystikerZeitScreen> createState() => _MystikerZeitScreenState();
}

class _MystikerZeitScreenState extends State<MystikerZeitScreen> {
  _Zeit _zeit = _Zeit.alle;

  @override
  Widget build(BuildContext context) {
    final teil = [
      for (final e in mystikZeitlinie)
        if (e.jahr >= _zeit.von && e.jahr < _zeit.bis) e,
    ];
    return WBSubPage(
      world: WBWorld.energie,
      title: 'Zeitlinie',
      children: [
        const Text(
            'Von Basra bis Hastings, über zwölf Jahrhunderte. Tippe auf ein '
            'Ereignis, um den Menschen dazu zu öffnen.',
            style: lehrText),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final z in _Zeit.values)
              ChoiceChip(
                materialTapTargetSize: MaterialTapTargetSize.padded,
                showCheckmark: false,
                selectedColor: lehrGold,
                backgroundColor: const Color(0xFF1A1B1F),
                side: BorderSide(color: z == _zeit ? lehrGold : Colors.white24),
                label: Text(z.label,
                    style: TextStyle(
                        fontSize: 15,
                        color: z == _zeit ? Colors.black : Colors.white)),
                selected: z == _zeit,
                onSelected: (_) => setState(() => _zeit = z),
              ),
          ],
        ),
        const SizedBox(height: 12),
        for (final e in teil)
          Semantics(
            button: true,
            child: InkWell(
              onTap: () => Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => MystikerMenschScreen(mensch: e.mensch)),
              ),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0x1FFFFFFF))),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${e.wann} · ${e.mensch.name}',
                        style: const TextStyle(color: lehrGold, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(e.text, style: lehrText),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
