// Lexicon of healing plants, one page per plant and the herbs of each month.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../../../data/heilkunde/hausmittel.dart';
import '../../../data/heilkunde/heilkunde_modell.dart';
import '../../../data/heilkunde/pflanzen.dart';
import '../../../theme/wb_cinematic_tokens.dart';
import '../../../widgets/merk_knopf.dart';
import '../../../widgets/wb/wb_world_home.dart';
import '../../../widgets/welten/wissen_bausteine.dart';
import '../../energie/jahreslauf/jahreslauf_teile.dart';
import '../../shared/akten/akten_screen.dart';
import 'hausmittel_screen.dart';
import 'heilkunde_teile.dart';
import 'studien_screen.dart';
import '../../../utils/suche.dart';

/// Plants whose name, Latin name or folk name contains [suche] and that are
/// used for [thema] (empty for all).
List<HeilPflanze> findePflanzen(String suche, [String thema = '']) {
  final s = suche.trim().toLowerCase();
  return [
    for (final p in heilPflanzen)
      if ((thema.isEmpty || p.hilft.contains(thema)) &&
          sucheTrifft(s, [p.name, p.lat, ...p.weitere]))
        p,
  ];
}

class PflanzenScreen extends StatefulWidget {
  const PflanzenScreen({super.key});

  @override
  State<PflanzenScreen> createState() => _PflanzenScreenState();
}

class _PflanzenScreenState extends State<PflanzenScreen> {
  final _suche = TextEditingController();
  String _thema = '';

  @override
  void dispose() {
    _suche.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final liste = findePflanzen(_suche.text, _thema);
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Heilpflanzen',
      children: [
        Text(
          '${heilPflanzen.length} Pflanzen mit Foto: woran du sie erkennst, '
          'wofür man sie nutzt und womit man sie verwechseln kann.',
          style: jlText,
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _suche,
          onChanged: (_) => setState(() {}),
          style: jlText,
          decoration: const InputDecoration(
            labelText: 'Pflanze suchen',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 14),
        HeilAuswahl<String>(
          werte: const {'': 'Alle', ...beschwerden},
          gewaehlt: _thema,
          onWahl: (t) => setState(() => _thema = t),
        ),
        const SizedBox(height: 10),
        if (liste.isEmpty)
          const Text(
            'Dazu haben wir keine Pflanze. Schau, ob oben noch ein Thema '
            'ausgewählt ist, oder schreib den Namen kürzer.',
            style: jlText,
          ),
        for (final p in liste) PflanzenZeile(p),
        const HeilHinweis(),
      ],
    );
  }
}

class PflanzenZeile extends StatelessWidget {
  const PflanzenZeile(this.pflanze, {super.key, this.text});
  final HeilPflanze pflanze;
  final String? text;

  @override
  Widget build(BuildContext context) => JlBildZeile(
        bild: pflanze.bild,
        titel: pflanze.name,
        text: text ?? heilThemen(pflanze),
        onTap: () => heilGeh(context, PflanzeScreen(pflanze: pflanze)),
      );
}

class PflanzeScreen extends StatelessWidget {
  const PflanzeScreen({super.key, required this.pflanze});
  final HeilPflanze pflanze;

  @override
  Widget build(BuildContext context) {
    final p = pflanze;
    final mittel = [
      for (final h in hausmittelThemen)
        if (h.pflanzen.contains(p.id)) h,
    ];
    return WBSubPage(
      world: WBWorld.ursprung,
      title: p.name,
      children: [
        AktenBildKarte(WBWorld.ursprung, p.bild),
        Text(
          p.lat,
          style: const TextStyle(
            color: jlGold,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(p.familie, style: jlSub),
        if (p.weitere.isNotEmpty)
          Text('Auch: ${p.weitere.join(', ')}', style: jlSub),
        MerkKnopf(quelle: 'heilkunde', id: 'pflanze/${p.id}'),
        HeilWarnung('Vorher lesen', p.achtung),
        JlAbschnitt('So erkennst du sie', p.erkennen),
        if (p.doppel.isNotEmpty) ...[
          const WissenTitel('Damit kann man sie verwechseln'),
          for (final d in p.doppel) _Doppel(d),
        ],
        JlAbschnitt('Wo sie wächst', p.ort),
        JlAbschnitt(
          'Wann man sammelt',
          p.monate.isEmpty
              ? (p.schutz.isEmpty
                  ? 'Diese Pflanze sammelst du besser nicht wild. Kauf sie im '
                      'Laden oder in der Apotheke.'
                  : p.schutz)
              : '${p.monate.map((m) => monatsnamen[m - 1]).join(', ')}. '
                  'Verwendet: ${p.teile}. ${p.schutz}',
        ),
        JlAbschnitt('Wofür man sie nutzt', p.nutzen),
        JlAbschnitt('So wird sie zubereitet', p.zubereitung),
        if (p.fachleute.isNotEmpty)
          JlAbschnitt('Was Fachstellen sagen', p.fachleute),
        JlAbschnitt('Im Lauf des Jahres', p.jahr),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () => heilGeh(context, StudienScreen(pflanze: p)),
          icon: const Icon(Icons.science_outlined),
          label: const Text('Studien dazu ansehen'),
        ),
        if (mittel.isNotEmpty) ...[
          const WissenTitel('Passende Hausmittel'),
          for (final h in mittel) HausmittelZeile(h),
        ],
        const HeilHinweis(),
      ],
    );
  }
}

class _Doppel extends StatelessWidget {
  const _Doppel(this.d);
  final Doppelgaenger d;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (d.bild case final b?) AktenBildKarte(WBWorld.ursprung, b),
            Text(
              d.giftig ? '${d.name}, giftig' : d.name,
              style: jlText.copyWith(
                fontWeight: FontWeight.w600,
                color: d.giftig ? jlGold : Colors.white,
              ),
            ),
            Text(d.lat, style: jlSub),
            const SizedBox(height: 4),
            Text(d.unterschied, style: jlText),
          ],
        ),
      );
}

/// What can be gathered in which month, with the poisonous doubles.
class KraeuterJahrScreen extends StatefulWidget {
  const KraeuterJahrScreen({super.key, this.monat});

  /// 1 to 12, today when missing.
  final int? monat;

  @override
  State<KraeuterJahrScreen> createState() => _KraeuterJahrScreenState();
}

class _KraeuterJahrScreenState extends State<KraeuterJahrScreen> {
  late int _monat = widget.monat ?? DateTime.now().month;

  String _zeile(HeilPflanze p) {
    final gift = [
      for (final d in p.doppel)
        if (d.giftig) d.name,
    ];
    return gift.isEmpty
        ? '${p.teile}.'
        : '${p.teile}. Giftige Doppelgänger: ${gift.join(', ')}.';
  }

  @override
  Widget build(BuildContext context) {
    final jetzt = [
      for (final p in heilPflanzen)
        if (p.monate.contains(_monat)) p,
    ];
    return WBSubPage(
      world: WBWorld.ursprung,
      title: 'Kräuter-Jahr',
      children: [
        const Text(
          'Was gerade wächst und was du davon sammeln kannst.',
          style: jlText,
        ),
        const SizedBox(height: 14),
        HeilAuswahl<int>(
          werte: {
            for (var m = 1; m <= 12; m++) m: monatsnamen[m - 1],
          },
          gewaehlt: _monat,
          onWahl: (m) => setState(() => _monat = m),
        ),
        WissenTitel(monatsnamen[_monat - 1]),
        Text(
          jetzt.length < 5
              ? 'Draußen ruht fast alles. Jetzt ist die Zeit für deine '
                  'getrockneten Vorräte.'
              : '${jetzt.length} Pflanzen kannst du in diesem Monat sammeln.',
          style: jlText,
        ),
        const SizedBox(height: 6),
        for (final p in jetzt) PflanzenZeile(p, text: _zeile(p)),
        const WissenTitel('So sammelst du richtig'),
        const Text(
          'Nimm nur, was du ganz sicher erkennst. Im Zweifel bleibt die '
          'Pflanze stehen.\n\n'
          'Erlaubt ist ein Handstrauß für dich selbst. In '
          'Naturschutzgebieten und Nationalparks ist das Sammeln verboten, '
          'geschützte Arten bleiben überall stehen.\n\n'
          'Lass immer den größten Teil wachsen. Meide Straßenränder, '
          'gespritzte Felder und Hundewege. Sammle an einem trockenen '
          'Vormittag und wasch alles gründlich.',
          style: jlText,
        ),
        const HeilWarnung(
          'Bei einer Verwechslung',
          'Ruf sofort die 112 oder den Giftnotruf an, auch wenn noch nichts '
              'zu spüren ist. Heb einen Rest der Pflanze auf.',
        ),
        const HeilHinweis(),
      ],
    );
  }
}
